//
//  PokemonConnector.swift
//  CatchThemAll
//
//  Created by a.drobot on 22.03.2025.
//

import Foundation

class PokeApiConnector {
    
    private let baseUrl = "https://pokeapi.co/api/v2/pokemon"
    private var nextUrl: URL?
    private var itemsPerPage: Int
    
    init(itemsPerPage: Int = 20) {
        self.itemsPerPage = itemsPerPage
        self.nextUrl = URL(string: "\(baseUrl)?limit=\(itemsPerPage)&offset=0")
    }
    
    func resetPagination() {
        self.nextUrl = URL(string: "\(baseUrl)?limit=\(itemsPerPage)&offset=0")
    }
    
    func fetchNextPokemonsPage() async throws -> PokemonObject {
        guard let url = nextUrl else {
            throw PokemonErrors.invalidURL
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw PokemonErrors.invalidResponse
        }
        
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        let result = try decoder.decode(PokemonObject.self, from: data)
        
        self.nextUrl = URL(string: result.next ?? "")
        return result
    }
    
    func getPokemonDetails(name: String) async throws -> PokemonDetailObject {
        let url = URL(string: "\(baseUrl)/\(name)")!
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard response is HTTPURLResponse else {
            throw PokemonErrors.invalidResponse
        }
        
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        
        do {
            let pokemonDetailsData = try decoder.decode(PokemonDetailObject.self, from: data)
            return pokemonDetailsData
        } catch {
            print("Decoding error: \(error)")
            throw error
        }
    }
    
    func getMove(for url: String) async throws -> MoveObject {
        let url = URL(string: url)!
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard response is HTTPURLResponse else {
            throw PokemonErrors.invalidResponse
        }
        
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        
        do {
            let moveData = try decoder.decode(MoveObject.self, from: data)
            return moveData
        } catch {
            print("Decoding error: \(error)")
            throw error
        }
    }
}

enum PokemonErrors: Error {
    case invalidResponse
    case invalidURL
}
