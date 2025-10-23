//
//  CacheManager.swift
//  CatchThemAll
//
//  Created by a.drobot on 02.04.2025.
//

import Foundation

class CacheManager {
    static let shared = CacheManager()
    private let fileManager = FileManager.default
    
    func cache<T: Codable>(_ data: T, key: String) {
        let documentsURL = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first!
        let fileURL = documentsURL.appendingPathComponent("\(key).json")
        do {
            let data = try JSONEncoder().encode(data)
            try data.write(to: fileURL)
        } catch {
            print("Error caching data: \(error)")
        }
    }
    
    func loadCached<T: Codable>(key: String) -> T? {
        let documentsURL = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first!
        let fileURL = documentsURL.appendingPathComponent("\(key).json")
        guard fileManager.fileExists(atPath: fileURL.path) else { return nil }
        do {
            let data = try Data(contentsOf: fileURL)
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            print("Error loading cached data: \(error)")
            return nil
        }
    }
}
