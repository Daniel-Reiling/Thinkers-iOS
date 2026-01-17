//
//  UILabel+Extensions.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 01/04/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

extension UILabel {
    func setText(text: String, withKerning kerning: Double) {
        attributedText = NSAttributedString(string: text, attributes: kerningAttribute(kerning))
    }

    func setText(text: String, withLineSpacing lineSpacing: CGFloat) {
        attributedText = NSAttributedString(string: text, attributes: lineSpacingAttribute(lineSpacing))
    }

    func setText(text: String, withLineHeightMultiple lineHeightMultiple: CGFloat) {
        attributedText = NSAttributedString(string: text, attributes: lineHeightMultipleAttribute( lineHeightMultiple))
    }

    func setText(text: String, withKerning kerning: Double, lineSpacing: CGFloat) {
        var attributes = kerningAttribute(kerning)
        attributes.add(lineSpacingAttribute(lineSpacing))
        attributedText = NSAttributedString(string: text, attributes: attributes)
    }

    func setText(text: String, withKerning kerning: Double, lineHeightMultiple: CGFloat) {
        var attributes = kerningAttribute(kerning)
        attributes.add(lineHeightMultipleAttribute(lineHeightMultiple))
        self.attributedText = NSAttributedString(string: text, attributes: attributes)
    }

    private func kerningAttribute(_ kerning: Double) -> [NSAttributedString.Key: Any] {
        [NSAttributedString.Key.kern: kerning]
    }

    private func lineSpacingAttribute(_ lineSpacing: CGFloat) -> [NSAttributedString.Key: Any] {
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.lineSpacing = lineSpacing
        return [NSAttributedString.Key.paragraphStyle: paragraphStyle]
    }

    private func lineHeightMultipleAttribute(_ lineHeightMultiple: CGFloat) -> [NSAttributedString.Key: Any] {
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.lineHeightMultiple = lineHeightMultiple
        return [NSAttributedString.Key.paragraphStyle: paragraphStyle]
    }
}

private extension Dictionary {
    mutating func add(_ dictionary: Dictionary) {
        for (name, value) in dictionary {
            self[name] = value
        }
    }
}
