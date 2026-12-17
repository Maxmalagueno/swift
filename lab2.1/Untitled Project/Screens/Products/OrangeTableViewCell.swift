import UIKit

final class OrangeProductCell: UICollectionViewCell {
    static let reuseID = "OrangeProductCell"
    private var imageURL: String?
    private let imageView: UIImageView = {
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
        v.font = .systemFont(ofSize: 13, weight: .medium)
        v.numberOfLines = 2
        v.textAlignment = .center
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()
    private let priceLabel: UILabel = {
        let v = UILabel()
        v.font = .systemFont(ofSize: 14, weight: .semibold)
        v.textColor = .systemBlue
        v.textAlignment = .center
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        contentView.backgroundColor = UIColor.systemOrange.withAlphaComponent(0.35)
        contentView.layer.cornerRadius = 12
        contentView.clipsToBounds = true
        [imageView, titleLabel, priceLabel].forEach(contentView.addSubview)
        NSLayoutConstraint.activate([
            imageView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            imageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 8),
            imageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -8),
            imageView.heightAnchor.constraint(equalTo: imageView.widthAnchor),
            titleLabel.topAnchor.constraint(equalTo: imageView.bottomAnchor, constant: 6),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 4),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -4),
            priceLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            priceLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 4),
            priceLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -4),
            priceLabel.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -8)
        ])
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(with product: Product) {
        titleLabel.text = product.title
        priceLabel.text = String(format: "%.2f $", product.price)
        imageURL = product.image
        imageView.image = nil
        guard let url = URL(string: product.image) else { return }
        URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
            guard let self, self.imageURL == product.image, let data, let image = UIImage(data: data) else { return }
            DispatchQueue.main.async { self.imageView.image = image }
        }.resume()
    }
    override func prepareForReuse() {
        super.prepareForReuse()
        imageURL = nil
        imageView.image = nil
        titleLabel.text = nil
        priceLabel.text = nil
    }
}
