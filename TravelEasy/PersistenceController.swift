//
//  PersistenceController.swift
//  TravelEasy
//
//  Created by Yu on 10/5/25.
//

import CoreData

// Handles Core Data setup and provides a shared NSPersistentContainer
struct PersistenceController {
    
    static let shared = PersistenceController()
    
    // A preview instance for SwiftUI Previews (uses in-memory store)
    static let preview: PersistenceController = {
        let controller = PersistenceController(inMemory: true)
        
        // Add some sample data for previews
        let context = controller.container.viewContext
        let sample = FavouriteDestination(context: context)
        sample.id = UUID()
        sample.name = "Paris"
        sample.country = "France"
        sample.timestamp = Date()
        
        try? context.save()
        return controller
    }()
    
    // The container that holds the Core Data stack
    let container: NSPersistentContainer
    
    // Main initializer
    init(inMemory: Bool = false) {
        // Try to load the model explicitly first
        guard let modelURL = Bundle.main.url(forResource: "TravelEasy", withExtension: "momd")
                ?? Bundle.main.url(forResource: "TravelEasy", withExtension: "mom"),
              let model = NSManagedObjectModel(contentsOf: modelURL) else {
            fatalError("❌ Cannot load Core Data model")
        }
        
        container = NSPersistentContainer(name: "TravelEasy", managedObjectModel: model)
        
        if inMemory {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }
        
        // Light migration
        let desc = container.persistentStoreDescriptions.first
        desc?.setOption(true as NSNumber, forKey: NSMigratePersistentStoresAutomaticallyOption)
        desc?.setOption(true as NSNumber, forKey: NSInferMappingModelAutomaticallyOption)
        
        container.loadPersistentStores { _, error in
            if let error = error as NSError? { // Error handling: checks for store loading
                fatalError("❌ Unresolved error \(error), \(error.userInfo)")
            }
        }
        container.viewContext.automaticallyMergesChangesFromParent = true
        
        print("📦 Model loaded from:", modelURL)
        print("📦 Entities:", container.managedObjectModel.entities.map { $0.name ?? "nil" })
    }
}

