//
//  ContentView.swift
//  TravelEasy
//
//  Created by Yu on 9/5/25.
//

import SwiftUI

struct ContentView: View {
    @State private var path: [Screen] = []
    @Environment(RecommendationViewModel.self) private var vm

    var body: some View {
        NavigationStack(path: $path) {
            LocationView(onNext: { path.append(.mood) })
                .navigationDestination(for: Screen.self) { screen in
                    switch screen {
                    case .location:
                        LocationView(onNext: { path.append(.mood) })
                    case .mood:
                        MoodView(
                            onPick: { _ in path.append(.distance) },
                            onAppearReset: { vm.resetForEnteringMood() }
                        )
                    case .distance:
                        DistanceView(generateAndGo: {
                            // generate multiple
                            vm.generateMultipleRecommendations()
                            if !vm.recommendedOptions.isEmpty {
                                path.append(.options)
                            }
                        })
                    case .options:
                        RecommendationOptionsView(
                            destinations: vm.recommendedOptions,
                            onSelect: { destination in
                                vm.selectDestination(destination)
                                path.append(.recommendation)
                            }
                        )
                    case .recommendation:
                        RecommendationView(tryAnother: {
                            vm.resetForEnteringMood()
                            path = [.mood]
                        })
                    }
                }
        }
    }
}

#Preview {
    ContentView()
        .environment(RecommendationViewModel())
}
