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
    private let viewModel: PokemonListViewModelType
    private let imageLoader: ImageLoading

    private let searchBar = UISearchBar(frame: .zero)
    private let collectionView: UICollectionView
    private let statusView = StatusView()
    private let loadingIndicator = UIActivityIndicatorView(style: .large)
    private let pagingIndicator = UIActivityIndicatorView(style: .medium)
    private let headerStackView = UIStackView()

    private var displayedCardCount = 0
    private var cancellables = Set<AnyCancellable>()
    private let searchTextSubject = PassthroughSubject<String, Never>()

    init(
        viewModel: PokemonListViewModelType,
        imageLoader: ImageLoading
    ) {
        self.viewModel = viewModel
        self.imageLoader = imageLoader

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
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        view.endEditing(true)
    }

    private func configureNavigationBar() {
        title = "Pokédex"
        navigationController?.navigationBar.prefersLargeTitles = true
        navigationItem.largeTitleDisplayMode = .always
        
        let filterImage = UIImage(systemName: "line.3.horizontal.decrease.circle")
        let filterButton = UIBarButtonItem(image: filterImage, style: .plain, target: self, action: #selector(didTapFilter))
        
        let sortImage = UIImage(systemName: "arrow.up.arrow.down.circle")
        
        let noneAction = UIAction(title: "Default Off", image: UIImage(systemName: "minus.circle")) { [weak self] _ in
            self?.viewModel.updateSortOrder(nil)
        }
        let ascAction = UIAction(title: "A-Z", image: UIImage(systemName: "arrow.down")) { [weak self] _ in
            self?.viewModel.updateSortOrder(.asc)
        }
        let descAction = UIAction(title: "Z-A", image: UIImage(systemName: "arrow.up")) { [weak self] _ in
            self?.viewModel.updateSortOrder(.desc)
        }
        
        let sortMenu = UIMenu(title: "Sort Order", children: [noneAction, ascAction, descAction])
        let sortButton = UIBarButtonItem(image: sortImage, menu: sortMenu)
        
        navigationItem.rightBarButtonItems = [filterButton, sortButton]
    }
    
    @objc private func didTapFilter() {
        let filterVC = FilterViewController(currentFilter: viewModel.currentFilter) { [weak self] newFilter in
            self?.viewModel.applyFilter(newFilter)
        }
        filterVC.modalPresentationStyle = .formSheet
        present(filterVC, animated: true)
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

        headerStackView.addArrangedSubview(searchBar)
        view.addSubview(headerStackView)

        collectionView.backgroundColor = .clear
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.alwaysBounceVertical = true
        collectionView.keyboardDismissMode = .onDrag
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

        viewModel.navigateToDetail = { [weak self] detailViewModel in
            let detailViewController = PokemonDetailViewController(viewModel: detailViewModel)
            self?.navigationController?.pushViewController(detailViewController, animated: true)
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

    private func render(_ state: PokemonListState) {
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

        let item = viewModel.cardItem(at: indexPath.item)
        cell.configure(with: item, imageLoader: imageLoader)
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        viewModel.didSelectCard(at: indexPath.item)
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


