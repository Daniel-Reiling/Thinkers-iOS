//
//  DataSyncAuth.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 2/9/21.
//  Copyright © 2021 Thinkers Manifesto. All rights reserved.
//

import FirebaseFunctions
import Foundation

struct DataSyncAuth {
    
    enum DataSyncAuthError: Error {
        case unknown
    }
    
    static func getAuthToken(completion: @escaping (Result<String, Error>) -> Void) {
        Functions.functions().httpsCallable("getAuthToken").call { (result, error) in

            if let error = error {
                completion(.failure(error))
                return
            }

            if let data = result?.data as? [String: String] {
                if let token = data["token"] {
                    completion(.success(token))
                    return
                }
            }

            completion(.failure(DataSyncAuthError.unknown))
        }
    }
}
