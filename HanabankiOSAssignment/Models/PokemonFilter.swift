//
//  PokemonFilter.swift
//  HanabankiOSAssignment
//
//  Created by kawago on 23/04/26.
//

import Foundation

struct PokemonFilter: Equatable {
    var name: String?
    var type: String?
    var evolvesFrom: String?

    func toQueryItems() -> [String] {
        var queries: [String] = []

        if let name = name, !name.isEmpty {
            if name.contains("=") {
                queries.append(name)
            } else {
                queries.append("name=\(name)")
            }
        }

        if let type = type, !type.isEmpty {
            queries.append("types=\(type)")
        }

        if let evolve = evolvesFrom, !evolve.isEmpty {
            queries.append("evolveFrom=\(evolve)")
        }

        return queries
    }
}
