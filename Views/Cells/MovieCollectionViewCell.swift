import UIKit

final class MovieCollectionViewCell: UICollectionViewCell {
    
    static let identifier = "MovieCollectionViewCell"
    
    // UI Elements
    private let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .secondarySystemGroupedBackground
        view.layer.cornerRadius = 14
        view.layer.masksToBounds = true
        return view
    }()
    
    private let posterImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.backgroundColor = .tertiarySystemFill
        iv.image = UIImage(systemName: "photo")
        iv.tintColor = .secondaryLabel
        return iv
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14, weight: .bold)
        label.textColor = .label
        label.numberOfLines = 2
        return label
    }()
    
    private let yearLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 12, weight: .medium)
        label.textColor = .secondaryLabel
        return label
    }()
    
    private let ratingBadge = RatingBadgeView()
    
    // Properties
    private var imageDownloadToken: UUID?
    
    // Initializer
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupCell()
        setupShadow()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // Lifecycle
    override func prepareForReuse() {
        super.prepareForReuse()
        // Önceki devam eden görsel indirmesini iptal et
        ImageLoader.shared.cancelLoad(for: imageDownloadToken)
        imageDownloadToken = nil
        
        // Default değerlere sıfırla
        posterImageView.image = UIImage(systemName: "photo")
        titleLabel.text = nil
        yearLabel.text = nil
    }
    
    // UI Layout
    private func setupCell() {
        contentView.addSubviewsForAutoLayout(containerView)
        containerView.pinToSuperview()
        
        containerView.addSubviewsForAutoLayout(
            posterImageView,
            ratingBadge,
            titleLabel,
            yearLabel
        )
        
        NSLayoutConstraint.activate([
            // Poster
            posterImageView.topAnchor.constraint(equalTo: containerView.topAnchor),
            posterImageView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            posterImageView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            posterImageView.heightAnchor.constraint(equalTo: containerView.heightAnchor, multiplier: 0.72),
            
            // Rating Badge (Poster üzerinde sağ üst köşe)
            ratingBadge.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 8),
            ratingBadge.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -8),
            
            // Title
            titleLabel.topAnchor.constraint(equalTo: posterImageView.bottomAnchor, constant: 8),
            titleLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 8),
            titleLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -8),
            
            // Year
            yearLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            yearLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 8),
            yearLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -8),
            yearLabel.bottomAnchor.constraint(lessThanOrEqualTo: containerView.bottomAnchor, constant: -8)
        ])
    }
    
    private func setupShadow() {
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.08
        layer.shadowOffset = CGSize(width: 0, height: 4)
        layer.shadowRadius = 8
        layer.masksToBounds = false
    }
    
    //Configuration
    func configure(with movie: Movie) {
        titleLabel.text = movie.title
        yearLabel.text = movie.releaseYear
        ratingBadge.configure(with: movie.formattedVoteAverage)
        
        // Asenkron görsel yükleme
        imageDownloadToken = ImageLoader.shared.loadImage(from: movie.posterURL) { [weak self] image in
            guard let self = self else { return }
            if let image = image {
                // Görsel geldiğinde yumuşak cross-fade geçişi
                UIView.transition(
                    with: self.posterImageView,
                    duration: 0.25,
                    options: .transitionCrossDissolve,
                    animations: {
                        self.posterImageView.image = image
                    }
                )
            }
        }
    }
}
