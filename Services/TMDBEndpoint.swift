import Foundation

enum TMDBEndpoint {
    case popular(page: Int)
    case topRated(page: Int)
    case nowPlaying(page: Int)
    case search(query: String, page: Int)
    
    var path: String {
        switch self {
        case .popular:
            return "/movie/popular"
        case .topRated:
            return "/movie/top_rated"
        case .nowPlaying:
            return "/movie/now_playing"
        case .search:
            return "/search/movie"
        }
    }
    
    var url: URL? {
        var components = URLComponents(string: Constants.baseURL + path)
        var queryItems = [
            URLQueryItem(name: "api_key", value: Constants.apiKey),
            URLQueryItem(name: "language", value: "tr-TR") // Türkçe film açıklamaları
        ]
        
        switch self {
        case .popular(let page), .topRated(let page), .nowPlaying(let page):
            queryItems.append(URLQueryItem(name: "page", value: String(page)))
        case .search(let query, let page):
            queryItems.append(URLQueryItem(name: "query", value: query))
            queryItems.append(URLQueryItem(name: "page", value: String(page)))
        }
        
        components?.queryItems = queryItems
        return components?.url
    }
}
