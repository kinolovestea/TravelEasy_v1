//
//  RecommendationOptionsView.swift
//  TravelEasy
//
//  Created by Yu on 10/6/25.
//

// give users more desti options


import SwiftUI

struct RecommendationOptionsView: View {
    @Environment(RecommendationViewModel.self) private var vm
    let destinations: [Destination]
    let onSelect: (Destination) -> Void
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Text("Your perfect destinations")
                    .font(.title)
                    .bold()
                    .multilineTextAlignment(.center)
                    .padding(.top)
                
                Text("Tap card to view details")
                    .foregroundStyle(.secondary)
                    .padding(.bottom, 8)
                
                ForEach(destinations) { destination in
                    DestinationCard(destination: destination) {
                        onSelect(destination)
                    }
                }
                .padding(.horizontal)
            }
            .padding(.bottom, 32)
        }
        
        .navigationBarTitleDisplayMode(.inline)
    }
}

// desti card
struct DestinationCard: View {
    let destination: Destination
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 12) {
                // image
                Image(destination.imageAssetName)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 180)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                
                // info
                VStack(alignment: .leading, spacing: 6) {
                    Text("\(destination.name), \(destination.country)")
                        .font(.title3)
                        .bold()
                        .foregroundStyle(.primary)
                    
                    HStack {
                        Text(destination.weatherEmoji)
                        Text("\(destination.avgTempC)°C")
                            .foregroundStyle(.secondary)
                        
                        Spacer()
                        
                        Text(flightTime(for: destination))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    
                    // activity tags
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(destination.activities.prefix(3), id: \.self) { activity in
                                Text(activity)
                                    .font(.caption)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 5)
                                    .background(Color.pink.opacity(0.15))
                                    .foregroundStyle(.pink)
                                    .clipShape(Capsule())
                            }
                        }
                    }
                }
                .padding(.horizontal, 4)
            }
            .padding()
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
        }
        .buttonStyle(.plain)
    }
    
    private func flightTime(for destination: Destination) -> String {
        switch destination.typicalBand {
        case .h1_2: return "1-2h flight"
        case .h3_5: return "3-5h flight"
        case .h5_plus: return "5+ h flight"
        }
    }
}

#Preview {
    NavigationStack {
        RecommendationOptionsView(
            destinations: [
                Destination(name: "Barcelona", country: "Spain",
                           typicalBand: .h5_plus, bestFor: [.vibrant],
                           activities: ["Sagrada Familia", "Beaches", "Tapas"],
                           avgTempC: 22, weatherEmoji: "☀️",
                           transportOptions: [.plane],
                           latitude: 41.3874, longitude: 2.1686),
                Destination(name: "Shanghai", country: "China",
                           typicalBand: .h5_plus, bestFor: [.vibrant],
                           activities: ["The Bund", "Disneyland"],
                           avgTempC: 20, weatherEmoji: "🌤",
                           transportOptions: [.plane],
                           latitude: 31.2304, longitude: 121.4737)
            ],
            onSelect: { _ in }
        )
        .environment(RecommendationViewModel())
    }
}
