

//
//  APIClient.swift
//  Examen
//
//  Created by Mananas on 4/12/25.
//

import Foundation

enum APIError: Error {
    case invalidURL
    case requestFailed
    case decodingError
    case apiError(String)
}

class APIClient {
    
    static let shared = APIClient()
    private init() {}
    
    private let apiKey = "c701571e"
    private let baseURL = "https://www.omdbapi.com/"
    
    // Buscar películas por título
    func fetchMovies(search: String, completion: @escaping (Result<[Movie], Error>) -> Void) {
        guard let query = search.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: "\(baseURL)?apikey=\(apiKey)&s=\(query)") else {
            completion(.failure(APIError.invalidURL))
            return
        }
        
        URLSession.shared.dataTask(with: url) { data, _, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let data = data else {
                completion(.failure(APIError.requestFailed))
                return
            }
            
            do {
                let searchResult = try JSONDecoder().decode(MovieSearchResult.self, from: data)
                completion(.success(searchResult.Search))
            } catch {
                completion(.failure(APIError.decodingError))
            }
        }.resume()
    }
    
    // Obtener detalle de una película por imdbID
    func fetchMovieDetail(imdbID: String, completion: @escaping (Result<MovieDetail, Error>) -> Void) {
        guard let url = URL(string: "\(baseURL)?apikey=\(apiKey)&i=\(imdbID)&plot=full") else {
            completion(.failure(APIError.invalidURL))
            return
        }
        
        URLSession.shared.dataTask(with: url) { data, _, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let data = data else {
                completion(.failure(APIError.requestFailed))
                return
            }
            
            do {
                let detail = try JSONDecoder().decode(MovieDetail.self, from: data)
                completion(.success(detail))
            } catch {
                completion(.failure(APIError.decodingError))
            }
        }.resume()
    }
}
