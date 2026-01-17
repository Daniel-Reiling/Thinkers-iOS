//
//  SceneDelegate.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 4/7/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Firebase
import Foundation
import SwiftUI
import FBSDKCoreKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    
    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {

        // Use this method to optionally configure and attach the UIWindow `window` to the provided UIWindowScene `scene`.
        // If using a storyboard, the `window` property will automatically be initialized and attached to the scene.
        // This delegate does not imply the connecting scene or session are new (see `application:configurationForConnectingSceneSession` instead).
        guard let windowScene = (scene as? UIWindowScene) else { return }

        // Check if user is logged in
        var initialViewController: UIViewController!
        if UserManager.isLoggedIn {
            
            initialViewController = StoryboardScene.Main.initialScene.instantiate()

            // If user is already logged in, check if they every had the old version of the app installed.
            if AuthenticationManager.shared.testLocalOldAppExisted() {
                initialViewController = UpgradeViewController().withDefaultNavigationController
            }

        } else {
            initialViewController = UIHostingController(rootView: OnboardingScreen())
        }

        window = UIWindow(frame: windowScene.coordinateSpace.bounds)
        window?.windowScene = windowScene
        window?.rootViewController = initialViewController
        window?.makeKeyAndVisible()

        // Handle deep links after presenting main scren
        if UserManager.isLoggedIn {
            if let userActivity = connectionOptions.userActivities.first,
               userActivity.activityType == NSUserActivityTypeBrowsingWeb,
               let incomingURL = userActivity.webpageURL {
                handle(incomingURL: incomingURL)
            }

            if let passedURL = connectionOptions.urlContexts.first?.url {
                handle(incomingURL: passedURL)
            }
        }
    }

    func scene(_ scene: UIScene, continue userActivity: NSUserActivity) {
        if UserManager.isLoggedIn {
            if userActivity.activityType == NSUserActivityTypeBrowsingWeb,
               let incomingURL = userActivity.webpageURL {
                print(incomingURL.absoluteString)
                handle(incomingURL: incomingURL)
            }
        }
    }

    func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
        if UserManager.isLoggedIn {
            if let incomingURL = URLContexts.first?.url {
                print(incomingURL.absoluteString)
                handle(incomingURL: incomingURL)
            }
        }

        // Reroute the url to the app delegate for the sake of the Facebook SDK
        guard let url = URLContexts.first?.url else {
            return
        }

        ApplicationDelegate.shared.application(
            UIApplication.shared,
            open: url,
            sourceApplication: nil,
            annotation: [UIApplication.OpenURLOptionsKey.annotation]
        )
    }

    func sceneDidDisconnect(_ scene: UIScene) {
        // Called as the scene is being released by the system.
        // This occurs shortly after the scene enters the background, or when its session is discarded.
        // Release any resources associated with this scene that can be re-created the next time the scene connects.
        // The scene may re-connect later, as its session was not neccessarily discarded (see `application:didDiscardSceneSessions` instead).
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        // Called when the scene has moved from an inactive state to an active state.
        // Use this method to restart any tasks that were paused (or not yet started) when the scene was inactive.

        // Clear the notification badge number count when launching the app
        UIApplication.shared.applicationIconBadgeNumber = 1
        UIApplication.shared.applicationIconBadgeNumber = 0
    }

    func sceneWillResignActive(_ scene: UIScene) {
        // Called when the scene will move from an active state to an inactive state.
        // This may occur due to temporary interruptions (ex. an incoming phone call).
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
        // Called as the scene transitions from the background to the foreground.
        // Use this method to undo the changes made on entering the background.
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        // Called as the scene transitions from the foreground to the background.
        // Use this method to save data, release shared resources, and store enough scene-specific state information
        // to restore the scene back to its current state.
    }

    // MARK: - Handle Deeplinks
    private func handle(incomingURL: URL) {

        guard let rootController = window?.rootViewController else { return }

        print("Handling url: \(incomingURL.absoluteString)")

        switch incomingURL.absoluteString {
        case GlobalConstants.UniversalLinks.appGuide:
            let appGuideController = GuideViewController(displayType: .guide).withBaseNavigationController
            appGuideController.modalPresentationStyle = .fullScreen
            rootController.present(appGuideController, animated: true, completion: nil)
        case GlobalConstants.UniversalLinks.subscriptionPage:
            let subscriptionViewController = SubscribeViewController(bannerMessaging: .standard).withTransparentNavigationBar
            subscriptionViewController.modalPresentationStyle = .fullScreen
            rootController.present(subscriptionViewController, animated: true, completion: nil)
        case GlobalConstants.UniversalLinks.messagesPage:
            if let tabBarController = rootController as? MainTabBarController {
                tabBarController.selectedIndex = 2
            }
        case GlobalConstants.UniversalLinks.captureThinkers:
            rootController.captureNewNote(ofType: .thinkersNote)
        case GlobalConstants.UniversalLinks.capturePhoto:
            rootController.captureNewNote(ofType: .photoNote)
        case GlobalConstants.UniversalLinks.captureWhiteboard:
            rootController.captureNewNote(ofType: .whiteboardNote)
        case GlobalConstants.UniversalLinks.captureDocument:
            rootController.captureNewNote(ofType: .documentNote)
        case GlobalConstants.UniversalLinks.captureAudio:
            rootController.captureNewNote(ofType: .audioNote)
        case GlobalConstants.UniversalLinks.captureVideo:
            rootController.captureNewNote(ofType: .videoNote)
        case GlobalConstants.UniversalLinks.captureText:
            rootController.captureNewNote(ofType: .textNote)
        default:
            Logger.log(level: .warn, "Could not handle universal link: \(incomingURL.absoluteString)")
        }

        #warning("Clean up later")

        let components = URLComponents(string: incomingURL.absoluteString)

        // Handle creating new folder
        if let path = components?.path, path == "/newfolder" {
            if let mainTabBar = rootController as? MainTabBarController {
                mainTabBar.mainViewController.handleUniversalLinkForNewFolder()
            }
        }

        // Hanlde message deep link
        if let path = components?.path, let params = components?.queryItems, path == "/message" {
            if let messageID = params.first(where: { $0.name == "messageid" })?.value {
                if let mainTabBar = rootController as? MainTabBarController {
                    mainTabBar.handleUniversalLinkToMessage(messageID)
                }
            }
        }

        // Handle note deeplink
        if let path = components?.path, let params = components?.queryItems, path == "/note" {
            if let noteID = params.first(where: { $0.name == "noteid" })?.value {
                if let mainTabBar = rootController as? MainTabBarController {
                    mainTabBar.handleUniversalLinkToNote(noteID)
                }
            }
        }
    }
}

extension SceneDelegate {

    /// Returns the shared instance of the SceneDelegate
    static var shared: SceneDelegate {
        guard let sceneDelegate = UIApplication.shared.connectedScenes
                .first!.delegate as? SceneDelegate else {
            fatalError("Wrong scene delegate class")
        }
        return sceneDelegate
    }

    static var loginAnimation: UIView.AnimationOptions = .transitionFlipFromRight
    static var logoutAnimation: UIView.AnimationOptions = .transitionFlipFromLeft

    /// Swaps out root view controller with animation
    func setRootView(_ viewController: UIViewController,
                     options: UIView.AnimationOptions = .transitionFlipFromRight,
                     animated: Bool = true,
                     duration: TimeInterval = 0.5,
                     completion: (() -> Void)? = nil) {

        guard animated else {
            self.window?.rootViewController = viewController
            return
        }

        UIView.transition(with: self.window!, duration: duration, options: options, animations: {
            self.window?.rootViewController = viewController
        }, completion: { _ in
            completion?()
        })
    }
}
