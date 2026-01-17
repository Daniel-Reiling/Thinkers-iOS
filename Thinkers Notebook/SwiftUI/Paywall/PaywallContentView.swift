//
//  PaywallContentView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 10/6/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import AVKit
import Combine
import SwiftUI

struct PaywallContentView: View {

    @ObservedObject var viewModel = SubscriptionViewModel()
    @State private var isPurchasing = false
    @State private var isPlayingVideo = false
    @State private var alertContent: AlertContent?

    let firstLaunch: Bool
    let onDismiss: (() -> Void)
    let onSuccess: (() -> Void)? = nil

    init(firstLaunch: Bool = false, onDismiss: @escaping (() -> Void)) {
        self.onDismiss = onDismiss
        self.firstLaunch = firstLaunch
        Logger.event(.subscriptionsPaywallViewed)
    }

    var videoURL: URL {
        return URL(string: GlobalConstants.Links.paywallVideo)!
    }

    var body: some View {
        // Bottom scrolling details
        ScrollView {

            if #available(iOS 14.0, *) {
                VideoPreviewView {
                    playVideo()
                }
                .fullScreenCover(isPresented: $isPlayingVideo) {
                    CustomVideoPlayer(player: AVPlayer(url: videoURL), open: $isPlayingVideo)
                }
            } else {
                Image("guide_cover")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
            }

            VStack(spacing: 20) {

                VStack(spacing: 10) {
                    Text("Unlock Every Feature and Unleash Your Ideas")
                        .font(.title)
                        .fontWeight(.bold)

                    Text("Get unlimited access to THINKERS+ when you start your 7-day free trial today.")
                        .font(.headline)
                        .foregroundColor(.secondary)
                }
                .multilineTextAlignment(.center)

                VStack(spacing: 16) {
                    if viewModel.isLoading {
                        LoadingView()
                    } else {

                        // Show banner if eligible for discounted offer
                        if let limitedTimeDeadline = viewModel.limitedTimeOfferDeadline, !viewModel.discountedPackages.isEmpty {
                            LimitedTimeBanner(offsetDate: limitedTimeDeadline)
                        }

                        if !viewModel.discountedPackages.isEmpty {
                            DiscountedSubscriptionOptions(standardPackages: viewModel.standardPackages,
                                                          discountedPackages: viewModel.discountedPackages,
                                                          annualDecoration: viewModel.annualDecoration,
                                                          selectedPackage: $viewModel.selectedPackage)
                        } else {
                            SubscriptionOptions(packages: viewModel.standardPackages, selectedPackage: $viewModel.selectedPackage)
                        }

                        StartSubscriptionButton(buttonTitle: viewModel.purchaseButtonTitle, currentOffer: viewModel.selectedPackage, isPurchasing: isPurchasing) {
                            onPurchase()
                        }

                        ContinueButton(buttonTitle: viewModel.continueButtonTitle) {
                            onContinue()
                        }
                    }
                }

                NoteCaptureDescriptions()
                    .padding(.vertical)

                SubscriptionBenefitsView()

                VStack(spacing: 10) {
                    Button(action: {
                        onRestore()
                    }, label: {
                        Text("Restore Purchases")
                            .font(.footnote)
                            .foregroundColor(.secondary)
                            .underline()
                    })

                    PaywallLegalView()
                }
            }
            .padding()
        }
        .edgesIgnoringSafeArea(.top)
        .alert(item: $alertContent, content: { alertContent in
            Alert(title: Text(alertContent.title), message: Text(alertContent.message), dismissButton: alertContent.button)
        })
    }

    // MARK: - Private Methods
    private func onContinue() {
        if firstLaunch {
            Logger.event(.subscriptionsFirstActionContinue)
        }
        onDismiss()
    }

    private func onRestore() {
        SubscriptionManager.restorePurchase { error in
            if let error = error {
                Logger.log(level: .error, "Error in restoring purchases. \(error.localizedDescription)")
                self.alertContent = AlertContent(title: "Restore Purchases Failed", message: "Could not restore purchases for this account.")
                return
            }

            self.alertContent = AlertContent(title: "Success!", message: "Your purchases have been successfully restored.")
        }
    }

    private func playVideo() {
        isPlayingVideo = true
    }

    private func onPurchase() {
        if firstLaunch {
            Logger.event(.subscriptionsFirstChoiceSubscribe)
        }
        guard let selectedOption = viewModel.selectedPackage else { return }
        print("Purchasing \(selectedOption.length.title)")
        isPurchasing = true
        viewModel.makePurchase(selectedOption) { completedPurchase in
            if completedPurchase {
                self.alertContent = AlertContent(title: "Thank You!", message: "Your account is upgraded to THINKERS+", button: Alert.Button.default(Text("Okay"), action: {
                    self.purchaseComplete()
                }))
            }
            self.isPurchasing = false
        }
    }

    private func purchaseComplete() {
        onSuccess?()
        onDismiss()
    }
}
