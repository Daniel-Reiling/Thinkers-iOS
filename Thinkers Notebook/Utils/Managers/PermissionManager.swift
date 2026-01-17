//
//  PermissionManager.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/5/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import AVKit
import CoreLocation
import Foundation
import AppTrackingTransparency

class PermissionManager {

    static let shared = PermissionManager()

    var isLocationEnabled: Bool {
        if CLLocationManager.locationServicesEnabled() {
            switch CLLocationManager.authorizationStatus() {
            case .denied, .restricted, .notDetermined:
                return false
            case .authorizedAlways, .authorizedWhenInUse:
                return true
            @unknown default:
                return false
            }
        } else {
            return false
        }
    }

    // MARK: - Public Methods
    func requestCameraPermission() {
        AVCaptureDevice.requestAccess(for: .video) { (granted) in
            Logger.log(level: .debug, "User promted for camera access with response: \(granted)")
        }
    }
    
    func requestAppTrackingTransparancy() {
        // Request App-Tracking transparancy
        Logger.log(level: .info, "Should be asking for ATT")
        ATTrackingManager.requestTrackingAuthorization { status in
            switch status {
            case .authorized:
                Logger.event(.answered_ATT_request, parameters: ["answer": "yes"])
                print("Authorizesd")
            case .denied:
                print("Denined")
                Logger.event(.answered_ATT_request, parameters: ["answer": "no"])
            case .notDetermined:
                print("notDetermined")
            case .restricted:
                print("Restricted")
            default:
                print("Unknown")
            }
        }
    }

    func requestLocationPermision() {
        LocationTracker.shared.requestLocationPermission()
    }

    func requestNotificationPermission(completion: ((Bool) -> Void)?) {

        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .badge, .sound]) { (granted, error) in
            if let error = error {
                Logger.log(level: .debug, "Error requesting notification permission: \(error.localizedDescription)")
                completion?(false)
                return
            }

            if granted {
                Logger.log(level: .debug, "notification permission granted")
                Logger.event(.enabledNotifications)
                completion?(true)
            } else {
                Logger.log(level: .debug, "notification permission denied")
                completion?(false)
            }
        }
    }

    func isNotificationPermissionEnabled(completion: @escaping ((Bool) -> Void)) {
        let userNotificationCenter = UNUserNotificationCenter.current()
        userNotificationCenter.getNotificationSettings { (notificationSettings) in

            // 🚨 Need to add .ephemeral when completely switched to Xcode 12.0 🚨
            switch notificationSettings.authorizationStatus {
            case .authorized, .provisional:
                completion(true)
            case .denied, .notDetermined:
                completion(false)
            case .ephemeral:
                completion(false)
            @unknown default:
                completion(false)
            }
        }
    }

    func shouldPresentPushNotificationPermissionRequest(completion: @escaping ((Bool) -> Void)) {
        let userNotificationCenter = UNUserNotificationCenter.current()
        userNotificationCenter.getNotificationSettings { (notificationSettings) in

            // 🚨 Need to add .ephemeral when completely switched to Xcode 12.0 🚨
            switch notificationSettings.authorizationStatus {
            case .notDetermined:
                completion(true)
            case .provisional, .denied, .authorized:
                completion(false)
            case .ephemeral:
                completion(false)
            @unknown default:
                completion(false)
            }
        }
    }
}
