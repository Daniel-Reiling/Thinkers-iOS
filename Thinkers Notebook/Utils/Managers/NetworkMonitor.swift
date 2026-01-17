//
//  NetworkMonitor.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 1/2/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation
import Network

class NetworkMonitor: NSObject {
    // MARK: - Shared Instance
    static let shared = NetworkMonitor()

    // MARK: - Public Properties
    var isConnected: Bool = true

    // MARK: - Private Properties
    private let monitor = NWPathMonitor()

    // MARK: - Initializers
    override init() {
        super.init()

        monitor.pathUpdateHandler = { path in
            if path.status == .satisfied {
                self.isConnected = true
            } else {
                self.isConnected = false
            }
        }

        let queue = DispatchQueue(label: "Monitor")
        monitor.start(queue: queue)
    }
}
