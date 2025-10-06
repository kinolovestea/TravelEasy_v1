//
//  DistanceCalculator.swift
//  TravelEasy
//
//  Created by Yu on 10/6/25.
//

import CoreLocation

struct DistanceCalculator {
    // Calculate approximate flight time in hours between two cities
    static func estimatedFlightHours(from origin: CLLocationCoordinate2D, to destination: CLLocationCoordinate2D) -> Double {
        let originLocation = CLLocation(latitude: origin.latitude, longitude: origin.longitude)
        let destLocation = CLLocation(latitude: destination.latitude, longitude: destination.longitude)
        
        // Distance in kilometers
        let distanceKm = originLocation.distance(from: destLocation) / 1000
        
        // Rough flight time calculation:
        // Average commercial flight speed: ~800 km/h
        // Add 1 hour for takeoff/landing overhead
        let flightHours = (distanceKm / 800.0) + 1.0
        
        return flightHours
    }
    
    // Convert hours to distance band
    static func hoursToBand(_ hours: Double) -> DistanceBand {
        switch hours {
        case 0..<2.5: return .h1_2
        case 2.5..<5.5: return .h3_5
        default: return .h5_plus
        }
    }
}
