import Foundation

enum NetworkError: Error, LocalizedError {
    case invalidURL
    case serverError(statusCode: Int)
    case decodingError(Error)
    case noData
    case unknown(Error)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Geçersiz URL adresi oluşturuldu."
        case .serverError(let statusCode):
            return "Sunucu hatası oluştu (Kod: \(statusCode)). Lütfen daha sonra tekrar deneyin."
        case .decodingError:
            return "Gelen veriler işlenirken (JSON parsing) bir hata oluştu."
        case .noData:
            return "Sunucudan herhangi bir veri alınamadı."
        case .unknown(let error):
            return error.localizedDescription
        }
    }
}
