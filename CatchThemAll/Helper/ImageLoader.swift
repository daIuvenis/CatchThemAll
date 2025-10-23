//
//  ImageLoader.swift
//  CatchThemAll
//
//  Created by a.drobot on 27.03.2025.
//

import Foundation
import UIKit

class ImageLoader {
    static let cache = NSCache<NSURL, UIImage>()
        
    @MainActor
    static func loadImage(from url: URL, completion: @escaping (UIImage?) -> Void) {
        if let cachedImage = cache.object(forKey: url as NSURL) {
            completion(cachedImage)
            return
        }
        
        URLSession.shared.dataTask(with: url) { data, response, error in
            if error != nil {
                completion(nil)
                return
            }
            
            guard let httpResponse = response as? HTTPURLResponse,
                  200...299 ~= httpResponse.statusCode else {
                completion(nil)
                return
            }
            
            guard let data = data, let image = UIImage(data: data) else {
                completion(nil)
                return
            }
            
            self.cache.setObject(image, forKey: url as NSURL)
            completion(image)
        }.resume()
    }
}
