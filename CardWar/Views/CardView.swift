//
//  CardView.swift
//  CardWar
//

import UIKit

/// A playing card that can show its face or its back, with a flip animation.
final class CardView: UIView {

    private let backView = CardBackView()
    private let faceView = UIView()

    private let topRankLabel = UILabel()
    private let centerSuitLabel = UILabel()
    private let bottomRankLabel = UILabel()

    private(set) var isFaceUp = false

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupViews()
    }

    private func setupViews() {
        layer.cornerRadius = 12
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.2
        layer.shadowRadius = 6
        layer.shadowOffset = CGSize(width: 0, height: 3)

        for view in [faceView, backView] as [UIView] {
            view.translatesAutoresizingMaskIntoConstraints = false
            view.layer.cornerRadius = 12
            view.clipsToBounds = true
            addSubview(view)
            NSLayoutConstraint.activate([
                view.topAnchor.constraint(equalTo: topAnchor),
                view.bottomAnchor.constraint(equalTo: bottomAnchor),
                view.leadingAnchor.constraint(equalTo: leadingAnchor),
                view.trailingAnchor.constraint(equalTo: trailingAnchor)
            ])
        }

        faceView.backgroundColor = .white
        faceView.layer.borderWidth = 1
        faceView.layer.borderColor = UIColor.systemGray4.cgColor

        topRankLabel.font = .systemFont(ofSize: 22, weight: .bold)
        topRankLabel.numberOfLines = 2
        topRankLabel.textAlignment = .center

        bottomRankLabel.font = .systemFont(ofSize: 22, weight: .bold)
        bottomRankLabel.numberOfLines = 2
        bottomRankLabel.textAlignment = .center
        bottomRankLabel.transform = CGAffineTransform(rotationAngle: .pi)

        centerSuitLabel.font = .systemFont(ofSize: 72)
        centerSuitLabel.textAlignment = .center
        centerSuitLabel.adjustsFontSizeToFitWidth = true

        for label in [topRankLabel, centerSuitLabel, bottomRankLabel] {
            label.translatesAutoresizingMaskIntoConstraints = false
            faceView.addSubview(label)
        }

        NSLayoutConstraint.activate([
            topRankLabel.topAnchor.constraint(equalTo: faceView.topAnchor, constant: 8),
            topRankLabel.leadingAnchor.constraint(equalTo: faceView.leadingAnchor, constant: 10),

            bottomRankLabel.bottomAnchor.constraint(equalTo: faceView.bottomAnchor, constant: -8),
            bottomRankLabel.trailingAnchor.constraint(equalTo: faceView.trailingAnchor, constant: -10),

            centerSuitLabel.centerXAnchor.constraint(equalTo: faceView.centerXAnchor),
            centerSuitLabel.centerYAnchor.constraint(equalTo: faceView.centerYAnchor),
            centerSuitLabel.widthAnchor.constraint(lessThanOrEqualTo: faceView.widthAnchor, multiplier: 0.8)
        ])

        showBack()
    }

    /// Shows the card face with a flip animation.
    func flipToFace(_ card: Card) {
        let text = "\(card.rankText)\n\(card.suit.symbol)"
        topRankLabel.text = text
        bottomRankLabel.text = text
        centerSuitLabel.text = card.suit.symbol
        for label in [topRankLabel, centerSuitLabel, bottomRankLabel] {
            label.textColor = card.suit.color
        }

        isFaceUp = true
        flip(from: backView, to: faceView, options: .transitionFlipFromLeft)
    }

    /// Turns the card back over with a flip animation.
    func flipToBack() {
        guard isFaceUp else { return }
        isFaceUp = false
        flip(from: faceView, to: backView, options: .transitionFlipFromRight)
    }

    private func showBack() {
        faceView.isHidden = true
        backView.isHidden = false
    }

    private func flip(from: UIView, to: UIView, options: UIView.AnimationOptions) {
        UIView.transition(from: from,
                          to: to,
                          duration: 0.45,
                          options: [options, .showHideTransitionViews],
                          completion: nil)
    }
}

/// The back side of a card: diagonal red stripes, drawn in code.
final class CardBackView: UIView {

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = UIColor(red: 0.90, green: 0.93, blue: 0.96, alpha: 1)
        contentMode = .redraw
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        contentMode = .redraw
    }

    override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else { return }

        let inset = rect.insetBy(dx: 10, dy: 10)
        context.setStrokeColor(UIColor.systemRed.withAlphaComponent(0.75).cgColor)
        context.setLineWidth(5)
        context.stroke(inset)

        context.saveGState()
        context.clip(to: inset)
        context.setLineWidth(9)
        context.setStrokeColor(UIColor.systemRed.withAlphaComponent(0.45).cgColor)

        let step: CGFloat = 26
        var x = inset.minX - inset.height
        while x < inset.maxX {
            context.move(to: CGPoint(x: x, y: inset.maxY))
            context.addLine(to: CGPoint(x: x + inset.height, y: inset.minY))
            x += step
        }
        context.strokePath()
        context.restoreGState()
    }
}
