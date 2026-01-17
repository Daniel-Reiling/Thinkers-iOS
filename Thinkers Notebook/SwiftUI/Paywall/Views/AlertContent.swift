//
//  AlertContent.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 10/12/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation
import SwiftUI

struct AlertContent: Identifiable {
    var id = UUID().uuidString
    var title: String
    var message: String
    var button: Alert.Button?
}
