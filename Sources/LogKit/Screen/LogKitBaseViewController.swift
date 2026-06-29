//
//  LogKitBaseViewController.swift
//  LogKit
//
//  Created by Nahid Habibov on 30.06.26.
//

import UIKit

open class LogKitBaseViewController: UIViewController {

    open override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        let name = String(describing: type(of: self))
        LogKitLogger.shared.log("Screen appeared: \(name)", level: .screen)
    }

    open override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        let name = String(describing: type(of: self))
        LogKitLogger.shared.log("Screen disappeared: \(name)", level: .screen)
    }
}
