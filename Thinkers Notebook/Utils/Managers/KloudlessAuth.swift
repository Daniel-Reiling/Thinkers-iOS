//
//  KloudlessAuth.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 10/30/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation
import FirebaseFunctions
import SwiftKeychainWrapper

class KloudlessAuth {

    enum KloudlessAuthError: Error {
        case unknown
    }

    func getKloudlessAuthToken(completion: @escaping (Result<String, Error>) -> Void) {
        if let token = KeychainWrapper.standard.string(forKey: GlobalConstants.Keychain.kloudlessAuthToken(with: UserManager.userID)) {
            Logger.log(level: .info, "Found stored kloudless auth token: \(token)")
            completion(.success(token))
        } else {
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

                completion(.failure(KloudlessAuthError.unknown))
            }
        }
    }

    func preloadAuthToken() {
        if let token = KeychainWrapper.standard.string(forKey: GlobalConstants.Keychain.kloudlessAuthToken(with: UserManager.userID)) {
            Logger.log(level: .info, "Found stored kloudless auth token: \(token)")
        } else {
            Functions.functions().httpsCallable("getAuthToken").call { (result, error) in
                if error != nil { return }
                if let data = result?.data as? [String: String] {
                    if let token = data["token"] {
                        KeychainWrapper.standard.set(token, forKey: GlobalConstants.Keychain.kloudlessAuthToken(with: UserManager.userID))
                        return
                    }
                }
            }
        }
    }
}
