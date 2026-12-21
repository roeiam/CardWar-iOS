//
//  LocationManager.swift
//  CardWar
//

import CoreLocation

protocol LocationManagerDelegate: AnyObject {
    func locationManager(_ manager: LocationManager, didFind side: PlayerSide)
    func locationManagerPermissionDenied(_ manager: LocationManager)
}

/// Samples the device location once and turns it into East / West side.
/// After the first location arrives, location updates are stopped.
final class LocationManager: NSObject {

    weak var delegate: LocationManagerDelegate?

    private let manager = CLLocationManager()
    private var isSampling = false

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyKilometer
    }

    /// Starts a new location sample (called on every app opening).
    func sampleLocation() {
        isSampling = true
        handleAuthorization(manager.authorizationStatus)
    }

    private func handleAuthorization(_ status: CLAuthorizationStatus) {
        guard isSampling else { return }

        switch status {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways:
            manager.startUpdatingLocation()
        case .denied, .restricted:
            isSampling = false
            delegate?.locationManagerPermissionDenied(self)
        @unknown default:
            break
        }
    }

    private func stopSampling() {
        isSampling = false
        manager.stopUpdatingLocation()
    }
}

// MARK: - CLLocationManagerDelegate
extension LocationManager: CLLocationManagerDelegate {

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        handleAuthorization(manager.authorizationStatus)
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard isSampling, let location = locations.last else { return }

        // Got a location -> stop asking for more updates.
        stopSampling()

        let side = PlayerSide(longitude: location.coordinate.longitude)
        delegate?.locationManager(self, didFind: side)
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        // A temporary failure (e.g. no fix yet) - Core Location keeps trying by itself.
        print("Location error: \(error.localizedDescription)")
    }
}
