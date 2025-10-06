//
//  Destination.swift
//  TravelEasy
//


import Foundation
import CoreLocation //for coordinates

//represent a travel destination with basic metadata
struct Destination: Identifiable, Codable {
    let id: UUID
    let name: String
    let country: String
    let typicalBand: DistanceBand
    let bestFor: [Mood]
    let activities: [String]
    let avgTempC: Int
    let weatherEmoji: String
    let transportOptions: [Transport]
    
    // for dynamic distance calculation
    let latitude: Double
    let longitude: Double

    init(
        id: UUID = UUID(),
        name: String, country: String, typicalBand: DistanceBand,
        bestFor: [Mood], activities: [String], avgTempC: Int,
        weatherEmoji: String, transportOptions: [Transport],
        latitude: Double,
        longitude: Double
    ) {
        self.id = id
        self.name = name
        self.country = country
        self.typicalBand = typicalBand
        self.bestFor = bestFor
        self.activities = activities
        self.avgTempC = avgTempC
        self.weatherEmoji = weatherEmoji
        self.transportOptions = transportOptions
        self.latitude = latitude
        self.longitude = longitude
    }
    
    // Computed property for CLLocationCoordinate2D
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

extension Destination {
    var imageAssetName: String {
        return "\(name)_\(country)"
            .lowercased()
            .replacingOccurrences(of: " ", with: "_")
    }
}

