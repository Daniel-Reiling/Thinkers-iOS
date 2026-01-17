//
//  OnboardingScreen.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 4/16/24.
//  Copyright © 2024 Thinkers Manifesto. All rights reserved.
//

import SwiftUI
import UIKit
import AppTrackingTransparency

struct OnboardingScreen: View {
    
    @StateObject var viewModel = OnboardingViewModel()
    
    var body: some View {
        switch viewModel.onboardingStep {
        case .welcome:
            WelcomeScreen(onCompleted: viewModel.onNextStep)
        default:
            ScrollerScreen(
                step: viewModel.onboardingStep,
                onCompleted: viewModel.onNextStep
            )
        }
    }
}

enum OnboardingStep: String {
    case welcome
    case scroller1
    case scroller2
    case scroller3
    case scroller4
    case scroller5
    case scroller6
    case scroller7
}

class OnboardingViewModel: ObservableObject {

    @Published var onboardingStep: OnboardingStep = .welcome
    
    func onNextStep() {
        switch onboardingStep {
        case .welcome:
            onboardingStep = .scroller1
        case .scroller1:
            onboardingStep = .scroller2
        case .scroller2:
            onboardingStep = .scroller3
        case .scroller3:
            onboardingStep = .scroller4
        case .scroller4:
            onboardingStep = .scroller5
        case .scroller5:
            onboardingStep = .scroller6
        case .scroller6:
            onboardingStep = .scroller7
        case .scroller7:
            onCompletedOnboarding()
        }
    }
    
    func onCompletedOnboarding() {
        Logger.event(.onboardingCompleted)
        let loginViewController = LoginViewController().withTransparentNavigationBar
        SceneDelegate.shared.window?.rootViewController = loginViewController
    }
}
