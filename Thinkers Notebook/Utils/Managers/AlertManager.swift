//
//  AlertManager.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 1/2/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

class AlertManager {
    
    // MARK: - Shared Instance
    static let shared = AlertManager()

    // MARK: - Public Methods
    func alertMessage(title: String, text: String, shouldDismiss: Bool) {
        OperationQueue.main.addOperation {
            let alertController = UIAlertController(title: title, message: text, preferredStyle: .alert)
            let okAction = UIAlertAction(title: "Ok", style: UIAlertAction.Style.default) { _ in
                if shouldDismiss {
                    self.currentTopViewController()?.dismiss(animated: true, completion: nil)
                }
            }
            alertController.addAction(okAction)
            let currentTopVC: UIViewController? = self.currentTopViewController()
            currentTopVC?.present(alertController, animated: true, completion: nil)
        }
    }

    func deletePermanently(title: String, text: String, yesHandler: @escaping () -> Void) {
        DispatchQueue.main.async {
            let alertController = UIAlertController(title: title, message: text, preferredStyle: .alert)
            let cancelAction = UIAlertAction(title: "Cancel", style: UIAlertAction.Style.cancel, handler: nil)
            let deleteAction = UIAlertAction(title: "Delete", style: .destructive) { _ in
                yesHandler()
            }
            alertController.addAction(cancelAction)
            alertController.addAction(deleteAction)
            let currentTopVC: UIViewController? = self.currentTopViewController()
            currentTopVC?.present(alertController, animated: true, completion: nil)
        }
    }

    // MARK: - Private Methods
    private func currentTopViewController() -> UIViewController? {
        UIApplication.topViewController()
    }
}
