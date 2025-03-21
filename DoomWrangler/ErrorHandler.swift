import Foundation
import SwiftUI
import os.log

/// A utility class for handling and recovering from errors in the app
class ErrorHandler {
    /// Singleton instance
    static let shared = ErrorHandler()
    
    /// Logger for the application
    private let logger = Logger(subsystem: "com.app.DoomWrangler", category: "ErrorHandler")
    
    /// Track whether we're in recovery mode
    private(set) var isInRecoveryMode = false
    
    /// Track errors that have been encountered
    private(set) var encounteredErrors: [String: Int] = [:]
    
    /// Private initializer for singleton
    private init() {
        logger.info("ErrorHandler initialized")
    }
    
    /// Log levels for messages
    enum LogLevel {
        case debug, info, warning, error, critical
    }
    
    /// Log a message with the specified log level
    func log(_ message: String, level: LogLevel = .info, file: String = #file, function: String = #function, line: Int = #line) {
        let fileName = URL(fileURLWithPath: file).lastPathComponent
        let logMessage = "[\(fileName):\(line)] \(function) - \(message)"
        
        switch level {
        case .debug:
            logger.debug("\(logMessage)")
        case .info:
            logger.info("\(logMessage)")
        case .warning:
            logger.warning("\(logMessage)")
        case .error:
            logger.error("\(logMessage)")
        case .critical:
            logger.critical("\(logMessage)")
        }
    }
    
    /// Record an error and determine if we should enter recovery mode
    func recordError(_ error: Error, context: String) {
        let errorKey = "\(context): \(error.localizedDescription)"
        encounteredErrors[errorKey, default: 0] += 1
        
        log("Error in \(context): \(error.localizedDescription)", level: .error)
        
        // If we've seen this error multiple times, activate recovery mode
        if encounteredErrors[errorKey, default: 0] > 2 {
            activateRecoveryMode()
        }
    }
    
    /// Record an error message string
    func recordError(_ message: String, context: String) {
        let errorKey = "\(context): \(message)"
        encounteredErrors[errorKey, default: 0] += 1
        
        log("Error in \(context): \(message)", level: .error)
        
        // If we've seen this error multiple times, activate recovery mode
        if encounteredErrors[errorKey, default: 0] > 2 {
            activateRecoveryMode()
        }
    }
    
    /// Activate recovery mode to stabilize the app
    func activateRecoveryMode() {
        guard !isInRecoveryMode else { return }
        
        isInRecoveryMode = true
        log("Entering recovery mode to stabilize the app", level: .warning)
        
        // Clear any caches or temporary state that might be corrupted
        UserDefaults.standard.removeObject(forKey: "temporaryAppState")
        
        // You could also reset other state here as needed
    }
    
    /// Reset recovery mode
    func resetRecoveryMode() {
        isInRecoveryMode = false
        encounteredErrors = [:]
        log("Exiting recovery mode", level: .info)
    }
}

/// A view modifier to apply error handling and recovery to any view
struct ErrorHandlingViewModifier: ViewModifier {
    @State private var hasError = false
    let context: String
    
    func body(content: Content) -> some View {
        content
            .onAppear {
                // Reset error state when view appears
                hasError = ErrorHandler.shared.isInRecoveryMode
                ErrorHandler.shared.log("View appeared: \(context)", level: .debug)
            }
            .onDisappear {
                ErrorHandler.shared.log("View disappeared: \(context)", level: .debug)
            }
            .background(
                ErrorHandler.shared.isInRecoveryMode ? 
                    Color.red.opacity(0.1) : Color.clear
            )
    }
}

extension View {
    /// Apply error handling to a view
    func withErrorHandling(context: String) -> some View {
        self.modifier(ErrorHandlingViewModifier(context: context))
    }
} 