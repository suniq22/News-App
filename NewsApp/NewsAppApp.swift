//
//  NewsAppApp.swift
//  NewsApp
//
//  Created by Владислав on 26.04.26.
//

import SwiftUI
import CoreData

@main
struct NewsAppApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
