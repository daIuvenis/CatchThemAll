//
//  PokemonObject.swift
//  CatchThemAll
//
//  Created by a.drobot on 22.03.2025.
//

// All pokemons response
struct PokemonObject: Codable {
    let next: String?
    let results: [PokemonListItem]
}

struct PokemonListItem: Codable {
    let name: String
    let url: String
}

// Single Pokemon Details response
struct PokemonDetailObject: Codable {
    let abilities: [Ability]
    let height: Int
    let id: Int
    let moves: [MoveWrapper]
    let sprites: Sprites
    let stats: [StatObject]
    let weight: Int?
}

struct Ability: Codable {
    let ability: AbilityDetail
}

struct AbilityDetail: Codable {
    let name: String
}

struct MoveWrapper: Codable {
    let move: Move
}

struct Move: Codable {
    let name: String
    let url: String
}

struct Sprites: Codable {
    let other: OtherSprites
}

struct OtherSprites: Codable {
    let home: Home
}

struct Home: Codable {
    let frontDefault: String!
}

struct StatObject: Codable {
    let baseStat: Int
    let stat: Stat
}

struct Stat: Codable {
    let name: String
}

// Move object
struct MoveObject: Codable {
    let accuracy: Int?
    let power: Int?
    let name: String
}
