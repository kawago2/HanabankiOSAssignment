//
//  PokemonCardCell.swift
//  HanabankiOSAssignment
//
//  Created by kawago on 23/04/26.
//

import UIKit
import SnapKit

final class PokemonCardCell: UICollectionViewCell {
    static let reuseIdentifier = "PokemonCardCell"

    private let containerView = UIView()
    private let cardImageView = UIImageView()
    private let gradientView = UIView()
    private let titleLabel = UILabel()
    private let loadingIndicator = UIActivityIndicatorView(style: .medium)

    private var imageTask: Cancellable?

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        imageTask?.cancel()
        imageTask = nil
        cardImageView.image = nil
        titleLabel.text = nil
        loadingIndicator.stopAnimating()
    }

    override var isHighlighted: Bool {
        didSet {
            UIView.animate(withDuration: 0.2) {
                self.containerView.transform = self.isHighlighted ? CGAffineTransform(scaleX: 0.96, y: 0.96) : .identity
                self.containerView.alpha = self.isHighlighted ? 0.85 : 1
            }
        }
    }

    func configure(with item: PokemonCardItemViewData, imageLoader: ImageLoading) {
        titleLabel.text = item.name

        guard let url = item.imageURL else {
            cardImageView.image = UIImage(systemName: "photo")
            cardImageView.contentMode = .scaleAspectFit
            return
        }

        loadingIndicator.startAnimating()
        imageTask = imageLoader.loadImage(from: url) { [weak self] image in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.loadingIndicator.stopAnimating()
                
                let isNewImage = self.cardImageView.image == nil
                self.cardImageView.contentMode = .scaleAspectFill
                self.cardImageView.image = image
                
                if isNewImage {
                    self.cardImageView.alpha = 0
                    UIView.animate(withDuration: 0.25) {
                        self.cardImageView.alpha = 1
                    }
                }
            }
        }
    }

    private func setupView() {
        backgroundColor = .clear

        containerView.backgroundColor = .secondarySystemBackground
        containerView.layer.cornerRadius = 20
        containerView.layer.cornerCurve = .continuous

        containerView.layer.shadowColor = UIColor.black.cgColor
        containerView.layer.shadowOpacity = 0.08
        containerView.layer.shadowRadius = 10
        containerView.layer.shadowOffset = CGSize(width: 0, height: 4)

        cardImageView.contentMode = .scaleAspectFill
        cardImageView.clipsToBounds = true
        cardImageView.layer.cornerRadius = 20
        cardImageView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]

        gradientView.layer.cornerRadius = 20
        gradientView.layer.maskedCorners = [.layerMinXMaxYCorner, .layerMaxXMaxYCorner]

        let gradient = CAGradientLayer()
        gradient.colors = [
            UIColor.clear.cgColor,
            UIColor.black.withAlphaComponent(0.7).cgColor
        ]
        gradient.locations = [0.0, 1.0]
        gradientView.layer.addSublayer(gradient)

        titleLabel.font = .systemFont(ofSize: 15, weight: .semibold)
        titleLabel.textColor = .white
        titleLabel.numberOfLines = 2

        contentView.addSubview(containerView)
        containerView.addSubview(cardImageView)
        containerView.addSubview(gradientView)
        containerView.addSubview(titleLabel)
        
        loadingIndicator.hidesWhenStopped = true
        loadingIndicator.color = .systemGray
        containerView.addSubview(loadingIndicator)

        containerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        cardImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        gradientView.snp.makeConstraints { make in
            make.leading.trailing.bottom.equalToSuperview()
            make.height.equalTo(60)
        }

        titleLabel.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(12)
            make.bottom.equalToSuperview().inset(10)
        }

        loadingIndicator.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }

        gradientView.layoutIfNeeded()
        if let gradient = gradientView.layer.sublayers?.first as? CAGradientLayer {
            gradient.frame = gradientView.bounds
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        if let gradient = gradientView.layer.sublayers?.first as? CAGradientLayer {
            gradient.frame = gradientView.bounds
        }
    }
}
