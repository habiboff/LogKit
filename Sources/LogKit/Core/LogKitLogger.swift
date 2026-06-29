//
//  LogKitLogger.swift
//  LogKit
//
//  Created by Nahid Habibov on 30.06.26.
//

import Foundation

public protocol LogOutput {
    func write(level: LogLevel, message: String, file: String, line: Int)
}

public final class LogKitLogger {

    public static let shared = LogKitLogger()

    private var outputs: [LogOutput] = []
    private let queue = DispatchQueue(label: "com.logkit.logger", qos: .utility)

    private init() {}

    public func addOutput(_ output: LogOutput) {
        queue.async { self.outputs.append(output) }
    }

    public func log(
        _ message: String,
        level: LogLevel = .info,
        file: String = #file,
        line: Int = #line
    ) {
        #if DEBUG
        let fileName = (file as NSString).lastPathComponent
        queue.async {
            self.outputs.forEach { $0.write(level: level, message: message, file: fileName, line: line) }
        }
        #endif
    }
}
