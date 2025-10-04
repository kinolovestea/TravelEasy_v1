//
//  RecommendationView.swift
//  TravelEasy
//
//  Modified by Yu on 4/10/25.
//


import SwiftUI
import MapKit

// Fourth screen to display recommendated result
struct RecommendationView: View {
    @Environment(RecommendationViewModel.self) private var vm
    let tryAnother: () -> Void
    
    @StateObject private var weatherService = WeatherService() //add real-time weather
    private let contentWidth: CGFloat = 350
    
    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .center, spacing: 16) {
                    if let d = vm.recommended {
                        Text("Your perfect destination").font(.title).bold()
                            .padding(.top, 11)
                        
                        Image(d.imageAssetName) //attach image of that destination
                            .resizable()
                            .scaledToFit()
                            .frame(width: contentWidth)
                            .cornerRadius(12)
                        
                        // Map if we have a coordinate
                        if let coord = weatherService.lastCoordinate {
                            Map {
                                Marker("\(d.name)", coordinate: coord)
                            }
                            .frame(height: 200)
                            .frame(width: contentWidth)
                            .cornerRadius(12)
                        }
                        
                        
                        // Destination info card and real-time weather
                        VStack(alignment: .leading, spacing: 8) {
                            Text("\(d.name), \(d.country)")
                                .font(.title3).bold()
                                .lineLimit(nil)
                                .fixedSize(horizontal: false, vertical: true)
                                .layoutPriority(2)
                            
                            if let w = weatherService.current {
                                Text("\(Int(w.tempC))°C, \(w.condition)")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(nil)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            
                            Text(hoursLine(for: d))
                                .foregroundStyle(.secondary)
                            
                            Text("Perfect for \(vm.prefs.mood?.title ?? "you")\(vm.prefs.mood?.emoji ?? "")")
                                .padding(.top, 6)
                            
                            Text("Famous for \(d.activities.joined(separator: ", "))")
                                .foregroundStyle(.secondary)
                                .lineLimit(4)
                                .fixedSize(horizontal: false, vertical: true)
                            
                        }
                        .padding()
                        .frame(width: contentWidth, alignment: .leading)
                        .background(Color.pink.opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .padding(.bottom, 8)
                        
                    } else {
                        Text("No recommendation yet")
                            .foregroundStyle(.secondary)
                            .padding(.top, 40)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.horizontal)
                .padding(.bottom, 20)
            }
            
            Button("Try Another 🔄") {
                tryAnother()
            }
            .buttonStyle(.bordered)
            .frame(maxWidth: .infinity)
            .padding()
            
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {ToolbarItem(placement: .navigationBarLeading) { EmptyView() }}
        .toolbarBackground(Color.clear, for: .navigationBar)
        .toolbarBackground(.hidden, for: .navigationBar)
            
        
        // when the recommendation changes, resolve precise coords then fetch current weather
        .task(id: vm.recommended?.id) {
            weatherService.current = nil
            weatherService.lastCoordinate = nil
            guard let d = vm.recommended else { return }
            await weatherService.fetchBySearch(city: d.name, country: d.country)
        }
    }

    
    private func hoursLine(for d: Destination) -> String {
        switch d.typicalBand {
        case .h1_2: return "Approx. 1–2 hour flight"
        case .h3_5: return "Approx. 3–5 hour flight"
        case .h5_plus: return "5+ hour flight"
        }
    }
}
