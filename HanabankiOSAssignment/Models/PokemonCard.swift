//
//  PokemonCard.swift
//  HanabankiOSAssignment
//
//  Created by kawago on 23/04/26.
//


struct PokemonCard {
    let id: String
    let localID: String
    let name: String
    let imageURL: String
}

extension PokemonCard {
    var imageURLHigh: String {
        if imageURL != "" {
            return imageURL + "/high.webp"
        }
        return ""
    }

    var imageURLLow: String {
        if imageURL != "" {
            return imageURL + "/low.webp"
        }
        return ""    }
}
