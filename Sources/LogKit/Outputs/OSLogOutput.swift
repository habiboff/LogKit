//
//  OSLogOutput.swift
//  LogKit
//
//  Created by Nahid Habibov on 30.06.26.
//

import Foundation
import OSLog

public final class OSLogOutput: LogOutput {

    private let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "com.logkit", category: "LogKit")

    public init() {}

    public func write(level: LogLevel, message: String, file: String, line: Int) {
        let formatted = "\(level.rawValue) : \(message)"
        switch level {
        case .info:    logger.info("\(formatted, privacy: .public)")
        case .warning: logger.warning("\(formatted, privacy: .public)")
        case .error:   logger.error("\(formatted, privacy: .public)")
        case .success: logger.debug("\(formatted, privacy: .public)")
        case .screen:  logger.debug("\(formatted, privacy: .public)")
        }
    }
}
