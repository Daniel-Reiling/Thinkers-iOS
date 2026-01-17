//
//  SubscriptionViewModel.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 10/6/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Combine
import FirebaseRemoteConfig
import Foundation
import Purchases

class SubscriptionViewModel: ObservableObject {

    @Published var isLoading = true
    @Published var error: Error?

    @Published var purchaseButtonTitle = "Try Free and Subscribe"
    @Published var continueButtonTitle = "Continue with Notebook Scan Only"
    @Published var annualDecoration = "$30 OFF!"

    @Published var standardPackages: [SubscriptionOffer] = []
    @Published var limitedTimeOfferDeadline: Date?
    @Published var discountedPackages: [SubscriptionOffer] = []
    @Published var selectedPackage: SubscriptionOffer?

    let remoteConfig = RemoteConfig.remoteConfig()

    init() {
        loadOffers()
    }

    private func loadOffers() {
        limitedTimeOfferDeadline = SubscriptionManager.limitedTimeOfferDeadline()
        if limitedTimeOfferDeadline != nil {
            loadDiscountedOffers()
        } else {
            loadStandardSubscriptionOptions()
        }
    }

    private func loadDiscountedOffers() {
        SubscriptionManager.getLimitedTimeOffer { [weak self] result in
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                switch result {
                case .failure(let error):
                    print(error.localizedDescription)
                    self.error = error
                case .success(let packages):
                    self.discountedPackages = packages
                    self.selectedPackage = packages.last
                    self.loadStandardSubscriptionOptions()
                }
                self.isLoading = false
            }
        }
    }

    private func loadStandardSubscriptionOptions() {
        SubscriptionManager.currentPackages { [weak self] result in
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                switch result {
                case .failure(let error):
                    print(error.localizedDescription)
                    self.error = error
                case .success(let packages):
                    self.standardPackages = packages
                    self.selectedPackage = self.discountedPackages.last ?? self.standardPackages.last
                }
                self.isLoading = false
            }
        }
    }

    // MARK: - Public Methods
    func makePurchase(_ offer: SubscriptionOffer, completion: @escaping ((Bool) -> Void)) {
        SubscriptionManager.makePurchase(offer) { (error) in
            if let error = error {
                Logger.log(level: .error, "Could not purchase package: \(error.localizedDescription)")
                completion(false)
                return
            }
            completion(true)
        }
    }

    private func loadRemoteConfigValues() {
        if let purchaseTitle = remoteConfig.configValue(forKey: RemoteConfigDefaults.Keys.paywallPurchaseButtonTitle).stringValue {
            purchaseButtonTitle = purchaseTitle
        }

        if let continueTitle = remoteConfig.configValue(forKey: RemoteConfigDefaults.Keys.paywallContinueButtonTitle).stringValue {
            continueButtonTitle = continueTitle
        }

        if let annualButtonDecoration = remoteConfig.configValue(forKey: RemoteConfigDefaults.Keys.paywallAnnualButtonDecoration).stringValue {
            annualDecoration = annualButtonDecoration
        }
    }
}
