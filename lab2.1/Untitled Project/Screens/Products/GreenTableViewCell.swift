import UIKit

final class GreenProductCell: UITableViewCell {
    static let reuseID = "GreenProductCell"
    private var imageURL: String?
    private let productImageView: UIImageView = {
        let v = UIImageView()
        v.contentMode = .scaleAspectFit
        v.clipsToBounds = true
        v.backgroundColor = .systemGray6
        v.layer.cornerRadius = 8
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()
    private let titleLabel: UILabel = {
        let v = UILabel()
        v.font = .systemFont(ofSize: 16, weight: .medium)
        v.numberOfLines = 2
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()
    private let categoryLabel: UILabel = {
        let v = UILabel()
        v.font = .systemFont(ofSize: 13)
        v.textColor = .secondaryLabel
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()
    private let priceLabel: UILabel = {
        let v = UILabel()
        v.font = .systemFont(ofSize: 14, weight: .semibold)
        v.textColor = .systemBlue
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        contentView.backgroundColor = UIColor.systemGreen.withAlphaComponent(0.18)
        [productImageView, titleLabel, categoryLabel, priceLabel].forEach(contentView.addSubview)
        NSLayoutConstraint.activate([
            productImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            productImageView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            productImageView.widthAnchor.constraint(equalToConstant: 70),
            productImageView.heightAnchor.constraint(equalToConstant: 70),
            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            titleLabel.leadingAnchor.constraint(equalTo: productImageView.trailingAnchor, constant: 12),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            categoryLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            categoryLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            categoryLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
            priceLabel.topAnchor.constraint(equalTo: categoryLabel.bottomAnchor, constant: 6),
            priceLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            priceLabel.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -8)
        ])
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(with product: Product) {
        titleLabel.text = product.title
        categoryLabel.text = product.category.capitalized
        priceLabel.text = String(format: "%.2f $", product.price)
        imageURL = product.image
        productImageView.image = nil
        guard let url = URL(string: product.image) else { return }
        URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
            guard let self, self.imageURL == product.image, let data, let image = UIImage(data: data) else { return }
            DispatchQueue.main.async { self.productImageView.image = image }
        }.resume()
    }
    override func prepareForReuse() {
        super.prepareForReuse()
        imageURL = nil
        productImageView.image = nil
        titleLabel.text = nil
        categoryLabel.text = nil
        priceLabel.text = nil
    }
}
