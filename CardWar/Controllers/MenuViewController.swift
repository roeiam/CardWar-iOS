//
//  MenuViewController.swift
//  CardWar
//
//  Page 1 (Main.storyboard): player name + location (East / West side) + START button.
//

import UIKit

class MenuViewController: UIViewController {

    // MARK: - Outlets
    @IBOutlet weak var insertNameButton: UIButton!
    @IBOutlet weak var helloLabel: UILabel!
    @IBOutlet weak var statusLabel: UILabel!
    @IBOutlet weak var startButton: UIButton!
    @IBOutlet weak var westImageView: UIImageView!
    @IBOutlet weak var westLabel: UILabel!
    @IBOutlet weak var eastImageView: UIImageView!
    @IBOutlet weak var eastLabel: UILabel!

    private let locationManager = LocationManager()
    private var playerSide: PlayerSide?
    private var locationPermissionDenied = false

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        locationManager.delegate = self
        updateNameUI()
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

    /// First time: show the "Insert name" button. After that: show the name instead of the button.
    private func updateNameUI() {
        if let name = NameStorage.name {
            insertNameButton.isHidden = true
            helloLabel.isHidden = false
            helloLabel.text = "Hi \(name)"
        } else {
            insertNameButton.isHidden = false
            helloLabel.isHidden = true
        }
        updateStartButton()
    }

    /// Highlights the side the player got and fades the other side.
    private func updateSideUI() {
        setSide(imageView: westImageView, label: westLabel, side: .west)
        setSide(imageView: eastImageView, label: eastLabel, side: .east)
        updateStartButton()
    }

    private func setSide(imageView: UIImageView, label: UILabel, side: PlayerSide) {
        guard let playerSide = playerSide else {
            imageView.alpha = 1
            label.alpha = 1
            label.text = side.title
            label.font = .systemFont(ofSize: 16)
            return
        }
        let selected = playerSide == side
        imageView.alpha = selected ? 1 : 0.25
        label.alpha = selected ? 1 : 0.4
        label.text = selected ? "\(side.title) (You)" : side.title
        label.font = .systemFont(ofSize: 16, weight: selected ? .bold : .regular)
    }

    /// The game can't start without a name and a location.
    private func updateStartButton() {
        startButton.isHidden = !(NameStorage.name != nil && playerSide != nil)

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

    @IBAction func insertNameTapped(_ sender: UIButton) {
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

    @IBAction func startTapped(_ sender: UIButton) {
        guard NameStorage.name != nil, playerSide != nil else { return }
        performSegue(withIdentifier: "showGame", sender: self)
    }

    // MARK: - Navigation

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "showGame",
           let gameVC = segue.destination as? GameViewController,
           let name = NameStorage.name,
           let side = playerSide {
            gameVC.playerName = name
            gameVC.playerSide = side
        }
    }

    /// Unwind segue target - the "BACK TO MENU" button on the result page comes back here.
    @IBAction func unwindToMenu(_ segue: UIStoryboardSegue) {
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
