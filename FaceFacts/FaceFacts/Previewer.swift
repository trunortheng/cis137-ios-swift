//
//  Previewer.swift
//  Assignment 16: FaceFacts
//  Author: Erick Ramos
//  Date: 12/05/26


import Foundation
import SwiftData

@MainActor
struct Previewer {
    let container: ModelContainer
    let event: Event
    let person: Person

    init() throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        container = try ModelContainer(for: Person.self, configurations: config)

        event = Event(name: "Transportation Beam", location: "Jupiter")
        person = Person(name: "Barack Obama", emailAddress: "obama@president.gov", details: "", metAt: event)

        container.mainContext.insert(person)
    }
}
