import UIKit

final class ImageCache {
    
    static let shared = ImageCache()
    
    // NSCache (Key: NSString URL, Value: UIImage)
    private let cache = NSCache<NSString, UIImage>()
    
    private init() {
        // Bellek sınırları: maksimum 100 adet görsel veya 50 MB
        cache.countLimit = 100
        cache.totalCostLimit = 50 * 1024 * 1024
    }
    
    func set(_ image: UIImage, forKey key: String) {
        let nsKey = NSString(string: key)
        cache.setObject(image, forKey: nsKey)
    }
    
    func get(forKey key: String) -> UIImage? {
        let nsKey = NSString(string: key)
        return cache.object(forKey: nsKey)
    }
    
    func remove(forKey key: String) {
        let nsKey = NSString(string: key)
        cache.removeObject(forKey: nsKey)
    }
    
    func clear() {
        cache.removeAllObjects()
    }
}
