//
//  LogKitNetworkLogger.swift
//  LogKit
//
//  Created by Nahid Habibov on 30.06.26.
//

import Foundation

final class LogKitNetworkLogger {

    static let shared = LogKitNetworkLogger()

    private init() {}

    func log(request: URLRequest, response: HTTPURLResponse, data: Data, duration: TimeInterval) {
        let url = request.url?.absoluteString ?? "unknown"
        let method = request.httpMethod ?? "GET"
        let ms = String(format: "%.0f ms", duration * 1000)

        var output = ""
        output += "\n--------------------- NETWORK ---------------------\n"
        output += "\nURL: \(url)"
        output += "\nMethod: \(method)"
        output += "\nStatus Code: \(response.statusCode)"
        output += "\nDuration: \(ms)\n"

        if let headers = request.allHTTPHeaderFields, !headers.isEmpty {
            output += "\n-------------------------- HEADERS --------------------\n"
            headers.forEach { key, value in output += "[\(key): \(value)]\n" }
        }

        if let body = request.httpBody, let pretty = prettyPrinted(data: body) {
            output += "\n-------------------------- Request Body --------------------\n"
            output += pretty + "\n"
        }

        output += "\n-------------------------- Response Body --------------------\n"
        output += responseBody(data: data) + "\n"

        let level: LogLevel
        switch response.statusCode {
        case 200..<300: level = .success
        case 300..<400: level = .warning
        case 400..<500: level = .warning
        case 500..<600: level = .error
        default:        level = .error
        }
        LogKitLogger.shared.log(output, level: level)
    }

    func logError(_ error: Error, request: URLRequest) {
        let url = request.url?.absoluteString ?? "unknown"
        var output = "\n--------------------- NETWORK ERROR ---------------------\n"
        output += "\nURL: \(url)"
        output += "\nError: \(error.localizedDescription)\n"

        if let decodingError = error as? DecodingError {
            output += "\n-------------------------- Decode Detail --------------------\n"
            output += decodeErrorDetail(decodingError) + "\n"
        }

        LogKitLogger.shared.log(output, level: .error)
    }

    private func decodeErrorDetail(_ error: DecodingError) -> String {
        switch error {
        case .dataCorrupted(let context):
            return "Data Corrupted: \(context.debugDescription)"
        case .keyNotFound(let key, let context):
            return "Key '\(key.stringValue)' not found: \(context.debugDescription)\nCodingPath: \(context.codingPath)"
        case .typeMismatch(let type, let context):
            return "Type mismatch for '\(type)': \(context.debugDescription)\nCodingPath: \(context.codingPath)"
        case .valueNotFound(let type, let context):
            return "Value not found for '\(type)': \(context.debugDescription)\nCodingPath: \(context.codingPath)"
        default:
            return "Decoding error: \(error)"
        }
    }

    private func prettyPrinted(data: Data) -> String? {
        guard let json = try? JSONSerialization.jsonObject(with: data, options: .mutableContainers),
              let jsonData = try? JSONSerialization.data(withJSONObject: json, options: .prettyPrinted) else {
            return nil
        }
        return String(decoding: jsonData, as: UTF8.self)
    }

    private func responseBody(data: Data) -> String {
        if let pretty = prettyPrinted(data: data) {
            return pretty
        }
        let raw = String(decoding: data, as: UTF8.self)
        let extracted = extractStreamText(from: raw)
        return extracted.isEmpty ? raw : extracted
    }

    private func extractStreamText(from raw: String) -> String {
        var result = ""
        for line in raw.components(separatedBy: "\n") {
            guard line.hasPrefix("data:") else { continue }
            let jsonString = line.dropFirst(5).trimmingCharacters(in: .whitespaces)
            guard let jsonData = jsonString.data(using: .utf8),
                  let json = try? JSONSerialization.jsonObject(with: jsonData) as? [String: Any],
                  let type_ = json["type"] as? String,
                  type_ == "content_block_delta",
                  let delta = json["delta"] as? [String: Any],
                  let text = delta["text"] as? String else { continue }
            result += text
        }
        return result
    }
}
