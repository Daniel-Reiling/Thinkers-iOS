//
//  GuideViewController.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/5/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Combine
import UIKit

class GuideViewController: BaseViewController {

    // MARK: - Types
    enum Section {
        case main
    }

    enum Cell: Hashable {
        case header
        case item(section: GuideSection)
    }

    enum DisplayType {
        case whatsNext
        case guide

        var title: String {
            switch self {
            case .whatsNext: return "What's Next"
            case .guide: return "App Guide"
            }
        }
    }

    // MARK: - Private Properties
    private var tableView: UITableView!
    private var dataSource: UITableViewDiffableDataSource<Section, Cell>!
    private var guideViewModel = GuideViewModel()
    private var display: DisplayType

    // MARK: - Initializers
    init(displayType: DisplayType) {
        self.display = displayType
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - UIViewController
    override func viewDidLoad() {
        super.viewDidLoad()

        setupNavbar()
        setupTableView()
        setupUI()
        configureDataSource()
        updateUI()

        cancellables.append(
            guideViewModel.$items.sink { [weak self] _ in
                DispatchQueue.main.async { [weak self] in
                    self?.updateUI(animated: false)
                }
            }
        )
    }

    // MARK: - Private Properties
    private func setupNavbar() {
        navigationController?.navigationBar.prefersLargeTitles = true
        navigationController?.navigationBar.tintColor = .systemOrange
        navigationItem.title = display.title
        navigationItem.largeTitleDisplayMode = .always

        let doneButton = UIBarButtonItem(barButtonSystemItem: .done, target: self, action: #selector(onContinue))
        navigationItem.rightBarButtonItem = doneButton
    }

    private func setupTableView() {
        tableView = UITableView(frame: .zero, style: .plain)
        tableView.tableFooterView = UIView()
        tableView.delegate = self

        tableView.contentInset.bottom = view.safeAreaInsets.bottom + 60

        tableView.register(cellType: GuideHeaderTableViewCell.self)
        tableView.register(cellType: GuideSectionTableViewCell.self)
    }

    private func setupUI() {
        view.backgroundColor = .systemBackground

        view.addSubview(tableView)
        tableView.addConstraintFill()
    }

    // MARK: - Handler
    @objc func onContinue() {
        dismiss(animated: true, completion: nil)
    }
}

// MARK: - UITableViewDataSource & UITableViewDelegate
extension GuideViewController: UITableViewDelegate {

    private func configureDataSource() {
        dataSource = UITableViewDiffableDataSource<Section, Cell>(tableView: tableView, cellProvider: { [weak self] (tableView, indexPath, type) -> UITableViewCell? in

            guard let self = self else { return nil }

            switch type {
            case .header:
                let cell = tableView.dequeueReusableCell(for: indexPath, cellType: GuideHeaderTableViewCell.self)
                cell.headerImageView.image = UIImage(named: "guide_header")
                cell.separatorInset = UIEdgeInsets(top: 0, left: self.tableView.bounds.width, bottom: 0, right: 0)
                return cell
            case .item(let section):
                let cell = tableView.dequeueReusableCell(for: indexPath, cellType: GuideSectionTableViewCell.self)
                cell.separatorInset = UIEdgeInsets(top: 0, left: 122, bottom: 0, right: 0)
                cell.configure(withGuideSection: section)
                return cell
            }
        })
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        guard let cell = dataSource.itemIdentifier(for: indexPath) else { return UITableView.automaticDimension }
        switch cell {
        case .header: return 240
        case .item: return UITableView.automaticDimension
        }
    }

    private func updateUI(animated: Bool = false) {
        var snapshot = NSDiffableDataSourceSnapshot<Section, Cell>()
        snapshot.appendSections([.main])
        snapshot.appendItems([.header])

        // Static permission sections
        let staticCells = guideViewModel.items.map({ Cell.item(section: $0) })
        snapshot.appendItems(staticCells)

        dataSource.apply(snapshot, animatingDifferences: animated)
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)

        guard let cellType = dataSource.itemIdentifier(for: indexPath) else { return }
        switch cellType {
        case .item(let section):
            let sectionViewController = GuideSectionViewController(section: section)
            show(sectionViewController, sender: nil)
        default:
            break
        }

    }
}
