//
//  ScannerViewControllerDelegate.swift
//  Scanner
//
//  Created by Daniel Reiling on 12/17/19.
//  Copyright © 2019 Thinkers Manifesto. All rights reserved.
//

import Foundation
import UIKit

public protocol ScannerViewControllerDelegate: AnyObject {
    func scannerViewController(_ controller: ScannerViewController, didFinishWith scanResult: ScanResult)
    func scannerViewControllerDidCancel(_ controller: ScannerViewController)
}
