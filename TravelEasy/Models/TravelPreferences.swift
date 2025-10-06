//
//  TravelPreferences.swift
//  TravelEasy
//
//  Modified by Yu on 6/10/25.
//

import Foundation
import CoreLocation

// Store user-selected travel preferences
// Only origin is persisted using UserDefaults for future sessions

struct TravelPreferences: Codable {
    var origin: String = "Sydney, Australia"
    var originCoordinate: CLLocationCoordinate2D = CLLocationCoordinate2D(
        latitude: -33.8688,
        longitude: 151.2093
    ) // default coordinates
    var mood: Mood?
    var distance: DistanceBand?
    var surprise: Bool = false
    var transport: Transport = .plane

    // Validate user input before generating recommendation
    func validate() throws {
        let trimmed = origin.trimmingCharacters(in: .whitespacesAndNewlines)

        if trimmed.isEmpty || CharacterSet.decimalDigits.isSuperset(of: CharacterSet(charactersIn: trimmed)) {
            throw AppError.invalidInput("Please enter a valid city name.")
        }

        if !surprise && (mood == nil || distance == nil) {
            throw AppError.invalidInput("Please choose your mood and distance, or tap Surprise me.")
        }
    }

    // Save only origin and coordinate to UserDefaults
    func save() {
        let data: [String: Any] = [
            "origin": origin,
            "latitude": originCoordinate.latitude,
            "longitude": originCoordinate.longitude
        ]
        UserDefaults.standard.set(data, forKey: "travelOrigin")
    }

    // Load only origin and coordinate from UserDefaults
    static func load() -> TravelPreferences {
        if let data = UserDefaults.standard.dictionary(forKey: "travelOrigin"),
           let origin = data["origin"] as? String,
           let lat = data["latitude"] as? Double,
           let lon = data["longitude"] as? Double {
            return TravelPreferences(
                origin: origin,
                originCoordinate: CLLocationCoordinate2D(latitude: lat, longitude: lon)
            )
        } else {
            return TravelPreferences() // default
        }
    }
}

// Make CLLocationCoordinate2D Codable for saving preferences if needed elsewhere
extension CLLocationCoordinate2D: Codable {
    public func encode(to encoder: Encoder) throws {
        var container = encoder.unkeyedContainer()
        try container.encode(latitude)
        try container.encode(longitude)
    }

    public init(from decoder: Decoder) throws {
        var container = try decoder.unkeyedContainer()
        let latitude = try container.decode(Double.self)
        let longitude = try container.decode(Double.self)
        self.init(latitude: latitude, longitude: longitude)
    }
}

// Mood categories
enum Mood: String, CaseIterable, Codable {
    case chill, adventurous, peaceful, vibrant
    var title: String { rawValue.capitalized }
    var emoji: String {
        switch self {
        case .chill: return "🏖️"
        case .adventurous: return "⛰️"
        case .peaceful: return "😌"
        case .vibrant: return "🥳"
        }
    }
}

// Travel distance range
enum DistanceBand: String, CaseIterable, Codable {
    case h1_2, h3_5, h5_plus
    var title: String {
        switch self {
        case .h1_2: return "✈️ 1–2 hours"
        case .h3_5: return "✈️ 3–5 hours"
        case .h5_plus: return "✈️ 5+ hours"
        }
    }
}

// Transport methods
enum Transport: String, CaseIterable, Codable {
    case plane, train, any
}
