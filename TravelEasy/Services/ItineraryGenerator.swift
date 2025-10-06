//
//  ItineraryGenerator.swift
//  TravelEasy
//
//  Created by Yu on 10/6/25.
//


import Foundation

struct ItineraryGenerator {
    
    static func generate(for destination: Destination, days: Int = 5) -> TravelItinerary {
        let dayItineraries = (1...days).map { dayNum in
            generateDay(dayNumber: dayNum, destination: destination, totalDays: days)
        }
        
        let tips = generateTips(for: destination)
        
        return TravelItinerary(
            destination: destination.name,
            country: destination.country,
            totalDays: days,
            days: dayItineraries,
            generalTips: tips
        )
    }
    
    private static func generateDay(dayNumber: Int, destination: Destination, totalDays: Int) -> DayItinerary {
        let items: [ItineraryItem]
        let title: String
        
        switch dayNumber {
        case 1:
            title = "Day 1: Arrival & Settling In"
            items = generateArrivalDay(destination: destination)
        case totalDays:
            title = "Day \(dayNumber): Last Day & Departure"
            items = generateDepartureDay(destination: destination)
        default:
            title = "Day \(dayNumber): Exploration"
            items = generateExplorationDay(destination: destination, dayNumber: dayNumber)
        }
        
        return DayItinerary(dayNumber: dayNumber, title: title, items: items)
    }
    
    private static func generateArrivalDay(destination: Destination) -> [ItineraryItem] {
        var items: [ItineraryItem] = [
            ItineraryItem(
                timeSlot: "Morning",
                activity: "Arrival",
                location: "Airport",
                description: "Arrive at \(destination.name), collect luggage, and transfer to hotel"
            ),
            ItineraryItem(
                timeSlot: "Afternoon",
                activity: "Hotel Check-in & Rest",
                location: "Hotel",
                description: "Check into your accommodation and take some time to relax after your flight"
            )
        ]
        
        if destination.activities.count > 0 {
            items.append(ItineraryItem(
                timeSlot: "Evening",
                activity: "Light Exploration",
                location: "City Center",
                description: "Take a gentle walk around the neighborhood, grab dinner at a local restaurant"
            ))
        }
        
        return items
    }
    
    private static func generateExplorationDay(destination: Destination, dayNumber: Int) -> [ItineraryItem] {
        var items: [ItineraryItem] = []
        
        let activityIndex = (dayNumber - 2) % destination.activities.count
        let mainActivity = destination.activities[activityIndex]
        
        items.append(ItineraryItem(
            timeSlot: "9:00 AM - 12:00 PM",
            activity: mainActivity,
            location: destination.name,
            description: "Spend the morning exploring \(mainActivity)"
        ))
        
        items.append(ItineraryItem(
            timeSlot: "12:00 PM - 2:00 PM",
            activity: "Lunch Break",
            location: "Local Restaurant",
            description: "Try authentic local cuisine and experience the food culture"
        ))
        
        if destination.activities.count > activityIndex + 1 {
            let afternoonActivity = destination.activities[activityIndex + 1]
            items.append(ItineraryItem(
                timeSlot: "2:30 PM - 6:00 PM",
                activity: afternoonActivity,
                location: destination.name,
                description: "Continue your adventure at \(afternoonActivity)"
            ))
        } else {
            items.append(ItineraryItem(
                timeSlot: "2:30 PM - 6:00 PM",
                activity: "Free Time",
                location: destination.name,
                description: "Explore local markets, shops, or relax at a café"
            ))
        }
        
        items.append(ItineraryItem(
            timeSlot: "Evening",
            activity: "Dinner & Leisure",
            location: "City",
            description: "Enjoy dinner and experience the local nightlife or simply relax"
        ))
        
        return items
    }
    
    private static func generateDepartureDay(destination: Destination) -> [ItineraryItem] {
        return [
            ItineraryItem(
                timeSlot: "Morning",
                activity: "Last Minute Shopping",
                location: "City Center",
                description: "Pick up souvenirs and last-minute items"
            ),
            ItineraryItem(
                timeSlot: "Late Morning",
                activity: "Hotel Check-out",
                location: "Hotel",
                description: "Check out from your accommodation"
            ),
            ItineraryItem(
                timeSlot: "Afternoon",
                activity: "Departure",
                location: "Airport",
                description: "Head to the airport for your flight home"
            )
        ]
    }
    
    private static func generateTips(for destination: Destination) -> [String] {
        var tips: [String] = [
            "Book accommodations in advance, especially during peak season",
            "Check visa requirements before traveling",
            "Download offline maps of \(destination.name)"
        ]
        
        if destination.avgTempC > 25 {
            tips.append("Pack light, breathable clothing and sunscreen")
            tips.append("Stay hydrated in the warm weather")
        } else if destination.avgTempC < 15 {
            tips.append("Bring warm layers and a jacket")
        }
        
        if destination.bestFor.contains(.adventurous) {
            tips.append("Consider travel insurance that covers adventure activities")
        }
        
        if destination.bestFor.contains(.chill) {
            tips.append("Book spa or relaxation activities in advance")
        }
        
        return tips
    }
}
