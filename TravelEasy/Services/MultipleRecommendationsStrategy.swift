//
//  MultipleRecommendationsStrategy.swift
//  TravelEasy
//
//  Created by Yu on 10/6/25.
//


import Foundation

struct MultipleRecommendationsStrategy: RecommendationStrategy {
    let maxResults: Int
    
    init(maxResults: Int = 3) {
        self.maxResults = maxResults
    }
    
    func recommend(from pool: [Destination], prefs: TravelPreferences) throws -> Destination {
        let results = try recommendMultiple(from: pool, prefs: prefs)
        guard let first = results.first else {
            throw AppError.noMatch
        }
        return first
    }
    
    func recommendMultiple(from pool: [Destination], prefs: TravelPreferences) throws -> [Destination] {
        let moodFiltered = prefs.mood.map { m in
            pool.filter { $0.bestFor.contains(m) }
        } ?? pool
        
        let band: DistanceBand? = prefs.surprise ?
            [DistanceBand.h1_2, .h3_5, .h5_plus].randomElement() :
            prefs.distance
        
        let final: [Destination]
        if let selectedBand = band {
            final = moodFiltered.filter { dest in
                let flightHours = DistanceCalculator.estimatedFlightHours(
                    from: prefs.originCoordinate,
                    to: dest.coordinate
                )
                let calculatedBand = DistanceCalculator.hoursToBand(flightHours)
                return calculatedBand == selectedBand
            }
        } else {
            final = moodFiltered
        }
        
        guard !final.isEmpty else {
            throw AppError.noMatch
        }
        
        let shuffled = final.shuffled()
        return Array(shuffled.prefix(maxResults))
    }
}
