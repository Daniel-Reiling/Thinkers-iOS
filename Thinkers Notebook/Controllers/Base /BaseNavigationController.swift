//
//  BaseNavigationController.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 4/20/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class BaseNavigationController: UINavigationController {

    // MARK: - Private Properties
    private var blurredBackground: UIView?
    private var backgroundAnimator: UIViewPropertyAnimator?
    private var allViewsAdded: [UIView] = []

    // MARK: - Initializers
    override init(rootViewController: UIViewController) {
        super.init(rootViewController: rootViewController)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {

        // Manually release animator to avoid crashes
        backgroundAnimator?.stopAnimation(true)
        backgroundAnimator?.finishAnimation(at: .start)
        backgroundAnimator = nil
        blurredBackground?.removeFromSuperview()
        blurredBackground = nil
    }

    // MARK: - UINavigaitonController
    override func viewDidLoad() {
        super.viewDidLoad()
        setupNavbar()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()

        // Calculate what the total height should be for the blurred background
        let backgroundFrame = CGRect(x: 0, y: 0, width: view.bounds.size.width, height: navigationBar.frame.origin.y + navigationBar.frame.size.height)
        blurredBackground?.frame = backgroundFrame
    }

    override var preferredStatusBarStyle: UIStatusBarStyle {
        return topViewController?.preferredStatusBarStyle ?? .darkContent
    }

    // MARK: - Public Methods
    func setBlurredBackground(_ blurred: Bool,
                              withBottomBorder: Bool = true,
                              withBlurEffect: UIBlurEffect.Style = .systemChromeMaterial) {
        if blurred && blurredBackground == nil {
            showBlurredBackground(withBottomBorder: withBottomBorder)
        } else if !blurred {
            hideBlurredBackground()
        }
    }

    func configureClearNavigationBar() {
        navigationBar.setBackgroundImage(UIImage(), for: .default)
        navigationBar.shadowImage = UIImage()
        navigationBar.isTranslucent = true
    }

    func configureDefaultNavigationBar() {
        navigationBar.setBackgroundImage(nil, for: .default)
        navigationBar.shadowImage = nil
        navigationBar.isTranslucent = true
    }

    // MARK: - Private Methods
    private func setupNavbar() {
        navigationBar.tintColor = .primaryColor
        toolbar.tintColor = .primaryColor
    }

    private func showBlurredBackground(withBottomBorder: Bool) {
        blurredBackground = createBlurredBackground(withBottomBorder: withBottomBorder)
        blurredBackground?.alpha = 0.0

        view.insertSubview(blurredBackground!, belowSubview: navigationBar)

        backgroundAnimator = UIViewPropertyAnimator(duration: 0.125, curve: .easeInOut, animations: { [weak self] in
            self?.blurredBackground?.alpha = 1.0
        })

        backgroundAnimator?.isReversed = false
        backgroundAnimator?.pausesOnCompletion = true
        backgroundAnimator?.startAnimation()
    }

    private func hideBlurredBackground() {
        if backgroundAnimator != nil {
            backgroundAnimator?.addCompletion({ [weak self] (_) in
                self?.blurredBackground?.removeFromSuperview()
                self?.blurredBackground = nil
                self?.backgroundAnimator = nil
            })

            backgroundAnimator?.pauseAnimation()
            backgroundAnimator?.isReversed = true
            backgroundAnimator?.pausesOnCompletion = false
            backgroundAnimator?.startAnimation()
        } else {
            blurredBackground?.removeFromSuperview()
            blurredBackground = nil
        }
    }

    private func clearBlurredBackgroundWithoutAnimation() {
        backgroundAnimator?.pauseAnimation()
        backgroundAnimator = nil
        blurredBackground?.removeFromSuperview()
        blurredBackground = nil
    }

    private func createBlurredBackground(withBottomBorder: Bool) -> UIView {

        let blur = UIBlurEffect(style: .systemChromeMaterial)
        let blurView = UIVisualEffectView(effect: blur)

        if withBottomBorder {
            let seperatorView = UIView()
            seperatorView.backgroundColor = .separator

            blurView.contentView.addSubview(seperatorView)
            seperatorView.addConstraint(fromLeft: 0.0, toRight: 0.0)
            seperatorView.addConstraintHeight(0.25)
            seperatorView.addConstraintFromBottom(0.0)
        }

        return blurView
    }

}
