//
//  RecommendationViewModel.swift
//  TravelEasy
//
//  Created by Yu on 9/5/25.
//

import Observation
import Foundation
import CoreLocation


// ViewModel in MVVM: Single source of truth for the app's recommendation flow
// Talks to Repository and Strategy
// Use @Observable so Views can automatically update when state changes


@Observable
class RecommendationViewModel {
    var prefs = TravelPreferences(origin: "Sydney, Australia")
    var recommended: Destination?
    var recommendedOptions: [Destination] = [] //new
    var error: AppError?
    
    // Repository (data): follows the DestinationRepository protocol
    // Strategy (algorithm): follows the RecommendationStrategy protocol
    private let repo: DestinationRepository
    private let strategy: RecommendationStrategy
    
    init(repo: DestinationRepository = LocalDestinationRepository(),
         strategy: RecommendationStrategy = SimpleRecommendationStrategy()) {
        self.repo = repo
        self.strategy = strategy
        self.prefs = TravelPreferences.load()
    }
    
  
    func updateOrigin(_ newOrigin: String, coordinate: CLLocationCoordinate2D) {
        prefs.origin = newOrigin
        prefs.originCoordinate = coordinate
        prefs.save() // Save to UserDefaults
    }
    
    // generate a recommendation based on current preference
    func generateRecommendation() {
        do {
            try prefs.validate()
            let dest = try strategy.recommend(from: repo.allDestinations(), prefs: prefs)
            self.recommended = dest
            self.error = nil
        } catch let appErr as AppError {
            self.error = appErr
        } catch {
            self.error = .network(error.localizedDescription)
        }
    }
    
    // new: generate multiple recommendations (1-3) based on current preference
    func generateMultipleRecommendations() {
        do {
            try prefs.validate()
            
            // use multiple recommendations strategy
            let multiStrategy = MultipleRecommendationsStrategy(maxResults: 3)
            let destinations = try multiStrategy.recommendMultiple(
                from: repo.allDestinations(),
                prefs: prefs
            )
            
            self.recommendedOptions = destinations
            self.recommended = destinations.first  // also set first as default
            self.error = nil
            
        } catch let appErr as AppError {
            self.error = appErr
            self.recommendedOptions = []
        } catch {
            self.error = .network(error.localizedDescription)
            self.recommendedOptions = []
        }
    }
    
    // new: select one destination from multiple options
    func selectDestination(_ destination: Destination) {
        self.recommended = destination
    }
    
    // go back to mood page with previous selected cleared
    func resetForEnteringMood() {
        recommended = nil
        recommendedOptions = []  // 🆕 also clear options
        error = nil
        prefs.mood = nil
        prefs.distance = nil
        prefs.surprise = false
    }
    
    // reserved for future extension
    func resetAllKeepingOrigin() {
        let origin = prefs.origin
        recommended = nil
        recommendedOptions = []  // also clear options
        error = nil
        prefs = TravelPreferences(origin: origin)
    }
    
    // reserved for future extension
    func reset() {
        recommended = nil
        recommendedOptions = []  // also clear options
        prefs = TravelPreferences()
    }
}
