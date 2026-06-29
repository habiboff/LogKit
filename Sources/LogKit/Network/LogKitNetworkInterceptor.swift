//
//  LogKitNetworkInterceptor.swift
//  LogKit
//
//  Created by Nahid Habibov on 30.06.26.
//

import Foundation

public final class LogKitNetworkInterceptor: URLProtocol {

    private var sessionTask: URLSessionDataTask?
    private var receivedData = Data()
    private var startTime: Date = Date()

    override public class func canInit(with request: URLRequest) -> Bool {
        guard URLProtocol.property(forKey: "LogKitHandled", in: request) == nil else { return false }
        return true
    }

    override public class func canonicalRequest(for request: URLRequest) -> URLRequest {
        return request
    }

    override public func startLoading() {
        let mutableRequest = (request as NSURLRequest).mutableCopy() as! NSMutableURLRequest
        URLProtocol.setProperty(true, forKey: "LogKitHandled", in: mutableRequest)

        startTime = Date()

        let session = URLSession(configuration: .default, delegate: self, delegateQueue: nil)
        sessionTask = session.dataTask(with: mutableRequest as URLRequest)
        sessionTask?.resume()
    }

    override public func stopLoading() {
        sessionTask?.cancel()
    }
}

extension LogKitNetworkInterceptor: URLSessionDataDelegate {

    public func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data) {
        receivedData.append(data)
        client?.urlProtocol(self, didLoad: data)
    }

    public func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive response: URLResponse, completionHandler: @escaping (URLSession.ResponseDisposition) -> Void) {
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        completionHandler(.allow)
    }

    public func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        let duration = Date().timeIntervalSince(startTime)

        if let error = error {
            LogKitNetworkLogger.shared.logError(error, request: request)
            client?.urlProtocol(self, didFailWithError: error)
        } else {
            if let httpResponse = task.response as? HTTPURLResponse {
                LogKitNetworkLogger.shared.log(request: request, response: httpResponse, data: receivedData, duration: duration)
            }
            client?.urlProtocolDidFinishLoading(self)
        }
    }
}
