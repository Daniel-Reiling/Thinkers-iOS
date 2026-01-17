//
//  MapCollectionViewCell.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/10/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit
import MapKit
import Combine

class MapCollectionViewCell: UICollectionViewCell, Reusable {

    // MARK: - UI
    var mapView = MKMapView()

    var blurOverlay: UIVisualEffectView = {
        let blur = UIBlurEffect(style: .regular)
        let view = UIVisualEffectView(effect: blur)
        return view
    }()

    lazy var enableLocaitonButton: InsetsAwareButton = {
        let button = InsetsAwareButton()
        button.titleEdgeInsets = UIEdgeInsets(top: 10, left: 30, bottom: 10, right: 30)
        button.titleLabel?.font = UIFont.preferredFont(for: .body, weight: .semibold)
        button.setTitle("Enable Location", for: .normal)
        button.setTitleColor(.label, for: .normal)
        button.backgroundColor = .systemGray5
        button.layer.cornerRadius = 10
        button.clipsToBounds = true
        button.addTarget(self, action: #selector(onEnableLocaiton), for: .touchUpInside)
        return button
    }()

    // MARK: - Public Properties
    var onOpenMap: (() -> Void)?

    // MARK: - Private Properties
    private var mapViewModel = MapViewModel()
    private var notes: [ThinkersNote] = []
    private var cancellable: AnyCancellable?

    // MARK: - Initializers
    override init(frame: CGRect) {
        super.init(frame: frame)

        setupMapView()
        setupUI()
        monitorLocation()
        setupTapGesture()
    }

    required init?(coder: NSCoder) {
        fatalError("Not implemented")
    }

    // MARK: - Private Methods
    private func setupMapView() {

        mapView.isZoomEnabled = false
        mapView.isRotateEnabled = false
        mapView.isScrollEnabled = false

        mapView.layer.cornerRadius = 10.0
        mapView.clipsToBounds = true
        mapView.delegate = self

        mapView.register(NoteAnnotationView.self, forAnnotationViewWithReuseIdentifier: MKMapViewDefaultAnnotationViewReuseIdentifier)
        mapView.register(NoteAnnotationView.self, forAnnotationViewWithReuseIdentifier: MKMapViewDefaultClusterAnnotationViewReuseIdentifier)

        let defaultLocation = CLLocationCoordinate2D(latitude: 32.841515, longitude: -96.774480)
        let defaultSpan = MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
        let defaultRegion = MKCoordinateRegion(center: defaultLocation, span: defaultSpan)
        mapView.setRegion(defaultRegion, animated: false)
    }

    private func setupUI() {
        addSubview(mapView)
        mapView.addConstraintFill()

        if !PermissionManager.shared.isLocationEnabled {
            mapView.addSubview(blurOverlay)
            blurOverlay.addConstraintFill()

            blurOverlay.contentView.addSubview(enableLocaitonButton)
            enableLocaitonButton.addConstraintCenteringXY()
        }
    }

    private func setupTapGesture() {
        let tapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(onMapSelected))
        mapView.addGestureRecognizer(tapGestureRecognizer)
    }

    private func monitorLocation() {
        cancellable = LocationTracker.shared.$lastLocation.sink { [weak self] location in
            guard let self = self, let location = location else { return }
            self.blurOverlay.removeFromSuperview()
            let span = MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
            let region = MKCoordinateRegion(center: location.coordinate, span: span)
            self.mapView.setRegion(region, animated: false)
            self.loadNotes()
        }
    }

    private func loadNotes() {
        mapViewModel.notesUpdated = { [weak self] newNotes in
            guard let self = self else { return }
            self.configure(withNotes: newNotes)
        }
    }

    private func displayPermissionDeniedAlert() {
        let alertController = UIAlertController(title: "Permission Denied",
                                                message: "You previously denied location permission for this app. To enable location permission you must change this setting in app settings.",
                                                preferredStyle: .alert)
        let settingsAction = UIAlertAction(title: "Settings", style: .default, handler: { _ in

            guard let settingsUrl = URL(string: UIApplication.openSettingsURLString) else {
                return
            }

            if UIApplication.shared.canOpenURL(settingsUrl) {
                UIApplication.shared.open(settingsUrl, completionHandler: nil)
            }
        })

        let cancelAction = UIAlertAction(title: "Cancel", style: .cancel, handler: nil)
        alertController.addAction(settingsAction)
        alertController.addAction(cancelAction)
        self.window?.rootViewController?.present(alertController, animated: true, completion: nil)
    }

    // MARK: - Public Methods
    func configure(withNotes notes: [ThinkersNote]) {

        self.notes = notes

        // Remove all preivous annotaitons
        mapView.removeAnnotations(mapView.annotations)

        for note in self.notes {
            guard let lat = note.location?.latitude, let lon  = note.location?.longitude else { continue }
            let coordinate = CLLocationCoordinate2D(latitude: lat, longitude: lon)
            let noteAnnotation = NoteAnnotation(note: note, coordinate: coordinate)
            mapView.addAnnotation(noteAnnotation)
        }
    }

    // MARK: - Hanlders
    @objc func onEnableLocaiton() {
        if CLLocationManager.locationServicesEnabled() {
            switch CLLocationManager.authorizationStatus() {
            case .notDetermined:
                PermissionManager.shared.requestLocationPermision()
            case .denied, .restricted:
                 displayPermissionDeniedAlert()
            case .authorizedAlways, .authorizedWhenInUse:
                Logger.log(level: .warn, "Location permission already granted.")
            @unknown default:
                break
            }
        } else {
            Logger.log(level: .warn, "Location services not available")
        }
    }

    @objc func onMapSelected() {
        if PermissionManager.shared.isLocationEnabled {
            onOpenMap?()
        }
    }
}

extension MapCollectionViewCell: MKMapViewDelegate {

    func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
        if annotation is MKUserLocation { return nil }

        if let noteAnnotaion = annotation as? NoteAnnotation {
            let view = mapView.dequeueReusableAnnotationView(withIdentifier: MKMapViewDefaultAnnotationViewReuseIdentifier, for: noteAnnotaion)
            view.clusteringIdentifier = "noteCluster"
            return view
        } else if let clusterAnnotation = annotation as? MKClusterAnnotation {
            let view = mapView.dequeueReusableAnnotationView(withIdentifier: MKMapViewDefaultClusterAnnotationViewReuseIdentifier, for: clusterAnnotation)
            view.clusteringIdentifier = "noteCluster"
            return view
        }

        return nil
    }

    func mapViewDidFinishLoadingMap(_ mapView: MKMapView) {
        if let userLocationView = mapView.view(for: mapView.userLocation) {
            userLocationView.canShowCallout = false
        }
    }
}
