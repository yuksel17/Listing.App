import Foundation

// Movie Model
struct Movie: Codable, Equatable {
    let id: Int
    let title: String
    let originalTitle: String?
    let overview: String
    let posterPath: String?
    let backdropPath: String?
    let releaseDate: String?
    let voteAverage: Double
    let voteCount: Int
    let popularity: Double?
    let genreIds: [Int]?

    // TMDB JSON alan adları
    enum CodingKeys: String, CodingKey {
        case id
        case title
        case originalTitle = "original_title"
        case overview
        case posterPath = "poster_path"
        case backdropPath = "backdrop_path"
        case releaseDate = "release_date"
        case voteAverage = "vote_average"
        case voteCount = "vote_count"
        case popularity
        case genreIds = "genre_ids"
    }
}

// Computed Properties & Helpers
extension Movie {
    // Tam poster URL adresi
    var posterURL: URL? {
        guard let posterPath = posterPath else { return nil }
        return URL(string: Constants.imageBaseURL + Constants.posterSize + posterPath)
    }

    // Tam arka plan URL adresi
    var backdropURL: URL? {
        guard let backdropPath = backdropPath else { return nil }
        return URL(string: Constants.imageBaseURL + Constants.backdropSize + backdropPath)
    }

    // Formatlanmış puan metni (Örn: 8.4)
    var formattedVoteAverage: String {
        return String(format: "%.1f", voteAverage)
    }

    // Yalnızca yıl bilgisi
    var releaseYear: String {
        guard let releaseDate = releaseDate, releaseDate.count >= 4 else {
            return "Bilinmiyor"
        }
        return String(releaseDate.prefix(4))
    }

    ///Formatlanmış tam yayın tarihi
    var formattedReleaseDate: String {
        guard let releaseDate = releaseDate else { return "Bilinmiyor" }
        
        let inputFormatter = DateFormatter()
        inputFormatter.dateFormat = "yyyy-MM-dd"
        
        guard let date = inputFormatter.date(from: releaseDate) else {
            return releaseDate
        }
        
        let outputFormatter = DateFormatter()
        outputFormatter.locale = Locale(identifier: "tr_TR")
        outputFormatter.dateFormat = "d MMMM yyyy"
        return outputFormatter.string(from: date)
    }
}
