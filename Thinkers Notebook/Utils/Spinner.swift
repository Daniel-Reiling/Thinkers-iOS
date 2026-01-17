//
//  Spinner.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 6/14/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

class Spinner {

    static let shared = Spinner()

    // MARK: - Private Properties
    private var currentSpinner: UIView?
    private var progressCircle: CAShapeLayer?

    // MARK: - Private Methods
    private func createSpinner(forWindow window: UIWindow, forProgress: Bool) -> UIView {

        let backgroundView = UIView(frame: window.bounds)
        backgroundView.backgroundColor = UIColor.black.withAlphaComponent(0.5)

        let logoImageView = UIImageView(image: Asset.bulbLogo.image)
        logoImageView.contentMode = .scaleAspectFit
        logoImageView.tintColor = .primaryColor

        backgroundView.addSubview(logoImageView)
        logoImageView.frame = CGRect(x: 0, y: 0, width: 50, height: 50)
        logoImageView.center = backgroundView.center

        let circlePath = UIBezierPath(arcCenter: CGPoint(x: 25, y: 25), radius: 40, startAngle: CGFloat(Double.pi * 1.5), endAngle: CGFloat(Double.pi * 1.5) + CGFloat(Double.pi * 2.0), clockwise: true)
        let circleLayer = CAShapeLayer()

        circleLayer.path = circlePath.cgPath
        circleLayer.bounds = circlePath.cgPath.boundingBox
        circleLayer.fillColor = UIColor.clear.cgColor
        circleLayer.strokeColor = UIColor.primaryColor.cgColor
        circleLayer.lineWidth = 6.0
        circleLayer.lineCap = .round

        if forProgress {
            circleLayer.strokeEnd = 0.01
            self.progressCircle = circleLayer
        } else {
            circleLayer.strokeEnd = 0.6
        }

        logoImageView.layer.addSublayer(circleLayer)
        circleLayer.frame = CGRect(x: -15, y: -15, width: circleLayer.bounds.size.width, height: circleLayer.bounds.size.height)

        if !forProgress {
            let rotation: CABasicAnimation = CABasicAnimation(keyPath: "transform.rotation.z")
            rotation.toValue = NSNumber(value: Double.pi * 2)
            rotation.duration = 1
            rotation.isCumulative = true
            rotation.repeatCount = Float.greatestFiniteMagnitude
            circleLayer.add(rotation, forKey: "rotationAnimation")
        }

        return backgroundView
    }

    // MARK: - Public Methods
    func show() {
        DispatchQueue.main.async {
            self.currentSpinner?.removeFromSuperview()
            self.currentSpinner = nil

            guard let window = UIApplication.shared.keyWindow else { return }
            let newSpinner = self.createSpinner(forWindow: window, forProgress: false)
            window.addSubview(newSpinner)
            self.currentSpinner = newSpinner
        }
    }

    func hide() {
        DispatchQueue.main.async {
            self.currentSpinner?.removeFromSuperview()
            self.currentSpinner = nil
            self.progressCircle = nil
        }
    }

    func showProgressSpinner() {
        DispatchQueue.main.async {
            self.currentSpinner?.removeFromSuperview()
            self.currentSpinner = nil

            guard let window = UIApplication.shared.keyWindow else { return }
            let newSpinner = self.createSpinner(forWindow: window, forProgress: true)
            window.addSubview(newSpinner)
            self.currentSpinner = newSpinner
        }
    }

    func updateProgress(_ progress: Float) {
        if Thread.isMainThread {
            progressCircle?.strokeEnd = CGFloat(progress)
        } else {
            DispatchQueue.main.async { [weak self] in
                self?.progressCircle?.strokeEnd = CGFloat(progress)
            }
        }
    }
}
