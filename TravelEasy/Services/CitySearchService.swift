//
//  CitySearchService.swift
//  TravelEasy
//
//  Created by Yu on 10/6/25.
//

import Foundation

@Observable
class CitySearchService {
    var suggestions: [CityResult] = []
    private let apiKey = "23bb1f2aa91442959db82828250410"
    
    func searchCities(query: String) async {
        guard !query.isEmpty, query.count >= 2 else {
            await MainActor.run { suggestions = [] }
            return
        }
        
        let urlString = "https://api.weatherapi.com/v1/search.json?key=\(apiKey)&q=\(query)"
        
        guard let encodedURL = urlString.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: encodedURL) else {
            return
        }
        
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let results = try JSONDecoder().decode([CityResult].self, from: data)
            await MainActor.run {
                self.suggestions = results
            }
        } catch {
            print("Search error:", error.localizedDescription)
            await MainActor.run { suggestions = [] }
        }
    }
}
