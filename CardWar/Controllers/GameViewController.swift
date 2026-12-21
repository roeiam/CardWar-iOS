//
//  GameViewController.swift
//  CardWar
//
//  Page 2: the game. No buttons - it starts automatically.
//  Every 5 seconds both cards flip and show new cards, stay open for 3 seconds
//  and flip back. After 10 rounds we move to the result page.
//

import UIKit

final class GameViewController: UIViewController {

    // Timing of one round (in seconds)
    private let roundDuration = 5
    private let cardsOpenDuration = 3

    private let gameManager: GameManager
    private let playerSide: PlayerSide

    private var timer: Timer?
    private var secondsLeft = 0

    // UI
    private let playerNameLabel = UILabel()
    private let playerScoreLabel = UILabel()
    private let pcNameLabel = UILabel()
    private let pcScoreLabel = UILabel()
    private let playerCardView = CardView()
    private let pcCardView = CardView()
    private let stopwatchImageView = UIImageView(image: UIImage(systemName: "stopwatch"))
    private let timerLabel = UILabel()
    private let roundLabel = UILabel()

    init(playerName: String, side: PlayerSide) {
        self.gameManager = GameManager(playerName: playerName)
        self.playerSide = side
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupViews()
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
        navigationController?.interactivePopGestureRecognizer?.isEnabled = true
    }

    // MARK: - UI

    private func setupViews() {
        for label in [playerNameLabel, pcNameLabel] {
            label.font = .systemFont(ofSize: 17, weight: .regular)
            label.textAlignment = .center
        }
        for label in [playerScoreLabel, pcScoreLabel] {
            label.font = .systemFont(ofSize: 34, weight: .bold)
            label.textAlignment = .center
        }
        playerNameLabel.text = gameManager.playerName
        pcNameLabel.text = GameManager.pcName

        stopwatchImageView.tintColor = .label
        stopwatchImageView.contentMode = .scaleAspectFit
        stopwatchImageView.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 44, weight: .regular)

        timerLabel.font = .monospacedDigitSystemFont(ofSize: 40, weight: .bold)
        timerLabel.textAlignment = .center

        roundLabel.font = .systemFont(ofSize: 14)
        roundLabel.textColor = .secondaryLabel
        roundLabel.textAlignment = .center

        let allViews: [UIView] = [playerNameLabel, playerScoreLabel, pcNameLabel, pcScoreLabel,
                                  playerCardView, pcCardView, stopwatchImageView, timerLabel, roundLabel]
        for subview in allViews {
            subview.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(subview)
        }

        // The player's side comes from the location found on the menu page.
        let leftName = playerSide == .west ? playerNameLabel : pcNameLabel
        let leftScore = playerSide == .west ? playerScoreLabel : pcScoreLabel
        let leftCard = playerSide == .west ? playerCardView : pcCardView
        let rightName = playerSide == .west ? pcNameLabel : playerNameLabel
        let rightScore = playerSide == .west ? pcScoreLabel : playerScoreLabel
        let rightCard = playerSide == .west ? pcCardView : playerCardView

        let safe = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            // Timer in the middle
            stopwatchImageView.centerXAnchor.constraint(equalTo: safe.centerXAnchor),
            stopwatchImageView.bottomAnchor.constraint(equalTo: safe.centerYAnchor, constant: -4),
            timerLabel.centerXAnchor.constraint(equalTo: safe.centerXAnchor),
            timerLabel.topAnchor.constraint(equalTo: safe.centerYAnchor, constant: 4),
            roundLabel.centerXAnchor.constraint(equalTo: safe.centerXAnchor),
            roundLabel.bottomAnchor.constraint(equalTo: safe.bottomAnchor, constant: -8),

            // Cards on both sides of the timer
            leftCard.trailingAnchor.constraint(equalTo: safe.centerXAnchor, constant: -60),
            rightCard.leadingAnchor.constraint(equalTo: safe.centerXAnchor, constant: 60),
            leftCard.centerYAnchor.constraint(equalTo: safe.centerYAnchor, constant: 6),
            rightCard.centerYAnchor.constraint(equalTo: safe.centerYAnchor, constant: 6),
            leftCard.heightAnchor.constraint(equalTo: safe.heightAnchor, multiplier: 0.72),
            rightCard.heightAnchor.constraint(equalTo: leftCard.heightAnchor),
            leftCard.widthAnchor.constraint(equalTo: leftCard.heightAnchor, multiplier: 0.7),
            rightCard.widthAnchor.constraint(equalTo: leftCard.widthAnchor),

            // Names + scores in the top corners
            leftName.topAnchor.constraint(equalTo: safe.topAnchor, constant: 8),
            leftName.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: 24),
            leftScore.topAnchor.constraint(equalTo: leftName.bottomAnchor, constant: 2),
            leftScore.centerXAnchor.constraint(equalTo: leftName.centerXAnchor),

            rightName.topAnchor.constraint(equalTo: safe.topAnchor, constant: 8),
            rightName.trailingAnchor.constraint(equalTo: safe.trailingAnchor, constant: -24),
            rightScore.topAnchor.constraint(equalTo: rightName.bottomAnchor, constant: 2),
            rightScore.centerXAnchor.constraint(equalTo: rightName.centerXAnchor)
        ])
    }

    private func updateScores() {
        playerScoreLabel.text = "\(gameManager.playerScore)"
        pcScoreLabel.text = "\(gameManager.pcScore)"
        roundLabel.text = "Round \(gameManager.roundsPlayed) / \(GameManager.totalRounds)"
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
        playerCardView.flipToFace(round.playerCard)
        pcCardView.flipToFace(round.pcCard)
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
            playerCardView.flipToBack()
            pcCardView.flipToBack()
        }

        guard secondsLeft <= 0 else { return }

        if gameManager.isGameOver {
            finishGame()
        } else {
            startNextRound()
        }
    }

    private func finishGame() {
        stopTimer()
        let winner = gameManager.winner
        let resultVC = ResultViewController(winnerName: winner.name, score: winner.score)

        // Replace the game page with the result page, so "Back to menu" goes straight to the menu.
        guard let navigationController = navigationController else { return }
        var stack = navigationController.viewControllers
        stack.removeLast()
        stack.append(resultVC)
        navigationController.setViewControllers(stack, animated: true)
    }
}
