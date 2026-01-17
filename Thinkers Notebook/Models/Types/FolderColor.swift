//
//  FolderColors.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 3/5/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation
import UIKit

enum FolderColor: String, CaseIterable {
    
    case red = "FolderColorRed"
    case orange = "FolderColorOrange"
    case yellow = "FolderColorYellow"
    case purple = "FolderColorPurple"
    case indego = "FolderColorIndego"
    case blue = "FolderColorBlue"
    case teal = "FolderColorTeal"
    case green = "FolderColorGreen"
    case gray = "FolderColorGray"

    static var mainFolderColor: UIColor {
        return .systemOrange
    }

    func uiColor() -> UIColor {
        switch self {
        case .red: return UIColor.systemRed
        case .orange: return UIColor.systemOrange
        case .yellow: return UIColor.systemYellow
        case .purple: return UIColor.systemPurple
        case .indego: return UIColor.systemIndigo
        case .blue: return UIColor.systemBlue
        case .teal: return UIColor.systemTeal
        case .green: return UIColor.systemGreen
        case .gray: return UIColor.systemGray
        }
    }

    /// Image URL for fallback image for sharing social metadata OG image
    func metadataOGImageURL() -> String {
        switch self {
        case .red: return GlobalConstants.DefaultSocialMetadataImageURLs.red
        case .orange: return GlobalConstants.DefaultSocialMetadataImageURLs.orange
        case .yellow: return GlobalConstants.DefaultSocialMetadataImageURLs.yellow
        case .purple: return GlobalConstants.DefaultSocialMetadataImageURLs.purple
        case .indego: return GlobalConstants.DefaultSocialMetadataImageURLs.indego
        case .blue: return GlobalConstants.DefaultSocialMetadataImageURLs.blue
        case .teal: return GlobalConstants.DefaultSocialMetadataImageURLs.teal
        case .green: return GlobalConstants.DefaultSocialMetadataImageURLs.green
        case .gray: return GlobalConstants.DefaultSocialMetadataImageURLs.gray
        }
    }
}

extension FolderColor {

    static func defaultFolderColor() -> FolderColor {
        return FolderColor.orange
    }

    static func random<G: RandomNumberGenerator>(using generator: inout G) -> FolderColor {
        FolderColor.allCases.randomElement(using: &generator)!
    }

    static func random() -> FolderColor {
        var generator = SystemRandomNumberGenerator()
        return FolderColor.random(using: &generator)
    }
}
