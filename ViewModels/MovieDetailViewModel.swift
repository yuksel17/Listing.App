import Foundation

final class MovieDetailViewModel {
    
    let movie: Movie
    
    init(movie: Movie) {
        self.movie = movie
    }
    
    var title: String {
        return movie.title
    }
    
    var originalTitle: String? {
        if let original = movie.originalTitle, original != movie.title {
            return "Orijinal Başlık: \(original)"
        }
        return nil
    }
    
    var overview: String {
        return movie.overview.isEmpty ? "Bu film için henüz bir açıklama bulunmuyor." : movie.overview
    }
    
    var ratingText: String {
        return "\(movie.formattedVoteAverage) / 10"
    }
    
    var voteCountText: String {
        return "(\((movie.voteCount)) oy)"
    }
    
    var releaseDateText: String {
        return movie.formattedReleaseDate
    }
    
    var backdropURL: URL? {
        return movie.backdropURL ?? movie.posterURL
    }
    
    var posterURL: URL? {
        return movie.posterURL
    }
}
