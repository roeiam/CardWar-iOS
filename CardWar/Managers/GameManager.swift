//
//  GameManager.swift
//  CardWar
//

import Foundation

/// Holds the game logic: dealing cards, comparing them and keeping the score.
/// It knows nothing about the UI.
final class GameManager {

    static let totalRounds = 10
    static let pcName = "PC"

    let playerName: String
    private(set) var playerScore = 0
    private(set) var pcScore = 0
    private(set) var roundsPlayed = 0

    private var deck: [Card] = Deck.shuffled()

    init(playerName: String) {
        self.playerName = playerName
    }

    var isGameOver: Bool {
        roundsPlayed >= GameManager.totalRounds
    }

    /// Deals one card to each player and gives a point to the stronger card.
    /// If both cards are equal nobody gets a point.
    func playRound() -> (playerCard: Card, pcCard: Card) {
        if deck.count < 2 {
            deck = Deck.shuffled()
        }
        let playerCard = deck.removeLast()
        let pcCard = deck.removeLast()

        if playerCard.strength > pcCard.strength {
            playerScore += 1
        } else if pcCard.strength > playerCard.strength {
            pcScore += 1
        }

        roundsPlayed += 1
        return (playerCard, pcCard)
    }

    /// The winner of the game. On a tie the house (PC) wins.
    var winner: (name: String, score: Int) {
        if playerScore > pcScore {
            return (playerName, playerScore)
        }
        return (GameManager.pcName, pcScore)
    }
}
