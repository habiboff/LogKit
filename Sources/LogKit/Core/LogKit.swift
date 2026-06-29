//
//  LogKit.swift
//  LogKit
//
//  Created by Nahid Habibov on 30.06.26.
//

import Foundation

public struct LogKit {

    public struct Configuration {
        public var enableNetwork: Bool
        public var screenTracking: ScreenTrackingMode
        public var outputs: [LogOutput]

        public enum ScreenTrackingMode {
            case swizzling
            case baseClass
            case both
        }

        public init(
            enableNetwork: Bool = true,
            screenTracking: ScreenTrackingMode = .both,
            outputs: [LogOutput] = [ConsoleOutput(), OSLogOutput()]
        ) {
            self.enableNetwork = enableNetwork
            self.screenTracking = screenTracking
            self.outputs = outputs
        }
    }

    public static func start(with configuration: Configuration = Configuration()) {
        #if DEBUG
        configuration.outputs.forEach { LogKitLogger.shared.addOutput($0) }

        if configuration.enableNetwork {
            URLProtocol.registerClass(LogKitNetworkInterceptor.self)
        }

        switch configuration.screenTracking {
        case .swizzling, .both:
            LogKitScreenTracker.startSwizzling()
        default:
            break
        }
        #endif
    }
}
