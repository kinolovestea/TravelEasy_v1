//
//  FavouritesManager.swift
//  TravelEasy
//
//  Created by Yu on 10/5/25.
//


import CoreData

final class FavouritesManager {
    static let shared = FavouritesManager()
    private var context: NSManagedObjectContext
    
    init(context: NSManagedObjectContext? = nil) {
        self.context = context ?? PersistenceController.shared.container.viewContext
    }
    
    // Update context (useful for previews)
    func setContext(_ newContext: NSManagedObjectContext) {
        self.context = newContext
    }

    // Check if destination is favourite by ID or name+country
    func isFavourite(id: UUID, name: String? = nil, country: String? = nil) -> Bool {
        let r: NSFetchRequest<FavouriteDestination> = FavouriteDestination.fetchRequest()
        r.entity = NSEntityDescription.entity(forEntityName: "FavouriteDestination", in: context) // explicit entity for preview compatibility
        
        var preds: [NSPredicate] = [NSPredicate(format: "id == %@", id as CVarArg)]
        if let name, let country {
            preds.append(NSPredicate(format: "name ==[c] %@ AND country ==[c] %@", name, country))
        }
        r.predicate = NSCompoundPredicate(orPredicateWithSubpredicates: preds)
        r.fetchLimit = 1
        let count = (try? context.count(for: r)) ?? 0
        return count > 0
    }

    // Convenience method
    func isFavourite(_ destination: Destination) -> Bool {
        isFavourite(id: destination.id, name: destination.name, country: destination.country)
    }
    
    // Add destination to favourites
    func add(_ destination: Destination) {
        let r: NSFetchRequest<FavouriteDestination> = FavouriteDestination.fetchRequest()
        r.entity = NSEntityDescription.entity(forEntityName: "FavouriteDestination", in: context) // explicit entity for preview compatibility
        
        // Treat same city (name+country) as the same favourite
        let p1 = NSPredicate(format: "id == %@", destination.id as CVarArg)
        let p2 = NSPredicate(format: "name ==[c] %@ AND country ==[c] %@", destination.name, destination.country)
        r.predicate = NSCompoundPredicate(orPredicateWithSubpredicates: [p1, p2])
        r.fetchLimit = 1

        if let existing = (try? context.fetch(r))?.first {
            existing.timestamp = Date()
            try? context.save()
            return
        }

        let fav = FavouriteDestination(context: context)
        fav.id = destination.id
        fav.name = destination.name
        fav.country = destination.country
        fav.timestamp = Date()

        try? context.save()
    }

    // Remove destination from favourites
    func remove(id: UUID, name: String? = nil, country: String? = nil) {
        let r: NSFetchRequest<FavouriteDestination> = FavouriteDestination.fetchRequest()
        r.entity = NSEntityDescription.entity(forEntityName: "FavouriteDestination", in: context) // explicit entity for preview compatibility
        
        var preds: [NSPredicate] = [NSPredicate(format: "id == %@", id as CVarArg)]
        if let name, let country {
            preds.append(NSPredicate(format: "name ==[c] %@ AND country ==[c] %@", name, country))
        }
        r.predicate = NSCompoundPredicate(orPredicateWithSubpredicates: preds)
        if let results = try? context.fetch(r) {
            results.forEach { context.delete($0) }
            try? context.save()
        }
    }

    func remove(_ destination: Destination) {
        remove(id: destination.id)
    }

    // Get all favourites sorted by timestamp
    func getAll() -> [FavouriteDestination] {
        let request: NSFetchRequest<FavouriteDestination> = FavouriteDestination.fetchRequest()
        request.entity = NSEntityDescription.entity(forEntityName: "FavouriteDestination", in: context) // explicit entity for preview compatibility
        request.sortDescriptors = [NSSortDescriptor(keyPath: \FavouriteDestination.timestamp, ascending: false)]
        return (try? context.fetch(request)) ?? []
    }
}


