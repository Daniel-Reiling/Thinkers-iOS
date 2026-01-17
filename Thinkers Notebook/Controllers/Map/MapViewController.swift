//
//  MapViewController.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/8/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation
import MapKit
import UIKit

class MapViewController: BaseViewController {

    // MARK: - UI
    private let mapView = MKMapView()

    // MARK: - Private Properties
    private var mapViewModel: MapViewModel!
    private var notes: [ThinkersNote] = []
    private var setUserLocation = false
    
    // MARK: - Initializers
    init() {
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - UIViewController
    override func viewDidLoad() {
        super.viewDidLoad()

        setupNavbar()
        setupMapView()
        setupUI()
        setupMapViewModel()
        setUserCurrentLocationOnMap()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        refreshAnnotations()
    }

    // MARK: - UIViewController
    private func setupNavbar() {
        navigationItem.title = "Notes"
    }

    private func setupMapView() {
        mapView.delegate = self
        mapView.showsUserLocation = true
        mapView.register(NoteAnnotationView.self, forAnnotationViewWithReuseIdentifier: MKMapViewDefaultAnnotationViewReuseIdentifier)
        mapView.register(NoteAnnotationView.self, forAnnotationViewWithReuseIdentifier: MKMapViewDefaultClusterAnnotationViewReuseIdentifier)

        let defaultLocation = CLLocationCoordinate2D(latitude: 32.841515, longitude: -96.774480)
        let defaultSpan = MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
        let defaultRegion = MKCoordinateRegion(center: defaultLocation, span: defaultSpan)
        mapView.setRegion(defaultRegion, animated: false)
    }

    private func setupUI() {
        view.backgroundColor = .systemBackground
        view.addSubview(mapView)
        mapView.addConstraintFill()
    }

    private func setupMapViewModel() {
        mapViewModel = MapViewModel()
        mapViewModel.notesUpdated = { [weak self] notes in
            self?.notes = notes
            self?.updateUI()
        }
    }

    private func updateUI() {

        // Remove all preivous annotaitons
        mapView.removeAnnotations(mapView.annotations)

        for note in notes {
            guard let lat = note.location?.latitude, let lon  = note.location?.longitude else { continue }
            let coordinate = CLLocationCoordinate2D(latitude: lat, longitude: lon)
            let noteAnnotation = NoteAnnotation(note: note, coordinate: coordinate)
            mapView.addAnnotation(noteAnnotation)
        }
    }

    private func refreshAnnotations() {
        let annotations = mapView.annotations
        mapView.removeAnnotations(annotations)
        mapView.addAnnotations(annotations)
    }
    
    private func setUserCurrentLocationOnMap() {
        cancellables.append(
            LocationTracker.shared.$lastLocation.sink { [weak self] location in
                guard let self = self else { return }
                if !self.setUserLocation {
                    guard let userLocation = location else { return }
                    let center = CLLocationCoordinate2D(latitude: userLocation.coordinate.latitude, longitude: userLocation.coordinate.longitude)
                    let span = MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
                    let region = MKCoordinateRegion(center: center, span: span)
                    self.mapView.setRegion(region, animated: false)
                    self.setUserLocation = true
                }
            }
        )
    }

    // MARK: - Handlers
    @objc func onDone() {
        dismiss(animated: true, completion: nil)
    }
}

// MARK: - MKMapViewDelegate
extension MapViewController: MKMapViewDelegate {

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

    func mapView(_ mapView: MKMapView, didSelect view: MKAnnotationView) {

        if let cluster = view.annotation as? MKClusterAnnotation {
            let notes = cluster.memberAnnotations.compactMap({ ($0 as? NoteAnnotation)?.note })
            let resultsViewController = NoteResultsViewController(notes: notes)
            show(resultsViewController, sender: nil)
        }

        if let noteAnnotation = view.annotation as? NoteAnnotation {
            let noteViewController = NoteViewController(note: noteAnnotation.note)
            show(noteViewController, sender: nil)
        }
    }
}
