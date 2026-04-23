//
//  ImageLoader.swift
//  HanabankiOSAssignment
//
//  Created by kawago on 23/04/26.
//

import UIKit

final class ImageLoader {
    static let shared = ImageLoader()

    private let cache = NSCache<NSURL, UIImage>()

    func loadImage(from url: URL, completion: @escaping (UIImage?) -> Void) -> Cancellable? {
        if let cachedImage = cache.object(forKey: url as NSURL) {
            DispatchQueue.main.async {
                completion(cachedImage)
            }
            return nil
        }

        let task = URLSession.shared.dataTask(with: url) { [weak self] data, _, error in
            let image: UIImage?
            if error != nil {
                image = nil
            } else if let data, let decodedImage = UIImage(data: data) {
                self?.cache.setObject(decodedImage, forKey: url as NSURL)
                image = decodedImage
            } else {
                image = nil
            }

            DispatchQueue.main.async {
                completion(image)
            }
        }

        task.resume()
        return task
    }
}
