//
//  PokemonListViewModel.swift
//  HanabankiOSAssignment
//
//  Created by kawago on 23/04/26.
//

import Foundation
import Combine

final class PokemonListViewModel {
    struct State {
        let cards: [PokemonCard]
        let isInitialLoading: Bool
        let isLoadingMore: Bool
        let canLoadMore: Bool
        let emptyMessage: String?
        let errorMessage: String?
    }

    var onStateChange: ((State) -> Void)?
    var onError: ((String) -> Void)?

    private let service: PokemonServiceType
    private let pageSize = 8

    private var cards: [PokemonCard] = []
    private var searchText = ""
    private var sortOrder: PokemonSortOrder = .asc
    private var page = 1
    private var totalCount = 0
    private var isInitialLoading = false
    private var isLoadingMore = false
    private var currentRequestID = UUID()

    init(service: PokemonServiceType = PokemonAPIService()) {
        self.service = service
    }

    func loadInitialCards() {
        load(reset: true)
    }

    func updateQuery(_ query: String) {
        let trimmedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)

        guard trimmedQuery != self.searchText else {
            return
        }

        self.searchText = trimmedQuery
        load(reset: true)
    }

    func updateSortOrder(_ order: PokemonSortOrder) {
        guard order != sortOrder else {
            return
        }

        sortOrder = order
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
        let state = State(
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
        var queryParts: [String] = [
            "sort:field=name",
            "sort:order=\(sortOrder.rawValue)"
        ]

        if !searchText.isEmpty {
            if searchText.contains("=") {
                queryParts.append(searchText)
            } else {
                queryParts.append("name=\(searchText)")
            }
        }

        return queryParts.joined(separator: "&")
    }
}

enum PokemonSortOrder: String {
    case asc = "ASC"
    case desc = "DESC"
}
