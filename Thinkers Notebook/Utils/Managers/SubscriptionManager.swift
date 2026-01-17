//
//  SubscriptionManager.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 7/27/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import SwiftKeychainWrapper
import Foundation
import Purchases

/// Handles interaction between app and RevenueCat SDK
class SubscriptionManager {

    enum Constants {
        static let plusSubscriptionEntitlementKey = "plus"
        static let limitedTimeOfferOfferIdentifier = "limited_time_offer"

        @UserDefault(GlobalConstants.Debug.subscriptionOverride, defaultValue: false)
        static var debugSubscriptionOverride: Bool
    }

    // MARK: - Types
    enum SubscriptionError: Error {

        case couldNotGetCurrentOfferings
        case userCancelledSubscriptionProcess
        case couldNotFindOffering

        var localizedDescription: String {
            switch self {
            case .couldNotGetCurrentOfferings: return "Error occurred while retrieving offerings from RevenueCat SDK."
            case .userCancelledSubscriptionProcess: return "User cancelled subscription process."
            case .couldNotFindOffering: return "Could not find offering/package."
            }
        }
    }

    typealias CurrentPackagesCompletion = (Result<[Purchases.Package], Error>) -> Void
    typealias PurchaserInfoCompletion = (Result<Purchases.PurchaserInfo, Error>) -> Void
    typealias PurchaseCompletion = (Error?) -> Void
    typealias SubscriptionCheckCompletion = (Bool) -> Void

    // MARK: - Static Methods

    /// Returns the deadline for the 24 hour offer if the user is still eligible
    static func limitedTimeOfferDeadline() -> Date? {
        let defaults = UserDefaults.standard
        
        if (defaults.value(forKey: GlobalConstants.Keychain.limitedTimeOfferStart) == nil) {
            defaults.setValue(Date(), forKey: GlobalConstants.Keychain.limitedTimeOfferStart)
        }
        
        if let accountCreationDate = defaults.value(forKey: GlobalConstants.Keychain.limitedTimeOfferStart) as? Date {
            let deadline =  accountCreationDate.addingTimeInterval(60 * 60 * 24)
            if Date() < deadline {
                return deadline
            }
        }
        
        return nil
    }

    static func currentSubscriptionPackages(completion: @escaping CurrentPackagesCompletion) {

        Purchases.shared.offerings { (offerings, error) in

            if let error = error {
                completion(.failure(error))
                return
            }

            guard let offerings = offerings else {
                completion(.failure(SubscriptionError.couldNotGetCurrentOfferings))
                return
            }

            guard let currentPackages = offerings.current?.availablePackages else {
                completion(.failure(SubscriptionError.couldNotGetCurrentOfferings))
                return
            }

            completion(.success(currentPackages))
        }
    }

    static func currentPackages(completion: @escaping (Result<[SubscriptionOffer], Error>) -> Void) {

        Purchases.shared.offerings { (offerings, error) in

            if let error = error {
                completion(.failure(error))
                return
            }

            guard let offerings = offerings else {
                completion(.failure(SubscriptionError.couldNotGetCurrentOfferings))
                return
            }

            guard let currentPackages = offerings.current?.availablePackages,
                  let offeringID = offerings.current?.identifier else {
                completion(.failure(SubscriptionError.couldNotGetCurrentOfferings))
                return
            }

            let purchasables = currentPackages.compactMap { package -> SubscriptionOffer? in
                guard let length = subscriptionLength(from: package.packageType) else { return nil }
                return SubscriptionOffer(id: package.identifier,
                                         offeringID: offeringID,
                                         priceString: package.localizedPriceString,
                                         introPriceString: package.localizedIntroductoryPriceString,
                                         length: length)
            }

            completion(.success(purchasables))
        }
    }

    static func getLimitedTimeOffer(completion: @escaping (Result<[SubscriptionOffer], Error>) -> Void) {
        Purchases.shared.offerings { (offerings, error) in

            if let error = error {
                completion(.failure(error))
                return
            }

            guard let limitedTimeOffer = offerings?.offering(identifier: Constants.limitedTimeOfferOfferIdentifier) else {
                completion(.failure(SubscriptionError.couldNotFindOffering))
                return
            }

            let offerID = limitedTimeOffer.identifier

            let purchasables = limitedTimeOffer.availablePackages.compactMap { package -> SubscriptionOffer? in
                guard let length = subscriptionLength(from: package.packageType) else { return nil }
                return SubscriptionOffer(id: package.identifier,
                                         offeringID: offerID,
                                         priceString: package.localizedPriceString,
                                         introPriceString: package.localizedIntroductoryPriceString,
                                         length: length)
            }

            completion(.success(purchasables))
        }
    }

    static func makePurchase(_ offer: SubscriptionOffer, completion: @escaping PurchaseCompletion) {
        Purchases.shared.offerings { (offerings, error) in

            if let error = error {
                completion(error)
                return
            }

            guard let package = offerings?.all[offer.offeringID]?.package(identifier: offer.id) else {
                completion(SubscriptionError.couldNotFindOffering)
                return
            }

            purchasePackage(package, completion: completion)
        }
    }
    
    static func makePurchaseFromPromoDetailScreen(completion: @escaping PurchaseCompletion) {
        
        Purchases.shared.products([
            "ta_4999_1y",
            "ta_7999_1y"
        ]) { products in
            
            var product: SKProduct? = nil
            
//            if SubscriptionManager.limitedTimeOfferDeadline() != nil {
            if SubscriptionManager.limitedTimeOfferDeadline() != nil {
                if let limtedTimeOfferProduct = products.first { $0.productIdentifier == "ta_4999_1y"} {
                    product = limtedTimeOfferProduct
                } else {
                    completion(SubscriptionError.couldNotFindOffering)
                    return
                }
            } else {
                if let otherProduct = products.first { $0.productIdentifier == "ta_7999_1y"} {
                    product = otherProduct
                } else {
                    completion(SubscriptionError.couldNotFindOffering)
                    return
                }
            }
            
            if let product = product {
                Purchases.shared.purchaseProduct(product) { transaction, info, error, cancelled in
                    if let error = error {
                        completion(error)
                        return
                    }
                    DispatchQueue.main.async {
                        completion(nil)
                    }
                }
            }

        }
    }

    static func purchasePackage(_ package: Purchases.Package, completion: @escaping PurchaseCompletion) {
        Purchases.shared.purchasePackage(package) { (_, _, error, userCancelled) in

            if userCancelled {
                completion(SubscriptionError.userCancelledSubscriptionProcess)
                return
            }

            if let error = error {
                completion(error)
            }

            completion(nil)
        }
    }

    static func restorePurchase(completion: @escaping (Error?) -> Void) {
        Purchases.shared.restoreTransactions { (_, error) in
            if let error = error {
                completion(error)
                return
            }

            completion(nil)
        }
    }

    static func identifyUser(_ userID: String, completion: ((Bool) -> Void)?) {
        Purchases.shared.identify(userID) { (purchaserInfo, error) in

            if let error = error {
                Logger.log(level: .warn, "RevenueCat Error: Could note identify user: \(error.localizedDescription)")
            }

            if purchaserInfo?.originalAppUserId == userID {
                completion?(true)
                return
            }

            completion?(false)
        }
    }

    static func reset() {
        Purchases.shared.reset { (_, error) in
            if let error = error {
                Logger.log(level: .warn, "Could not reset user in RevenueCat due to reason: \(error.localizedDescription)")
            }
        }
    }

    static func isSubscribed(completion: @escaping SubscriptionCheckCompletion) {

        // Only for debug return true if overrided
        #if DEBUG
        if Constants.debugSubscriptionOverride {
            completion(true)
            return
        }
        #endif

        Purchases.shared.purchaserInfo { (purchaserInfo, error) in

            if let error = error {
                Logger.log(level: .warn, "RevenueCat Error: Could not get purchaserInfo: \(error.localizedDescription)")
            }

            if purchaserInfo?.entitlements.all[Constants.plusSubscriptionEntitlementKey]?.isActive == true {
                completion(true)
            } else {
                completion(false)
            }
        }
    }

    static func purchaserInfo(completion: @escaping (Purchases.PurchaserInfo?, Bool) -> Void) {
        Purchases.shared.purchaserInfo { (purchaserInfo, error) in

            if let error = error {
                Logger.log(level: .warn, "RevenueCat Error: Could not get purchaserInfo: \(error.localizedDescription)")
            }
            
            if let info = purchaserInfo {
                let isSub = info.entitlements.all[Constants.plusSubscriptionEntitlementKey]?.isActive == true
                completion(info, isSub)
                return
            }

            completion(nil, false)
        }
    }

    // MARK: - Private Methods
    static func subscriptionLength(from packageType: Purchases.PackageType) -> SubscriptionLength? {
        switch packageType {
        case .monthly: return SubscriptionLength.oneMonth
        case .sixMonth: return SubscriptionLength.sixMonth
        case .annual: return SubscriptionLength.oneYear
        default: return nil
        }
    }
}
