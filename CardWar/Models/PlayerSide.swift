//
//  PlayerSide.swift
//  CardWar
//

import Foundation

/// The side of the screen the player plays on, decided by the device location.
enum PlayerSide {
    case west
    case east

    /// The longitude that splits the map into East and West.
    static let middleLongitude = 34.817549168324334

    /// East of the middle line -> East side, otherwise -> West side.
    init(longitude: Double) {
        self = longitude > PlayerSide.middleLongitude ? .east : .west
    }

    var title: String {
        switch self {
        case .west: return "West Side"
        case .east: return "East Side"
        }
    }
}
