//
//  SimpleRecommendationStrategy.swift
//  TravelEasy
//
//  Modified by Yu on 6/10/25.
//


import Foundation

// simple strategy that picks one destination based on mood and distance
// conforms to RecommendationStrategy protocol

struct SimpleRecommendationStrategy: RecommendationStrategy {
    func recommend(from pool: [Destination], prefs: TravelPreferences) throws -> Destination {
        // filter by mood
        let moodFiltered = prefs.mood.map { m in pool.filter { $0.bestFor.contains(m) } } ?? pool
        // choose distance, if surprise mode: pick a random
        let band: DistanceBand? = prefs.surprise ? [DistanceBand.h1_2, .h3_5, .h5_plus].randomElement() : prefs.distance
        
        // filter the moodFiltered list by the chosen distance band
        // filter by distance band using dynamic calculation
        let final: [Destination]
        if let selectedBand = band {
            final = moodFiltered.filter { dest in
                // Calculate actual flight time from user's origin
                let flightHours = DistanceCalculator.estimatedFlightHours(
                    from: prefs.originCoordinate,
                    to: dest.coordinate
                )
                // Convert to band and compare
                let calculatedBand = DistanceCalculator.hoursToBand(flightHours)
                return calculatedBand == selectedBand
            }
        } else {
            final = moodFiltered
        }
        
        // pick a random destination from the filtered list
        guard let pick = final.randomElement() else {
            throw AppError.noMatch  // throw error if no matching found
        }
        return pick
    }
}

