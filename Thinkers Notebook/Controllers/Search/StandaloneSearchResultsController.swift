//
//  StandaloneSearchController.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 24/07/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation
import InstantSearchClient

class StandaloneSearchResultsController: SearchResultsController {

    // MARK: - Private Properties
    private lazy var searchBar = UISearchBar(frame: .zero)
    private let searchToken: String
    private let tags: [String]

    // MARK: - Public Properties
    var onNoteSelection: ((StandaloneSearchResultsController, ThinkersNote?) -> Void)?

    // MARK: - Initializers
    init(tags: [String], searchToken: String) {
        self.searchToken = searchToken
        self.tags = tags
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - UIViewController
    override func viewDidLoad() {
        super.viewDidLoad()

        setupNavigationBar()
        setupSearchBar()
        setupUI()
        dataSource.constraintsSetup = { [weak self] view in
            guard let self = self else { return }
            view.addConstraintFromViewBottom(self.searchBar, distance: 0)
            view.addConstraintFromLeft(0, toRight: 0)
            view.addConstraintFromBottom(0, moveWithKeyboard: true)
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        searchForNotes()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        searchBar.becomeFirstResponder()
    }
    
    private func setupNavigationBar() {
        navigationItem.title = Strings.search
        navigationItem.rightBarButtonItem = UIBarButtonItem(barButtonSystemItem: .done,
                                                            target: self,
                                                            action: #selector(close))
    }
    
    private func setupSearchBar() {
        for tag in tags {
            searchBar.searchTextField.insertText(tag)
        }
        searchBar.searchTextField.tokenBackgroundColor = .primaryColor
        searchBar.delegate = self
        searchBar.placeholder = Strings.search
    }
    
    override func setupUI() {
        view.backgroundColor = .systemBackground
        
        view.addSubview(searchBar)
        searchBar.addConstraintFromLeft(0, toRight: 0)
        searchBar.addConstraintFromTopSafeArea()
        
        view.addSubview(collectionView)
        collectionView.addConstraintFromViewBottom(searchBar, distance: 0)
        collectionView.addConstraintFromLeft(0, toRight: 0)
        collectionView.addConstraintFromBottom(0, moveWithKeyboard: true)
    }
    
    @objc func close() {
        dismiss(animated: true, completion: nil)
    }
}

extension StandaloneSearchResultsController {
    override func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard let item = dataSource.itemIdentifier(for: indexPath) else { return }
        if let note = item.content as? ThinkersNote {
            onNoteSelection?(self, note)
        }
    }
}

extension StandaloneSearchResultsController: UISearchBarDelegate {

    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        DispatchQueue.main.asyncDebounce(target: self, after: 0.25) { [weak self] in
            self?.searchForNotes(searchText)
        }
    }
    
    func searchForNotes(_ searchQuery: String? = nil) {

        let client = Client(appID: GlobalConstants.Algolia.appID, apiKey: searchToken)
        let index = client.index(withName: "Notes")

        let textToSearch = searchQuery ?? searchBar.searchTextField.text ?? nil
        
        let query = Query(query: textToSearch)
        index.search(query) { [weak self] content, error in

            guard error == nil else {
                print("Error: \(error?.localizedDescription ?? "")")
                return
            }
            
            guard let content = content else {
                print("Error: empty content in the response")
                return
            }
            
            if let hits = content["hits"] as? [[String: Any]] {
                let notes = hits.compactMap {
                    ThinkersNote.decode(
                        fromDict: $0,
                        documentID: $0["objectID"] as? String ?? ""
                    )
                }
                self?.notes = notes
            }
        }
    }
}
