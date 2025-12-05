//
//  Models.swift
//  Examen2
//
//  Created by Mananas on 4/12/25.
//

import Foundation

struct MovieSearchResult: Decodable {
    let Search: [Movie]
}

struct Movie: Decodable {
    let Title: String
    let Year: String
    let imdbID: String
    let Poster: String
}

struct MovieDetail: Decodable {
    let Title: String
    let Year: String
    let Poster: String
    let Plot: String
    let Runtime: String
    let Director: String
    let Genre: String
    let Country: String
}
