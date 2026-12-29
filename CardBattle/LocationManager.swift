import Foundation
import CoreLocation
import Combine

enum PlayerSide {
    case east
    case west

    var title: String { self == .east ? "East Side" : "West Side" }
}

final class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    static let middleLongitude: Double = 34.817549168324334

    @Published private(set) var side: PlayerSide?
    @Published private(set) var errorMessage: String?
    @Published private(set) var isLoading = false
    @Published private(set) var needsSettings = false

    private let manager = CLLocationManager()
    private var timeout: Timer?

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
        requestLocation()
    }

    func requestLocation() {
        guard side == nil, !isLoading else { return }
        errorMessage = nil
        needsSettings = false

        switch manager.authorizationStatus {
        case .notDetermined:
            isLoading = true
            manager.requestWhenInUseAuthorization()
        case .denied:
            fail("Location access is off. Allow it in Settings and try again.", settings: true)
        case .restricted:
            fail("Location access is restricted on this device.", settings: true)
        case .authorizedWhenInUse, .authorizedAlways:
            startLocationUpdates()
        @unknown default:
            fail("Location is unavailable. Please try again.")
        }
    }

    private func startLocationUpdates() {
        guard side == nil else { return }
        stopUpdates()
        errorMessage = nil
        needsSettings = false
        isLoading = true
        manager.startUpdatingLocation()
        timeout = Timer.scheduledTimer(withTimeInterval: 15, repeats: false) { [weak self] _ in
            self?.fail("Couldn't get your location. Please try again.")
        }
    }

    private func stopUpdates() {
        manager.stopUpdatingLocation()
        timeout?.invalidate()
        timeout = nil
    }

    private func fail(_ message: String, settings: Bool = false) {
        stopUpdates()
        isLoading = false
        errorMessage = message
        needsSettings = settings
    }

    // CLLocationManager is created on the main thread, so its delegate runs there.
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            // Also resumes automatically when permission is granted in Settings.
            if side == nil { startLocationUpdates() }
        case .denied:
            side = nil
            fail("Location access is off. Allow it in Settings and try again.", settings: true)
        case .restricted:
            side = nil
            fail("Location access is restricted on this device.", settings: true)
        case .notDetermined:
            break
        @unknown default:
            fail("Location is unavailable. Please try again.")
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard isLoading, side == nil,
              let location = locations.last(where: {
                  $0.horizontalAccuracy >= 0 && CLLocationCoordinate2DIsValid($0.coordinate)
              }) else { return }

        stopUpdates()
        side = location.coordinate.longitude > Self.middleLongitude ? .east : .west
        errorMessage = nil
        needsSettings = false
        isLoading = false
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        guard isLoading, side == nil else { return }
        if (error as? CLError)?.code == .locationUnknown {
            // Temporary GPS failure: continue until a valid fix or the timeout.
            return
        }
        if (error as? CLError)?.code == .denied {
            fail("Location access is off. Allow it in Settings and try again.", settings: true)
        } else {
            fail("Couldn't get your location. Please try again.")
        }
    }
}
