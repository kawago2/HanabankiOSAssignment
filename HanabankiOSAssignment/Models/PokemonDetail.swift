//
//  PokemonDetail.swift
//  HanabankiOSAssignment
//
//  Created by kawago on 23/04/26.
//


struct PokemonDetail {
    let id: String
    let name: String
    let imageURL: String
    let category: String
    let illustrator: String
    let rarity: String
    let hp: Int
    let types: [String]
    let evolveFrom: String?
    let description: String
    let stage: String
    let attacks: [PokemonAttack]
    let weaknesses: [PokemonWeakness]
    let retreat: Int
}

struct PokemonAttack {
    let cost: [String]
    let name: String
    let effect: String
    let damage: String
}

struct PokemonWeakness {
    let type: String
    let value: String
}
