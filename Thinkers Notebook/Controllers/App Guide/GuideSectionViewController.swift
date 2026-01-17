//
//  GuideSectionViewController.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/4/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class GuideSectionViewController: UIPageViewController {

    // MARK: - UI
    let pageIndicatorLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.preferredFont(for: .footnote, weight: .regular)
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        label.backgroundColor = .systemBackground
        label.text = "0 of 0"
        return label
    }()

    // MARK: - Private Properties
    private var section: GuideSection
    private var currentIndex: Int = 0
    private var controllers: [UIViewController] = []

    // MARK: - Initializer
    init(section: GuideSection) {
        self.section = section
        super.init(transitionStyle: .scroll, navigationOrientation: .horizontal, options: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - UIPageViewController
    override func viewDidLoad() {
        super.viewDidLoad()

        setupNavbar()
        setupUI()

        self.dataSource = self
        self.delegate = self

        controllers = viewControllersFromItems()
        setViewControllers([controllers[0]], direction: .forward, animated: false, completion: nil)
        updateLabel(withIndex: 0)
    }

    // MARK: - Private Properties
    private func setupNavbar() {
        navigationItem.largeTitleDisplayMode = .never
    }

    private func setupUI() {
        view.backgroundColor = .systemBackground

        view.addSubview(pageIndicatorLabel)

        let containerView = UIView()
        containerView.backgroundColor = .systemBackground

        containerView.addSubview(pageIndicatorLabel)
        pageIndicatorLabel.addConstraintFromTop(6)
        pageIndicatorLabel.addConstraintCenteringX()

        view.addSubview(containerView)
        containerView.addConstraintFromBottom(0)
        containerView.addConstraintHeight(Float(60))
        containerView.addConstraint(fromLeft: 0, toRight: 0)
    }

    private func viewControllersFromItems() -> [UIViewController] {
        section.items.map { GuidePageViewController(guideItem: $0) }
    }

    private func updateLabel(withIndex index: Int) {
        pageIndicatorLabel.text = "\(index + 1) of \(controllers.count)"
    }
}

extension GuideSectionViewController: UIPageViewControllerDataSource {

    func pageViewController(_ pageViewController: UIPageViewController, viewControllerAfter viewController: UIViewController) -> UIViewController? {
        guard let viewControllerIndex = controllers.firstIndex(of: viewController) else { return nil }
        let nextIndex = viewControllerIndex + 1
        guard nextIndex < controllers.count else { return nil }
        return controllers[nextIndex]
    }

    func pageViewController(_ pageViewController: UIPageViewController, viewControllerBefore viewController: UIViewController) -> UIViewController? {
        guard let viewControllerIndex = controllers.firstIndex(of: viewController) else { return nil }
        let previousIndex = viewControllerIndex - 1
        guard previousIndex >= 0 else { return nil }
        return controllers[previousIndex]
    }
}

extension GuideSectionViewController: UIPageViewControllerDelegate {

    func pageViewController(_ pageViewController: UIPageViewController, didFinishAnimating finished: Bool, previousViewControllers: [UIViewController], transitionCompleted completed: Bool) {
        if completed {
            guard let currentlyPresentedVC = pageViewController.viewControllers?.first else { return }
            guard let viewControllerIndex = controllers.firstIndex(of: currentlyPresentedVC) else { return }
            updateLabel(withIndex: viewControllerIndex)
        }
    }
}
