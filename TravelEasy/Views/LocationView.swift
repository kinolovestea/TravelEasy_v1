//
//  LocationView.swift
//  TravelEasy
//
//  Modified by Yu on 6/10/25.
//

import SwiftUI
import CoreLocation

// First screen - user selects their starting location

struct LocationView: View {
    @Environment(RecommendationViewModel.self) private var vm
    @State private var originText: String = ""
    @State private var searchService = CitySearchService()
    @State private var showSuggestions = false
    @State private var hasSelectedCity = false  // Track if user selected from suggestions

    let onNext: () -> Void

    var body: some View {
        ZStack {
            // Main content - stays fixed
            VStack(spacing: 20) {
                Image("mainpagebg")
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 360)
                    .accessibilityHidden(true)
                
                Text("TravelEasy")
                    .font(.largeTitle).bold()

                Text("Where do you live?")
                    .font(.title3)

                

                // Search field
                TextField("City, Country", text: $originText)
                    .textFieldStyle(.roundedBorder)
                    .padding(.horizontal)
                    .onAppear {
                        originText = vm.prefs.origin
                        hasSelectedCity = true  // Default city counts as selected
                    }
                    .onChange(of: originText) { oldValue, newValue in
                        // Only reset hasSelectedCity if user is manually typing (not from button click)
                        if newValue.isEmpty {
                            hasSelectedCity = false
                            showSuggestions = false
                            return
                        }
                        
                        // Don't reset hasSelectedCity here, let button click handle it
                        
                        // Only show suggestions if user is actively typing
                        if newValue != vm.prefs.origin {
                            showSuggestions = true
                            Task {
                                await searchService.searchCities(query: newValue)
                            }
                        } else {
                            showSuggestions = false
                        }
                    }

                // Go button
                Button("Go!") {
                    let trimmed = originText.trimmingCharacters(in: .whitespacesAndNewlines)

                    // Basic validation:
                    // - must not be empty
                    // - must not be only numbers
                    if trimmed.isEmpty || CharacterSet.decimalDigits.isSuperset(of: CharacterSet(charactersIn: trimmed)) {
                        vm.error = .invalidInput("Please enter a valid city name.")
                        return
                    }
                    
                    // Must select a city from suggestions
                    if !hasSelectedCity {
                        vm.error = .invalidInput("City name is not found")
                        return
                    }

                    // Save to ViewModel (MVVM: write data)
                    vm.prefs.origin = trimmed
                    showSuggestions = false
                    
                    // Let the parent view handle navigation (routing with Screen enum)
                    onNext()
                }
                .buttonStyle(.borderedProminent)

                Spacer()
            }
            .padding(.top, 32)
            
            // Suggestions overlay - floats on top without affecting layout
            if showSuggestions && !searchService.suggestions.isEmpty {
                VStack {
                    Spacer()
                        .frame(height: 460)
                    
                    ScrollView {
                        VStack(alignment: .leading, spacing: 0) {
                            ForEach(searchService.suggestions.prefix(5)) { city in
                                Button {
                                    originText = city.displayName
                                    vm.prefs.origin = city.displayName
                                    // Save coordinates for distance calculation
                                    vm.prefs.originCoordinate = CLLocationCoordinate2D(
                                        latitude: city.lat,
                                        longitude: city.lon
                                    )
                                    hasSelectedCity = true  // Mark as selected
                                    showSuggestions = false
                                } label: {
                                    Text(city.displayName)
                                        .foregroundStyle(.primary)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .padding(.vertical, 10)
                                        .padding(.horizontal, 12)
                                }
                                .background(Color(.systemBackground))
                                
                                if city.id != searchService.suggestions.last?.id {
                                    Divider()
                                }
                            }
                        }
                    }
                    .background(Color(.systemBackground))
                    .cornerRadius(8)
                    .shadow(radius: 4)
                    .padding(.horizontal, 20)
                    .frame(height: 90)
                    
                    Spacer()
                }
            }
        }
        // Show errors as alert (centralized error handling in AppError + ViewModel)
        .alert(item: Binding(get: { vm.error }, set: { _ in vm.error = nil })) { err in
            Alert(
                title: Text("Error"),
                message: Text(err.localizedDescription),
                dismissButton: .default(Text("OK"))
            )
        }
    }
}
