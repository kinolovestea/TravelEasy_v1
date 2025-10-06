//
//  CityResult.swift
//  TravelEasy
//
//  Created by Yu on 10/6/25.
//

import Foundation

// City result model for WeatherAPI.com search endpoint
struct CityResult: Codable, Identifiable {
    let id: Int
    let name: String
    let region: String
    let country: String
    let lat: Double
    let lon: Double
    let url: String
    
    // Display name for UI (City, Region, Country or City, Country)
    var displayName: String {
        if !region.isEmpty {
            return "\(name), \(region), \(country)"
        }
        return "\(name), \(country)"
    }
}

