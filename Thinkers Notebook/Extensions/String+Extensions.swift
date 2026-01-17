//
//  String+Extensions.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 10/04/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

extension String {
    var links: [String] {
        var toReturn = [String]()
        var location = 0
        
        do {
            let regex = try NSRegularExpression(pattern: "(\\s+|^)(\\*)(.+?)(\\2)", options: [])
            while let regexMatch =
                regex.firstMatch(
                    in: self, options: .withoutAnchoringBounds,
                    range: NSRange(location: location, length: count - location)
            ) {
                                    
                let oldLength = count
                toReturn.append((self as NSString).substring(with: regexMatch.range(at: 3)))
                let newLength = count
                location = regexMatch.range.location + regexMatch.range.length + newLength - oldLength
            }
            
        } catch {}
        return toReturn
    }
    
    func isValidEmail() -> Bool {
        let emailRegEx = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailTest = NSPredicate(format: "SELF MATCHES %@", emailRegEx)
        return emailTest.evaluate(with: self)
    }
}

extension NSAttributedString {
    var mutable: NSMutableAttributedString {
        return NSMutableAttributedString(attributedString: self)
    }
    
    func formatted(with fontSize: CGFloat = UIFont.smallSystemFontSize,
                   foregroundColor: UIColor = .label) -> NSAttributedString {
        
        let mutable = self.mutable
        var location = 0
        
        do {
            let regex = try NSRegularExpression(pattern: "(\\s+|^)(\\*)(.+?)(\\2)", options: [])
           
            while let regexMatch = regex.firstMatch(
                in: mutable.string, options: .withoutAnchoringBounds,
                range: NSRange(location: location, length: mutable.length - location)
            ) {
                let oldLength = mutable.length
                match(regexMatch, attributedString: mutable,
                      foregroundColor: foregroundColor, fontSize: fontSize)
                let newLength = mutable.length
                location = regexMatch.range.location + regexMatch.range.length + newLength - oldLength
            }
        } catch {}
        
        return mutable
    }
    
    private func addAttributes(
        _ attributedString: NSMutableAttributedString,
        range: NSRange,
        foregroundColor: UIColor,
        fontSize: CGFloat) {
        
        let font = UIFont.systemFont(ofSize: fontSize, weight: .medium)
        attributedString.addAttributes([
            .foregroundColor: foregroundColor,
            .font: font as Any], range: range)
    }
    
    func match(_ match: NSTextCheckingResult,
               attributedString: NSMutableAttributedString,
               foregroundColor: UIColor,
               fontSize: CGFloat) {
        
        attributedString.deleteCharacters(in: match.range(at: 4))
        addAttributes(attributedString, range: match.range(at: 3),
                      foregroundColor: foregroundColor, fontSize: fontSize)
        attributedString.deleteCharacters(in: match.range(at: 2))
    }
}
