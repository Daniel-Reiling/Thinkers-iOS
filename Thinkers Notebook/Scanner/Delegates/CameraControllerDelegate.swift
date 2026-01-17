//
//  CameraControllerDelegate.swift
//  Scanner
//
//  Created by Daniel Reiling on 12/18/19.
//  Copyright © 2019 Thinkers Manifesto. All rights reserved.
//

import Foundation
import UIKit

protocol CameraControllerDelegate: AnyObject {
    func cameraController(_ controller: CameraController, didProcessScanWithResult image: UIImage)
    func cameraController(_ controller: CameraController, didUpdateUserInstructions instructions: String)
    func cameraControllerDidError(_ controller: CameraController)
    func cameraControllerNeedsOrientation(_ controller: CameraController) -> TNScannerViewController.Orientation
}
