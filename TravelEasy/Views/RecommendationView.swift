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
    
    @StateObject private var weatherService = WeatherService() // add real-time weather
    @State private var isFavourite = false // favourite
    @State private var showMapSheet = false
    @State private var showItinerarySheet = false // for itinerary
    
    private let contentWidth: CGFloat = 350
    
    
    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .center, spacing: 16) {
                    // if we have a recommended destination
                    if let d = vm.recommended {
                        // header
                        Text("Your perfect destination")
                            .font(.title)
                            .bold()
                            .padding(.top, 11)
                        
                        // attach image of that destination
                        Image(d.imageAssetName)
                            .resizable()
                            .scaledToFit()
                            .frame(width: contentWidth)
                            .cornerRadius(12)
                        
                        // Destination info card and real-time weather
                        destinationInfoCard(for: d)
                        
                        // Plan Itinerary button
                        Button {
                            generateItinerary(for: d)
                        } label: {
                            HStack {
                                Image(systemName: "calendar.badge.plus")
                                Text("Plan Itinerary")
                                    .fontWeight(.semibold)
                            }
                            .padding()
                            .frame(width: contentWidth)
                            .background(Color.pink)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        .buttonStyle(.plain)
                        
                        // Map if we have a coordinate
                        if let coord = weatherService.lastCoordinate {
                            destinationMap(for: d, coordinate: coord)
                        }
                        
                    } else {
                        // no recommendation yet
                        Text("No recommendation yet")
                            .foregroundStyle(.secondary)
                            .padding(.top, 40)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.horizontal)
                .padding(.bottom, 20)
            }
            
            
            // "Try Another" button
            Button("Try Another 🔄") {
                tryAnother()
            }
            .buttonStyle(.bordered)
            .frame(maxWidth: .infinity)
            .padding()
        }
        
        
        .onAppear {
            if let d = vm.recommended {
                // use the new matcher (id or name+country)
                isFavourite = FavouritesManager.shared.isFavourite(d)
            } else {
                isFavourite = false
            }
        }
        .onChange(of: vm.recommended?.id) {
            if let d = vm.recommended {
                isFavourite = FavouritesManager.shared.isFavourite(d)
            } else {
                isFavourite = false
            }
        }
        
        
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                EmptyView()
            }

            // A favourites button on top right
            ToolbarItem(placement: .topBarTrailing) {
                if let d = vm.recommended {
                    Button {
                        if isFavourite {
                            FavouritesManager.shared.remove(d)
                            isFavourite = false
                        } else {
                            FavouritesManager.shared.add(d)
                            isFavourite = true
                        }
                    } label: {
                        Image(systemName: isFavourite ? "heart.fill" : "heart")
                            .foregroundStyle(.pink)
                            .font(.title3)
                            .accessibilityLabel(isFavourite ? "Remove from favourites" : "Save to favourites")
                    }
                }
            }
        }
        .toolbarBackground(Color.clear, for: .navigationBar)
        .toolbarBackground(.hidden, for: .navigationBar)
        
        // for map
        .sheet(isPresented: $showMapSheet) {
            if let coord = weatherService.lastCoordinate, let d = vm.recommended {
                NavigationStack {
                    Map {
                        Marker(d.name, coordinate: coord)
                    }
                    .navigationTitle(d.name)
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button("Done") {
                                showMapSheet = false
                            }
                        }
                    }
                }
            }
        }
        
        // 🆕 for itinerary
        .sheet(isPresented: $showItinerarySheet) {
            if let d = vm.recommended {
                NavigationStack {
                    ItineraryView(itinerary: ItineraryGenerator.generate(for: d, days: 5))
                }
            }
        }
        
        // when the recommendation changes, resolve precise coords then fetch current weather
        .task(id: vm.recommended?.id) {
            weatherService.current = nil
            weatherService.lastCoordinate = nil
            guard let d = vm.recommended else { return }
            await weatherService.fetchBySearch(city: d.name, country: d.country)
            isFavourite = FavouritesManager.shared.isFavourite(d)
        }
    }

    // Mark: helper method
    
    // generate itinerary
    private func generateItinerary(for destination: Destination) {
        showItinerarySheet = true
    }
    
    
    // Mark: subviews and helpers

    // show map if coordinate is available - clickable to open full map
    private func destinationMap(for d: Destination, coordinate: CLLocationCoordinate2D) -> some View {
        Button {
            showMapSheet = true
        } label: {
            Map(interactionModes: []) {
                Marker("\(d.name)", coordinate: coordinate)
            }
            .frame(height: 200)
            .frame(width: contentWidth)
            .cornerRadius(12)
            .overlay(
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Image(systemName: "arrow.up.left.and.arrow.down.right")
                            .padding(8)
                            .background(.ultraThinMaterial)
                            .clipShape(Circle())
                            .padding(8)
                    }
                }
            )
        }
        .buttonStyle(.plain)
    }

    // show info card (pink background)
    private func destinationInfoCard(for d: Destination) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("\(d.name), \(d.country)")
                .font(.title3).bold()
            
            if let w = weatherService.current {
                Text("\(Int(w.tempC))°C, \(w.condition)")
                    .foregroundStyle(.secondary)
            }
            
            Text(hoursLine(for: d))
                .foregroundStyle(.secondary)
            
            Text("Perfect for \(vm.prefs.mood?.title ?? "you")\(vm.prefs.mood?.emoji ?? "")")
                .padding(.top, 6)
            
            let joinedActivities = d.activities.joined(separator: ", ")
            Text("Famous for \(joinedActivities)")
                .foregroundStyle(.secondary)
                .lineLimit(4)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding()
        .frame(width: contentWidth, alignment: .leading)
        .background(Color.pink.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // describe typical travel hours
    private func hoursLine(for d: Destination) -> String {
        switch d.typicalBand {
        case .h1_2: return "Approx. 1–2 hour flight"
        case .h3_5: return "Approx. 3–5 hour flight"
        case .h5_plus: return "5+ hour flight"
        }
    }
}
