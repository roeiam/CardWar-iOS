//
//  MenuViewController.swift
//  CardWar
//
//  Page 1: player name + location (East / West side) + START button.
//

import UIKit

final class MenuViewController: UIViewController {

    private let locationManager = LocationManager()

    private let insertNameButton = UIButton(type: .system)
    private let helloLabel = UILabel()
    private let statusLabel = UILabel()
    private let startButton = UIButton(type: .system)
    private let westView = HalfGlobeView(side: .west)
    private let eastView = HalfGlobeView(side: .east)

    private var playerSide: PlayerSide?
    private var locationPermissionDenied = false

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupViews()
        updateNameUI()

        locationManager.delegate = self
        startLocationSample()

        // Sample the location again every time the app is opened.
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(appWillEnterForeground),
                                               name: UIApplication.willEnterForegroundNotification,
                                               object: nil)
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    // MARK: - UI

    private func setupViews() {
        insertNameButton.setTitle("Insert name", for: .normal)
        insertNameButton.titleLabel?.font = .systemFont(ofSize: 18)
        insertNameButton.addTarget(self, action: #selector(insertNameTapped), for: .touchUpInside)

        helloLabel.font = .systemFont(ofSize: 32, weight: .regular)
        helloLabel.textAlignment = .center

        statusLabel.font = .systemFont(ofSize: 15)
        statusLabel.textColor = .secondaryLabel
        statusLabel.textAlignment = .center
        statusLabel.numberOfLines = 2

        startButton.setTitle("START", for: .normal)
        startButton.titleLabel?.font = .systemFont(ofSize: 20, weight: .medium)
        startButton.setTitleColor(.white, for: .normal)
        startButton.backgroundColor = UIColor(red: 0.27, green: 0.45, blue: 0.77, alpha: 1)
        startButton.layer.cornerRadius = 10
        startButton.addTarget(self, action: #selector(startTapped), for: .touchUpInside)

        let allViews: [UIView] = [insertNameButton, helloLabel, statusLabel, startButton, westView, eastView]
        for subview in allViews {
            subview.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(subview)
        }

        let safe = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            insertNameButton.topAnchor.constraint(equalTo: safe.topAnchor, constant: 16),
            insertNameButton.centerXAnchor.constraint(equalTo: safe.centerXAnchor),

            helloLabel.topAnchor.constraint(equalTo: insertNameButton.bottomAnchor, constant: 8),
            helloLabel.centerXAnchor.constraint(equalTo: safe.centerXAnchor),

            statusLabel.centerXAnchor.constraint(equalTo: safe.centerXAnchor),
            statusLabel.centerYAnchor.constraint(equalTo: safe.centerYAnchor, constant: 10),
            statusLabel.widthAnchor.constraint(lessThanOrEqualTo: safe.widthAnchor, multiplier: 0.45),

            startButton.bottomAnchor.constraint(equalTo: safe.bottomAnchor, constant: -20),
            startButton.centerXAnchor.constraint(equalTo: safe.centerXAnchor),
            startButton.widthAnchor.constraint(equalToConstant: 170),
            startButton.heightAnchor.constraint(equalToConstant: 54),

            westView.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: 40),
            westView.centerYAnchor.constraint(equalTo: safe.centerYAnchor, constant: 10),

            eastView.trailingAnchor.constraint(equalTo: safe.trailingAnchor, constant: -40),
            eastView.centerYAnchor.constraint(equalTo: safe.centerYAnchor, constant: 10)
        ])
    }

    /// First time: show the "Insert name" button. After that: show the name instead of the button.
    private func updateNameUI() {
        if let name = NameStorage.name {
            insertNameButton.isHidden = true
            helloLabel.text = "Hi \(name)"
        } else {
            insertNameButton.isHidden = false
            helloLabel.text = nil
        }
        updateStartButton()
    }

    private func updateSideUI() {
        westView.setSelected(playerSide.map { $0 == .west })
        eastView.setSelected(playerSide.map { $0 == .east })
        updateStartButton()
    }

    /// The game can't start without a name and a location.
    private func updateStartButton() {
        let ready = NameStorage.name != nil && playerSide != nil
        startButton.isHidden = !ready

        if locationPermissionDenied {
            statusLabel.text = "Location permission is required.\nEnable it in Settings."
        } else if playerSide == nil {
            statusLabel.text = "Waiting for location..."
        } else if NameStorage.name == nil {
            statusLabel.text = "Please insert your name"
        } else {
            statusLabel.text = nil
        }
    }

    // MARK: - Location

    private func startLocationSample() {
        playerSide = nil
        locationPermissionDenied = false
        updateSideUI()
        locationManager.sampleLocation()
    }

    @objc private func appWillEnterForeground() {
        // Only re-sample while the menu is the screen on top.
        guard navigationController?.topViewController === self else { return }
        startLocationSample()
    }

    // MARK: - Actions

    @objc private func insertNameTapped() {
        let alert = UIAlertController(title: "Insert name", message: nil, preferredStyle: .alert)
        alert.addTextField { textField in
            textField.placeholder = "Your name"
            textField.autocapitalizationType = .words
        }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Save", style: .default) { [weak self, weak alert] _ in
            let name = alert?.textFields?.first?.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            guard !name.isEmpty else { return }
            NameStorage.name = name
            self?.updateNameUI()
        })
        present(alert, animated: true)
    }

    @objc private func startTapped() {
        guard let name = NameStorage.name, let side = playerSide else { return }
        let gameVC = GameViewController(playerName: name, side: side)
        navigationController?.pushViewController(gameVC, animated: true)
    }
}

// MARK: - LocationManagerDelegate
extension MenuViewController: LocationManagerDelegate {

    func locationManager(_ manager: LocationManager, didFind side: PlayerSide) {
        DispatchQueue.main.async {
            self.playerSide = side
            self.locationPermissionDenied = false
            self.updateSideUI()
        }
    }

    func locationManagerPermissionDenied(_ manager: LocationManager) {
        DispatchQueue.main.async {
            self.playerSide = nil
            self.locationPermissionDenied = true
            self.updateSideUI()
        }
    }
}
