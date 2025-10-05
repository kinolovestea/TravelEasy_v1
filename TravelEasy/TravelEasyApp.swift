//
//  TravelEasyApp.swift
//  TravelEasy
//
//  Created by Yu on 9/5/25.
//

import SwiftUI

@main
struct TravelEasyApp: App {
    @State private var vm = RecommendationViewModel()
    private let persistence = PersistenceController.shared
    
    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environment(vm)
                .environment(\.managedObjectContext,
                            persistence.container.viewContext)
        }
    }
}

