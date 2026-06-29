//
//  ConsoleOutput.swift
//  LogKit
//
//  Created by Nahid Habibov on 30.06.26.
//

import Foundation

public final class ConsoleOutput: LogOutput {

    public init() {}

    private let formatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "MM/dd/yyyy HH:mm"
        return f
    }()

    public func write(level: LogLevel, message: String, file: String, line: Int) {
        let timestamp = formatter.string(from: Date())
        print("[\(timestamp)] \(level.rawValue) \(message)")
    }
}
