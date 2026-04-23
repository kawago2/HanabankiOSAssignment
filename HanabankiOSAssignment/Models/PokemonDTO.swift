//
//  PokemonDTO.swift
//  HanabankiOSAssignment
//
//  Created by kawago on 23/04/26.
//

import Foundation

struct PokemonDTO: Codable, Sendable {
    let category, id, illustrator: String?
    let image: String?
    let localID, name, rarity: String?
    let pokemonDTOSet: SetPokemon?
    let variants: Variants?
    let dexID: [Int]?
    let hp: Int?
    let types: [String]?
    let evolveFrom, description, stage: String?
    let attacks: [Attack]?
    let weaknesses: [Weakness]?
    let retreat: Int?
    let regulationMark: String?
    let legal: Legal?
    let updated: Date?
    let pricing: Pricing?
    
    enum CodingKeys: String, CodingKey {
        case category, id, illustrator, image
        case localID = "localId"
        case name, rarity
        case pokemonDTOSet = "set"
        case variants
        case dexID = "dexId"
        case hp, types, evolveFrom, description, stage, attacks, weaknesses, retreat, regulationMark, legal, updated, pricing
    }
}

struct Attack: Codable, Sendable {
    let cost: [String]?
    let name, effect: String?
    let damage: String?
    
    enum CodingKeys: String, CodingKey {
        case cost, name, effect, damage
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        cost = try? container.decode([String].self, forKey: .cost)
        name = try? container.decode(String.self, forKey: .name)
        effect = try? container.decode(String.self, forKey: .effect)
        
        if let intValue = try? container.decode(Int.self, forKey: .damage) {
            damage = String(intValue)
        } else if let stringValue = try? container.decode(String.self, forKey: .damage) {
            damage = stringValue
        } else {
            damage = nil
        }
    }
}

struct Legal: Codable, Sendable {
    let standard, expanded: Bool?
}

struct SetPokemon: Codable, Sendable {
    let cardCount: CardCount?
    let id: String?
    let logo: String?
    let name: String?
    let symbol: String?
}

struct CardCount: Codable, Sendable {
    let official, total: Int?
}

struct Pricing: Codable, Sendable {
    let cardmarket: Cardmarket?
    let tcgplayer: Tcgplayer?
}

struct Cardmarket: Codable, Sendable {
    let updated, unit: String?
    let avg, low, trend, avg1: Double?
    let avg7, avg30, avgHolo, lowHolo: Double?
    let trendHolo, avg1Holo, avg7Holo, avg30Holo: Double?
    
    enum CodingKeys: String, CodingKey {
        case updated, unit, avg, low, trend, avg1, avg7, avg30
        case avgHolo = "avg-holo"
        case lowHolo = "low-holo"
        case trendHolo = "trend-holo"
        case avg1Holo = "avg1-holo"
        case avg7Holo = "avg7-holo"
        case avg30Holo = "avg30-holo"
    }
}

struct Tcgplayer: Codable, Sendable {
    let updated, unit: String?
    let normal, reverse: Normal?
}

struct Normal: Codable, Sendable {
    let lowPrice, midPrice, highPrice, marketPrice: Double?
    let directLowPrice: Double?
}

struct Variants: Codable, Sendable {
    let firstEdition, holo, normal, reverse: Bool?
    let wPromo: Bool?
}

struct Weakness: Codable, Sendable {
    let type, value: String?
}

extension PokemonDTO {
    func toDomain() -> PokemonDetail {
        PokemonDetail(
            id: id ?? "",
            name: name ?? "-",
            imageURL: image ?? "",
            category: category ?? "-",
            illustrator: illustrator ?? "-",
            rarity: rarity ?? "-",
            hp: hp ?? 0,
            types: types ?? [],
            evolveFrom: evolveFrom,
            description: description ?? "-",
            stage: stage ?? "-",
            attacks: (attacks ?? []).map { $0.toDomain() },
            weaknesses: (weaknesses ?? []).map { $0.toDomain() },
            retreat: retreat ?? 0
        )
    }
}

extension Attack {
    func toDomain() -> PokemonAttack {
        PokemonAttack(
            cost: cost ?? [],
            name: name ?? "-",
            effect: effect ?? "-",
            damage: damage ?? "-"
        )
    }
}

extension Weakness {
    func toDomain() -> PokemonWeakness {
        PokemonWeakness(
            type: type ?? "-",
            value: value ?? "-"
        )
    }
}
