//
//  PokemonDetailViewController.swift
//  HanabankiOSAssignment
//
//  Created by kawago on 23/04/26.
//

import UIKit
import SnapKit

final class PokemonDetailViewController: UIViewController {
    private let service: PokemonServiceType
    private var card: PokemonCard
    private var detail: PokemonDetail?
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let stackView = UIStackView()
    private var skeletonViews: [UIView] = []
    private let imageView = UIImageView()
    private let nameLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let detailsStackView = UIStackView()

    private var imageTask: Cancellable?

    init(card: PokemonCard, service: PokemonServiceType = PokemonAPIService()) {
        self.card = card
        self.service = service
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        imageTask?.cancel()
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        configureNavigationBar()
        setupView()
        populate()
        fetchCardDetail()
    }

    private func configureNavigationBar() {
        title = card.name
        navigationItem.largeTitleDisplayMode = .never
    }

    private func setupView() {
        view.backgroundColor = .systemBackground

        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        contentView.addSubview(stackView)

        scrollView.snp.makeConstraints { make in
            make.edges.equalTo(view.safeAreaLayoutGuide)
        }

        contentView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.width.equalToSuperview()
        }

        stackView.axis = .vertical
        stackView.spacing = 20
        stackView.layoutMargins = UIEdgeInsets(top: 20, left: 20, bottom: 30, right: 20)
        stackView.isLayoutMarginsRelativeArrangement = true

        stackView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.width.equalToSuperview()
        }

        setupHeader()
        setupDetailStack()
    }

    private func setupHeader() {
        imageView.contentMode = .scaleAspectFit
        imageView.backgroundColor = .secondarySystemBackground
        imageView.layer.cornerRadius = 20
        imageView.clipsToBounds = true

        nameLabel.font = .systemFont(ofSize: 26, weight: .bold)
        nameLabel.numberOfLines = 0

        subtitleLabel.font = .systemFont(ofSize: 14, weight: .medium)
        subtitleLabel.textColor = .secondaryLabel
        subtitleLabel.numberOfLines = 0

        stackView.addArrangedSubview(imageView)
        stackView.addArrangedSubview(nameLabel)
        stackView.addArrangedSubview(subtitleLabel)

        imageView.snp.makeConstraints { make in
            make.height.equalTo(imageView.snp.width).multipliedBy(1.3)
        }
    }

    private func setupDetailStack() {
        detailsStackView.axis = .vertical
        detailsStackView.spacing = 12

        stackView.addArrangedSubview(detailsStackView)
    }

    private func populate() {
        clearDetailRows()

        nameLabel.text = detail?.name ?? card.name
        subtitleLabel.text = detail?.category ?? ""

        loadImage()

        guard let detail = detail else { return }

        let rows: [(String, String?)] = [
            ("Types", detail.types.joined(separator: ", ")),
            ("Evolves From", detail.evolveFrom),
            ("HP", "\(detail.hp)"),
            ("Weaknesses", detail.weaknesses.map { "\($0.type) \($0.value)" }.joined(separator: ", ")),
            ("Attacks", detail.attacks.map { "\($0.name) (\($0.damage))" }.joined(separator: "\n")),
            ("Rarity", detail.rarity),
            ("Artist", detail.illustrator)
        ]

        rows.compactMap { title, value in
            guard let value, !value.isEmpty else { return nil }
            return DetailRowView(title: title, value: value)
        }
        .forEach { detailsStackView.addArrangedSubview($0) }

        if !detail.description.isEmpty {
            detailsStackView.addArrangedSubview(
                DetailRowView(title: "Description", value: detail.description)
            )
        }
    }

    private func loadImage() {
        imageTask?.cancel()

        let urlString = (detail?.imageURL ?? card.imageURL) + "/high.webp"

        guard let url = URL(string: urlString) else {
            imageView.image = UIImage(systemName: "photo")
            return
        }

        imageTask = ImageLoader.shared.loadImage(from: url) { [weak self] image in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.imageView.image = image ?? UIImage(systemName: "photo")
            }
        }
    }

    private func fetchCardDetail() {
        service.fetchCardDetail(id: card.id) { [weak self] result in
            guard let self = self else { return }

            DispatchQueue.main.async {
                switch result {
                case .success(let detail):
                    self.detail = detail
                    self.title = detail.name
                    self.populate()

                case .failure:
                    break
                }
            }
        }
    }

    private func clearDetailRows() {
        detailsStackView.arrangedSubviews.forEach {
            detailsStackView.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }
    }
}

final class DetailRowView: UIView {
    private let titleLabel = UILabel()
    private let valueLabel = UILabel()

    init(title: String, value: String) {
        super.init(frame: .zero)
        setupView(title: title, value: value)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupView(title: String, value: String) {
        backgroundColor = .secondarySystemBackground
        layer.cornerRadius = 14

        titleLabel.text = title.uppercased()
        titleLabel.font = .systemFont(ofSize: 11, weight: .semibold)
        titleLabel.textColor = .secondaryLabel

        valueLabel.text = value
        valueLabel.font = .systemFont(ofSize: 15, weight: .medium)
        valueLabel.numberOfLines = 0

        let stack = UIStackView(arrangedSubviews: [titleLabel, valueLabel])
        stack.axis = .vertical
        stack.spacing = 6
        stack.alignment = .fill
        
        addSubview(stack)

        stack.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(14)
        }
    }
}
