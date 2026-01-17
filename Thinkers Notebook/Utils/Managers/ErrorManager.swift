//
//  ErrorManager.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 3/11/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

class ErrorManager {
    // MARK: - Shared Instance
    static let shared = ErrorManager()

    // MARK: - Public Methods
    func displayError(from viewController: UIViewController?, error: Error? = nil, title: String? = nil, message: String? = nil) {

        guard let viewController = viewController else { return }

        DispatchQueue.main.async {
            let errorTitle = title ?? "Error"
            let errorMessage = message ?? "An unknown error has occurred."
            let fullMessage = errorMessage.appending(" Click the Report button and we will address the issue ASAP.")

            let alertController = UIAlertController(title: errorTitle, message: fullMessage, preferredStyle: .alert)
            let reportAction = UIAlertAction(title: "Report", style: .default, handler: nil)
            let ignoreAction = UIAlertAction(title: "Dismiss", style: .cancel, handler: nil)
            alertController.addAction(reportAction)
            alertController.addAction(ignoreAction)

            viewController.present(alertController, animated: true, completion: nil)
        }
    }

    func displayError(from viewController: UIViewController?, error: Error?) {
        guard let viewController = viewController else { return }

        DispatchQueue.main.async {
            let errorTitle = "Error"
            let errorMessage = error?.localizedDescription ?? "An unknown error has occurred."
            let fullMessage = errorMessage.appending(" ").appending("Click the Report button and we will address the issue ASAP.")

            let alertController = UIAlertController(title: errorTitle, message: fullMessage, preferredStyle: .alert)
            let reportAction = UIAlertAction(title: "Report", style: .default, handler: nil)
            let ignoreAction = UIAlertAction(title: "Dismiss", style: .cancel, handler: nil)
            alertController.addAction(reportAction)
            alertController.addAction(ignoreAction)

            viewController.present(alertController, animated: true, completion: nil)
        }
    }
    
    func displayError(from viewController: UIViewController?, message: String) {
        guard let viewController = viewController else { return }
        DispatchQueue.main.async {
            let errorTitle = "Error"
            let errorMessage = message
            let fullMessage = errorMessage.appending(" ").appending("Click the Report button and we will address the issue ASAP.")

            let alertController = UIAlertController(title: errorTitle, message: fullMessage, preferredStyle: .alert)
            let reportAction = UIAlertAction(title: "Report", style: .default, handler: nil)
            let ignoreAction = UIAlertAction(title: "Dismiss", style: .cancel, handler: nil)
            alertController.addAction(reportAction)
            alertController.addAction(ignoreAction)

            viewController.present(alertController, animated: true, completion: nil)
        }
    }
}
