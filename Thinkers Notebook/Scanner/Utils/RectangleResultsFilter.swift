//
//  RectangleResultsFilter.swift
//  Scanner
//
//  Created by Daniel Reiling on 12/11/19.
//  Copyright © 2019 Thinkers Manifesto. All rights reserved.
//

import Foundation
import UIKit

class RectangleResultsFilter {
    enum Config {
        static let maxRectsForCalculation = 15
    }

    enum CornerPosition {
        case topLeft
        case topRight
        case bottomLeft
        case bottomRight
    }

    // MARK: - Private Properties
    private var topLeft: [CGPoint?] = []
    private var topRight: [CGPoint?] = []
    private var bottomLeft: [CGPoint?] = []
    private var bottomRight: [CGPoint?] = []

    private var boundingBox: [CGRect?] = []

    // MARK: - Public Methods
    func filter(withRect rect: TNRectangle?) -> TNRectangle? {
        // remove oldest rect
        if topLeft.count >= Config.maxRectsForCalculation {
            topLeft.removeFirst()
            topRight.removeFirst()
            bottomLeft.removeFirst()
            bottomRight.removeFirst()
            boundingBox.removeFirst()
        }

        // input new values for rect
        if let newRect = rect {
            topLeft.append(newRect.topLeft)
            topRight.append(newRect.topRight)
            bottomLeft.append(newRect.bottomLeft)
            bottomRight.append(newRect.bottomRight)
            boundingBox.append(newRect.boundingBox)
        } else {
            topLeft.append(nil)
            topRight.append(nil)
            bottomLeft.append(nil)
            bottomRight.append(nil)
            boundingBox.append(nil)
        }

        // Check if arrays are empty
        if topLeft.count == 0 {
            return nil
        }

        let nonNilArray = topLeft.filter({ $0 != nil })

        guard !nonNilArray.isEmpty else {
            // All elements are empty
            return nil
        }

        // calculate rect to show user
        let topLeftAVG = getAveragePointFor(position: .topLeft)
        let topRightAVG = getAveragePointFor(position: .topRight)
        let bottomLeftAVG = getAveragePointFor(position: .bottomLeft)
        let botomRightAVG = getAveragePointFor(position: .bottomRight)

        // Get average bounding box
        let boundingBoxAVG = getAverageBoundingBox()

        // return calculated rect
        return TNRectangle(topLeft: topLeftAVG!, topRight: topRightAVG!, bottomLeft: bottomLeftAVG!, bottomRight: botomRightAVG!, boundingBox: boundingBoxAVG!)
    }

    func getAverageRect() -> TNRectangle? {
        // Check if arrays are empty
        if topLeft.count == 0 {
            return nil
        }

        let nonNilArray = topLeft.filter({ $0 != nil })

        guard !nonNilArray.isEmpty else {
            // All elements are empty
            return nil
        }

        // calculate rect to show user
        let topLeftAVG = getAveragePointFor(position: .topLeft)
        let topRightAVG = getAveragePointFor(position: .topRight)
        let bottomLeftAVG = getAveragePointFor(position: .bottomLeft)
        let botomRightAVG = getAveragePointFor(position: .bottomRight)

        // Get average bounding box
        let boundingBoxAVG = getAverageBoundingBox()

        // return calculated rect
        return TNRectangle(topLeft: topLeftAVG!, topRight: topRightAVG!, bottomLeft: bottomLeftAVG!, bottomRight: botomRightAVG!, boundingBox: boundingBoxAVG!)
    }

    // MARK: - Private Methods
    private func getAveragePointFor(position: CornerPosition) -> CGPoint? {
        switch position {
        case .topLeft:
            return avg(array: self.topLeft)

        case .topRight:
            return avg(array: self.topRight)

        case .bottomLeft:
            return avg(array: self.bottomLeft)

        case .bottomRight:
            return avg(array: self.bottomRight)
        }
    }

    private func getAverageBoundingBox() -> CGRect? {
        guard boundingBox.count != 0 else {
            return nil
        }

        let nonNilArray = boundingBox.filter({ $0 != nil })

        guard !nonNilArray.isEmpty else {
            return nil
        }

        let totalX = nonNilArray.reduce(into: 0.0) { result, rect in
            result += rect!.origin.x
        }

        let totalY = nonNilArray.reduce(into: 0.0) { result, rect in
            result += rect!.origin.y
        }

        let width = nonNilArray.reduce(into: 0.0) { result, rect in
            result += rect!.size.width
        }

        let height = nonNilArray.reduce(into: 0.0) { result, rect in
            result += rect!.size.height
        }

        let arrayCount = CGFloat(nonNilArray.count)

        return CGRect(x: (totalX / arrayCount), y: (totalY / arrayCount), width: (width / arrayCount), height: (height / arrayCount))
    }

    private func avg(array: [CGPoint?]) -> CGPoint? {
        // Check for empty array
        guard array.count != 0 else {
            return nil
        }

        // Check of all nils
        let nonNilArray = array.filter({ $0 != nil })

        guard !nonNilArray.isEmpty else {
            return nil
        }

        let totalX = nonNilArray.reduce(into: 0.0) { result, point in
            result += point!.x
        }

        let totalY = nonNilArray.reduce(into: 0.0) { result, point in
            result += point!.y
        }

        let arrCount = CGFloat(nonNilArray.count)
        return CGPoint(x: (totalX / arrCount), y: (totalY / arrCount))
    }
}
