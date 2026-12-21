//
//  ResultViewController.swift
//  CardWar
//
//  Page 3: summary - the winner and the score, and a button back to the menu.
//

import UIKit

final class ResultViewController: UIViewController {

    private let winnerName: String
    private let score: Int

    private let trophyImageView = UIImageView(image: UIImage(systemName: "trophy.fill"))
    private let winnerLabel = UILabel()
    private let scoreLabel = UILabel()
    private let backButton = UIButton(type: .system)

    init(winnerName: String, score: Int) {
        self.winnerName = winnerName
        self.score = score
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        navigationItem.hidesBackButton = true
        setupViews()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        navigationController?.interactivePopGestureRecognizer?.isEnabled = false
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.interactivePopGestureRecognizer?.isEnabled = true
    }

    private func setupViews() {
        trophyImageView.tintColor = .systemYellow
        trophyImageView.contentMode = .scaleAspectFit
        trophyImageView.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 54)

        winnerLabel.text = "Winner: \(winnerName)"
        winnerLabel.font = .systemFont(ofSize: 40, weight: .bold)
        winnerLabel.textAlignment = .center

        scoreLabel.text = "score: \(score)"
        scoreLabel.font = .systemFont(ofSize: 30, weight: .regular)
        scoreLabel.textAlignment = .center

        backButton.setTitle("BACK TO MENU", for: .normal)
        backButton.titleLabel?.font = .systemFont(ofSize: 20, weight: .medium)
        backButton.setTitleColor(.white, for: .normal)
        backButton.backgroundColor = UIColor(red: 0.27, green: 0.45, blue: 0.77, alpha: 1)
        backButton.layer.cornerRadius = 10
        backButton.addTarget(self, action: #selector(backToMenuTapped), for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [trophyImageView, winnerLabel, scoreLabel])
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 10

        for subview in [stack, backButton] as [UIView] {
            subview.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(subview)
        }

        let safe = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: safe.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: safe.centerYAnchor, constant: -30),

            backButton.bottomAnchor.constraint(equalTo: safe.bottomAnchor, constant: -20),
            backButton.centerXAnchor.constraint(equalTo: safe.centerXAnchor),
            backButton.widthAnchor.constraint(equalToConstant: 220),
            backButton.heightAnchor.constraint(equalToConstant: 54)
        ])
    }

    @objc private func backToMenuTapped() {
        navigationController?.popToRootViewController(animated: true)
    }
}
