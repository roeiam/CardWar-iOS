//
//  ResultViewController.swift
//  CardWar
//
//  Page 3 (Main.storyboard): the winner and the score.
//  "BACK TO MENU" is an unwind segue (defined in the storyboard) back to the menu.
//

import UIKit

class ResultViewController: UIViewController {

    @IBOutlet weak var winnerLabel: UILabel!
    @IBOutlet weak var scoreLabel: UILabel!

    // Set by GameViewController in prepare(for:sender:)
    var winnerName = ""
    var score = 0

    override func viewDidLoad() {
        super.viewDidLoad()
        winnerLabel.text = "Winner: \(winnerName)"
        scoreLabel.text = "score: \(score)"
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        navigationController?.interactivePopGestureRecognizer?.isEnabled = false
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.interactivePopGestureRecognizer?.isEnabled = true
    }
}
