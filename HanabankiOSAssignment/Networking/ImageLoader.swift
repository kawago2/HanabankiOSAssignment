//
//  ImageLoader.swift
//  HanabankiOSAssignment
//
//  Created by kawago on 23/04/26.
//

import UIKit

protocol ImageLoading {
    @discardableResult
    func loadImage(from url: URL, completion: @escaping (UIImage?) -> Void) -> Cancellable?
}

final class ImageLoader: ImageLoading {
    private let session: URLSession

    private let cache = NSCache<NSURL, UIImage>()

    init(session: URLSession) {
        self.session = session
        self.cache.countLimit = 60 
        self.cache.totalCostLimit = 1024 * 1024 * 40
    }

    @discardableResult
    func loadImage(from url: URL, completion: @escaping (UIImage?) -> Void) -> Cancellable? {
        if let cachedImage = cache.object(forKey: url as NSURL) {
            DispatchQueue.main.async {
                completion(cachedImage)
            }
            return nil
        }

        let task = session.dataTask(with: url) { [weak self] data, _, error in
            if let error = error as? URLError, error.code == .cancelled {
                return
            }
            
            let image: UIImage?
            if error != nil {
                image = nil
            } else if let data = data, let decodedImage = UIImage(data: data) {
                let bytesPerPixel = 4
                let cost = Int(decodedImage.size.width * decodedImage.size.height) * bytesPerPixel
                self?.cache.setObject(decodedImage, forKey: url as NSURL, cost: cost)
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
