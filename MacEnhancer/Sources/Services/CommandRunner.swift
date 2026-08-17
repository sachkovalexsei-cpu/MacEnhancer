//
//  CommandRunner.swift
//  MacEnhancer
//
//  Secure command execution service for running shell commands
//

import Foundation
import os.log

final class CommandRunner {
    static let shared = CommandRunner()
    private let logger = Logger(subsystem: "com.macenhancer.app", category: "CommandRunner")
    
    private init() {}
    
    /// Execute a shell command with timeout and error handling
    /// - Parameters:
    ///   - command: The command to execute
    ///   - timeout: Maximum time to wait for command completion in seconds
    ///   - arguments: Optional arguments to pass to the command
    /// - Returns: Standard output as String
    /// - Throws: CommandError if command fails
    func executeCommand(
        _ command: String,
        timeout: TimeInterval = 10.0,
        arguments: [String] = []
    ) async throws -> String {
        logger.info("Executing command: \(command)")
        
        return try await withCheckedThrowingContinuation { continuation in
            let process = Process()
            let pipe = Pipe()
            let errorPipe = Pipe()
            
            process.executableURL = URL(fileURLWithPath: "/bin/bash")
            process.arguments = ["-c", command]
            process.standardOutput = pipe
            process.standardError = errorPipe
            process.currentDirectoryURL = FileManager.default.homeDirectoryForCurrentUser
            
            // Capture output
            var output = ""
            var errorOutput = ""
            
            pipe.fileHandleForReading.readabilityHandler = { fileHandle in
                let data = fileHandle.availableData
                if !data.isEmpty {
                    output += String(decoding: data, as: UTF8.self)
                }
            }
            
            errorPipe.fileHandleForReading.readabilityHandler = { fileHandle in
                let data = fileHandle.availableData
                if !data.isEmpty {
                    errorOutput += String(decoding: data, as: UTF8.self)
                }
            }
            
            // Handle process termination
            process.terminationHandler = { [weak process] proc in
                // Clean up handlers
                pipe.fileHandleForReading.readabilityHandler = nil
                errorPipe.fileHandleForReading.readabilityHandler = nil
                
                guard let proc = proc else {
                    continuation.resume(throwing: CommandError.unknownError("Process reference lost"))
                    return
                }
                
                let exitCode = proc.terminationStatus
                
                if exitCode == 0 {
                    self.logger.debug("Command succeeded: \(command)")
                    continuation.resume(returning: output.trimmingCharacters(in: .whitespacesAndNewlines))
                } else {
                    let errorMessage = errorOutput.isEmpty ? 
                        "Command exited with code \(exitCode)" : 
                        errorOutput.trimmingCharacters(in: .whitespacesAndNewlines)
                    self.logger.warning("Command failed: \(command) - \(errorMessage)")
                    continuation.resume(throwing: CommandError.executionFailed(errorMessage, exitCode: Int(exitCode)))
                }
            }
            
            do {
                try process.run()
                
                // Schedule timeout
                DispatchQueue.global().asyncAfter(deadline: .now() + timeout) {
                    if process.isRunning {
                        process.terminate()
                        
                        if process.isRunning {
                            process.forceTerminate()
                        }
                        
                        continuation.resume(throwing: CommandError.timeout(timeout))
                    }
                }
            } catch {
                self.logger.error("Failed to start process: \(error.localizedDescription)")
                continuation.resume(throwing: CommandError.processLaunchFailed(error.localizedDescription))
            }
        }
    }
    
    /// Execute a command that requires user confirmation (shows the command instead of running it)
    /// - Parameter command: The command to show
    /// - Returns: A formatted string showing the command for manual execution
    func getCommandForManualExecution(_ command: String) -> String {
        return """
        To execute this command manually in Terminal:
        
        \(command)
        
        Copy the command above and paste it into Terminal.app
        """
    }
    
    /// Check if a command would require elevated privileges
    /// - Parameter command: The command to check
    /// - Returns: True if the command appears to need sudo/admin access
    func requiresElevatedPrivileges(_ command: String) -> Bool {
        let privilegedPatterns = [
            "sudo",
            "pkexec",
            "/private/",
            "/System/",
            "/usr/bin/csrutil",
            "chown root",
            "chmod 777"
        ]
        
        return privilegedPatterns.contains { command.contains($0) }
    }
    
    /// Validate that a command is safe to execute
    /// - Parameter command: The command to validate
    /// - Returns: True if the command passes safety checks
    func isCommandSafe(_ command: String) -> Bool {
        let dangerousPatterns = [
            "rm -rf /",
            "rm -rf /*",
            "dd if=",
            ":(){:|:&};:",
            "mkfs",
            "newfs",
            "csrutil disable",
            "spctl --master-disable",
            "xattr -d com.apple.quarantine",
            "codesign --force --sign -"
        ]
        
        for pattern in dangerousPatterns {
            if command.lowercased().contains(pattern.lowercased()) {
                logger.warning("Blocked dangerous command: \(command)")
                return false
            }
        }
        
        return true
    }
}

// MARK: - Command Errors

enum CommandError: LocalizedError {
    case timeout(TimeInterval)
    case executionFailed(String, exitCode: Int?)
    case processLaunchFailed(String)
    case notAllowed(String)
    case unknownError(String)
    
    var errorDescription: String? {
        switch self {
        case .timeout(let duration):
            return "Command timed out after \(duration) seconds"
        case .executionFailed(let message, let exitCode):
            if let code = exitCode {
                return "Command failed with exit code \(code): \(message)"
            }
            return "Command failed: \(message)"
        case .processLaunchFailed(let message):
            return "Could not launch process: \(message)"
        case .notAllowed(let reason):
            return "Command not allowed: \(reason)"
        case .unknownError(let message):
            return "An unknown error occurred: \(message)"
        }
    }
    
    var failureReason: String? {
        switch self {
        case .timeout:
            return "The command took too long to complete"
        case .executionFailed:
            return "The command executed but returned an error"
        case .processLaunchFailed:
            return "Could not start the command"
        case .notAllowed:
            return "This command is blocked for safety reasons"
        case .unknownError:
            return "An unexpected error occurred"
        }
    }
    
    var recoverySuggestion: String? {
        switch self {
        case .timeout:
            return "Try running the command manually in Terminal, or contact support if the issue persists."
        case .executionFailed:
            return "Check that you have the necessary permissions and try again."
        case .processLaunchFailed:
            return "Restart the app and try again. If the problem continues, restart your Mac."
        case .notAllowed:
            return "This command is blocked because it could be dangerous. Contact support if you believe this is incorrect."
        case .unknownError:
            return "Try again or contact support with the error details."
        }
    }
}

// MARK: - Process Extension for Force Terminate

extension Process {
    func forceTerminate() {
        #if os(macOS)
        if processIdentifier > 0 {
            kill(processIdentifier, SIGKILL)
        }
        #endif
    }
}
