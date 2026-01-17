//
//  AutoCaptureControllerDelegate.swift
//  Scanner
//
//  Created by Daniel Reiling on 12/18/19.
//  Copyright © 2019 Thinkers Manifesto. All rights reserved.
//

import Foundation

protocol AutoCaptureControllerDelegate: AnyObject {
    func autoCaptureControllerDidSignalAutoCapture(_ controller: AutoCaptureController)
}
