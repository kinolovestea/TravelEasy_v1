//
//  WeatherService.swift
//  TravelEasy
//
//  Created by Yu on 10/4/25.
//

import Foundation
import CoreLocation

// Weather model
struct Weather: Codable {
    let tempC: Double        // temperature in Celsius
    let condition: String    // short description of weather condition
}

// Service that talks to WeatherAPI.com
@MainActor
final class WeatherService: ObservableObject {
    @Published var current: Weather?   // Published so SwiftUI updates UI
    @Published var lastCoordinate: CLLocationCoordinate2D?  // for a map pin
    
    private let apiKey = "23bb1f2aa91442959db82828250410"
    
    // search city, country and fetch weather by lat and longitude
    func fetchBySearch(city: String, country: String) async {
        do {
            let query = "\(city), \(country)"
            guard let loc = try await searchLocation(query: query) else {
                self.current = nil
                self.lastCoordinate = nil
                return
            }
            self.lastCoordinate = CLLocationCoordinate2D(latitude: loc.lat, longitude: loc.lon)
            
            let w = try await fetchCurrent(lat: loc.lat, lon: loc.lon)
            self.current = w
        } catch {
            print("WeatherService error:", error)
            self.current = nil
        }
    }
    
    
    // Mark: helpers
    // WeatherAPI: /search.json
    private func searchLocation(query: String) async throws -> SearchLocation? {
        var comps = URLComponents(string: "https://api.weatherapi.com/v1/search.json")!
        comps.queryItems = [
            .init(name: "key", value: apiKey),
            .init(name: "q",   value: query)
        ]
        let (data, _) = try await URLSession.shared.data(from: comps.url!)
        let results = try JSONDecoder().decode([SearchLocation].self, from: data)
        return results.first // simple pick; you can improve selection later
    }
    
    
    private func fetchCurrent(lat: Double, lon: Double) async throws -> Weather {
        var comps = URLComponents(string: "https://api.weatherapi.com/v1/current.json")!
        comps.queryItems = [
            .init(name: "key", value: apiKey),
            .init(name: "q",   value: "\(lat),\(lon)"),
            .init(name: "aqi", value: "no")
        ]
        let (data, _) = try await URLSession.shared.data(from: comps.url!)
        let decoded = try JSONDecoder().decode(WeatherAPIResponse.self, from: data)
        return Weather(tempC: decoded.current.temp_c,
                       condition: decoded.current.condition.text)
    }
    
}


// Mark: API decode models
private struct SearchLocation: Decodable {
    let name: String
    let region: String
    let country: String
    let lat: Double
    let lon: Double
}

private struct WeatherAPIResponse: Decodable {
    let current: CurrentWeather
}
private struct CurrentWeather: Decodable {
    let temp_c: Double
    let condition: Condition
}
private struct Condition: Decodable {
    let text: String
}

