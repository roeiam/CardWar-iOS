//
//  HalfGlobeView.swift
//  CardWar
//

import UIKit

/// Shows half of a globe (left half for West, right half for East) with a title under it.
final class HalfGlobeView: UIView {

    private let side: PlayerSide
    private let clipView = UIView()
    private let globeImageView = UIImageView()
    private let titleLabel = UILabel()

    private let globeSize: CGFloat = 150

    init(side: PlayerSide) {
        self.side = side
        super.init(frame: .zero)
        setupViews()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupViews() {
        // Real Earth images (Assets): the West one shows the Americas, the East one shows Africa / Asia.
        globeImageView.image = UIImage(named: side == .west ? "GlobeWest" : "GlobeEast")
        globeImageView.contentMode = .scaleAspectFit

        clipView.clipsToBounds = true

        titleLabel.text = side.title
        titleLabel.font = .systemFont(ofSize: 16, weight: .regular)
        titleLabel.textAlignment = .center

        for view in [clipView, titleLabel] as [UIView] {
            view.translatesAutoresizingMaskIntoConstraints = false
            addSubview(view)
        }
        globeImageView.translatesAutoresizingMaskIntoConstraints = false
        clipView.addSubview(globeImageView)

        // West shows the left half of the globe, East shows the right half.
        let globeHorizontal = side == .west
            ? globeImageView.leadingAnchor.constraint(equalTo: clipView.leadingAnchor)
            : globeImageView.trailingAnchor.constraint(equalTo: clipView.trailingAnchor)

        NSLayoutConstraint.activate([
            clipView.topAnchor.constraint(equalTo: topAnchor),
            clipView.centerXAnchor.constraint(equalTo: centerXAnchor),
            clipView.widthAnchor.constraint(equalToConstant: globeSize / 2),
            clipView.heightAnchor.constraint(equalToConstant: globeSize),

            globeImageView.widthAnchor.constraint(equalToConstant: globeSize),
            globeImageView.heightAnchor.constraint(equalToConstant: globeSize),
            globeImageView.centerYAnchor.constraint(equalTo: clipView.centerYAnchor),
            globeHorizontal,

            titleLabel.topAnchor.constraint(equalTo: clipView.bottomAnchor, constant: 12),
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor),
            titleLabel.trailingAnchor.constraint(equalTo: trailingAnchor),
            titleLabel.bottomAnchor.constraint(equalTo: bottomAnchor),
            widthAnchor.constraint(greaterThanOrEqualToConstant: globeSize / 2)
        ])
    }

    /// Highlights the side the player got, and fades the other side.
    func setSelected(_ selected: Bool?) {
        guard let selected = selected else {
            // Location not known yet
            alpha = 1
            titleLabel.text = side.title
            titleLabel.font = .systemFont(ofSize: 16, weight: .regular)
            return
        }
        alpha = selected ? 1 : 0.25
        titleLabel.text = selected ? "\(side.title) (You)" : side.title
        titleLabel.font = .systemFont(ofSize: 16, weight: selected ? .bold : .regular)
    }
}
