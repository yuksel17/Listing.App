import Foundation

//ViewState Enum
enum ViewState {
    case loading
    case loaded
    case empty
    case error(String)
}

// MovieListViewModel
final class MovieListViewModel {
    
    //Properties
    private let service: TMDBServiceProtocol
    
    private(set) var movies: [Movie] = []
    private var currentPage: Int = 1
    private var totalPages: Int = 1
    private(set) var isFetchingMore: Bool = false
    private var currentSearchQuery: String?
    
    // Data Binding Closures
    var onStateChange: ((ViewState) -> Void)?
    var onMoviesUpdated: (() -> Void)?
    var onPaginationStateChange: ((Bool) -> Void)?
    
    //Initializer
    init(service: TMDBServiceProtocol = TMDBService.shared) {
        self.service = service
    }
    

    
    // İlk sayfayı veya filtreyi yükler
    func fetchInitialMovies() {
        currentPage = 1
        currentSearchQuery = nil
        onStateChange?(.loading)
        
        service.fetchMovies(endpoint: .popular(page: 1)) { [weak self] result in
            guard let self = self else { return }
            
            switch result {
            case .success(let response):
                self.movies = response.results
                self.totalPages = response.totalPages
                
                if self.movies.isEmpty {
                    self.onStateChange?(.empty)
                } else {
                    self.onStateChange?(.loaded)
                    self.onMoviesUpdated?()
                }
                
            case .failure(let error):
                self.onStateChange?(.error(error.localizedDescription))
            }
        }
    }
    
    // Sayfalama: Listenin sonuna gelindiğinde sonraki sayfayı getirir
    func fetchNextPage() {
        // Zaten yükleniyorsa veya son sayfadaysak tekrar istek atma
        guard !isFetchingMore, currentPage < totalPages else { return }
        
        isFetchingMore = true
        onPaginationStateChange?(true)
        
        let nextPage = currentPage + 1
        let endpoint: TMDBEndpoint
        
        if let query = currentSearchQuery, !query.isEmpty {
            endpoint = .search(query: query, page: nextPage)
        } else {
            endpoint = .popular(page: nextPage)
        }
        
        service.fetchMovies(endpoint: endpoint) { [weak self] result in
            guard let self = self else { return }
            self.isFetchingMore = false
            self.onPaginationStateChange?(false)
            
            switch result {
            case .success(let response):
                self.currentPage = response.page
                self.totalPages = response.totalPages
                self.movies.append(contentsOf: response.results)
                self.onMoviesUpdated?()
                
            case .failure(let error):
                // Sayfalama hatası durumunda mevcut listeyi bozmadan bilgi verebiliriz
                print("Pagination error: \(error.localizedDescription)")
            }
        }
    }
    
    // Arama sorgusu ile film ara
    func searchMovies(query: String) {
        let trimmedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if trimmedQuery.isEmpty {
            fetchInitialMovies()
            return
        }
        
        currentSearchQuery = trimmedQuery
        currentPage = 1
        onStateChange?(.loading)
        
        service.fetchMovies(endpoint: .search(query: trimmedQuery, page: 1)) { [weak self] result in
            guard let self = self else { return }
            
            switch result {
            case .success(let response):
                self.movies = response.results
                self.totalPages = response.totalPages
                
                if self.movies.isEmpty {
                    self.onStateChange?(.empty)
                } else {
                    self.onStateChange?(.loaded)
                    self.onMoviesUpdated?()
                }
                
            case .failure(let error):
                self.onStateChange?(.error(error.localizedDescription))
            }
        }
    }
    
    //Helper Getters
    var numberOfMovies: Int {
        return movies.count
    }
    
    func movie(at index: Int) -> Movie? {
        guard index >= 0, index < movies.count else { return nil }
        return movies[index]
    }
}
