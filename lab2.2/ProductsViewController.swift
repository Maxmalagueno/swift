import UIKit
import SwiftUI

final class ProductsViewController: UIViewController {
    
    private var allOrangeProducts: [Product] = []
    private var filteredOrangeProducts: [Product] = []
    private var greenProducts: [Product] = []
    
    private var isAscending: Bool = StorageManager.shared.isSortedAscending
    
    private lazy var searchBar: UISearchBar = {
        let sb = UISearchBar()
        sb.placeholder = "Поиск"
        sb.delegate = self
        return sb
    }()
    
    private lazy var sortButton: UIBarButtonItem = {
        let imageName = isAscending ? "arrow.up" : "arrow.down"
        return UIBarButtonItem(image: UIImage(systemName: imageName), style: .plain, target: self, action: #selector(toggleSort))
    }()
    
    private lazy var logoutButton: UIBarButtonItem = {
        return UIBarButtonItem(image: UIImage(systemName: "rectangle.portrait.and.arrow.right"), style: .plain, target: self, action: #selector(handleLogout))
    }()
    
    private lazy var profileButton: UIBarButtonItem = {
        return UIBarButtonItem(image: UIImage(systemName: "person.crop.circle"), style: .plain, target: self, action: #selector(openProfile))
    }()
    
    private let activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.hidesWhenStopped = true
        indicator.translatesAutoresizingMaskIntoConstraints = false
        return indicator
    }()
    
    private let loadingLabel: UILabel = {
        let label = UILabel()
        label.text = "Загрузка..."
        label.textColor = .secondaryLabel
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let errorLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .center
        label.numberOfLines = 0
        label.textColor = .systemRed
        label.isHidden = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var retryButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("Загрузить еще раз", for: .normal)
        btn.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        btn.isHidden = true
        btn.addTarget(self, action: #selector(loadData), for: .touchUpInside)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    private lazy var collectionView: UICollectionView = {
        let cv = UICollectionView(frame: .zero, collectionViewLayout: createLayout())
        cv.backgroundColor = .systemBackground
        cv.keyboardDismissMode = .onDrag
        cv.dataSource = self
        cv.register(ProductCell.self, forCellWithReuseIdentifier: ProductCell.reuseId)
        cv.isHidden = true
        cv.translatesAutoresizingMaskIntoConstraints = false
        return cv
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupNavigationBar()
        setupViews()
        loadData()
    }
    
    private func setupNavigationBar() {
        navigationItem.leftBarButtonItem = logoutButton
        navigationItem.titleView = nil
        navigationItem.rightBarButtonItem = nil
    }
    
    private func setupViews() {
        view.addSubview(collectionView)
        view.addSubview(activityIndicator)
        view.addSubview(loadingLabel)
        view.addSubview(errorLabel)
        view.addSubview(retryButton)
        
        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -16),
            
            loadingLabel.topAnchor.constraint(equalTo: activityIndicator.bottomAnchor, constant: 12),
            loadingLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            
            errorLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -20),
            errorLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            errorLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            
            retryButton.topAnchor.constraint(equalTo: errorLabel.bottomAnchor, constant: 16),
            retryButton.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }

    private func createLayout() -> UICollectionViewCompositionalLayout {
        return UICollectionViewCompositionalLayout { sectionIndex, _ in
            if sectionIndex == 0 {
                let itemSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0), heightDimension: .fractionalHeight(1.0))
                let item = NSCollectionLayoutItem(layoutSize: itemSize)
                item.contentInsets = NSDirectionalEdgeInsets(top: 6, leading: 6, bottom: 6, trailing: 6)
                
                let groupSize = NSCollectionLayoutSize(widthDimension: .absolute(160), heightDimension: .absolute(120))
                let group = NSCollectionLayoutGroup.horizontal(layoutSize: groupSize, subitems: [item])
                
                let section = NSCollectionLayoutSection(group: group)
                section.orthogonalScrollingBehavior = .continuous
                section.contentInsets = NSDirectionalEdgeInsets(top: 12, leading: 10, bottom: 16, trailing: 10)
                return section
            } else {
                let itemSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0), heightDimension: .estimated(80))
                let item = NSCollectionLayoutItem(layoutSize: itemSize)
                item.contentInsets = NSDirectionalEdgeInsets(top: 6, leading: 0, bottom: 6, trailing: 0)
                
                let groupSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0), heightDimension: .estimated(80))
                let group = NSCollectionLayoutGroup.vertical(layoutSize: groupSize, subitems: [item])
                
                let section = NSCollectionLayoutSection(group: group)
                section.contentInsets = NSDirectionalEdgeInsets(top: 8, leading: 16, bottom: 16, trailing: 16)
                return section
            }
        }
    }
    
    @objc private func loadData() {
        navigationItem.leftBarButtonItem = logoutButton
        navigationItem.titleView = nil
        navigationItem.rightBarButtonItem = nil
        collectionView.isHidden = true
        errorLabel.isHidden = true
        retryButton.isHidden = true
        loadingLabel.isHidden = false
        activityIndicator.startAnimating()
        
        let group = DispatchGroup()
        var firstResult: Result<[Product], Error>?
        var secondResult: Result<[Product], Error>?
        let baseUrl = "https://fakestoreapi.com"
        
        group.enter()
        NetworkManager.shared.fetchProducts(urlString: baseUrl + "/products?limit=8") { result in
            firstResult = result
            group.leave()
        }
        
        group.enter()
        NetworkManager.shared.fetchProducts(urlString: baseUrl + "/products") { result in
            secondResult = result
            group.leave()
        }
        
        group.notify(queue: .main) { [weak self] in
            guard let self = self else { return }
            self.activityIndicator.stopAnimating()
            self.loadingLabel.isHidden = true
            
            switch (firstResult, secondResult) {
            case (.success(let orangeItems), .success(let greenItems)):
                self.allOrangeProducts = orangeItems
                self.filteredOrangeProducts = orangeItems
                self.greenProducts = greenItems
                self.applySorting()
                self.showLoadedState()
                
            case (.failure(let error), _), (_, .failure(let error)):
                self.showErrorState(message: "Ошибка загрузки: \(error.localizedDescription)")
            default:
                self.showErrorState(message: "Неизвестная ошибка загрузки")
            }
        }
    }
    
    private func showLoadedState() {
        // Заменяем кнопку выхода на переход в SwiftUI-профиль
        navigationItem.leftBarButtonItem = profileButton
        navigationItem.titleView = searchBar
        navigationItem.rightBarButtonItem = sortButton
        collectionView.isHidden = false
        collectionView.reloadData()
    }
    
    private func showErrorState(message: String) {
        errorLabel.text = message
        errorLabel.isHidden = false
        retryButton.isHidden = false
    }
    
    @objc private func toggleSort() {
        isAscending.toggle()
        StorageManager.shared.isSortedAscending = isAscending
        sortButton.image = UIImage(systemName: isAscending ? "arrow.up" : "arrow.down")
        applySorting()
        collectionView.reloadSections(IndexSet(integer: 1))
    }
    
    private func applySorting() {
        greenProducts.sort {
            if isAscending {
                return $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending
            } else {
                return $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedDescending
            }
        }
    }
    
    @objc private func openProfile() {
        let profileView = ProfileView(
            onLogout: { [weak self] in
                if let sceneDelegate = self?.view.window?.windowScene?.delegate as? SceneDelegate {
                    sceneDelegate.logoutWithoutClearing()
                }
            },
            onReset: { [weak self] in
                if let sceneDelegate = self?.view.window?.windowScene?.delegate as? SceneDelegate {
                    sceneDelegate.logoutAndSwitchToRegistration()
                }
            }
        )
        let hostingController = UIHostingController(rootView: profileView)
        navigationController?.pushViewController(hostingController, animated: true)
    }
    
    @objc private func handleLogout() {
        if let sceneDelegate = view.window?.windowScene?.delegate as? SceneDelegate {
            sceneDelegate.logoutAndSwitchToRegistration()
        }
    }
}

extension ProductsViewController: UICollectionViewDataSource {
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 2
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return section == 0 ? filteredOrangeProducts.count : greenProducts.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: ProductCell.reuseId, for: indexPath) as? ProductCell else {
            return UICollectionViewCell()
        }
        if indexPath.section == 0 {
            cell.configure(with: filteredOrangeProducts[indexPath.item], isOrangeSection: true)
        } else {
            cell.configure(with: greenProducts[indexPath.item], isOrangeSection: false)
        }
        return cell
    }
}

extension ProductsViewController: UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if query.isEmpty {
            filteredOrangeProducts = allOrangeProducts
        } else {
            filteredOrangeProducts = allOrangeProducts.filter {
                $0.title.localizedCaseInsensitiveContains(query)
            }
        }
        collectionView.reloadSections(IndexSet(integer: 0))
    }
    
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
    }
}
    