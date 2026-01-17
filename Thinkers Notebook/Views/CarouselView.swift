//
//  CarouselView.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 13/07/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

final class CarouselView: UIView, UICollectionViewDelegateFlowLayout, UICollectionViewDelegate, UICollectionViewDataSource {
    
    private var timer: Timer = Timer()
    var interval: Double?
    
    var slides: [SlideView] = [] {
        didSet {
            DispatchQueue.main.async {
                self.collectionView.reloadData()
                self.pageControl.numberOfPages = self.slides.count
                self.pageControl.size(forNumberOfPages: self.slides.count)
            }
        }
    }
    
    private lazy var tapGesture: UITapGestureRecognizer = {
        let tap = UITapGestureRecognizer(target: self,
                                         action: #selector(tapGestureHandler(tap:)))
        return tap
    }()
    
    lazy var pageControl: UIPageControl = {
        let control = UIPageControl()
        control.currentPage = 0
        control.hidesForSinglePage = true
        control.pageIndicatorTintColor = .lightGray
        control.currentPageIndicatorTintColor = .label
        control.translatesAutoresizingMaskIntoConstraints = false
        return control
    }()
    
    lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        let view = UICollectionView(frame: .zero, collectionViewLayout: layout)
        view.delegate = self
        view.dataSource = self
        view.isPagingEnabled = true
        view.register(cellType: CarouselCollectionViewCell.self)
        view.clipsToBounds = true
        view.backgroundColor = .clear
        view.showsHorizontalScrollIndicator = false
        view.bounces = false
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }
    
    required public init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        setup()
    }
    
    private func setup() {
        backgroundColor = .clear
        
        addSubview(collectionView)
        collectionView.addConstraintFill()
        collectionView.addGestureRecognizer(tapGesture)
        
        addSubview(pageControl)
        pageControl.addConstraintFromBottom(5)
        pageControl.addConstraintCenteringX()
        
        bringSubviewToFront(pageControl)
    }
    
    @objc private func tapGestureHandler(tap: UITapGestureRecognizer?) {
        var visibleRect = CGRect()
        visibleRect.origin = collectionView.contentOffset
        visibleRect.size = collectionView.bounds.size
        let visiblePoint = CGPoint(x: visibleRect.midX, y: visibleRect.midY)
        let visibleIndexPath: IndexPath = collectionView.indexPathForItem(at: visiblePoint) ?? IndexPath(item: 0, section: 0)
        let index = visibleIndexPath.item
        
        if index == slides.count - 1 {
            let indexPathToShow = IndexPath(item: 0, section: 0)
            collectionView.selectItem(at: indexPathToShow,
                                      animated: true,
                                      scrollPosition: .centeredHorizontally)
        } else {
            let indexPathToShow = IndexPath(item: (index + 1), section: 0)
            collectionView.selectItem(at: indexPathToShow,
                                      animated: true,
                                      scrollPosition: .centeredHorizontally)
        }
    }
    
    func start(with interval: Double? = nil) {
        timer = Timer.scheduledTimer(timeInterval: interval ?? 1.0,
                                     target: self,
                                     selector: #selector(tapGestureHandler(tap:)),
                                     userInfo: nil,
                                     repeats: true)
        timer.fire()
    }
    
    func stop() {
        timer.invalidate()
    }
    
    func disableTap() {
        collectionView.removeGestureRecognizer(tapGesture)
    }
    
    func selectedIndexPath() -> IndexPath? {
        var visibleRect = CGRect()
        visibleRect.origin = collectionView.contentOffset
        visibleRect.size = collectionView.bounds.size
        let visiblePoint = CGPoint(x: visibleRect.midX, y: visibleRect.midY)
        
        return collectionView.indexPathForItem(at: visiblePoint)
    }
    
    func collectionView(_ collectionView: UICollectionView,
                        cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        let cell = collectionView.dequeueReusableCell(for: indexPath, cellType: CarouselCollectionViewCell.self)
        cell.slide = self.slides[indexPath.item]
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView,
                        numberOfItemsInSection section: Int) -> Int {
         slides.count
    }
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        1
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let size = CGSize(width: collectionView.frame.width, height: collectionView.frame.height)
        return size
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        0
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let pageNumber = round(scrollView.contentOffset.x / scrollView.frame.size.width)
        pageControl.currentPage = Int(pageNumber)
    }
}

class CarouselCollectionViewCell: UICollectionViewCell, Reusable {
    fileprivate var slide: SlideView? {
        didSet {
            guard let slide = slide else {
                return
            }
            setup(for: slide)
        }
    }
    
    private lazy var imageView: UIImageView = {
        let view = UIImageView()
        view.contentMode = .scaleAspectFill
        view.backgroundColor = .clear
        view.clipsToBounds = true
        return view
    }()
    
    private var titleLabel: UILabel = {
        let label = UILabel()
        label.adjustsFontSizeToFitWidth = true
        label.font = UIFont.boldSystemFont(ofSize: 40)
        label.textColor = .white
        label.textAlignment = .center
        return label
    }()
    
    private var descriptionLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 19)
        label.textColor = .white
        label.textAlignment = .center
        label.numberOfLines = 0
        label.backgroundColor = .clear
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setup() {
        backgroundColor = .clear
        clipsToBounds = true
        
        addSubview(imageView)
        imageView.addConstraintFill()
        
        addSubview(descriptionLabel)
        var constraints = descriptionLabel.addConstraint(fromLeft: 16, toRight: 16) ?? []
        constraints += [
            NSLayoutConstraint(
                item: descriptionLabel, attribute: .bottom, relatedBy: .equal, toItem: self, attribute: .bottom, multiplier: 0.9, constant: 0
            ),
            NSLayoutConstraint(
                item: descriptionLabel, attribute: .top, relatedBy: .equal, toItem: self, attribute: .centerY, multiplier: 1.25, constant: 0
            )
        ]
        
        addSubview(titleLabel)
        constraints += titleLabel.addConstraint(fromLeft: 16, toRight: 16) ?? []
        constraints += [
            NSLayoutConstraint(item: titleLabel, attribute: .height, relatedBy: .equal, toItem: nil, attribute: .notAnAttribute, multiplier: 1.0, constant: 43)
        ]
        if let space = titleLabel.addConstraintFromViewTop(descriptionLabel, distance: 8) {
            constraints += [space]
        }
        NSLayoutConstraint.activate(constraints)
    }
    
    private func setup(for slide: SlideView) {
        if let image = slide.slideImage {
            imageView.image = image
        }
        
        if let title = slide.slideTitle {
            titleLabel.text = title
        }
        
        if let description = slide.slideDescription {
            descriptionLabel.text = description
        }
        
        return
    }
    
}

struct SlideView {
    var slideImage: UIImage?
    var slideTitle: String?
    var slideDescription: String?
    
    init(image: UIImage,
         title: String? = nil,
         description: String? = nil) {
        
        slideImage = image
        slideTitle = title
        slideDescription = description
    }
}
