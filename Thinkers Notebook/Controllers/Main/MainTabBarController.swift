//
//  MainTabBarController.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 4/29/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit
import VisionKit
import SwiftUI

class MainTabBarController: UITabBarController {

    enum Constants {
        static let captureMenuAnimationDuration: TimeInterval = 0.15
    }

    // MARK: - TabBar View Controllers
    var mainViewController: MainViewController! = nil
    var activityViewController: ActivityTableViewController! = nil

    // MARK: - UI
    private var captureButton: UIButton!
    private var captureMenu: CaptureMenu!

    private var backgroundOverlay: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(named: Asset.backgroundOverlay.name )
        return view
    }()

    // MARK: - Private Properties
    private var displayingCaptureMenu = false
    private var captureMenuAnimator: UIViewPropertyAnimator?

    // MARK: - UITabBarController
    override func viewDidLoad() {
        super.viewDidLoad()

        delegate = self

        setupViewControllers()
        setupTabBar()
        setupUI()
        forceLoadControllers()
        registerForNotifications()
    }

    // MARK: - Public Methods
    func handleUniversalLinkToNote(_ noteID: String) {
        selectedIndex = 0
        mainViewController.handleUniversalLink(to: noteID)
    }

    func handleUniversalLinkToMessage(_ messageID: String) {
        selectedIndex = 2
        activityViewController.handleUniversalLink(to: messageID)
    }

    // MARK: - Private Methods
    private func setupViewControllers() {

        let mainViewController = MainViewController()
        let mainNavigationController = mainViewController.withBaseNavigationController
        mainNavigationController.tabBarItem = UITabBarItem(title: Strings.Main.notes, image: UIImage(named: Asset.notes.name), selectedImage: nil)
        self.mainViewController = mainViewController

        let dummyViewController = UIViewController()
        dummyViewController.tabBarItem = UITabBarItem(title: Strings.Main.capture, image: nil, selectedImage: nil)

        let activityViewController = ActivityTableViewController()
        let activityNavigationController = activityViewController.withLargeTitleNavigationController
        activityNavigationController.tabBarItem = UITabBarItem(title: Strings.Main.messages, image: UIImage(named: Asset.messages.name), selectedImage: nil)
        self.activityViewController = activityViewController

        setViewControllers([mainNavigationController, dummyViewController, activityNavigationController], animated: false)
    }

    private func setupUI() {
        view.backgroundColor = .systemBackground

        captureMenu = CaptureMenu(frame: CGRect.zero)
        captureMenu.delegate = self

        let tapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(onBackgroundTap))
        backgroundOverlay.addGestureRecognizer(tapGestureRecognizer)
    }

    private func setupTabBar() {
        view.addSubview(tabBar)
        tabBar.tintColor = .primaryColor

        // Setup capture button
        let frame = CGRect(x: (view.bounds.width / 2) - 24, y: -16, width: 48, height: 48)
        captureButton = UIButton(frame: frame)
        captureButton.setImage(Asset.captureIcon.image, for: .normal)
        captureButton.addTarget(self, action: #selector(self.menuButtonAction), for: .touchUpInside)

        tabBar.addSubview(captureButton)
        view.layoutIfNeeded()
    }

    private func forceLoadControllers() {

        // Kickstart loading of all tabs
        viewControllers?.forEach({
            let view = ($0 as? UINavigationController)?.viewControllers.first?.view

            // Not good way of hiding warning of not using return result of above line 🤷‍♂️
            if view?.isHidden == true {}
        })
    }

    private func registerForNotifications() {
        NotificationCenter.default.addObserver(self, selector: #selector(openedPushNotificaiton), name: Notification.Name(GlobalConstants.NotificationKey.openedPushNotification), object: nil)
    }

    func toggleCaptureMenu() {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
        displayingCaptureMenu ? dismissCaptureMenu() : showCaptureMenu()
    }

    func showCaptureMenu() {
        displayingCaptureMenu = true
        captureButton.setImage(UIImage(named: Asset.captureIconSelected.name), for: .normal)

        if captureMenuAnimator == nil {

            let menuFrame = CGRect(x: 0, y: self.tabBar.frame.minY, width: self.view.frame.width, height: 132)
            let backgroundFrame = CGRect(x: 0, y: 0, width: view.bounds.width, height: view.bounds.height)

            captureMenu.frame = menuFrame
            captureMenu.maskingView.frame = CGRect(x: 0.0, y: 0.0, width: captureMenu.bounds.width, height: 0.0)

            // Setup capture menu
            view.insertSubview(captureMenu, belowSubview: tabBar)
            view.insertSubview(backgroundOverlay, belowSubview: captureMenu)

            backgroundOverlay.frame = backgroundFrame
            backgroundOverlay.alpha = 0.0

            captureMenuAnimator = UIViewPropertyAnimator(duration: Constants.captureMenuAnimationDuration, curve: .easeInOut) { [weak self] in
                guard let self = self else { return}
                let newMenuFrame = CGRect(x: 0, y: (self.tabBar.frame.minY - 130), width: self.view.frame.width, height: 132)
                self.captureMenu.frame = newMenuFrame
                self.captureMenu.maskingView.frame = self.captureMenu.bounds
                self.backgroundOverlay.alpha = 1.0
            }
        }

        captureMenuAnimator?.pauseAnimation()
        captureMenuAnimator?.pausesOnCompletion = true
        captureMenuAnimator?.isReversed = false
        captureMenuAnimator?.startAnimation()
    }

    func dismissCaptureMenu() {
        displayingCaptureMenu = false
        captureButton.setImage(UIImage(named: Asset.captureIcon.name), for: .normal)

        captureMenuAnimator?.pauseAnimation()
        captureMenuAnimator?.isReversed = true
        captureMenuAnimator?.pausesOnCompletion = false
        captureMenuAnimator?.startAnimation()
        captureMenuAnimator?.addCompletion({ [weak self] (_) in
            self?.captureMenuAnimator = nil
            self?.captureMenu.removeFromSuperview()
            self?.backgroundOverlay.removeFromSuperview()
        })
    }

    func refreshOptions() {
        captureMenu.refreshOptions()
    }

    // MARK: - Handlers
    @objc func menuButtonAction(sender: UIButton) {
        toggleCaptureMenu()
    }

    @objc func onBackgroundTap() {
        dismissCaptureMenu()
    }

    @objc func openedPushNotificaiton() {
        selectedIndex = 2
    }
}

// MARK: - UITabBarControllerDelegate
extension MainTabBarController: UITabBarControllerDelegate {
    func tabBarController(_ tabBarController: UITabBarController, shouldSelect viewController: UIViewController) -> Bool {
        if type(of: viewController) == UIViewController.self {
            toggleCaptureMenu()
            return false
        } else {
            dismissCaptureMenu()
            return true
        }
    }
}

// MARK: - CaptureMenuDelegate
extension MainTabBarController: CaptureMenuDelegate {

    func captureMenu(_ captureMenu: CaptureMenu, didChooseCaptureType captureType: NoteType) {

        var parentFolder: ThinkersFolder?
        if let folderViewController = UIApplication.topViewController() as? FolderViewController {
            parentFolder = folderViewController.getFolder()
        }

        dismissCaptureMenu()
        captureNewNote(ofType: captureType, withParentFolder: parentFolder)
    }
}
