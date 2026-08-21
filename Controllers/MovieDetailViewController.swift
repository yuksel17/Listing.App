import UIKit

final class MovieDetailViewController: UIViewController {
    
    // Properties
    private let viewModel: MovieDetailViewModel
    
    // UI Elements
    private let scrollView: UIScrollView = {
        let sv = UIScrollView()
        sv.alwaysBounceVertical = true
        return sv
    }()
    
    private let contentView = UIView()
    
    private let backdropImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.backgroundColor = .secondarySystemBackground
        return iv
    }()
    
    private let gradientOverlay: CAGradientLayer = {
        let gradient = CAGradientLayer()
        gradient.colors = [
            UIColor.clear.cgColor,
            UIColor.systemBackground.withAlphaComponent(0.8).cgColor,
            UIColor.systemBackground.cgColor
        ]
        gradient.locations = [0.0, 0.6, 1.0]
        return gradient
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 24, weight: .bold)
        label.textColor = .label
        label.numberOfLines = 0
        return label
    }()
    
    private let originalTitleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14, weight: .medium)
        label.textColor = .secondaryLabel
        label.numberOfLines = 0
        return label
    }()
    
    // Bilgi Rozetleri (Puan + Tarih)
    private let infoStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 16
        stack.alignment = .center
        return stack
    }()
    
    private let ratingView: RatingBadgeView = {
        let view = RatingBadgeView()
        return view
    }()
    
    private let releaseDateLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14, weight: .semibold)
        label.textColor = .secondaryLabel
        return label
    }()
    
    private let sectionTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Özet & Açıklama"
        label.font = .systemFont(ofSize: 18, weight: .bold)
        label.textColor = .label
        return label
    }()
    
    private let overviewLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 15, weight: .regular)
        label.textColor = .label
        label.numberOfLines = 0
        label.lineBreakMode = .byWordWrapping
        return label
    }()
    
    // Initializer
    init(viewModel: MovieDetailViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        configureData()
        animateContentEntrance()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        // Gradient katmanının boyutunu güncelle
        gradientOverlay.frame = backdropImageView.bounds
    }
    
    // UI Setup
    private func setupUI() {
        view.backgroundColor = .systemBackground
        navigationItem.largeTitleDisplayMode = .never
        
        view.addSubviewsForAutoLayout(scrollView)
        scrollView.pinToSuperview()
        
        scrollView.addSubviewsForAutoLayout(contentView)
        contentView.pinToSuperview()
        
        // ScrollView genişliğini ana ekrana sabitleme
        contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor).isActive = true
        
        backdropImageView.layer.addSublayer(gradientOverlay)
        
        infoStackView.addArrangedSubview(ratingView)
        infoStackView.addArrangedSubview(releaseDateLabel)
        
        contentView.addSubviewsForAutoLayout(
            backdropImageView,
            titleLabel,
            originalTitleLabel,
            infoStackView,
            sectionTitleLabel,
            overviewLabel
        )
        
        NSLayoutConstraint.activate([
            // Backdrop
            backdropImageView.topAnchor.constraint(equalTo: contentView.topAnchor),
            backdropImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            backdropImageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            backdropImageView.heightAnchor.constraint(equalToConstant: 260),
            
            // Title
            titleLabel.topAnchor.constraint(equalTo: backdropImageView.bottomAnchor, constant: 16),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            // Original Title
            originalTitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            originalTitleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            originalTitleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            // Info Stack (Rating + Date)
            infoStackView.topAnchor.constraint(equalTo: originalTitleLabel.bottomAnchor, constant: 12),
            infoStackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            infoStackView.trailingAnchor.constraint(lessThanOrEqualTo: contentView.trailingAnchor, constant: -20),
            
            // Section Title
            sectionTitleLabel.topAnchor.constraint(equalTo: infoStackView.bottomAnchor, constant: 24),
            sectionTitleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            sectionTitleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            // Overview
            overviewLabel.topAnchor.constraint(equalTo: sectionTitleLabel.bottomAnchor, constant: 8),
            overviewLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            overviewLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            overviewLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -32)
        ])
    }
    
    //Data Configuration
    private func configureData() {
        titleLabel.text = viewModel.title
        originalTitleLabel.text = viewModel.originalTitle
        originalTitleLabel.isHidden = (viewModel.originalTitle == nil)
        
        ratingView.configure(with: viewModel.ratingText)
        releaseDateLabel.text = "📅 " + viewModel.releaseDateText
        overviewLabel.text = viewModel.overview
        
        // Asenkron görsel yükleme
        ImageLoader.shared.loadImage(from: viewModel.backdropURL) { [weak self] image in
            guard let self = self, let image = image else { return }
            UIView.transition(
                with: self.backdropImageView,
                duration: 0.3,
                options: .transitionCrossDissolve,
                animations: {
                    self.backdropImageView.image = image
                }
            )
        }
    }
    
    // Animations
    private func animateContentEntrance() {
        // Başlık ve metin alanlarına hafif yukarıdan gelme animasyonu
        let animatedViews = [titleLabel, infoStackView, sectionTitleLabel, overviewLabel]
        
        for (index, animView) in animatedViews.enumerated() {
            animView.alpha = 0
            animView.transform = CGAffineTransform(translationX: 0, y: 20)
            
            UIView.animate(
                withDuration: 0.4,
                delay: 0.1 + Double(index) * 0.08,
                options: [.curveEaseOut],
                animations: {
                    animView.alpha = 1
                    animView.transform = .identity
                }
            )
        }
    }
}
