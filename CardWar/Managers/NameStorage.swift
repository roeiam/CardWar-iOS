//
//  NameStorage.swift
//  CardWar
//

import Foundation

/// Saves the player's name on the device (UserDefaults) so it is asked only once.
enum NameStorage {

    private static let key = "player_name"

    static var name: String? {
        get {
            let saved = UserDefaults.standard.string(forKey: key)
            return (saved?.isEmpty ?? true) ? nil : saved
        }
        set {
            UserDefaults.standard.set(newValue, forKey: key)
        }
    }
}
