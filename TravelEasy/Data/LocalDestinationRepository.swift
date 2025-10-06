//
//  LocalDestinationRepository.swift
//  TravelEasy
//
//  Modified by Yu on 6/10/25.
//



// Multiple sample destinations

struct LocalDestinationRepository: DestinationRepository {
    func allDestinations() -> [Destination] {
        return [
            Destination(name: "Cairns", country: "Australia",
                        typicalBand: .h1_2, bestFor: [.chill],
                        activities: ["Great Barrier Reef", "Waterfall hiking", "Surfing"],
                        avgTempC: 27, weatherEmoji: "☀️",
                        transportOptions: [.plane],
                        latitude: -16.9186, longitude: 145.7781),
            
            Destination(name: "Canterbury", country: "New Zealand",
                        typicalBand: .h3_5, bestFor: [.adventurous],
                        activities: ["Christchurch City", "Mount Cook National Park", "Lake Tekapo"],
                        avgTempC: 15, weatherEmoji: "⛅️",
                        transportOptions: [.plane],
                        latitude: -43.5321, longitude: 172.6362),
            
            Destination(name: "Barcelona", country: "Spain",
                        typicalBand: .h5_plus, bestFor: [.vibrant],
                        activities: ["Sagrada Familia", "Beaches", "Tapas tour"],
                        avgTempC: 22, weatherEmoji: "☀️",
                        transportOptions: [.plane],
                        latitude: 41.3874, longitude: 2.1686),
            
            Destination(name: "Shanghai", country: "China",
                        typicalBand: .h5_plus, bestFor: [.vibrant],
                        activities: ["The Bund", "Disneyland", "Nanjing Road"],
                        avgTempC: 20, weatherEmoji: "🌤",
                        transportOptions: [.plane],
                        latitude: 31.2304, longitude: 121.4737),
            
            Destination(name: "Bali", country: "Indonesia",
                        typicalBand: .h5_plus, bestFor: [.chill, .peaceful],
                        activities: ["Beaches", "Ubud Rice Terraces", "Surfing"],
                        avgTempC: 29, weatherEmoji: "🌴",
                        transportOptions: [.plane],
                        latitude: -8.4095, longitude: 115.1889),
            
            Destination(name: "Melbourne", country: "Australia",
                        typicalBand: .h1_2, bestFor: [.vibrant],
                        activities: ["Great Ocean Road", "Coffee culture", "Art laneways"],
                        avgTempC: 18, weatherEmoji: "☁️",
                        transportOptions: [.plane, .train],
                        latitude: -37.8136, longitude: 144.9631),
            
            Destination(name: "Perth", country: "Australia",
                        typicalBand: .h3_5, bestFor: [.chill],
                        activities: ["Cottesloe Beach", "Rottnest Island", "Kings Park"],
                        avgTempC: 23, weatherEmoji: "☀️",
                        transportOptions: [.plane],
                        latitude: -31.9505, longitude: 115.8605),
            
            Destination(name: "Honolulu", country: "United States",
                        typicalBand: .h5_plus, bestFor: [.chill, .peaceful],
                        activities: ["Waikiki Beach", "Pearl Harbor", "Diamond Head"],
                        avgTempC: 28, weatherEmoji: "🌴",
                        transportOptions: [.plane],
                        latitude: 21.3099, longitude: -157.8581),
            
            Destination(name: "Los Angeles", country: "United States",
                        typicalBand: .h5_plus, bestFor: [.chill, .vibrant],
                        activities: ["Hollywood", "Santa Monica", "Disneyland"],
                        avgTempC: 24, weatherEmoji: "☀️",
                        transportOptions: [.plane],
                        latitude: 34.0522, longitude: -118.2437),
            
            Destination(name: "Paris", country: "France",
                        typicalBand: .h5_plus, bestFor: [.vibrant],
                        activities: ["Eiffel Tower", "Louvre Museum", "Seine River cruise"],
                        avgTempC: 17, weatherEmoji: "☁️",
                        transportOptions: [.plane],
                        latitude: 48.8566, longitude: 2.3522),
            
            Destination(name: "Machu Picchu", country: "Peru",
                        typicalBand: .h5_plus, bestFor: [.adventurous],
                        activities: ["Inca Trail", "Ancient ruins", "Sacred Valley"],
                        avgTempC: 12, weatherEmoji: "🌤️",
                        transportOptions: [.plane],
                        latitude: -13.1631, longitude: -72.5450),
            
            Destination(name: "Brisbane", country: "Australia",
                        typicalBand: .h1_2, bestFor: [.vibrant, .chill],
                        activities: ["South Bank Parklands", "Brisbane Riverwalk", "Fortitude Valley"],
                        avgTempC: 25, weatherEmoji: "🌞",
                        transportOptions: [.plane],
                        latitude: -27.4698, longitude: 153.0251),

            Destination(name: "Jervis Bay", country: "Australia",
                        typicalBand: .h1_2, bestFor: [.chill, .adventurous],
                        activities: ["Hyams Beach", "Dolphin Watching", "Kayaking"],
                        avgTempC: 22, weatherEmoji: "🐚",
                        transportOptions: [.plane, .train],
                        latitude: -35.0667, longitude: 150.7000)
            
        ]
    }
}

