//
//  ThinkersNoteContentEditorViewController.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 5/12/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit
import Kingfisher
import CropViewController

class ImageEditingViewController: UIViewController {

    // MARK: - UI
    let imageSlider = ImageSlider()

    lazy var filterSelectionView: FilterSelectionView = {
        let view = FilterSelectionView()
        view.delegate = self
        return view
    }()

    let filterMenuMaskingView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemBackground
        return view
    }()

    var activityIndicator: UIActivityIndicatorView?

    lazy var spaceToolbarItem = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
    lazy var cropToolBarItem = UIBarButtonItem(image: UIImage(systemName: "crop"), style: .plain, target: self, action: #selector(onCrop))
    lazy var trashToolBarItem = UIBarButtonItem(image: UIImage(systemName: "trash"), style: .plain, target: self, action: #selector(onDelete))
    lazy var filterToolbarItem = UIBarButtonItem(customView: filterButton)
    lazy var filterButton: UIButton = {
        let button = UIButton(type: .system)
        button.tintColor = .systemOrange
        button.setImage(Asset.filterIcon.image, for: .normal)
        button.addTarget(self, action: #selector(onFilter), for: .touchUpInside)
        button.imageEdgeInsets = UIEdgeInsets(top: 1, left: 1, bottom: 1, right: 1)
        button.layer.cornerRadius = 3
        button.clipsToBounds = true
        return button
    }()

    // MARK: - Private Properties
    private var note: ThinkersNote!
    private var images: [UIImage] = [] {
        didSet {
            trashToolBarItem.isEnabled = images.count > 1
        }
    }

    private var displayingFilterMenu = false
    private var filterMenuAnimator: UIViewPropertyAnimator?

    /// Flag to set when any changes are made that need to be saved to DB/Storage
    private var changesMade = false

    /// Indicies of images that were changed to update
    private var imagesChanged = Set<Int>()

    // MARK: - Initializers
    init(note: ThinkersNote) {
        self.note = note
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - UIViewController
    override func viewDidLoad() {
        super.viewDidLoad()

        setupNavbar()
        setupToolbar()
        setupUI()
        loadImages()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)

        // Check and release filte menu animator if neccessary
        hideFilterSelection()
    }

    // MARK: - Private Methods
    private func setupNavbar() {
        navigationItem.title = "Edit Document"
        navigationItem.rightBarButtonItem = UIBarButtonItem(barButtonSystemItem: .done, target: self, action: #selector(onDone))
    }

    private func setupToolbar() {
        navigationController?.isToolbarHidden = false
        setToolbarItems([cropToolBarItem, spaceToolbarItem, filterToolbarItem, spaceToolbarItem, trashToolBarItem], toNavigationVC: true)
    }

    private func setupUI() {
        view.backgroundColor = .systemBackground

        view.addSubview(imageSlider)
        imageSlider.addConstraintFromTopSafeArea()
        imageSlider.addConstraintFromBottomSafeArea()
        imageSlider.addConstraint(fromLeft: 0.0, toRight: 0.0)

        view.addSubview(filterSelectionView)
    }

    private func loadImages() {

        guard let imagesPaths = note.imagePaths() else { return }

        imagesPaths.forEach({
            ImageTools.getImageWithName($0.0) { [weak self] (result) in
                switch result {
                case .failure:
                    Logger.log(level: .warn, "Could not load image in image editor.")
                case .success(let image):
                    self?.images.append(image)
                    if self?.images.count == imagesPaths.count {
                        DispatchQueue.main.async {
                            self?.updateUI()
                        }
                    }

                }
            }
        })
    }

    private func showActivitySpinner() {
        if activityIndicator == nil {
            activityIndicator = UIActivityIndicatorView(style: .large)
            view.addSubview(activityIndicator!)
            activityIndicator?.center = view.center
            activityIndicator?.startAnimating()
        }
    }

    private func hideActivitySpinner() {
        activityIndicator?.stopAnimating()
        activityIndicator?.removeFromSuperview()
        activityIndicator = nil
    }

    private func updateUI() {
        imageSlider.setImages(images)
    }

    // MARK: - Handlers
    @objc func onDone() {
        dismiss(animated: true, completion: nil)
    }

    @objc func onCrop() {
        let currentImage = imageSlider.currentImage
        let cropViewController = CropViewController(image: currentImage)
        cropViewController.delegate = self
        guard let imageView = imageSlider.viewForImage(at: imageSlider.currentImageIndex)?.zoomView else { return }
        cropViewController.presentAnimatedFrom(self, fromView: imageView, fromFrame: imageView.contentClippingRect, setup: nil, completion: nil)
    }

    @objc func onFilter() {
        toggleFilterSelection()
    }

    @objc func onDelete() {

        let currentIndex = imageSlider.currentImageIndex
        guard let newNote = note.deleteImage(atIndex: currentIndex) else {
            print("ERROR: Could not delete image at index \(currentIndex).")
            return
        }

        self.note = newNote
        self.images.remove(at: currentIndex)
        self.updateUI()
    }
}

// MARK: - CropViewControllerDelegate
extension ImageEditingViewController: CropViewControllerDelegate {

    func cropViewController(_ cropViewController: CropViewController, didCropToImage image: UIImage, withRect cropRect: CGRect, angle: Int) {

        let currentImageIndex = imageSlider.currentImageIndex
        imageSlider.updateImage(at: currentImageIndex, toImage: image)
        cropViewController.dismiss(animated: true, completion: nil)
        changesMade = true
        imagesChanged.insert(currentImageIndex)

        // Update note
        guard let newNote = note.updateImage(atIndex: currentImageIndex, toImage: image) else {
            print("ERROR: Could not update image.")
            return
        }

        self.note = newNote
        self.images[currentImageIndex] = image
        imageSlider.updateImage(at: currentImageIndex, toImage: image)
    }

    func cropViewController(_ cropViewController: CropViewController, didFinishCancelled cancelled: Bool) {
        cropViewController.dismiss(animated: true, completion: nil)
    }
}

// MARK: - FilterSelectionView
extension ImageEditingViewController {

    func toggleFilterSelection() {
        displayingFilterMenu ? hideFilterSelection() : showFilterSelection()
    }

    func showFilterSelection() {
        displayingFilterMenu = true
        filterButton.tintColor = .white
        filterButton.backgroundColor = .systemOrange

        if filterMenuAnimator == nil {

            // Set initial frame for filter menu before animation
            let menuFrame = CGRect(x: 0.0, y: view.bounds.height, width: view.bounds.width, height: 100.0)
            filterSelectionView.frame = menuFrame

            // Set frame for masking view to not show animation under bottom toolbar
            let maskingViewFrame = CGRect(x: 0.0, y: (view.bounds.height - view.safeAreaInsets.bottom), width: view.bounds.width, height: view.bounds.height - (view.bounds.height - view.safeAreaInsets.bottom))
            filterMenuMaskingView.frame = maskingViewFrame

            view.addSubview(filterSelectionView)
            view.addSubview(filterMenuMaskingView)

            filterMenuAnimator = UIViewPropertyAnimator(duration: 0.2, curve: .easeInOut, animations: { [weak self] in
                guard let self = self else { return }
                let newMenuFrame = CGRect(x: 0.0, y: (self.view.bounds.height - (100 + self.view.safeAreaInsets.bottom)), width: self.view.bounds.width, height: 100.0)
                self.filterSelectionView.frame = newMenuFrame
            })
        }

        filterMenuAnimator?.pauseAnimation()
        filterMenuAnimator?.pausesOnCompletion = true
        filterMenuAnimator?.isReversed = false
        filterMenuAnimator?.startAnimation()

        filterSelectionView.refresh()
    }

    func hideFilterSelection() {
        displayingFilterMenu = false
        filterButton.tintColor = .systemOrange
        filterButton.backgroundColor = .clear

        filterMenuAnimator?.pauseAnimation()
        filterMenuAnimator?.isReversed = true
        filterMenuAnimator?.pausesOnCompletion = false
        filterMenuAnimator?.startAnimation()
        filterMenuAnimator?.addCompletion({ [weak self] (_) in
            self?.filterMenuAnimator = nil
            self?.filterSelectionView.removeFromSuperview()
            self?.filterMenuMaskingView.removeFromSuperview()
        })
    }
}

// MARK: - FilterSelectionViewDelegate
extension ImageEditingViewController: FilterSelectionViewDelegate {

    func filterSelectionView(_ filterSelectionView: FilterSelectionView, didSelectNewFilter filter: ImageFilter) {

        showActivitySpinner()

        let currentImageIndex = imageSlider.currentImageIndex

        // Get original image of currently selected image
        guard let imagePaths = note.imagePaths() else {
            print("ERROR: Could not get image paths from note.")
            return
        }

        let currentOriginalImage = imagePaths[currentImageIndex].1 ?? imagePaths[currentImageIndex].0

        DispatchQueue.global(qos: .userInitiated).async {

            ImageTools.getImageWithName(currentOriginalImage) { [weak self] (result) in
                guard let self = self else { return }

                switch result {
                case .success(let image):
                    var newFilteredImage: UIImage
                    switch filter {
                    case .color: newFilteredImage = OpenCVWrapper.processImage(forOptionColor: image)
                    case .grayscale: newFilteredImage = OpenCVWrapper.processImage(forOptionGrayscale: image)
                    case .blackAndWhite: newFilteredImage = OpenCVWrapper.processImage(forOptionBlackAndWhite: image)
                    case .photo: newFilteredImage = image
                    }

                    DispatchQueue.main.async {
                        self.imageSlider.updateImage(at: currentImageIndex, toImage: newFilteredImage)

                        // Update note
                        guard let newNote = self.note.updateImage(atIndex: currentImageIndex, toImage: newFilteredImage) else {
                            self.hideActivitySpinner()
                            ErrorManager.shared.displayError(from: self)
                            return
                        }

                        self.note = newNote
                        self.images[currentImageIndex] = newFilteredImage
                        self.imageSlider.updateImage(at: currentImageIndex, toImage: newFilteredImage)

                        self.hideActivitySpinner()
                    }
                case .failure:
                    DispatchQueue.main.async {
                        self.hideActivitySpinner()
                        ErrorManager.shared.displayError(from: self)
                    }
                }
            }
        }
    }
}
