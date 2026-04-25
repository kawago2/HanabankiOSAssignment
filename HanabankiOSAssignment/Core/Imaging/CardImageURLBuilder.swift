//
//  CardImageURLBuilding.swift
//  HanabankiOSAssignment
//
//  Created by kawago on 23/04/26.
//

import Foundation

enum CardImageQuality: String {
    case low
    case high
}

enum CardImageFormat: String {
    case webp
    case png
    case jpg
}

protocol CardImageURLBuilding {
    func makeURL(from basePath: String, quality: CardImageQuality, format: CardImageFormat) -> URL?
}

struct CardImageURLBuilder: CardImageURLBuilding {
    func makeURL(from basePath: String, quality: CardImageQuality = .low, format: CardImageFormat = .webp) -> URL? {
        let trimmed = basePath.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        if let parsed = URL(string: trimmed), parsed.pathExtension.isEmpty == false {
            return parsed
        }

        let normalized = trimmed.hasSuffix("/") ? String(trimmed.dropLast()) : trimmed
        return URL(string: "\(normalized)/\(quality.rawValue).\(format.rawValue)")
    }
}
