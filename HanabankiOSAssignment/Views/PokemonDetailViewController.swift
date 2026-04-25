//
//  PokemonDetailViewController.swift
//  HanabankiOSAssignment
//
//  Created by kawago on 23/04/26.
//

import UIKit
import SnapKit

final class PokemonDetailViewController: UIViewController {
    private let viewModel: PokemonDetailViewModelType
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let stackView = UIStackView()
    private let imageView = UIImageView()
    private let imageLoadingIndicator = UIActivityIndicatorView(style: .large)
    private let nameLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let detailsStackView = UIStackView()

    init(viewModel: PokemonDetailViewModelType) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        configureNavigationBar()
        setupView()
        bindViewModel()
        viewModel.loadData()
    }

    private func configureNavigationBar() {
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

        imageView.addSubview(imageLoadingIndicator)
        
        imageLoadingIndicator.hidesWhenStopped = true
        imageLoadingIndicator.color = .systemGray
        imageLoadingIndicator.startAnimating()
        
        imageLoadingIndicator.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }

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

    private func bindViewModel() {
        viewModel.onStateChange = { [weak self] state in
            self?.render(state)
        }

        viewModel.onImageLoaded = { [weak self] image in
            self?.imageLoadingIndicator.stopAnimating()
            
            guard let self = self else { return }
            let hasOriginalImage = self.imageView.image != nil
            self.imageView.image = image ?? UIImage(systemName: "photo")
            
            if !hasOriginalImage {
                self.imageView.alpha = 0
                UIView.animate(withDuration: 0.3) {
                    self.imageView.alpha = 1
                }
            }
        }
    }

    private func render(_ state: PokemonDetailState) {
        title = state.name
        nameLabel.text = state.name
        subtitleLabel.text = state.subtitle

        clearDetailRows()

        state.detailRows.forEach { row in
            let detailRow = DetailRowView(title: row.title, value: row.value)
            detailsStackView.addArrangedSubview(detailRow)
        }

        if let desc = state.description {
            let detailRow = DetailRowView(title: "Description", value: desc)
            detailsStackView.addArrangedSubview(detailRow)
        }

        if let errorMessage = state.errorMessage {
            let alert = UIAlertController(title: "Error", message: errorMessage, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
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
