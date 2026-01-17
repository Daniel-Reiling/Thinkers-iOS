//
//  Helper.swift
//  Thinkers Notebook
//
//  Created by Aleksandar Draskovic on 3/20/19.
//  Copyright © 2019 Ridgemax. All rights reserved.
//

import Foundation
import UIKit

class Helper {
    
    func cropBottomImage(image: UIImage) -> UIImage {
        let rect = CGRect(x: image.size.width / 1.8 + 815, y: image.size.height - 385, width: 310, height: 310)
        return cropImage(image: image, toRect: rect)
    }

    func increaseContrast(_ image: UIImage) -> UIImage {
        let inputImage = CIImage(image: image)!
        let outputImage = inputImage.applyingFilter("CIColorControls", parameters: ["inputSaturation": 0, "inputBrightness": 0.6])

        let context = CIContext(options: nil)
        let img = context.createCGImage(outputImage, from: outputImage.extent)!
        return UIImage(cgImage: img)
    }

    func cropImage(image: UIImage, toRect rect: CGRect) -> UIImage {
        let imageRef: CGImage = image.cgImage!.cropping(to: rect)!
        let croppedImage = UIImage(cgImage: imageRef)
        return croppedImage
    }

    // Sourced from: https://firebase.google.com/docs/auth/ios/apple
    // Adapted from https://auth0.com/docs/api-auth/tutorials/nonce#generate-a-cryptographically-random-nonce
    static func randomNonceString(length: Int = 32) -> String {
        precondition(length > 0)
        let charset: [Character] =
            Array("0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._")
        var result = ""
        var remainingLength = length

        while remainingLength > 0 {
            let randoms: [UInt8] = (0 ..< 16).map { _ in
                var random: UInt8 = 0
                let errorCode = SecRandomCopyBytes(kSecRandomDefault, 1, &random)
                if errorCode != errSecSuccess {
                    fatalError("Unable to generate nonce. SecRandomCopyBytes failed with OSStatus \(errorCode)")
                }
                return random
            }

            randoms.forEach { random in
                if length == 0 {
                    return
                }

                if random < charset.count {
                    result.append(charset[Int(random)])
                    remainingLength -= 1
                }
            }
        }

        return result
    }
}
