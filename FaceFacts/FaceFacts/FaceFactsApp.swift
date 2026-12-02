//
//  FaceFactsApp.swift
//  Assignment 16: FaceFacts
//  Author: Erick Ramos
//  Date: 12/05/26

import SwiftData
import SwiftUI

@main
struct FaceFactsApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: Person.self)
    }
}
