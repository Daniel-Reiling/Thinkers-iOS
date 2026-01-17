//
//  ScanReviewViewController.swift
//  Scanner
//
//  Created by Daniel Reiling on 1/27/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import ImageSlideshow
import UIKit

protocol ScanReviewViewControllerDelegate: AnyObject {
    func scanReviewViewController(_ controller: ScanReviewViewController, didFinishWithImages images: [UIImage])
}

class ScanReviewViewController: UIViewController {
    
    enum Constants {
        static let cellID = "ScanReviewCollectionViewCell"
    }

    // MARK: - IBOutlets
    @IBOutlet weak var slideshow: ImageSlideshow!

    // MARK: - Public Properties
    weak var delegate: ScanReviewViewControllerDelegate?
    var images: [UIImage] = []

    // MARK: - UIViewController
    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .black

        setupNavbar()
        setupSlideshow()

        updateSlideshow()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        UIDevice.current.setValue(Int(UIInterfaceOrientation.portrait.rawValue), forKey: "orientation")
    }

    // MARK: - Private Methods
    private func setupNavbar() {
        let doneBarButtonItem = UIBarButtonItem(barButtonSystemItem: .done, target: self, action: #selector(onDone))
        navigationItem.leftBarButtonItem = doneBarButtonItem

        let deleteBarButtonItem = UIBarButtonItem(barButtonSystemItem: .trash, target: self, action: #selector(onDelete))
        navigationItem.rightBarButtonItem = deleteBarButtonItem
    }

    private func setupSlideshow() {
        slideshow.backgroundColor = .black
        slideshow.circular = false
        slideshow.zoomEnabled = true
    }

    private func updateTitle(totalCount: Int, currentPage: Int) {
        navigationItem.title = "\(currentPage) of \(totalCount)"
    }

    private func updateSlideshow() {
        let imageSources = images.map { image -> ImageSource in
            ImageSource(image: image)
        }
        slideshow.setImageInputs(imageSources)
    }

    // MARK: - Handlers
    @objc func onDelete() {
        print(slideshow.currentPage)

        if images.count > slideshow.currentPage {
            images.remove(at: slideshow.currentPage)
        }

        if images.count <= 0 {
            self.delegate?.scanReviewViewController(self, didFinishWithImages: self.images)
        } else {
            updateSlideshow()
        }
    }

    @objc func onDone() {
        self.delegate?.scanReviewViewController(self, didFinishWithImages: images)
    }

    @objc func canRotate() {
        print("Can support rotate")
    }
}
