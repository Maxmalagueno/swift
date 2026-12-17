import UIKit

final class LoadingViewController: UIViewController {
    private let indicator: UIActivityIndicatorView = {
        let v = UIActivityIndicatorView(style: .large)
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()
    private let statusLabel: UILabel = {
        let v = UILabel()
        v.text = "Загрузка..."
        v.textAlignment = .center
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()
    private let errorLabel: UILabel = {
        let v = UILabel()
        v.textAlignment = .center
        v.numberOfLines = 0
        v.isHidden = true
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()
    private let retryButton: UIButton = {
        let v = UIButton(type: .system)
        v.setTitle("Загрузить ещё раз", for: .normal)
        v.isHidden = true
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        navigationItem.hidesBackButton = true
        view.addSubview(indicator)
        view.addSubview(statusLabel)
        view.addSubview(errorLabel)
        view.addSubview(retryButton)
        retryButton.addTarget(self, action: #selector(retryTapped), for: .touchUpInside)
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "rectangle.portrait.and.arrow.right"),
            style: .plain, target: self, action: #selector(logoutTapped)
        )
        NSLayoutConstraint.activate([
            indicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            indicator.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -16),
            statusLabel.topAnchor.constraint(equalTo: indicator.bottomAnchor, constant: 16),
            statusLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            errorLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            errorLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            errorLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            errorLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32),
            retryButton.topAnchor.constraint(equalTo: errorLabel.bottomAnchor, constant: 12),
            retryButton.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
        loadData()
    }

    private func loadData() {
        indicator.startAnimating()
        statusLabel.isHidden = false
        errorLabel.isHidden = true
        retryButton.isHidden = true
        Task {
            do {
                let result = try await ProductsService.shared.fetchAll()
                await MainActor.run {
                    let vc = ProductsViewController(orange: result.orange, green: result.green)
                    navigationController?.setViewControllers([vc], animated: true)
                }
            } catch {
                await MainActor.run {
                    indicator.stopAnimating()
                    statusLabel.isHidden = true
                    errorLabel.text = "Не удалось загрузить данные.\nПроверьте интернет и попробуйте ещё раз."
                    errorLabel.isHidden = false
                    retryButton.isHidden = false
                }
            }
        }
    }

    @objc private func retryTapped() { loadData() }
    @objc private func logoutTapped() {
        navigationController?.setViewControllers([LoginViewController()], animated: true)
    }
}
