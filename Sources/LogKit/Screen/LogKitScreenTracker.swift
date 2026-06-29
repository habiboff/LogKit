//
//  LogKitScreenTracker.swift
//  LogKit
//
//  Created by Nahid Habibov on 30.06.26.
//

import UIKit

final class LogKitScreenTracker {

    static func startSwizzling() {
        let original = class_getInstanceMethod(UIViewController.self, #selector(UIViewController.viewDidAppear(_:)))
        let swizzled = class_getInstanceMethod(UIViewController.self, #selector(UIViewController.logkit_viewDidAppear(_:)))

        if let original, let swizzled {
            method_exchangeImplementations(original, swizzled)
        }
    }
}

extension UIViewController {

    @objc func logkit_viewDidAppear(_ animated: Bool) {
        logkit_viewDidAppear(animated)

        let name = String(describing: type(of: self))

        let systemPrefixes = ["UI", "AV", "SK", "MK", "_", "PKCanvas"]
        let isSystem = systemPrefixes.contains(where: { name.hasPrefix($0) })

        guard !isSystem else { return }

        LogKitLogger.shared.log("\(name)", level: .screen)
    }
}
