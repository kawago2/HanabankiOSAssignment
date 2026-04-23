//
//  ListPokemonDTO.swift
//  HanabankiOSAssignment
//
//  Created by kawago on 23/04/26.
//

import Foundation

struct ListPokemonDTO: Codable, Sendable {
    let id, localID, name: String?
    let image: String?

    enum CodingKeys: String, CodingKey {
        case id
        case localID = "localId"
        case name, image
    }
}

extension ListPokemonDTO {
    func toDomain() -> PokemonCard {
        PokemonCard(
            id: id ?? "",
            localID: localID ?? "",
            name: name ?? "-",
            imageURL: image ?? ""
        )
    }
}
