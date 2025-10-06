//
//  Screen.swift
//  TravelEasy
//
//  Created by Yu on 9/7/25.
//


// define all navigation routes in the app
// centralize navigation control from the parent (ContentView)
import Foundation

enum Screen: Hashable {
    case location
    case mood
    case distance
    case options
    case recommendation
}


