import Foundation
protocol TMDBServiceProtocol {
    func fetchMovies(
        endpoint: TMDBEndpoint,
        completion: @escaping (Result<MovieResponse, NetworkError>) -> Void
    )
}

// TMDB Service Implementation
final class TMDBService: TMDBServiceProtocol {
    
    // Singleton Instance
    static let shared = TMDBService()
    
    private let urlSession: URLSession
    
    // Initializer
    init(urlSession: URLSession = .shared) {
        self.urlSession = urlSession
    }
    
    // MARK: - Fetch Movies Method
    func fetchMovies(
        endpoint: TMDBEndpoint,
        completion: @escaping (Result<MovieResponse, NetworkError>) -> Void
    ) {
        guard let url = endpoint.url else {
            completion(.failure(.invalidURL))
            return
        }
        
        let request = URLRequest(url: url, cachePolicy: .useProtocolCachePolicy, timeoutInterval: 15.0)
        
        let task = urlSession.dataTask(with: request) { data, response, error in
            // 1. Ağ hatası kontrolü
            if let error = error {
                DispatchQueue.main.async {
                    completion(.failure(.unknown(error)))
                }
                return
            }
            
            // 2. HTTP Durum Kodu kontrolü
            if let httpResponse = response as? HTTPURLResponse, !(200...299).contains(httpResponse.statusCode) {
                DispatchQueue.main.async {
                    completion(.failure(.serverError(statusCode: httpResponse.statusCode)))
                }
                return
            }
            
            // 3. Veri varlığı kontrolü
            guard let data = data else {
                DispatchQueue.main.async {
                    completion(.failure(.noData))
                }
                return
            }
            
            // 4. JSON Decode işlemi
            do {
                let decoder = JSONDecoder()
                let decodedResponse = try decoder.decode(MovieResponse.self, from: data)
                DispatchQueue.main.async {
                    completion(.success(decodedResponse))
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(.decodingError(error)))
                }
            }
        }
        
        task.resume()
    }
}
