//
//  BaseViewController.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 7/30/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import SafariServices
import UIKit
import Combine

class BaseViewController: UIViewController {

    // MARK: - Private Properties
    var statusBarStyle: UIStatusBarStyle = .lightContent
    var cancellables: [AnyCancellable] = []

    // MARK: - Initializers
    override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
        super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
        statusBarStyle = (traitCollection.userInterfaceStyle == .light) ? .darkContent : .lightContent
        navigationItem.largeTitleDisplayMode = .never
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - UIViewController
    override func viewDidLoad() {
        super.viewDidLoad()
        Logger.log(level: .debug, "Loaded View Controller: \(NSStringFromClass(type(of: self)))")
    }

    override var preferredStatusBarStyle: UIStatusBarStyle {
        return statusBarStyle
    }

    // MARK: - Private Methods
    func openWebURL(_ url: URL) {
        let safariViewController = SFSafariViewController(url: url)
        safariViewController.preferredControlTintColor = .systemOrange
        present(safariViewController, animated: true, completion: nil)
    }

    func shareItems(_ items: [Any], completion: ((Bool) -> Void)? = nil) {
        let activityViewController = UIActivityViewController(activityItems: items, applicationActivities: nil)
        activityViewController.popoverPresentationController?.sourceView = self.view // so that iPads won't crash
        activityViewController.completionWithItemsHandler = { _, completed, _, _ in
            completion?(completed)
        }
        present(activityViewController, animated: true, completion: nil)
    }
}
