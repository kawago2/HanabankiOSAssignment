//
//  PokemonDetailViewModel.swift
//  HanabankiOSAssignment
//
//  Created by kawago on 23/04/26.
//

import UIKit

struct PokemonDetailState {
    let name: String
    let subtitle: String
    let detailRows: [(title: String, value: String)]
    let description: String?
    let imageURL: URL?
    let isLoading: Bool
    let errorMessage: String?
}

protocol PokemonDetailViewModelType: AnyObject {
    var onStateChange: ((PokemonDetailState) -> Void)? { get set }
    var onImageLoaded: ((UIImage?) -> Void)? { get set }
    
    func loadData()
}

final class PokemonDetailViewModel: PokemonDetailViewModelType {

    var onStateChange: ((PokemonDetailState) -> Void)?
    var onImageLoaded: ((UIImage?) -> Void)?

    private let card: PokemonCard
    private let service: PokemonServiceType
    private let imageLoader: ImageLoading
    private let imageURLBuilder: CardImageURLBuilding

    private var detail: PokemonDetail?
    private var isFetching = false
    private var errorMessage: String?
    private var imageTask: Cancellable?

    var title: String {
        detail?.name ?? card.name
    }

    init(
        card: PokemonCard,
        service: PokemonServiceType,
        imageLoader: ImageLoading,
        imageURLBuilder: CardImageURLBuilding
    ) {
        self.card = card
        self.service = service
        self.imageLoader = imageLoader
        self.imageURLBuilder = imageURLBuilder
    }

    deinit {
        imageTask?.cancel()
    }

    func loadData() {
        // Initial state immediately
        publishState()
        loadImage()

        guard !isFetching else { return }
        isFetching = true

        service.fetchCardDetail(id: card.id) { [weak self] result in
            guard let self = self else { return }

            DispatchQueue.main.async {
                self.isFetching = false
                switch result {
                case .success(let detail):
                    self.detail = detail
                    self.publishState()
                    self.loadImage()
                case .failure(let error):
                    self.errorMessage = error.localizedDescription
                    self.publishState()
                }
            }
        }
    }

    private func publishState() {
        let name = detail?.name ?? card.name
        let subtitle = detail?.category ?? ""

        var rows: [(String, String)] = []

        if let detail = detail {
            if !detail.id.isEmpty {
                rows.append(("ID", detail.id))
            }
            if !detail.types.isEmpty {
                rows.append(("Types", detail.types.joined(separator: ", ")))
            }
            if let evolvesFrom = detail.evolveFrom, !evolvesFrom.isEmpty {
                rows.append(("Evolves From", evolvesFrom))
            }
            if detail.hp > 0 {
                rows.append(("HP", "\(detail.hp)"))
            }
            if !detail.weaknesses.isEmpty {
                rows.append(("Weaknesses", detail.weaknesses.map { "\($0.type) \($0.value)" }.joined(separator: ", ")))
            }
            if !detail.attacks.isEmpty {
                rows.append(("Attacks", detail.attacks.map { "\($0.name) (\($0.damage))" }.joined(separator: "\n")))
            }
            if !detail.rarity.isEmpty {
                rows.append(("Rarity", detail.rarity))
            }
            if !detail.illustrator.isEmpty {
                rows.append(("Artist", detail.illustrator))
            }
        }

        let desc = detail?.description.isEmpty == false ? detail?.description : nil

        let basePath = detail?.imageURL ?? card.imageURL
        let imageURL = imageURLBuilder.makeURL(from: basePath, quality: .high, format: .webp)

        let state = PokemonDetailState(
            name: name,
            subtitle: subtitle,
            detailRows: rows,
            description: desc,
            imageURL: imageURL,
            isLoading: isFetching,
            errorMessage: errorMessage
        )

        onStateChange?(state)
    }

    private func loadImage() {
        imageTask?.cancel()

        let basePath = detail?.imageURL ?? card.imageURL
        guard let url = imageURLBuilder.makeURL(from: basePath, quality: .high, format: .webp) else {
            onImageLoaded?(nil)
            return
        }

        imageTask = imageLoader.loadImage(from: url) { [weak self] image in
            guard let self = self else { return }
            self.onImageLoaded?(image)
        }
    }
}
