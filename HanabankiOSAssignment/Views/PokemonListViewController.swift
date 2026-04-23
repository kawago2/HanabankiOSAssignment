//
//  PokemonListViewController.swift
//  HanabankiOSAssignment
//
//  Created by kawago on 23/04/26.
//

import UIKit
import SnapKit
import Combine

final class PokemonListViewController: UIViewController {
    private let viewModel: PokemonListViewModel

    private let searchBar = UISearchBar(frame: .zero)
    private let sortControl = UISegmentedControl(items: ["ASC", "DESC"])
    private let collectionView: UICollectionView
    private let statusView = StatusView()
    private let loadingIndicator = UIActivityIndicatorView(style: .large)
    private let pagingIndicator = UIActivityIndicatorView(style: .medium)
    private let headerStackView = UIStackView()

    private var searchWorkItem: DispatchWorkItem?
    private var displayedCardCount = 0
    private var cancellables = Set<AnyCancellable>()
    private let searchTextSubject = PassthroughSubject<String, Never>()

    init(viewModel: PokemonListViewModel = PokemonListViewModel()) {
        self.viewModel = viewModel

        let layout = UICollectionViewFlowLayout()
        layout.minimumLineSpacing = 16
        layout.minimumInteritemSpacing = 12
        layout.sectionInset = UIEdgeInsets(top: 12, left: 16, bottom: 16, right: 16)
        collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)

        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        configureNavigationBar()
        setupView()
        setupSearchBinding()
        bindViewModel()
        viewModel.loadInitialCards()
    }

    private func configureNavigationBar() {
        title = "Pokédex"
        navigationController?.navigationBar.prefersLargeTitles = true
        navigationItem.largeTitleDisplayMode = .always
    }

    private func setupView() {
        view.backgroundColor = .systemGroupedBackground

        headerStackView.axis = .vertical
        headerStackView.spacing = 12
        headerStackView.layoutMargins = UIEdgeInsets(top: 12, left: 16, bottom: 0, right: 16)
        headerStackView.isLayoutMarginsRelativeArrangement = true

        searchBar.placeholder = "Search card name (e.g. pikachu)"
        searchBar.searchBarStyle = .minimal
        searchBar.delegate = self
        searchBar.autocapitalizationType = .none
        searchBar.autocorrectionType = .no
        searchBar.returnKeyType = .search

        sortControl.selectedSegmentIndex = 0
        sortControl.addTarget(self, action: #selector(sortOrderChanged), for: .valueChanged)

        headerStackView.addArrangedSubview(searchBar)
        headerStackView.addArrangedSubview(sortControl)
        view.addSubview(headerStackView)

        collectionView.backgroundColor = .clear
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.alwaysBounceVertical = true
        collectionView.register(PokemonCardCell.self, forCellWithReuseIdentifier: PokemonCardCell.reuseIdentifier)
        view.addSubview(collectionView)

        statusView.isHidden = true
        view.addSubview(statusView)

        loadingIndicator.hidesWhenStopped = true
        view.addSubview(loadingIndicator)

        pagingIndicator.hidesWhenStopped = true
        view.addSubview(pagingIndicator)

        headerStackView.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide)
            make.leading.trailing.equalToSuperview()
        }

        collectionView.snp.makeConstraints { make in
            make.top.equalTo(headerStackView.snp.bottom).offset(12)
            make.leading.trailing.bottom.equalTo(view.safeAreaLayoutGuide)
        }

        statusView.snp.makeConstraints { make in
            make.center.equalTo(collectionView)
            make.leading.trailing.equalToSuperview().inset(24)
        }

        loadingIndicator.snp.makeConstraints { make in
            make.center.equalTo(collectionView)
        }

        pagingIndicator.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.bottom.equalTo(view.safeAreaLayoutGuide).inset(12)
        }
    }

    private func bindViewModel() {
        viewModel.onStateChange = { [weak self] state in
            self?.render(state)
        }

        viewModel.onError = { [weak self] message in
            self?.presentError(message)
        }
    }
    
    private func setupSearchBinding() {
        searchTextSubject
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .removeDuplicates()
            .filter { $0.count >= 2 || $0.isEmpty }
            .debounce(for: .milliseconds(800), scheduler: RunLoop.main)
            .sink { [weak self] text in
                guard let self else { return }
                self.viewModel.updateQuery(text)
            }
            .store(in: &cancellables)
    }

    private func render(_ state: PokemonListViewModel.State) {
        if state.isInitialLoading {
            loadingIndicator.startAnimating()
        } else {
            loadingIndicator.stopAnimating()
        }

        if state.isLoadingMore {
            pagingIndicator.startAnimating()
        } else {
            pagingIndicator.stopAnimating()
        }

        if let errorMessage = state.errorMessage {
            statusView.isHidden = false
            collectionView.isHidden = true
            statusView.configure(
                title: "Something went wrong",
                subtitle: errorMessage,
                buttonTitle: "Retry",
                action: { [weak self] in
                    self?.viewModel.retry()
                }
            )
        } else if let emptyMessage = state.emptyMessage {
            statusView.isHidden = false
            collectionView.isHidden = true
            statusView.configure(
                title: "No Results",
                subtitle: emptyMessage,
                buttonTitle: nil,
                action: nil
            )
        } else {
            statusView.isHidden = true
            collectionView.isHidden = false
        }

        if state.cards.count > displayedCardCount && displayedCardCount > 0 {
            let startIndex = displayedCardCount
            displayedCardCount = state.cards.count
            let indexPaths = (startIndex..<state.cards.count).map { IndexPath(item: $0, section: 0) }
            collectionView.performBatchUpdates {
                collectionView.insertItems(at: indexPaths)
            }
        } else {
            displayedCardCount = state.cards.count
            collectionView.reloadData()
        }
    }

    private func presentError(_ message: String) {
        let alert = UIAlertController(title: "Network Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    @objc private func sortOrderChanged() {
        let order: PokemonSortOrder = sortControl.selectedSegmentIndex == 1 ? .desc : .asc
        viewModel.updateSortOrder(order)
    }
}

extension PokemonListViewController: UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        searchTextSubject.send(searchText)
    }

    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchTextSubject.send(searchBar.text ?? "")
        searchBar.resignFirstResponder()
    }
}

extension PokemonListViewController: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        viewModel.cardCount
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: PokemonCardCell.reuseIdentifier, for: indexPath) as? PokemonCardCell else {
            return UICollectionViewCell()
        }

        cell.configure(with: viewModel.card(at: indexPath.item))
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let detailViewController = PokemonDetailViewController(
            card: viewModel.card(at: indexPath.item),
        )
        navigationController?.pushViewController(detailViewController, animated: true)
    }

    func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
        if indexPath.item == viewModel.cardCount - 1 {
            viewModel.loadNextPageIfNeeded()
        }
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let columns: CGFloat = traitCollection.horizontalSizeClass == .regular ? 3 : 2
        let spacing: CGFloat = 12
        let insets: CGFloat = 32
        let width = floor((collectionView.bounds.width - insets - spacing * (columns - 1)) / columns)
        return CGSize(width: width, height: width * 1.12 + 52)
    }
}


