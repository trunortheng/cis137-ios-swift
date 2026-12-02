//
//  Event.swift
//  Assignment 16: FaceFacts
//  Author: Erick Ramos
//  Date: 12/05/26


import Foundation
import SwiftData

@Model
class Event {
    var name: String
    var location: String
    var people = [Person]()

    init(name: String, location: String) {
        self.name = name
        self.location = location
    }
}
