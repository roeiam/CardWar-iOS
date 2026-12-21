//
//  Card.swift
//  CardWar
//

import UIKit

/// The four suits of a regular deck.
enum Suit: CaseIterable {
    case spades, hearts, diamonds, clubs

    var symbol: String {
        switch self {
        case .spades:   return "♠"
        case .hearts:   return "♥"
        case .diamonds: return "♦"
        case .clubs:    return "♣"
        }
    }

    var color: UIColor {
        switch self {
        case .hearts, .diamonds: return .systemRed
        case .spades, .clubs:    return .black
        }
    }
}

/// A single playing card. The rank is also the card's strength (2 = weakest, 14 = Ace = strongest).
struct Card {
    let rank: Int
    let suit: Suit

    var strength: Int { rank }

    var rankText: String {
        switch rank {
        case 11: return "J"
        case 12: return "Q"
        case 13: return "K"
        case 14: return "A"
        default: return "\(rank)"
        }
    }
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
