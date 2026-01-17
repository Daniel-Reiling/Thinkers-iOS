//
//  UserImage.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/19/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import SwiftUI
import struct Kingfisher.KFImage

struct UserImage: View {

    var imageURL: String?
    var name: String?

    var body: some View {

        ZStack {

            KFImage(URL(string: imageURL ?? ""))
                .resizable()
                .aspectRatio(contentMode: .fill)
                .background(Color(generateColorFor(text: name)))
                .clipShape(Circle())

            if imageURL == nil && name != nil {
                Text(initialsFor(name))
                    .font(.footnote)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .minimumScaleFactor(0.1)
            }
        }
    }

    private func initialsFor(_ name: String?) -> String {

        guard let name = name else { return "" }

        let splitName = name.split(separator: Character(" "))
        if splitName.count > 1 {
            let first = splitName.first!
            let second = splitName.last!
            let initials = "\(first.first?.uppercased() ?? "")\(second.first?.uppercased() ?? "")"
            return initials
        } else if splitName.count > 0 {
            let first = splitName.first!
            if splitName.count > 1 {
                let initials = "\(first.first?.uppercased() ?? "")\(first[first.index(first.startIndex, offsetBy: 1)])"
                return initials
            } else {
                let initials = "\(first.first?.uppercased() ?? "")"
                return initials
            }
        }

        return ""
    }

    private func generateColorFor(text: String?) -> UIColor {

        guard let text = text else { return UIColor.systemGray }

        var hash = 0
        let colorConstant = 131
        let maxSafeValue = Int.max / colorConstant
        for char in text.unicodeScalars {
            if hash > maxSafeValue {
                hash /= colorConstant
            }
            hash = Int(char.value) + ((hash << 5) - hash)
        }
        let finalHash = abs(hash) % (256*256*256)
        // let color = UIColor(hue:CGFloat(finalHash)/255.0 , saturation: 0.40, brightness: 0.75, alpha: 1.0)
        let color = UIColor(red: CGFloat((finalHash & 0xFF0000) >> 16) / 255.0, green: CGFloat((finalHash & 0xFF00) >> 8) / 255.0, blue: CGFloat((finalHash & 0xFF)) / 255.0, alpha: 1.0)
        return color
    }
}
