//
//  CombineObserver.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 9/16/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Combine
import Foundation

protocol CombineObserver {
    var cancellables: [AnyCancellable] { get set }
}
