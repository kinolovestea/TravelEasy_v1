//
//  ItineraryView.swift
//  TravelEasy
//
//  Created by Yu on 10/6/25.
//


import SwiftUI

struct ItineraryView: View {
    let itinerary: TravelItinerary
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    Text("\(itinerary.totalDays)-Day Itinerary")
                        .font(.title2)
                        .bold()
                    
                    Text("\(itinerary.destination), \(itinerary.country)")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal)
                .padding(.top)
                
                // General Tips Section
                if !itinerary.generalTips.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Label("Travel Tips", systemImage: "lightbulb.fill")
                            .font(.headline)
                            .foregroundStyle(.orange)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            ForEach(itinerary.generalTips, id: \.self) { tip in
                                HStack(alignment: .top, spacing: 8) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(.green)
                                        .font(.caption)
                                    Text(tip)
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                    .padding()
                    .background(Color.orange.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .padding(.horizontal)
                }
                
                // Daily Itinerary
                VStack(spacing: 16) {
                    ForEach(itinerary.days) { day in
                        DayItineraryCard(day: day)
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 32)
            }
        }
        .navigationTitle("Your Itinerary")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Done") {
                    dismiss()
                }
            }
        }
    }
}


struct DayItineraryCard: View {
    let day: DayItinerary
    @State private var isExpanded = true
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Day Header
            Button {
                withAnimation(.spring(response: 0.3)) {
                    isExpanded.toggle()
                }
            } label: {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(day.title)
                            .font(.headline)
                        Text("\(day.items.count) activities")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    
                    Spacer()
                    
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .foregroundStyle(.secondary)
                        .font(.caption)
                }
                .padding()
                .background(Color.pink.opacity(0.15))
            }
            .buttonStyle(.plain)
            
            // Day Items
            if isExpanded {
                VStack(spacing: 0) {
                    ForEach(Array(day.items.enumerated()), id: \.element.id) { index, item in
                        ItineraryItemRow(item: item, isLast: index == day.items.count - 1)
                    }
                }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.pink.opacity(0.3), lineWidth: 1)
        )
    }
}


struct ItineraryItemRow: View {
    let item: ItineraryItem
    let isLast: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 12) {
                // Timeline indicator
                VStack(spacing: 0) {
                    Circle()
                        .fill(Color.pink)
                        .frame(width: 10, height: 10)
                    
                    if !isLast {
                        Rectangle()
                            .fill(Color.pink.opacity(0.3))
                            .frame(width: 2)
                    }
                }
                
                // Content
                VStack(alignment: .leading, spacing: 8) {
                    Text(item.timeSlot)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    
                    Text(item.activity)
                        .font(.subheadline)
                        .bold()
                    
                    Label(item.location, systemImage: "mappin.circle.fill")
                        .font(.caption)
                        .foregroundStyle(.pink)
                    
                    Text(item.description)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    
                    if let cost = item.estimatedCost {
                        Text(cost)
                            .font(.caption)
                            .foregroundStyle(.green)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.green.opacity(0.1))
                            .clipShape(Capsule())
                    }
                }
                .padding(.bottom, isLast ? 0 : 16)
                
                Spacer()
            }
            .padding(.horizontal)
            .padding(.top, 16)
            .padding(.bottom, isLast ? 16 : 0)
        }
        .background(Color.white)
    }
}

// Preview
#Preview {
    NavigationStack {
        ItineraryView(itinerary: TravelItinerary(
            destination: "Barcelona",
            country: "Spain",
            totalDays: 5,
            days: [
                DayItinerary(
                    dayNumber: 1,
                    title: "Day 1: Arrival",
                    items: [
                        ItineraryItem(
                            timeSlot: "Morning",
                            activity: "Arrival",
                            location: "Airport",
                            description: "Arrive in Barcelona"
                        )
                    ]
                )
            ],
            generalTips: ["Book tickets in advance", "Try local tapas!"]
        ))
    }
}
