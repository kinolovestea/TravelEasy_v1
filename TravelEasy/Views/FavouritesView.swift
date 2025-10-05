//
//  FavouritesView.swift
//  TravelEasy
//
//  Created by Yu on 10/5/25.
//

import SwiftUI
import CoreData

struct FavouritesView: View {
    @Environment(\.managedObjectContext) private var context
    
    @FetchRequest(
        entity: FavouriteDestination.entity(),
        sortDescriptors: [NSSortDescriptor(keyPath: \FavouriteDestination.timestamp, ascending: false)],
        animation: .easeInOut
    )
    private var favourites: FetchedResults<FavouriteDestination>
    
    var body: some View {
        NavigationStack {
            if favourites.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "heart.fill")
                        .font(.system(size: 40))
                        .foregroundStyle(.pink)
                    Text("No favourites yet")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(.systemGroupedBackground))
            } else {
                List {
                    ForEach(favourites) { fav in
                        VStack(alignment: .leading, spacing: 4) {
                            Text("\(fav.name ?? ""), \(fav.country ?? "")")
                                .font(.headline)
                            Text(fav.timestamp?.formatted(date: .abbreviated, time: .omitted) ?? "")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        .swipeActions {
                            Button(role: .destructive) {
                                delete(fav)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }
                    // edit mode
                    .onDelete { offsets in
                        offsets.map { favourites[$0] }.forEach(delete)
                    }
                }
                .toolbar {
                    EditButton()
                }
                
                .navigationTitle("My Favourites")
            }
        }
    }
    
    
    private func delete(_ fav: FavouriteDestination) {
        context.delete(fav)
        do {
            try context.save()
            print("🗑️ Deleted:", fav.name ?? "")
        } catch { // Error handling: catches save failures
            print("❌ Delete failed:", error.localizedDescription)
            context.rollback() // Error handling: reverts changes on failure
        }
    }
    
}

//#Preview {
    //FavouritesView()
//}
