//
//  PokemonListViewModel.swift
//  HanabankiOSAssignment
//
//  Created by kawago on 23/04/26.
//

import Foundation

struct PokemonListState {
    let cards: [PokemonCard]
    let isInitialLoading: Bool
    let isLoadingMore: Bool
    let canLoadMore: Bool
    let emptyMessage: String?
    let errorMessage: String?
}

protocol PokemonListViewModelType: AnyObject {
    var onStateChange: ((PokemonListState) -> Void)? { get set }
    var onError: ((String) -> Void)? { get set }
    var navigateToDetail: ((PokemonDetailViewModelType) -> Void)? { get set }
    
    var cardCount: Int { get }
    var currentFilter: PokemonFilter { get }
    func cardItem(at index: Int) -> PokemonCardItemViewData
    func didSelectCard(at index: Int)
    
    func loadInitialCards()
    func updateQuery(_ query: String)
    func applyFilter(_ filter: PokemonFilter)
    func updateSortOrder(_ order: PokemonSortOrder?)
    func loadNextPageIfNeeded()
    func retry()
}

final class PokemonListViewModel: PokemonListViewModelType {

    var onStateChange: ((PokemonListState) -> Void)?
    var onError: ((String) -> Void)?
    var navigateToDetail: ((PokemonDetailViewModelType) -> Void)?

    private let service: PokemonServiceType
    private let imageLoader: ImageLoading
    private let imageURLBuilder: CardImageURLBuilding
    private let pageSize = 8

    private var cards: [PokemonCard] = []
    private var filter = PokemonFilter()
    private var sortOrder: PokemonSortOrder? = nil
    private var page = 1
    private var totalCount = 0
    private var isInitialLoading = false
    private var isLoadingMore = false
    private var currentRequestID = UUID()

    init(service: PokemonServiceType, imageLoader: ImageLoading, imageURLBuilder: CardImageURLBuilding) {
        self.service = service
        self.imageLoader = imageLoader
        self.imageURLBuilder = imageURLBuilder
    }

    func loadInitialCards() {
        load(reset: true)
    }

    func updateQuery(_ query: String) {
        let trimmedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)

        guard trimmedQuery != self.filter.name else {
            return
        }

        self.filter.name = trimmedQuery
        load(reset: true)
    }

    func applyFilter(_ newFilter: PokemonFilter) {
        guard newFilter != self.filter else {
            return
        }
        
        self.filter = newFilter
        load(reset: true)
    }

    var currentFilter: PokemonFilter {
        return filter
    }

    func updateSortOrder(_ order: PokemonSortOrder?) {
        guard order != self.sortOrder else {
            return
        }

        self.sortOrder = order
        load(reset: true)
    }

    func loadNextPageIfNeeded() {
        guard canLoadMore, !isInitialLoading, !isLoadingMore else {
            return
        }

        load(reset: false)
    }

    func retry() {
        load(reset: cards.isEmpty)
    }

    func card(at index: Int) -> PokemonCard {
        cards[index]
    }

    func cardItem(at index: Int) -> PokemonCardItemViewData {
        let card = cards[index]
        let lowImageURL = imageURLBuilder.makeURL(from: card.imageURL, quality: .low, format: .webp)
        return PokemonCardItemViewData(id: card.id, name: card.name, imageURL: lowImageURL)
    }

    func didSelectCard(at index: Int) {
        let selectedCard = card(at: index)
        let detailViewModel = PokemonDetailViewModel(
            card: selectedCard,
            service: service,
            imageLoader: imageLoader,
            imageURLBuilder: imageURLBuilder
        )
        navigateToDetail?(detailViewModel)
    }

    var cardCount: Int {
        cards.count
    }

    private var canLoadMore: Bool {
        cards.count < totalCount || totalCount == 0
    }

    private func load(reset: Bool) {
        let requestID = UUID()
        currentRequestID = requestID

        if reset {
            page = 1
            totalCount = 0
            cards.removeAll()
            isInitialLoading = true
            isLoadingMore = false
            publishState(emptyMessage: nil, errorMessage: nil)
        } else {
            isLoadingMore = true
            publishState(emptyMessage: nil, errorMessage: nil)
        }

        service.fetchCards(query: makeQuery(), page: page, pageSize: pageSize) { [weak self] result in
            guard let self = self, self.currentRequestID == requestID else {
                return
            }

            self.isInitialLoading = false
            self.isLoadingMore = false

            switch result {
            case .success(let pageResult):
                if reset {
                    self.cards = pageResult.cards
                } else {
                    self.cards.append(contentsOf: pageResult.cards)
                }

                self.totalCount = pageResult.totalCount
                self.page += 1

                if self.cards.isEmpty {
                    self.publishState(emptyMessage: "No Pokémon cards matched your search.", errorMessage: nil)
                } else {
                    self.publishState(emptyMessage: nil, errorMessage: nil)
                }

            case .failure(let error):
                if self.cards.isEmpty {
                    self.publishState(emptyMessage: nil, errorMessage: error.localizedDescription)
                } else {
                    self.publishState(emptyMessage: nil, errorMessage: nil)
                    self.onError?(error.localizedDescription)
                }
            }
        }
    }

    private func publishState(emptyMessage: String?, errorMessage: String?) {
        let state = PokemonListState(
            cards: cards,
            isInitialLoading: isInitialLoading,
            isLoadingMore: isLoadingMore,
            canLoadMore: canLoadMore,
            emptyMessage: emptyMessage,
            errorMessage: errorMessage
        )

        DispatchQueue.main.async {
            self.onStateChange?(state)
        }
    }

    private func makeQuery() -> String {
        var queryParts: [String] = []

        if let sortOrder = sortOrder {
            queryParts.append("sort:field=name")
            queryParts.append("sort:order=\(sortOrder.rawValue)")
        }

        queryParts.append(contentsOf: filter.toQueryItems())

        return queryParts.joined(separator: "&")
    }
}

enum PokemonSortOrder: String {
    case asc = "ASC"
    case desc = "DESC"
}

struct PokemonCardItemViewData {
    let id: String
    let name: String
    let imageURL: URL?
}
