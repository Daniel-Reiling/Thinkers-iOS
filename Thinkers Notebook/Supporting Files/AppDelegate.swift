//
//  AppDelegate.swift
//  Thinkers Notebook
//
//  Created by Aleksandar Draskovic on 12/6/18.
//  Copyright © 2018 Ridgemax. All rights reserved.
//

import SwiftUI
import FBSDKCoreKit
import FBSDKLoginKit
import FirebaseCore
import FirebaseAuth
import FirebaseFirestore
import FirebaseMessaging
import FirebaseInstanceID
import FirebaseRemoteConfig
import GoogleSignIn
import IQKeyboardManagerSwift
import Purchases
import UIKit
import UserNotifications
import WidgetKit
import Mixpanel

@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate {
    
    enum Config {
        @UserDefault("appLaunchCount", defaultValue: 0)
        static var launchCount: Int
    }

    // MARK: - Private Properties
    var window: UIWindow?

    // MARK: - UIApplicationDelegate
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {

        // Get current launch count
        let currentLaunchCount = Config.launchCount

        // Set up services
        setupMessaging(application: application)
        setupFirebase(application: application)
        setupFacebook(application: application, launchOptions: launchOptions, currentCount: currentLaunchCount)
        setupGoogle()
        setupMixpanel()
        configureRevenueCatPurchasesSDK()
        configureSyncBetweenFirebaseAndRevenueCat()
        setupKeyboardManager()
        setupNetworkMonitor()
        setupLocationTracker()

        // Increment the launch count
        Config.launchCount = currentLaunchCount + 1

        return true
    }

    func application(_ app: UIApplication,
                     open url: URL,
                     options: [UIApplication.OpenURLOptionsKey: Any] = [:]) -> Bool {
        let facebookHandled = ApplicationDelegate.shared.application(app, open: url, options: options)
        let googleHandled = GIDSignIn.sharedInstance().handle(url)
        return facebookHandled || googleHandled
    }

    func application(_ application: UIApplication,
                     supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {

        if let rootViewController = self.topViewControllerWithRootViewController(rootViewController: window?.rootViewController) {
            if rootViewController.responds(to: #selector(ScanReviewViewController.canRotate)) {
                return .allButUpsideDown
            }
        }

        // Only allow portrait (standard behavior)
        return .portrait
    }

    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        InstanceID.instanceID().instanceID(handler: { _, error in
            if let error = error {
                Logger.log(level: .error, "Error registering for remote notifications: \(error.localizedDescription)")
            }
        })
    }

    // MARK: - Private Methods
    private func setupMessaging(application: UIApplication) {
        UNUserNotificationCenter.current().delegate = self
        application.registerForRemoteNotifications()
        UIApplication.shared.applicationIconBadgeNumber = 0
    }

    private func setupFirebase(application: UIApplication) {
        FirebaseApp.configure()
        Messaging.messaging().delegate = self

        let settings = Firestore.firestore().settings
        settings.cacheSizeBytes = FirestoreCacheSizeUnlimited
        Firestore.firestore().settings = settings

        do {
            try Auth.auth().useUserAccessGroup(GlobalConstants.AppConfiguration.keychainSharingGroupID)
        } catch let error as NSError {
            Logger.log(level: .error, "Can not change user access group for Firebase Auth: \(error.localizedDescription)")
        }

        // Setup, fetch, and activate values from Firebase RemoteConfig
        let remoteConfig = RemoteConfig.remoteConfig()
        let remoteConfigSettings = RemoteConfigSettings()
        remoteConfigSettings.minimumFetchInterval = 60 * 60 * 1 // One hour
        remoteConfig.configSettings = remoteConfigSettings
        remoteConfig.setDefaults(RemoteConfigDefaults.defaultValues)
        remoteConfig.fetch { (_, error) in
            if let error = error {
                Logger.log(level: .warn, "Could not fetch remote config values. \(error.localizedDescription)")
            } else {
                Logger.log(level: .debug, "Fetched Firebase RemoteConfig values.")
                remoteConfig.activate { (_, error) in
                    if let error = error {
                        Logger.log(level: .warn, "Could not apply remote config values. \(error.localizedDescription)")
                    } else {
                        Logger.log(level: .debug, "Activated fetched Firebase RemoteConfig values.")
                    }
                }
            }
        }
    }
    
    private func setupMixpanel() {
        let MIXPANEL_API_TOKEN = "02c386e3e48c8b7e1bd1027433878261"
        Mixpanel.initialize(token: MIXPANEL_API_TOKEN, trackAutomaticEvents: true)
    }

    private func setupFacebook(application: UIApplication,
                               launchOptions: [UIApplication.LaunchOptionsKey: Any]?,
                               currentCount: Int) {
        if currentCount == 0 {
            if AccessToken.current != nil {
                LoginManager().logOut()
            }
            try? Auth.auth().signOut()
        }

        ApplicationDelegate.shared.application(application, didFinishLaunchingWithOptions: launchOptions)
    }

    private func setupGoogle() {
        GIDSignIn.sharedInstance().clientID = FirebaseApp.app()?.options.clientID
    }

    private func configureRevenueCatPurchasesSDK() {
        Purchases.debugLogsEnabled = true
        Purchases.configure(withAPIKey: GlobalConstants.RevenueCat.publicSDKKey)
    }
    
    private func configureSyncBetweenFirebaseAndRevenueCat() {
        // Add state change listener for Firebase Authentication
            Auth.auth().addStateDidChangeListener { (_, user) in
                if let uid = user?.uid {   
                    // identify Purchases with new Firebase user
                    Purchases.shared.identify(uid, { (_, error) in
                        if let errorFound = error {
                            print("Sign in error: \(errorFound.localizedDescription)")
                        } else {
                            print("User \(uid) signed in")
                        }
                    })
                }
            }
    }

    private func setupKeyboardManager() {
        
    }

    private func setupNetworkMonitor() {
        _ = NetworkMonitor.shared
    }

    private func setupLocationTracker() {
        _ = LocationTracker.shared
    }

    private func topViewControllerWithRootViewController(rootViewController: UIViewController?) -> UIViewController? {
        guard let root = rootViewController else {
            return nil
        }

        if let tabRoot = root as? UITabBarController {
            return topViewControllerWithRootViewController(rootViewController: tabRoot.selectedViewController)
        }

        if let navRoot = root as? UINavigationController {
            return topViewControllerWithRootViewController(rootViewController: navRoot.visibleViewController)
        }

        if let presentedViewController = root.presentedViewController {
            return topViewControllerWithRootViewController(rootViewController: presentedViewController)
        }

        return rootViewController
    }
}

// MARK: - UNUserNotificationCenterDelegate
extension AppDelegate: UNUserNotificationCenterDelegate {

    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.alert, .badge, .sound])
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {

        if #available(iOS 14.0, *) {
            WidgetCenter.shared.reloadTimelines(ofKind: "CommentsWidget")
        }

        let userInfo = response.notification.request.content.userInfo
        Logger.log(level: .debug, "User opened push notification with user info: \(userInfo)")

        // Post notification for tab bar controller to select messages tab when push notification is tapped
        NotificationCenter.default.post(Notification(name: Notification.Name(GlobalConstants.NotificationKey.openedPushNotification)))

        completionHandler()
    }

    func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable: Any], fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
        Logger.log(level: .debug, "Reloading timelines due to new notification recieved in background.")
        if #available(iOS 14.0, *) {
            WidgetCenter.shared.reloadTimelines(ofKind: "CommentsWidget")
        }
        completionHandler(UIBackgroundFetchResult.newData)
    }
}

// MARK: - Firebase MessagingDelegate
extension AppDelegate: MessagingDelegate {

    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        
        if let token = fcmToken {
            // Save new FCM token for user
            if UserManager.isLoggedIn {
                Logger.log(level: .debug, "Updating users \(UserManager.userID) FCM token: \(token)")
                Server.update.updateUsersFCMToken(UserManager.userID, newToken: token)
            }
        }
    }
}
