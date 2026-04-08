import UIKit

final class HierarchyViewController: UIViewController {
    private let tableView = UITableView(frame: .zero, style: .plain)

    private var people: [Person] = [
        Person(
            name: "Donald J. Trump",
            party: "Republican",
            state: "FL",
            modelScore: 82,
            publicScore: 73,
            summary: "President of the United States. Current profile includes model and crowd score snapshots."
        ),
        Person(
            name: "J.D. Vance",
            party: "Republican",
            state: "OH",
            modelScore: 70,
            publicScore: 61,
            summary: "Vice President of the United States and former U.S. Senator from Ohio."
        ),
        Person(
            name: "Chuck Schumer",
            party: "Democrat",
            state: "NY",
            modelScore: 14,
            publicScore: 22,
            summary: "U.S. Senator from New York and senior Democratic leadership figure."
        )
    ]

    // Tracks the single expanded row. Nil means all cards are collapsed.
    private var expandedIndexPath: IndexPath?

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Hierarchy"
        view.backgroundColor = .systemBackground
        configureTableView()
        layoutTableView()
    }

    private func configureTableView() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.showsVerticalScrollIndicator = false
        tableView.register(PersonCardCell.self, forCellReuseIdentifier: PersonCardCell.reuseIdentifier)
        tableView.dataSource = self
        tableView.delegate = self

        // Automatic dimension lets the cell grow naturally when expandedView becomes visible.
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 120
    }

    private func layoutTableView() {
        view.addSubview(tableView)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func toggleExpansion(at indexPath: IndexPath) {
        let previousExpanded = expandedIndexPath

        if expandedIndexPath == indexPath {
            expandedIndexPath = nil
        } else {
            expandedIndexPath = indexPath
        }

        // Reconfigure only the affected visible cells instead of calling reloadData().
        if let previousExpanded,
           let previousCell = tableView.cellForRow(at: previousExpanded) as? PersonCardCell {
            previousCell.setExpanded(false, animated: false)
        }

        if let currentExpanded = expandedIndexPath,
           let currentCell = tableView.cellForRow(at: currentExpanded) as? PersonCardCell {
            currentCell.setExpanded(true, animated: false)
        }

        // beginUpdates/endUpdates animates the height change inline and pushes surrounding cells.
        tableView.beginUpdates()
        tableView.endUpdates()

        // If the newly expanded row is partially off-screen, bring it into view.
        if let currentExpanded = expandedIndexPath {
            tableView.scrollToRow(at: currentExpanded, at: .none, animated: true)
        }
    }
}

extension HierarchyViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        people.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: PersonCardCell.reuseIdentifier,
            for: indexPath
        ) as? PersonCardCell else {
            return UITableViewCell()
        }

        let person = people[indexPath.row]
        let isExpanded = (expandedIndexPath == indexPath)
        cell.configure(with: person, isExpanded: isExpanded)
        return cell
    }
}

extension HierarchyViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        // One expanded card at a time:
        // tapping a new row collapses the old one first by replacing expandedIndexPath.
        // tapping the same row again clears expandedIndexPath and collapses it.
        toggleExpansion(at: indexPath)
    }
}
