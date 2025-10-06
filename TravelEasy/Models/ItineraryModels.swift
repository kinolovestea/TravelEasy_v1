//
//  ItineraryModels.swift
//  TravelEasy
//
//  Created by Yu on 10/6/25.
//


import Foundation

struct ItineraryItem: Identifiable, Codable {
    let id: UUID
    let timeSlot: String
    let activity: String
    let location: String
    let description: String
    let estimatedCost: String?
    
    init(id: UUID = UUID(), timeSlot: String, activity: String, location: String, description: String, estimatedCost: String? = nil) {
        self.id = id
        self.timeSlot = timeSlot
        self.activity = activity
        self.location = location
        self.description = description
        self.estimatedCost = estimatedCost
    }
}


struct DayItinerary: Identifiable, Codable {
    let id: UUID
    let dayNumber: Int
    let title: String
    let items: [ItineraryItem]
    
    init(id: UUID = UUID(), dayNumber: Int, title: String, items: [ItineraryItem]) {
        self.id = id
        self.dayNumber = dayNumber
        self.title = title
        self.items = items
    }
}


struct TravelItinerary: Identifiable, Codable {
    let id: UUID
    let destination: String
    let country: String
    let totalDays: Int
    let days: [DayItinerary]
    let createdAt: Date
    let generalTips: [String]
    
    init(id: UUID = UUID(), destination: String, country: String, totalDays: Int, days: [DayItinerary], createdAt: Date = Date(), generalTips: [String] = []) {
        self.id = id
        self.destination = destination
        self.country = country
        self.totalDays = totalDays
        self.days = days
        self.createdAt = createdAt
        self.generalTips = generalTips
    }
}
