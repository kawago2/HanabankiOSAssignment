//
//  HTTPClient.swift
//  HanabankiOSAssignment
//
//  Created by kawago on 23/04/26.
//

import Foundation

protocol HTTPClient {
    func send(_ request: URLRequest, completion: @escaping (Result<(Data, HTTPURLResponse), Error>) -> Void)
}

final class URLSessionHTTPClient: HTTPClient {
    private let session: URLSession

    init(session: URLSession) {
        self.session = session
    }

    func send(_ request: URLRequest, completion: @escaping (Result<(Data, HTTPURLResponse), Error>) -> Void) {
        session.dataTask(with: request) { data, response, error in
            if let error {
                completion(.failure(error))
                return
            }

            guard let httpResponse = response as? HTTPURLResponse, let data else {
                completion(.failure(NetworkTransportError.invalidResponse))
                return
            }

            completion(.success((data, httpResponse)))
        }.resume()
    }
}

enum NetworkTransportError: LocalizedError {
    case invalidResponse

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return "Unexpected response from the server."
        }
    }
}

