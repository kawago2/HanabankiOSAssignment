//
//  PokemonAPIService.swift
//  HanabankiOSAssignment
//
//  Created by kawago on 23/04/26.
//

import Foundation
import os

struct PokemonCardPage {
    let cards: [PokemonCard]
    let totalCount: Int
}

enum NetworkError: LocalizedError {
    case invalidURL
    case offline
    case server(String)
    case decoding
    case transport(Error)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The request could not be created."
        case .offline:
            return "You appear to be offline. Check your connection and try again."
        case .server(let message):
            return message
        case .decoding:
            return "We could not understand the server response."
        case .transport(let error):
            return error.localizedDescription
        }
    }
}

protocol PokemonServiceType {
    func fetchCards(
        query: String,
        page: Int,
        pageSize: Int,
        completion: @escaping (Result<PokemonCardPage, NetworkError>) -> Void
    )

    func fetchCardDetail(
        id: String,
        completion: @escaping (Result<PokemonDetail, NetworkError>) -> Void
    )
}

final class PokemonAPIService: PokemonServiceType {
    private let session: URLSession
    private let baseURL = URL(string: "https://api.tcgdex.net/v2/en/cards")!
    private let logger = Logger(subsystem: "com.hanabank.assignment", category: "network")

    init(session: URLSession = .shared) {
        self.session = session
    }

    func fetchCards(
        query: String,
        page: Int,
        pageSize: Int,
        completion: @escaping (Result<PokemonCardPage, NetworkError>) -> Void
    ) {
        guard var components = URLComponents(url: baseURL, resolvingAgainstBaseURL: false) else {
            completion(.failure(.invalidURL))
            return
        }

        var queryItems = [
            URLQueryItem(name: "pagination:page", value: String(page)),
            URLQueryItem(name: "pagination:itemsPerPage", value: String(pageSize))
        ]
        queryItems.append(contentsOf: additionalQueryItems(from: query))

        components.queryItems = queryItems

        guard let url = components.url else {
            completion(.failure(.invalidURL))
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        let startTime = Date()
        logger.info("API request started: \(request.url?.absoluteString ?? "-")")

        session.dataTask(with: request) { data, response, error in
            let duration = Date().timeIntervalSince(startTime)

            if let urlError = error as? URLError {
                self.logger.error("API request failed (URLError): \(urlError.localizedDescription, privacy: .public), duration: \(duration, format: .fixed(precision: 3))s")
                if urlError.code == .notConnectedToInternet || urlError.code == .networkConnectionLost {
                    completion(.failure(.offline))
                } else {
                    completion(.failure(.transport(urlError)))
                }
                return
            }

            if let error {
                self.logger.error("API request failed: \(error.localizedDescription, privacy: .public), duration: \(duration, format: .fixed(precision: 3))s")
                completion(.failure(.transport(error)))
                return
            }

            guard let httpResponse = response as? HTTPURLResponse else {
                self.logger.error("API request failed: invalid HTTP response, duration: \(duration, format: .fixed(precision: 3))s")
                completion(.failure(.server("Unexpected response from the server.")))
                return
            }

            guard (200...299).contains(httpResponse.statusCode), let data else {
                self.logger.error("API request failed with status: \(httpResponse.statusCode), duration: \(duration, format: .fixed(precision: 3))s")
                if let data, let apiError = try? JSONDecoder().decode(TCGdexAPIErrorResponse.self, from: data) {
                    completion(.failure(.server(apiError.message ?? "The TCGdex API returned an error.")))
                } else {
                    completion(.failure(.server("The TCGdex API returned an error.")))
                }
                return
            }

            do {
                let dtos = try JSONDecoder().decode([ListPokemonDTO].self, from: data)
                let cards = dtos.map { $0.toDomain() }
                let estimatedTotalCount = cards.count == pageSize ? Int.max : (page - 1) * pageSize + cards.count

                self.logResponse(data: data, response: httpResponse, duration: duration)
                completion(.success(PokemonCardPage(cards: cards, totalCount: estimatedTotalCount)))
            } catch {
                self.logger.error("API decode failed: \(error.localizedDescription, privacy: .public), duration: \(duration, format: .fixed(precision: 3))s")
                completion(.failure(.decoding))
            }
        }.resume()
    }

    func fetchCardDetail(
        id: String,
        completion: @escaping (Result<PokemonDetail, NetworkError>) -> Void
    ) {
        let url = baseURL.appendingPathComponent(id)
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        let startTime = Date()
        logger.info("API detail request started: \(request.url?.absoluteString ?? "-")")

        session.dataTask(with: request) { data, response, error in
            let duration = Date().timeIntervalSince(startTime)

            if let urlError = error as? URLError {
                self.logger.error("API detail request failed (URLError): \(urlError.localizedDescription, privacy: .public), duration: \(duration, format: .fixed(precision: 3))s")
                if urlError.code == .notConnectedToInternet || urlError.code == .networkConnectionLost {
                    completion(.failure(.offline))
                } else {
                    completion(.failure(.transport(urlError)))
                }
                return
            }

            if let error {
                self.logger.error("API detail request failed: \(error.localizedDescription, privacy: .public), duration: \(duration, format: .fixed(precision: 3))s")
                completion(.failure(.transport(error)))
                return
            }

            guard let httpResponse = response as? HTTPURLResponse else {
                completion(.failure(.server("Unexpected response from the server.")))
                return
            }

            guard (200...299).contains(httpResponse.statusCode), let data else {
                completion(.failure(.server("The TCGdex API returned an error.")))
                return
            }

            do {
                let decoder = JSONDecoder()
                decoder.dateDecodingStrategy = .iso8601
                let dto = try decoder.decode(PokemonDTO.self, from: data)
                let detail = dto.toDomain()
                self.logResponse(data: data, response: httpResponse, duration: duration)
                completion(.success(detail))
            } catch {
                print("❌ DECODING ERROR:", error)
                completion(.failure(.decoding))
            }
        }.resume()
    }

    private func additionalQueryItems(from query: String) -> [URLQueryItem] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }

        let normalized = trimmed.hasPrefix("?") ? String(trimmed.dropFirst()) : trimmed
        let pairs = normalized.split(separator: "&")

        return pairs.compactMap { pair in
            guard let separatorIndex = pair.firstIndex(of: "=") else {
                return nil
            }

            let name = String(pair[..<separatorIndex])
            let value = String(pair[pair.index(after: separatorIndex)...])
            guard !name.isEmpty else { return nil }
            return URLQueryItem(name: name, value: value)
        }
    }
    
    private func logResponse(data: Data?, response: HTTPURLResponse, duration: TimeInterval) {
        let status = response.statusCode
        
        guard let data else {
            logger.error("Response empty | status=\(status) | duration=\(duration, format: .fixed(precision: 3))s")
            return
        }

        #if DEBUG
        if let jsonObject = try? JSONSerialization.jsonObject(with: data),
           let prettyData = try? JSONSerialization.data(withJSONObject: jsonObject, options: .prettyPrinted),
           let prettyString = String(data: prettyData, encoding: .utf8) {
            
            logger.debug("""
            ✅ RESPONSE:
            status: \(status)
            duration: \(duration, format: .fixed(precision: 3))s
            body:
            \(prettyString, privacy: .public)
            """)
        } else {
            let raw = String(data: data, encoding: .utf8) ?? "-"
            logger.debug("RAW RESPONSE: \(raw, privacy: .public)")
        }
        #else
        logger.info("Response received | status=\(status) | duration=\(duration, format: .fixed(precision: 3))s")
        #endif
    }
}

private struct TCGdexAPIErrorResponse: Codable, Sendable {
    let message: String?
}

protocol Cancellable {
    func cancel()
}

extension URLSessionTask: Cancellable {}
