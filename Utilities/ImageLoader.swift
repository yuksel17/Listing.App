import UIKit

final class ImageLoader {
    
    static let shared = ImageLoader()
    
    private var runningTasks: [UUID: URLSessionDataTask] = [:]
    private let queue = DispatchQueue(label: "com.movieapp.imageloader", attributes: .concurrent)
    
    private init() {}
    
       // Verilen URL'den görseli indirir veya önbellekten döndürür.
      // - Parameters:
     //url: Görsel URL'i
    //completion: İndirme tamamlandığında çağrılacak closure
   //Returns: İptal edilebilmesi için UUID token
    @discardableResult
    func loadImage(from url: URL?, completion: @escaping (UIImage?) -> Void) -> UUID? {
        guard let url = url else {
            completion(nil)
            return nil
        }
        
        let urlString = url.absoluteString
        
        // Önce Cache kontrolü yapıyoruz (Eğer varsa anında dön)
        if let cachedImage = ImageCache.shared.get(forKey: urlString) {
            DispatchQueue.main.async {
                completion(cachedImage)
            }
            return nil
        }
        
        // Cache'te yoksa internetten asenkron indir
        let token = UUID()
        
        let task = URLSession.shared.dataTask(with: url) { [weak self] data, _, error in
            defer {
                self?.queue.async(flags: .barrier) {
                    self?.runningTasks.removeValue(forKey: token)
                }
            }
            
            guard let data = data, let image = UIImage(data: data), error == nil else {
                DispatchQueue.main.async {
                    completion(nil)
                }
                return
            }
            
            // indirilen görseli önbelleğe al
            ImageCache.shared.set(image, forKey: urlString)
            
            DispatchQueue.main.async {
                completion(image)
            }
        }
        
        task.resume()
        
        queue.async(flags: .barrier) {
            self.runningTasks[token] = task
        }
        
        return token
    }
    
    // Hücre ekrandan çıktığında devam eden indirme işlemini iptal eder
    func cancelLoad(for token: UUID?) {
        guard let token = token else { return }
        queue.async(flags: .barrier) {
            self.runningTasks[token]?.cancel()
            self.runningTasks.removeValue(forKey: token)
        }
    }
}
