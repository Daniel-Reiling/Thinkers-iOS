//
//  WebViewController.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 4/29/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit
import WebKit

class WebViewController: UIViewController, WKNavigationDelegate {

    // MARK: - Private Properties
    private var webView: WKWebView!
    private var initialURL: String!

    // MARK: - Intitializers
    init(initialURL: String, title: String? = nil) {
        self.initialURL = initialURL
        super.init(nibName: nil, bundle: nil)
        self.title = title
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - UIViewController
    override func loadView() {
        webView = WKWebView()
        webView.navigationDelegate = self
        view = webView
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        setupNavbar()
        loadInitialURL()
    }

    // MARK: - Private Methods
    private func setupNavbar() {
        if let title = self.title {
            navigationItem.title = title
        }
    }

    private func loadInitialURL() {
        guard let url = URL(string: initialURL) else {
            dismiss(animated: true, completion: nil)
            return
        }

        webView.load(URLRequest(url: url))
        webView.allowsBackForwardNavigationGestures = true
    }

}
