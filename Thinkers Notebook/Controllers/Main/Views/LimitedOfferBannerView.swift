//
//  LimitedOfferBannerView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 10/28/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class LimitedOfferBannerView: UIView {

    // MARK: - UI
    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.text = "40% Off All Features"
        label.textColor = .systemBackground
        label.font = UIFont.preferredFont(for: .footnote, weight: .bold)
        return label
    }()

    lazy var subtitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Offer Expires: 23:34:34"
        label.textColor = .systemBackground
        label.font = UIFont.preferredFont(for: .footnote, weight: .semibold)
        return label
    }()

    // MARK: - Private Properties
    private var timer: Timer?

    private var title: String?
    private var subtitle: String?
    private var deadline: Date?

    // MARK: - Initializers
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Public Methods
    func configure(title: String, subtitle: String, deadline: Date) {
        self.title = title
        self.subtitle = subtitle
        self.deadline = deadline

        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true, block: { [weak self] _ in
            guard let self = self else { return }
            if let deadline = self.deadline {
                let diff = Date().distance(to: deadline)
                let interval = self.timeString(time: diff)
                self.subtitleLabel.text = "\(subtitle)\(interval)"
            } else {
                self.subtitleLabel.text = "Limited Time Offer!"
            }
        })
    }

    // MARK: - Private Methods
    private func setupUI() {

        backgroundColor = .label

        let stackView = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel])
        stackView.axis = .horizontal
        stackView.distribution = .equalSpacing
        stackView.translatesAutoresizingMaskIntoConstraints = false

        addSubview(stackView)
        NSLayoutConstraint.activate([
            stackView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            stackView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            stackView.topAnchor.constraint(equalTo: topAnchor, constant: 10),
            stackView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -10)
        ])
    }

    private func timeString(time: TimeInterval) -> String {
        let hours = Int(time) / 3600
        let minutes = Int(time) / 60 % 60
        let seconds = Int(time) % 60
        return String(format: "%02i:%02i:%02i", hours, minutes, seconds)
    }
}
