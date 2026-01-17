//
//  NoteCommentsHeaderView.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 20/06/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

class NoteCommentsHeaderView: UIView {
    
    // MARK: - UI
    var titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        return label
    }()
    
    var subtitleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 14, weight: .regular)
        label.textColor = .secondaryLabel
        return label
    }()
    
    var separatorView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.separator
        return view
    }()
    
    var background: UIView = {
        let blurEffect = UIBlurEffect(style: .systemChromeMaterial)
        return UIVisualEffectView(effect: blurEffect)
    }()
    
    // MARK: - UITableViewCell
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Private Methods
    private func setupUI() {
        
        let stackView = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel])
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .vertical
        
        addSubview(stackView)
        stackView.addConstraintFromTop(10.0, toBottom: 10.0)
        stackView.addConstraint(fromLeft: 16.0, toRight: 16.0)
        
        addSubview(separatorView)
        separatorView.addConstraintFromBottom(0.0)
        separatorView.addConstraint(fromLeft: 0.0, toRight: 0.0)
        separatorView.addConstraintHeight(0.5)
        
        insertSubview(background, at: 0)
        background.addConstraintFill()
    }
}
