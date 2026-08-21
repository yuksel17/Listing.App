import UIKit

final class EmptyStateView: UIView {
    
    //UI Elements
    private let imageView: UIImageView = {
        let iv = UIImageView()
        iv.image = UIImage(systemName: "film.stack")
        iv.tintColor = .secondaryLabel
        iv.contentMode = .scaleAspectFit
        return iv
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 18, weight: .bold)
        label.textColor = .label
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()
    
    private let messageLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14, weight: .regular)
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()
    
    private lazy var retryButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Yeniden Dene", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 15, weight: .semibold)
        button.setTitleColor(.white, for: .normal)
        button.backgroundColor = .systemRed
        button.layer.cornerRadius = 12
        button.addTarget(self, action: #selector(retryButtonTapped), for: .touchUpInside)
        return button
    }()
    
    private let containerStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 12
        stack.alignment = .center
        return stack
    }()
    
    // Callback
    var onRetry: (() -> Void)?
    
    //Initializer
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    //Setup
    private func setupUI() {
        backgroundColor = .systemBackground
        
        containerStackView.addArrangedSubview(imageView)
        containerStackView.addArrangedSubview(titleLabel)
        containerStackView.addArrangedSubview(messageLabel)
        containerStackView.addArrangedSubview(retryButton)
        
        containerStackView.setCustomSpacing(16, after: messageLabel)
        
        addSubviewsForAutoLayout(containerStackView)
        
        NSLayoutConstraint.activate([
            imageView.widthAnchor.constraint(equalToConstant: 72),
            imageView.heightAnchor.constraint(equalToConstant: 72),
            
            retryButton.widthAnchor.constraint(equalToConstant: 160),
            retryButton.heightAnchor.constraint(equalToConstant: 44),
            
            containerStackView.centerYAnchor.constraint(equalTo: centerYAnchor),
            containerStackView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 32),
            containerStackView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -32)
        ])
    }
    
    // Configuration
    func configure(
        image: UIImage? = UIImage(systemName: "wifi.slash"),
        title: String,
        message: String,
        isRetryVisible: Bool = true
    ) {
        imageView.image = image
        titleLabel.text = title
        messageLabel.text = message
        retryButton.isHidden = !isRetryVisible
    }
    
    @objc private func retryButtonTapped() {
        onRetry?()
    }
}
