//
//  OnboardingFolderViewModel.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 9/3/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Combine
import Foundation

class OnboardingFolderViewModel: ObservableObject {
    @Published var color: UIColor?
    @Published var image: UIImage?
}
