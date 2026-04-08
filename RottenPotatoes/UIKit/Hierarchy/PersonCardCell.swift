import UIKit

final class PersonCardCell: UITableViewCell {
    static let reuseIdentifier = "PersonCardCell"

    private let cardView = UIView()
    private let collapsedStack = UIStackView()
    private let expandedStack = UIStackView()
    private let contentStack = UIStackView()
    private let titleStack = UIStackView()
    private let detailsGrid = UIStackView()

    private let avatarImageView = UIImageView()
    private let nameLabel = UILabel()
    private let basicLabel = UILabel()
    private let partyValueLabel = UILabel()
    private let stateValueLabel = UILabel()
    private let summaryLabel = UILabel()

    private let modelTitleLabel = UILabel()
    private let publicTitleLabel = UILabel()
    private let modelScoreValueLabel = UILabel()
    private let publicScoreValueLabel = UILabel()
    private let modelSlider = UISlider()
    private let publicSlider = UISlider()

    private let cardBackgroundColor = UIColor { trait in
        trait.userInterfaceStyle == .dark
            ? UIColor(red: 0.10, green: 0.12, blue: 0.16, alpha: 1.0)
            : .secondarySystemBackground
    }

    private let cardBorderColor = UIColor { trait in
        let base = trait.userInterfaceStyle == .dark ? UIColor.white : UIColor.separator
        return base.withAlphaComponent(trait.userInterfaceStyle == .dark ? 0.12 : 0.28)
    }

    private let expandedBorderColor = UIColor { trait in
        UIColor.systemBlue.withAlphaComponent(trait.userInterfaceStyle == .dark ? 0.32 : 0.22)
    }

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        buildViewHierarchy()
        buildConstraints()
        applyStyling()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        avatarImageView.image = nil
        summaryLabel.text = nil
        expandedStack.isHidden = true
    }

    func configure(with person: Person, isExpanded: Bool) {
        nameLabel.text = person.name
        basicLabel.text = "\(person.party) • \(person.state)"
        partyValueLabel.text = person.party
        stateValueLabel.text = person.state
        summaryLabel.text = person.summary
        summaryLabel.isHidden = (person.summary?.isEmpty ?? true)

        modelSlider.value = person.modelScore
        publicSlider.value = person.publicScore
        modelScoreValueLabel.text = Self.percentString(for: person.modelScore)
        publicScoreValueLabel.text = Self.percentString(for: person.publicScore)

        avatarImageView.image = person.avatar ?? Self.placeholderImage
        avatarImageView.tintColor = .secondaryLabel

        setExpanded(isExpanded, animated: false)
    }

    func setExpanded(_ expanded: Bool, animated: Bool) {
        let updates = {
            self.expandedStack.isHidden = !expanded
            self.cardView.layer.shadowOpacity = expanded ? 0.12 : 0.08
            self.cardView.layer.borderColor = expanded
                ? self.expandedBorderColor.cgColor
                : self.cardBorderColor.cgColor
        }

        if animated {
            UIView.animate(withDuration: 0.22, delay: 0, options: [.curveEaseInOut]) {
                updates()
                self.layoutIfNeeded()
            }
        } else {
            updates()
        }
    }

    private func buildViewHierarchy() {
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear

        cardView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(cardView)

        collapsedStack.axis = .horizontal
        collapsedStack.alignment = .center
        collapsedStack.spacing = 12
        collapsedStack.translatesAutoresizingMaskIntoConstraints = false

        titleStack.axis = .vertical
        titleStack.alignment = .fill
        titleStack.spacing = 4

        contentStack.axis = .vertical
        contentStack.alignment = .fill
        contentStack.spacing = 14
        contentStack.translatesAutoresizingMaskIntoConstraints = false

        expandedStack.axis = .vertical
        expandedStack.alignment = .fill
        expandedStack.spacing = 12
        expandedStack.translatesAutoresizingMaskIntoConstraints = false
        expandedStack.isHidden = true

        detailsGrid.axis = .horizontal
        detailsGrid.alignment = .fill
        detailsGrid.distribution = .fillEqually
        detailsGrid.spacing = 12

        cardView.addSubview(contentStack)
        contentStack.addArrangedSubview(collapsedStack)
        contentStack.addArrangedSubview(expandedStack)

        collapsedStack.addArrangedSubview(avatarImageView)
        collapsedStack.addArrangedSubview(titleStack)

        titleStack.addArrangedSubview(nameLabel)
        titleStack.addArrangedSubview(basicLabel)

        detailsGrid.addArrangedSubview(makeStatBlock(title: "Party", valueLabel: partyValueLabel))
        detailsGrid.addArrangedSubview(makeStatBlock(title: "State", valueLabel: stateValueLabel))
        expandedStack.addArrangedSubview(detailsGrid)

        expandedStack.addArrangedSubview(makeScoreBlock(
            titleLabel: modelTitleLabel,
            title: "Model",
            valueLabel: modelScoreValueLabel,
            slider: modelSlider
        ))
        expandedStack.addArrangedSubview(makeScoreBlock(
            titleLabel: publicTitleLabel,
            title: "Public",
            valueLabel: publicScoreValueLabel,
            slider: publicSlider
        ))
        expandedStack.addArrangedSubview(summaryLabel)
    }

    private func buildConstraints() {
        NSLayoutConstraint.activate([
            cardView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            cardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            cardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            cardView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),

            contentStack.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 16),
            contentStack.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 16),
            contentStack.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -16),
            contentStack.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -16),

            avatarImageView.widthAnchor.constraint(equalToConstant: 52),
            avatarImageView.heightAnchor.constraint(equalToConstant: 52)
        ])
    }

    private func applyStyling() {
        cardView.backgroundColor = cardBackgroundColor
        cardView.layer.cornerRadius = 18
        cardView.layer.borderWidth = 1
        cardView.layer.borderColor = cardBorderColor.cgColor
        cardView.layer.shadowColor = UIColor.black.cgColor
        cardView.layer.shadowOpacity = 0.08
        cardView.layer.shadowOffset = CGSize(width: 0, height: 6)
        cardView.layer.shadowRadius = 16

        avatarImageView.backgroundColor = .tertiarySystemFill
        avatarImageView.contentMode = .scaleAspectFill
        avatarImageView.clipsToBounds = true
        avatarImageView.layer.cornerRadius = 14

        nameLabel.font = .preferredFont(forTextStyle: .headline)
        nameLabel.textColor = .label
        nameLabel.numberOfLines = 1

        basicLabel.font = .preferredFont(forTextStyle: .subheadline)
        basicLabel.textColor = .secondaryLabel
        basicLabel.numberOfLines = 1

        [partyValueLabel, stateValueLabel, modelScoreValueLabel, publicScoreValueLabel].forEach {
            $0.font = .preferredFont(forTextStyle: .body)
            $0.textColor = .label
        }

        [modelTitleLabel, publicTitleLabel].forEach {
            $0.font = .preferredFont(forTextStyle: .caption1)
            $0.textColor = .secondaryLabel
            $0.textAlignment = .left
        }

        [modelSlider, publicSlider].forEach {
            $0.minimumValue = 0
            $0.maximumValue = 100
            $0.isUserInteractionEnabled = false
            $0.minimumTrackTintColor = .systemBlue
            $0.maximumTrackTintColor = .systemRed.withAlphaComponent(0.35)
            $0.thumbTintColor = .systemGray3
        }

        summaryLabel.font = .preferredFont(forTextStyle: .footnote)
        summaryLabel.textColor = .secondaryLabel
        summaryLabel.numberOfLines = 0
    }

    private func makeStatBlock(title: String, valueLabel: UILabel) -> UIView {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 4

        let titleLabel = UILabel()
        titleLabel.font = .preferredFont(forTextStyle: .caption1)
        titleLabel.textColor = .secondaryLabel
        titleLabel.text = title

        stack.addArrangedSubview(titleLabel)
        stack.addArrangedSubview(valueLabel)
        return stack
    }

    private func makeScoreBlock(
        titleLabel: UILabel,
        title: String,
        valueLabel: UILabel,
        slider: UISlider
    ) -> UIView {
        let wrapper = UIStackView()
        wrapper.axis = .vertical
        wrapper.spacing = 6

        let header = UIStackView()
        header.axis = .horizontal
        header.alignment = .center
        header.distribution = .fill

        titleLabel.text = title
        valueLabel.textAlignment = .right
        valueLabel.font = .preferredFont(forTextStyle: .caption1)

        header.addArrangedSubview(titleLabel)
        header.addArrangedSubview(valueLabel)

        wrapper.addArrangedSubview(header)
        wrapper.addArrangedSubview(slider)
        return wrapper
    }

    private static func percentString(for value: Float) -> String {
        "\(Int(value.rounded()))"
    }

    private static let placeholderImage: UIImage? = {
        let config = UIImage.SymbolConfiguration(pointSize: 22, weight: .medium)
        return UIImage(systemName: "person.crop.square.fill", withConfiguration: config)
    }()
}
