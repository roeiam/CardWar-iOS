//
//  GameViewController.swift
//  CardWar
//
//  Page 2 (Main.storyboard): the game. No buttons - it starts automatically.
//  Every 5 seconds both cards flip and show new cards, stay open for 3 seconds
//  and flip back. After 10 rounds we move to the result page.
//

import UIKit

class GameViewController: UIViewController {

    // MARK: - Outlets (left / right side of the screen)
    @IBOutlet weak var leftNameLabel: UILabel!
    @IBOutlet weak var leftScoreLabel: UILabel!
    @IBOutlet weak var leftCardImageView: UIImageView!
    @IBOutlet weak var rightNameLabel: UILabel!
    @IBOutlet weak var rightScoreLabel: UILabel!
    @IBOutlet weak var rightCardImageView: UIImageView!
    @IBOutlet weak var timerLabel: UILabel!
    @IBOutlet weak var roundLabel: UILabel!

    // Set by MenuViewController in prepare(for:sender:)
    var playerName = ""
    var playerSide: PlayerSide = .west

    // Timing of one round (in seconds)
    private let roundDuration = 5
    private let cardsOpenDuration = 3

    private var gameManager: GameManager!
    private var timer: Timer?
    private var secondsLeft = 0

    // The player's side comes from the location: West = left, East = right.
    private var playerCardImageView: UIImageView { playerSide == .west ? leftCardImageView : rightCardImageView }
    private var pcCardImageView: UIImageView { playerSide == .west ? rightCardImageView : leftCardImageView }
    private var playerScoreLabel: UILabel { playerSide == .west ? leftScoreLabel : rightScoreLabel }
    private var pcScoreLabel: UILabel { playerSide == .west ? rightScoreLabel : leftScoreLabel }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        gameManager = GameManager(playerName: playerName)

        leftNameLabel.text = playerSide == .west ? playerName : GameManager.pcName
        rightNameLabel.text = playerSide == .west ? GameManager.pcName : playerName

        leftCardImageView.image = UIImage(named: Card.backImageName)
        rightCardImageView.image = UIImage(named: Card.backImageName)
        updateScores()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        // No back swipe in the middle of a game.
        navigationController?.interactivePopGestureRecognizer?.isEnabled = false
        if timer == nil && !gameManager.isGameOver {
            startNextRound()
            startTimer()
        }
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        stopTimer()
    }

    // MARK: - UI

    private func updateScores() {
        playerScoreLabel.text = "\(gameManager.playerScore)"
        pcScoreLabel.text = "\(gameManager.pcScore)"
        roundLabel.text = "Round \(gameManager.roundsPlayed) / \(GameManager.totalRounds)"
    }

    private func flip(_ imageView: UIImageView, to imageName: String, fromLeft: Bool) {
        UIView.transition(with: imageView,
                          duration: 0.45,
                          options: fromLeft ? .transitionFlipFromLeft : .transitionFlipFromRight,
                          animations: { imageView.image = UIImage(named: imageName) })
    }

    // MARK: - Game loop

    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            self?.tick()
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    /// Deals new cards, flips them open and updates the score.
    private func startNextRound() {
        let round = gameManager.playRound()
        flip(playerCardImageView, to: round.playerCard.imageName, fromLeft: true)
        flip(pcCardImageView, to: round.pcCard.imageName, fromLeft: true)
        updateScores()

        secondsLeft = roundDuration
        timerLabel.text = "\(secondsLeft)"
    }

    /// Called every second.
    private func tick() {
        secondsLeft -= 1
        timerLabel.text = "\(max(secondsLeft, 0))"

        // Cards were open for 3 seconds -> flip them back.
        if secondsLeft == roundDuration - cardsOpenDuration {
            flip(leftCardImageView, to: Card.backImageName, fromLeft: false)
            flip(rightCardImageView, to: Card.backImageName, fromLeft: false)
        }

        guard secondsLeft <= 0 else { return }

        if gameManager.isGameOver {
            stopTimer()
            performSegue(withIdentifier: "showResult", sender: self)
        } else {
            startNextRound()
        }
    }

    // MARK: - Navigation

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "showResult",
           let resultVC = segue.destination as? ResultViewController {
            let winner = gameManager.winner
            resultVC.winnerName = winner.name
            resultVC.score = winner.score
        }
    }
}
