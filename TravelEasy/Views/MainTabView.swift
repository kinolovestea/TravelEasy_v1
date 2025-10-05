//
//  MainTabView.swift
//  TravelEasy
//
//  Created by Yu on 10/5/25.
//

import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {  // Root container for bottom tab navigation
            
            ContentView()
                .tabItem {
                    Label("Home", systemImage: "house")
                }

            // CoreData/Favourites
            FavouritesView()
                .tabItem {
                    Label("Saved", systemImage: "heart.fill")
                }

            // profile page (empty for now)
            ProfileView()
                .tabItem {
                    Label("Profile", systemImage: "person")
                }
        }
        .tint(.pink)
    }
}

struct ProfileView: View {
    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: "person.circle.fill")
                .font(.system(size: 60))
                .foregroundStyle(.gray)
            Text("Your profile")
                .font(.title3)
                .foregroundStyle(.secondary)
        }
        
    }
}



#Preview {
    let previewController = PersistenceController.preview
    
    // Ensure the context is properly set up
    let context = previewController.container.viewContext
    FavouritesManager.shared.setContext(context)
    
    // Pre-warm the context by fetching entities (helps with preview initialization)
    _ = try? context.fetch(FavouriteDestination.fetchRequest())
    
    return MainTabView()
        .environment(RecommendationViewModel())
        .environment(\.managedObjectContext, context)
}
