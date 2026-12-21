//
//  Card.swift
//  CardWar
//

import Foundation

/// The four suits of a regular deck.
enum Suit: String, CaseIterable {
    case spades, hearts, diamonds, clubs
}

/// A single playing card. The rank is also the card's strength (2 = weakest, 14 = Ace = strongest).
struct Card {
    let rank: Int
    let suit: Suit

    var strength: Int { rank }

    /// Name of the card picture in Assets.xcassets, e.g. "card_14_hearts".
    var imageName: String {
        "card_\(rank)_\(suit.rawValue)"
    }

    static let backImageName = "card_back"
}

/// Builds a full shuffled deck of 52 cards.
enum Deck {
    static func shuffled() -> [Card] {
        var cards: [Card] = []
        for suit in Suit.allCases {
            for rank in 2...14 {
                cards.append(Card(rank: rank, suit: suit))
            }
        }
        return cards.shuffled()
    }
}
