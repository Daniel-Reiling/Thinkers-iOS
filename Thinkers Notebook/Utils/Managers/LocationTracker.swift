//
//  LocationTracker.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 7/17/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import CoreLocation
import Foundation

class LocationTracker: NSObject, CLLocationManagerDelegate, ObservableObject {

    enum Constants {
        static let recentLocationUpdatedExpirationInterval = (60 * 10) // Five minutes
    }

    enum Config {
        @UserDefault(GlobalConstants.Misc.loggedLocationEnabled, defaultValue: false)
        static var loggedLocationEnabled: Bool
    }

    enum LocationError: Error {
        case couldNotGenerateName
        case locationDisabled
        case unknown

        var localizedDescription: String {
            switch self {
            case .couldNotGenerateName: return "Error generating name from returned location"
            case .locationDisabled: return "Location permission denied."
            case .unknown: return "Unknown error occurred."
            }
        }
    }

    typealias ThinkersLocationResponse = (Result<ThinkersLocation, Error>) -> Void
    typealias LocationResponse = (Result<CLLocation, Error>) -> Void

    static let shared = LocationTracker()

    // MARK: - Public Properties
    @Published var lastLocation: CLLocation?

    // MARK: - Private Properties
    private var lastThinkersLocaiton: ThinkersLocation?
    private var lastUpdated: Date?

    private let locationManager = CLLocationManager()
    private var locationMonitors: [String: ThinkersLocationResponse] = [:]

    // MARK: - Initializers
    override init() {
        super.init()

        locationManager.distanceFilter = 160 // 0.1 miles in meters
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.delegate = self

        if CLLocationManager.locationServicesEnabled() {
            switch CLLocationManager.authorizationStatus() {
            case .denied, .restricted, .notDetermined:
                Logger.log(level: .info, "Location Services are denied.")
            case .authorizedAlways, .authorizedWhenInUse:
                locationManager.startUpdatingLocation()
            @unknown default:
                break
            }
        } else {
            Logger.log(level: .info, "Location services are not enabled")
        }
    }

    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
        switch status {
        case .denied, .notDetermined, .restricted:
            Logger.log(level: .info, "Location services set to denied")
            lastLocation = nil
            lastThinkersLocaiton = nil
        case .authorizedWhenInUse, .authorizedAlways:
            locationManager.startUpdatingLocation()
        @unknown default:
            break
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {

        guard let mostRecentLocation = locations.last else {
            Logger.log(level: .info, "Locaitons update empty.")
            return
        }

        if !Config.loggedLocationEnabled {
            Logger.event(.enabledLocation)
            Config.loggedLocationEnabled = true
        }

        updateLocation(mostRecentLocation)
        processNewLocation(mostRecentLocation)
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        Logger.error(error)
    }

    // MARK: - Private Methods
    private func processNewLocation(_ location: CLLocation) {

        // Try to geocode the location
        let geocoder = CLGeocoder()

        geocoder.reverseGeocodeLocation(location) { [weak self] (placemarks, error) in
            guard let self = self else { return }

            if let error = error {
                Logger.error(error)
                return
            }

            guard let firstPlace = placemarks?.first else {
                self.createLocation(withName: nil,
                                    lat: location.coordinate.latitude,
                                    lon: location.coordinate.longitude,
                                    completion: nil)
                return
            }

            let streetNumber = firstPlace.subThoroughfare
            let streetName = firstPlace.thoroughfare
            let city = firstPlace.locality
            let state = firstPlace.administrativeArea

            var combinedName: String? = ""

            if let number = streetNumber, let name = streetName {
                combinedName?.append("\(number) \(name)")

                if let cityName = city, let stateName = state {
                    combinedName?.append(", \(cityName), \(stateName)")
                }

            } else if let name = streetName {
                combinedName?.append("\(name)")

                if let cityName = city, let stateName = state {
                    combinedName?.append(", \(cityName), \(stateName)")
                }
            }

            if combinedName == "" {
                combinedName = firstPlace.name
            }

            self.createLocation(withName: combinedName,
                                 lat: location.coordinate.latitude,
                                 lon: location.coordinate.longitude,
                                 completion: nil)
        }
    }

    private func createLocation(withName name: String?, lat: Double, lon: Double, completion: ThinkersLocationResponse?) {
        let foundLocation = ThinkersLocation(name: name, latitude: lat, longitude: lon)
        updateThinkersLocation(foundLocation)
        completion?(.success(foundLocation))
    }

    private func updateLocation(_ location: CLLocation) {
        Logger.log(level: .info, "CLLocation Update: \(location)")
        self.lastLocation = location
    }

    private func updateThinkersLocation(_ location: ThinkersLocation) {
        Logger.log(level: .info, "ThinkersLocation Update: \(location)")
        lastThinkersLocaiton = location
        lastUpdated = Date()
    }

    // MARK: - Public Methods
    func requestLocationPermission() {
        locationManager.requestWhenInUseAuthorization()
    }

    func getThinkersLocation(completion: ThinkersLocationResponse) {

        guard PermissionManager.shared.isLocationEnabled else {
            completion(.failure(LocationError.locationDisabled))
            return
        }

        guard let location = lastThinkersLocaiton else {
            completion(.failure(LocationError.unknown))
            return
        }

        completion(.success(location))
    }
}
