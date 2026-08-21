import UIKit

final class MovieListViewController: UIViewController {
    
    // Properties
    private let viewModel: MovieListViewModel
    
    // MARK: - UI Elements
    private lazy var collectionView: UICollectionView = {
        let layout = createCollectionViewLayout()
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.backgroundColor = .systemGroupedBackground
        cv.register(MovieCollectionViewCell.self, forCellWithReuseIdentifier: MovieCollectionViewCell.identifier)
        cv.delegate = self
        cv.dataSource = self
        cv.alwaysBounceVertical = true
        return cv
    }()
    
    private let activityIndicator: UIActivityIndicatorView = {
        let spinner = UIActivityIndicatorView(style: .large)
        spinner.hidesWhenStopped = true
        spinner.color = .systemRed
        return spinner
    }()
    
    private let refreshControl = UIRefreshControl()
    
    private lazy var emptyStateView: EmptyStateView = {
        let view = EmptyStateView()
        view.isHidden = true
        view.onRetry = { [weak self] in
            self?.viewModel.fetchInitialMovies()
        }
        return view
    }()
    
    private lazy var searchController: UISearchController = {
        let sc = UISearchController(searchResultsController: nil)
        sc.searchResultsUpdater = self
        sc.obscuresBackgroundDuringPresentation = false
        sc.searchBar.placeholder = "Film ara..."
        sc.searchBar.delegate = self
        return sc
    }()
    
    // Initializer
    init(viewModel: MovieListViewModel = MovieListViewModel()) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        
        print("MOVIE LIST EKRANI AÇILDI")
        
        
        setupNavigationBar()
        setupUI()
        bindViewModel()
        viewModel.fetchInitialMovies()
    }
    
    // UI Setup
    private func setupNavigationBar() {
        title = "Popüler Filmler"
        navigationController?.navigationBar.prefersLargeTitles = true
        navigationItem.searchController = searchController
        navigationItem.hidesSearchBarWhenScrolling = false
        definesPresentationContext = true
    }
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        // Refresh Control
        refreshControl.addTarget(self, action: #selector(handleRefresh), for: .valueChanged)
        collectionView.refreshControl = refreshControl
        
        // Görünümleri AutoLayout ile ekleme
        view.addSubviewsForAutoLayout(collectionView, activityIndicator, emptyStateView)
        
        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            
            emptyStateView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            emptyStateView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            emptyStateView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            emptyStateView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    // CollectionView Layout (2 Kolonlu Responsive Grid)
    private func createCollectionViewLayout() -> UICollectionViewLayout {
        let layout = UICollectionViewFlowLayout()
        let spacing: CGFloat = 16
        let totalSpacing = spacing * 3 // Sol, Sağ ve Ortadaki boşluk
        let itemWidth = (UIScreen.main.bounds.width - totalSpacing) / 2
        let itemHeight = itemWidth * 1.65 // Aspect ratio
        
        layout.itemSize = CGSize(width: itemWidth, height: itemHeight)
        layout.minimumInteritemSpacing = spacing
        layout.minimumLineSpacing = spacing
        layout.sectionInset = UIEdgeInsets(top: spacing, left: spacing, bottom: spacing, right: spacing)
        return layout
    }
    
    //ViewModel Binding
    private func bindViewModel() {
        // State değişiklikleri (Loading, Loaded, Empty, Error)
        viewModel.onStateChange = { [weak self] state in
            guard let self = self else { return }
            
            self.refreshControl.endRefreshing()
            
            switch state {
            case .loading:
                self.activityIndicator.startAnimating()
                self.emptyStateView.isHidden = true
                self.collectionView.isHidden = self.viewModel.movies.isEmpty
                
            case .loaded:
                self.activityIndicator.stopAnimating()
                self.emptyStateView.isHidden = true
                self.collectionView.isHidden = false
                
            case .empty:
                self.activityIndicator.stopAnimating()
                self.collectionView.isHidden = true
                self.emptyStateView.isHidden = false
                self.emptyStateView.configure(
                    image: UIImage(systemName: "magnifyingglass"),
                    title: "Film Bulunamadı",
                    message: "Arama kriterlerinize uygun film kaydı bulunamadı.",
                    isRetryVisible: false
                )
                
            case .error(let errorMessage):
                self.activityIndicator.stopAnimating()
                if self.viewModel.movies.isEmpty {
                    self.collectionView.isHidden = true
                    self.emptyStateView.isHidden = false
                    self.emptyStateView.configure(
                        image: UIImage(systemName: "exclamationmark.triangle"),
                        title: "Bağlantı Hatası",
                        message: errorMessage,
                        isRetryVisible: true
                    )
                } else {
                    self.showAlert(message: errorMessage)
                }
            }
        }
        
        // Liste güncellemesi
        viewModel.onMoviesUpdated = { [weak self] in
            guard let self = self else { return }
            self.collectionView.reloadData()
        }
    }
    
    // Actions
    @objc private func handleRefresh() {
        viewModel.fetchInitialMovies()
    }
}

// UICollectionView DataSource & Delegate
extension MovieListViewController: UICollectionViewDataSource, UICollectionViewDelegate {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return viewModel.numberOfMovies
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: MovieCollectionViewCell.identifier,
            for: indexPath
        ) as? MovieCollectionViewCell,
        let movie = viewModel.movie(at: indexPath.item) else {
            return UICollectionViewCell()
        }
        
        cell.configure(with: movie)
        return cell
    }
    
    // Hücre ekrana gelme animasyonu (Entrance Animation)
    func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
        // Zarif Fade-in ve Scale animasyonu
        cell.alpha = 0
        cell.transform = CGAffineTransform(scaleX: 0.92, y: 0.92)
        
        UIView.animate(
            withDuration: 0.35,
            delay: 0.03 * Double(indexPath.item % 6),
            options: [.curveEaseOut, .allowUserInteraction],
            animations: {
                cell.alpha = 1.0
                cell.transform = .identity
            }
        )
        
        // Sayfalama (Pagination Trigger): Listenin son 4 elemanına yaklaşıldığında
        if indexPath.item >= viewModel.numberOfMovies - 4 {
            viewModel.fetchNextPage()
        }
    }
    
    // Detay ekranına geçiş (Programmatic Navigation)
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard let movie = viewModel.movie(at: indexPath.item) else { return }
        
        let detailVM = MovieDetailViewModel(movie: movie)
        let detailVC = MovieDetailViewController(viewModel: detailVM)
        navigationController?.pushViewController(detailVC, animated: true)
    }
}

// UISearchResultsUpdating & UISearchBarDelegate
extension MovieListViewController: UISearchResultsUpdating, UISearchBarDelegate {
    
    func updateSearchResults(for searchController: UISearchController) {
        guard let text = searchController.searchBar.text else { return }
        
        // Arama kutusu temizlendiğinde popüler filmlere geri dön
        if text.isEmpty {
            viewModel.fetchInitialMovies()
        }
    }
    
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        guard let text = searchBar.text, !text.isEmpty else { return }
        viewModel.searchMovies(query: text)
    }
    
    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        viewModel.fetchInitialMovies()
    }
}
