//
//  NoteAnnotationView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/17/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation
import MapKit
import Aztec

class NoteAnnotationView: MKAnnotationView {

    static let reuseID = "ImageAnnotationViewReuseID"

    private lazy var contentView: UIView = {
        let view = UIView()
        return view
    }()

    private lazy var backgroundView: UIView = {
        let contentView = UIView()
        contentView.layer.cornerRadius = 3
        contentView.clipsToBounds = true
        contentView.backgroundColor = .systemGray3
        return contentView
    }()

    private lazy var noteImageView: BaseKingfisherImageView = {
        let imageView = BaseKingfisherImageView()
        imageView.layer.cornerRadius = 3
        imageView.clipsToBounds = true
        imageView.contentMode = .scaleAspectFill
        return imageView
    }()

    private lazy var aztecTextView: TextView = {
        let textView = TextView(defaultFont: UIFont.systemFont(ofSize: 6), defaultParagraphStyle: .default, defaultMissingImage: UIImage())
        textView.isHidden = true
        textView.backgroundColor = .secondarySystemBackground
        return textView
    }()

    private lazy var triangleLayer: CAShapeLayer = {
        let shapeLayer = CAShapeLayer()
        shapeLayer.fillColor = UIColor.systemGray3.cgColor
        return shapeLayer
    }()

    private lazy var notesCountLabel: PaddedLabel = {
        let label = PaddedLabel()
        label.setInsets(edgeInsets: UIEdgeInsets(top: 4, left: 4, bottom: 4, right: 4))
        label.textColor = .white
        label.backgroundColor = .systemBlue
        label.textAlignment = .center
        label.clipsToBounds = true
        label.numberOfLines = 1
        label.minimumScaleFactor = 0.1
        label.translatesAutoresizingMaskIntoConstraints = false
        label.layer.cornerRadius = CGFloat(self.notesCountLabelHeight/2)
        label.isHidden = true
        return label
    }()

    // MARK: Properties
    private let contentViewHeight: Float = 60
    private let contentViewWidth: Float = 60
    private let notesCountLabelHeight: Float = 24
    private let triangleSpaheHeight: Float = 10

    var noteCount: Int = 0 {
        didSet {
            setNoteCount()
        }
    }

    // MARK: - Initializers
    override init(annotation: MKAnnotation?, reuseIdentifier: String?) {
        super.init(annotation: annotation, reuseIdentifier: reuseIdentifier)
        setupUI()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        
        noteImageView.cancelAndReset()
        notesCountLabel.isHidden = true
        noteCount = 0
        annotation = nil
    }

    override func prepareForDisplay() {
        super.prepareForDisplay()

        // Use the annotation to determine how to display the view
        if let noteAnnotation = annotation as? NoteAnnotation {
            setContent(withNote: noteAnnotation.note)
            notesCountLabel.isHidden = true
        } else if let clusterAnnotation = annotation as? MKClusterAnnotation {
            var notes = clusterAnnotation.memberAnnotations.compactMap({ ($0 as? NoteAnnotation)?.note })
            notes.sort(by: { $0.created > $1.created })
            setContent(withNote: notes.first)
            noteCount = clusterAnnotation.memberAnnotations.count
        }

        // Setting the default image to size sets the frame which is used for collision detection
        image = UIImage.emptyImage(with: CGSize(width: 100, height: 100))
    }

    private func setContent(withNote note: ThinkersNote?) {
        noteImageView.cancelAndReset()

        aztecTextView.isHidden = true

        guard let note = note else { return }

        if note.noteType == .textNote {
            noteImageView.cancelAndReset()
            noteImageView.backgroundColor = .secondarySystemFill
            if let html = note.htmlText() {
                aztecTextView.setHTML(html)
            }
            aztecTextView.isHidden = false
        } else {
            noteImageView.setImage(withStorageName: note.imageThumbnailPath)
        }
    }

    // MARK: - Private Methods
    private func setupUI() {

        addSubview(contentView)
        contentView.addConstraintCenteringXY()
        contentView.addConstraintHeight(60)
        contentView.addConstraintWidth(60)

        contentView.addSubview(backgroundView)
        backgroundView.addConstraintFill()

        backgroundView.addSubview(noteImageView)
        noteImageView.addConstraintsFillWithInsets(UIEdgeInsets(top: 3, left: 3, bottom: 3, right: 3))

        noteImageView.addSubview(aztecTextView)
        aztecTextView.addConstraintFill()
        aztecTextView.isHidden = true

        contentView.addSubview(notesCountLabel)
        notesCountLabel.addConstraintHeight(notesCountLabelHeight)
        notesCountLabel.addConstraintWidthGreaterOrEqual(notesCountLabelHeight)
        NSLayoutConstraint.activate([
            notesCountLabel.centerXAnchor.constraint(equalTo: contentView.trailingAnchor),
            notesCountLabel.centerYAnchor.constraint(equalTo: contentView.topAnchor)
        ])

        let contentSize = CGSize(width: CGFloat(contentViewWidth), height: CGFloat(contentViewHeight))
        let triangleSize = CGSize(width: 10, height: CGFloat(triangleSpaheHeight))
        let rectMidX = contentSize.width / 2

        let trianglePath = UIBezierPath()
        trianglePath.lineJoinStyle = .round
        trianglePath.lineWidth = 25

        trianglePath.move(to: CGPoint(x: rectMidX-(triangleSize.width), y: contentSize.height))
        trianglePath.addLine(to: CGPoint(x: rectMidX+(triangleSize.width), y: contentSize.height))
        trianglePath.addLine(to: CGPoint(x: rectMidX, y: contentSize.height+(triangleSize.height)))
        trianglePath.close()

        triangleLayer.path = trianglePath.cgPath
        contentView.layer.addSublayer(triangleLayer)
    }

    private func setNoteCount() {
        notesCountLabel.text = "\(noteCount)"
        notesCountLabel.isHidden = false
    }
}

extension UIImage {
    static func emptyImage(with size: CGSize) -> UIImage? {
        UIGraphicsBeginImageContext(size)
        let image = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return image
    }
}
