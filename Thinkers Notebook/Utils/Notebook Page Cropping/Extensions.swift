//
//  Extensions.swift
//  notebook-page-cropping
//
//  Created by Grave Walker on 7/14/20.
//  Copyright © 2020 THINKERS Manifesto. All rights reserved.
//

import UIKit

struct PageSectionFrames {
    var titleFrame: CGRect
    var dateFrame: CGRect
    var tagFrame: CGRect
}

/// QR Code Constants
enum NotebookRuler: String {
    
    /// Notebook v3 – NB 6x9 Dot Grid
    case sixByNineDG = "https://mythinkers.app/nb-69-dg"
    /// Notebook v3 – NB 6x9 College Ruled
    case sixByNineCR = "https://mythinkers.app/nb-69-cr"
    /// Notebook v3 – NB 6x9 blank
    case sixByNineBL = "https://mythinkers.app/nb-69-b"
    /// Notebook v3 – NB 9x6 Dot Grid
    case nineBySixDG = "https://mythinkers.app/nb-96-dg"
    /// Notebook v3 – NB 9x6 College Ruled
    case nineBySixCR = "https://mythinkers.app/nb-96-cr"
    /// Notebook v3 – NB 9x6 blank
    case nineBySixBL = "https://mythinkers.app/nb-96-b"
    /// Notebook v3 – NB 11 x 8 Dot Grid
    case elevenByEightDG = "https://mythinkers.app/nb-118-dg"
    /// Notebook v3 – NB 11 x 8 College Ruled
    case elevenByEightCR = "https://mythinkers.app/nb-118-cr"
    /// Notebook v3 – NB 11 x 8 Blank
    case elevenByEightBL = "https://mythinkers.app/nb-118-b"
    /// Notebook v3 – NB 8 x 11 Dot Grid
    case eightByElevenDG = "https://mythinkers.app/nb-811-dr"
    /// Notebook v3 – NB 8 x 11 College Ruled
    case eightByElevenCR = "https://mythinkers.app/nb-811-cr"
    /// Notebook v3 – NB 8 x 11 Blank
    case eightByElevenBL = "https://mythinkers.app/nb-811-b"
    /// Notebook v1
    case notebookv1 = "https://mythinkers.app"
    
    func constructFrame(from pageSize: CGSize) -> PageSectionFrames {
        let initialX: CGFloat = pageSize.width * initialXMultiplier(forTotalWidth: pageSize.width)
        let initialY: CGFloat = pageSize.height * bottomYMultiplier(forTotalHeight: pageSize.height)
        let height: CGFloat = (pageSize.height * heightMultiplier(forTotalHeight: pageSize.height)) + (initialY)
        let yPosition: CGFloat = pageSize.height-(height + (initialY))
        let titleFinalWidth = pageSize.width * titleWidth
        let titleFrame = CGRect(origin: CGPoint(x: initialX, y: yPosition), size: CGSize(width: titleFinalWidth, height: height))
        let dateFrame = CGRect(origin: CGPoint(x: titleFrame.size.width + initialX, y: yPosition), size: CGSize(width: pageSize.width * dateWidth(forTotalWidth: pageSize.width), height: height))
        let tagFrame = CGRect(origin: CGPoint(x: titleFrame.size.width + dateFrame.size.width + initialX, y: yPosition), size: CGSize(width: pageSize.width * tagWidth, height: height))
        return PageSectionFrames(titleFrame: titleFrame, dateFrame: dateFrame, tagFrame: tagFrame)
    }
    
    private func initialXMultiplier(forTotalWidth width: CGFloat) -> CGFloat {
        var xPoint: CGFloat = 0.01
        if width > 1600 {
            xPoint = 0.029
        } else if width > 1200 {
            xPoint = 0.009
        }
        return xPoint// 0.024
    }
    
    private func bottomYMultiplier(forTotalHeight height: CGFloat) -> CGFloat {
        return height < 800 ? 0.04 : 0.03
    }
    
    private func heightMultiplier(forTotalHeight height: CGFloat) -> CGFloat {
        return height < 800 ? 0.083 : 0.09
    }
    
    private var titleWidth: CGFloat {
        return 0.42
    }
    
    private func dateWidth(forTotalWidth width: CGFloat) -> CGFloat {
        return width > 1600 ? 0.17 : 0.16
    }
    
    private var tagWidth: CGFloat {
        return 0.244
    }
}
