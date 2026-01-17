//
//  LoginManager.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 1/14/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import AuthenticationServices
import FBSDKCoreKit
import FBSDKLoginKit
import FirebaseAnalytics
import FirebaseAuth
import FirebaseFirestore
import FirebaseFunctions
import Foundation
import SwiftKeychainWrapper

private enum Function: String {
    case nameForAccount
    case getSearchKey
}

/// Handles all login and signup interactions with Firebase Auth and Firestore
class AuthenticationManager {
    
    // MARK: - Shared Instance
    static let shared = AuthenticationManager()

    // MARK: - Values
    enum Constants {
        static let facebookImageURLStart = "http://graph.facebook.com/"
        static let facebookImageURLEnd = "/picture?type=large"
    }

    enum KeychainKey {
        static let appleSignInName = "apple_sign_in_name"
        static let appleSignInEmail = "apple_sign_in_email"
    }

    // MARK: - Types
    enum LoginError: Error {

        case unknown
        case noNetwork
        case emailNotVerified
        case accountAlreadyExistWithEmail
        case accountDoesNotExist
        case version2AccountExist

        var localizedName: String {
            switch self {
            case .unknown: return Strings.unknownError
            case .noNetwork: return Strings.checkNetworkConnection
            case .emailNotVerified: return ""
            case .accountAlreadyExistWithEmail: return "An account already exist using the provided email using another login method (Google, Apple, etc.)."
            case .accountDoesNotExist: return ""
            case .version2AccountExist: return "Version 2 Account Exist"
            }
        }
        
        var localizedDescription: String {
            switch self {
            case .unknown: return "Unknown error has occured."
            case .noNetwork: return "There is a problem with the network connection."
            case .emailNotVerified: return "Email has not been verified. Please verify your email and try again."
            case .accountAlreadyExistWithEmail: return "An account already exist using the provided email using another login method (Google, Apple, etc.)."
            case .accountDoesNotExist: return "An account does not exist using the provided credentials."
            case .version2AccountExist: return "Version 2 Account Exist"
            }
        }
    }

    typealias UserCreationCompletion = (Result<ThinkersUser, LoginError>, Bool?) -> Void
    typealias UserLoginCompletion = (Result<ThinkersUser, LoginError>, Bool?) -> Void
    typealias PasswordResetCompletion = (Error?) -> Void
    typealias EmailVerificationCompletion = (Error?) -> Void
    typealias EmailAccountCheckCompletion = (Result<Bool, Error>) -> Void

    // MARK: - Generic Login
    func loginWithProvider(_ provider: FirebaseAuthLoginProvider,
                           fromViewController viewController: UIViewController,
                           completion: @escaping (Result<AuthCredential, Error>) -> Void) {

        switch provider {
        case .facebook:
            facebookLoginFlow(fromController: viewController) { (result) in
                switch result {
                case .failure(let error):
                    completion(.failure(error))
                case .success(let credential):
                    completion(.success(credential))
                }
            }
        case .google: break
        case .apple: break
        default: break
        }

    }

    // MARK: - Email Login

    /// Check if email address is associated with an Email/Password account in Firebase
    ///
    /// - Parameters:
    ///     - email: Email to check in firebase for email/password account.
    ///     - completion: Completion handler that accepts Bool (if account has email/password account) and LoginError (If account has another provider associated with it).
    func passwordAccountExist(for email: String, completion: @escaping (Result<[String], Error>) -> Void) {
        guard NetworkMonitor.shared.isConnected else {
            DispatchQueue.main.async {
                print("NO NETWORK")
                completion(.failure(LoginError.noNetwork))
            }
            return
        }

        Auth.auth().fetchSignInMethods(forEmail: email) { providers, error in
            guard error == nil else {
                DispatchQueue.main.async {
                    completion(.failure(error!))
                }
                return
            }

            guard let providers = providers else {
                DispatchQueue.main.async {
                    completion(.failure(LoginError.unknown))
                }
                return
            }

            DispatchQueue.main.async {
                completion(.success(providers))
            }
        }
    }

    /// Uses cloud function to retrieve the name on the account for the given email
    ///
    /// - Parameters:
    ///     - email: Email associated with account we are searching the name for.
    ///     - completion: Completion handler that accepts Result type containing list of providers or nil.
    func retrieveNameOnAccount(with email: String, completion: @escaping (Result<String, Error>) -> Void) {

        let emailData = [
            "emailAddress": email
        ]

        https(function: Function.nameForAccount).call(emailData) { result, error in
            guard error == nil else {
                completion(.failure(error!))
                return
            }

            guard let data = result?.data as? [String: Any] else {
                completion(.failure(LoginError.unknown))
                return
            }

            if let error = data["error"] as? String {
                print("Error retrieving name: \(error)")
                completion(.failure(LoginError.unknown))
                return
            }

            if let name = data["name"] as? String {
                completion(.success(name))
                return
            }
        }
    }

    /// Creates new user in Firebase Auth and Firestore
    func createUser(name: String, email: String, password: String, completion: @escaping UserCreationCompletion) {

        guard NetworkMonitor.shared.isConnected else {
            DispatchQueue.main.async {
                completion(.failure(LoginError.noNetwork), nil)
            }
            return
        }

        Auth.auth().createUser(withEmail: email, password: password) { result, error in
            
            guard let result = result, error == nil else {
                DispatchQueue.main.async {
                    completion(.failure(LoginError.unknown), nil)
                }
                return
            }

            Logger.event(.accountCreated)

            result.user.sendEmailVerification { error in
                guard error == nil else {
                    DispatchQueue.main.async {
                        completion(.failure(LoginError.unknown), nil)
                    }
                    return
                }

                var overridingComponents = UserCreationOverridingComponents()
                overridingComponents.name = name

                self.verifyUserExistInFirestore(firebaseUser: result.user, overridingComponents: overridingComponents, completion: completion)
            }
        }
    }

    /// Logs in a user to FirebaseAuth while verifying the user object exist in Firestore
    func loginUser(withEmail email: String, andPassword password: String, completion: @escaping UserLoginCompletion) {

        guard NetworkMonitor.shared.isConnected else {
            DispatchQueue.main.async {
                completion(.failure(LoginError.noNetwork), nil)
            }
            return
        }

        Auth.auth().signIn(withEmail: email, password: password) { [weak self] result, error in

            guard let self = self else {
                completion(.failure(LoginError.unknown), nil)
                return
            }

            if let error = error {
                Logger.error(error)
                completion(.failure(LoginError.unknown), nil)
                return
            }

            guard let firebaseUser = result?.user else {
                completion(.failure(LoginError.unknown), nil)
                return
            }

            self.testFirestoreForVersion2Account(firebaseUser.uid) { (result) in

                switch result {
                case .failure(let error):
                    Logger.log(level: .warn, "Error checking if version 2 account exist with error: \(error.localizedDescription)")
                    completion(.failure(LoginError.unknown), nil)
                case .success(let version2AccountExist):
                    if version2AccountExist {
                        completion(.failure(LoginError.version2AccountExist), nil)
                    } else {
                        Server.update.doesUserExist(userID: firebaseUser.uid) { verifiedUser in

                            guard let user = verifiedUser else {
                                 DispatchQueue.main.async { completion(.failure(LoginError.unknown), nil) }
                                 return
                             }

                             DispatchQueue.main.async { completion(.success(user), nil) }
                        }
                    }
                }
            }
        }
    }

    /// Sends password reset email for specified email address
    func handlePasswordReset(forEmail email: String, completion: @escaping PasswordResetCompletion) {

        guard NetworkMonitor.shared.isConnected else {
            DispatchQueue.main.async {
                completion(LoginError.noNetwork)
            }
            return
        }

        Auth.auth().sendPasswordReset(withEmail: email) { error in
            guard error == nil else {
                DispatchQueue.main.async {
                    completion(LoginError.unknown)
                }
                return
            }

            DispatchQueue.main.async {
                completion(nil)
            }
        }
    }

    // MARK: - Apple Login
    func appleLoginFlow(with authorization: ASAuthorization, nonce: String, completion: @escaping (Result<AuthCredential, Error>) -> Void) {

        //
        //  Apple only returns name and email the FIRST time a user logs in with Apple for an app.
        //  After the first time, there is no way at all to get them, so we save them in KeyChain
        //  just in case the auth does not go through.
        //
        storeUserDataFromInitialUserResponse(authorization: authorization)

        guard let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential else {
            completion(.failure(LoginError.unknown))
            return
        }

        guard let appleIDToken = appleIDCredential.identityToken else {
            completion(.failure(LoginError.noNetwork))
            return
        }

        guard let idTokenString = String(data: appleIDToken, encoding: .utf8) else {
            completion(.failure(LoginError.noNetwork))
            return
        }

        completion(.success(OAuthProvider.credential(withProviderID: "apple.com", idToken: idTokenString, rawNonce: nonce)))
    }

    func appleLogin(with authorization: ASAuthorization, nonce: String, completion: @escaping UserLoginCompletion) {

        guard NetworkMonitor.shared.isConnected else {
            DispatchQueue.main.async {
                completion(.failure(LoginError.noNetwork), nil)
            }
            return
        }

        //
        //  Apple only returns name and email the FIRST time a user logs in with Apple for an app.
        //  After the first time, there is no way at all to get them, so we save them in KeyChain
        //  just in case the auth does not go through.
        //
        storeUserDataFromInitialUserResponse(authorization: authorization)

        guard let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential else {
            completion(.failure(LoginError.noNetwork), nil)
            return
        }

        guard let appleIDToken = appleIDCredential.identityToken else {
            completion(.failure(LoginError.noNetwork), nil)
            return
        }

        guard let idTokenString = String(data: appleIDToken, encoding: .utf8) else {
            completion(.failure(LoginError.noNetwork), nil)
            return
        }

        // See if we can get he name and email from keychain
        let name = KeychainWrapper.standard.string(forKey: KeychainKey.appleSignInName)
        let email = KeychainWrapper.standard.string(forKey: KeychainKey.appleSignInEmail)

        var overridingComponents = UserCreationOverridingComponents()
        overridingComponents.name = name
        overridingComponents.email = email

        let credential = OAuthProvider.credential(withProviderID: "apple.com", idToken: idTokenString, rawNonce: nonce)
        self.firebaseAuthWithCredential(credential: credential, withOverridingComponents: overridingComponents, completion: completion)
    }

    // MARK: - Facebook Login

    /// Preforms login flow for facebook and returns AuthCredential
    private func facebookLoginFlow(fromController controller: UIViewController,
                                   completion: @escaping (Result<AuthCredential, Error>) -> Void) {

        LoginManager().logIn(permissions: ["email", "public_profile"], from: controller) { result, error in

            guard let result = result, result.isCancelled == false, error == nil else {
                completion(.failure(LoginError.unknown))
                return
            }

            // Get data from facebook
            guard let tokenString = AccessToken.current?.tokenString else {
                completion(.failure(LoginError.unknown))
                return
            }

            completion(.success(FacebookAuthProvider.credential(withAccessToken: tokenString)))
        }
    }

    func facebookLogin(from controller: UIViewController, completion: @escaping UserLoginCompletion) {

        let loginManager = LoginManager()
        loginManager.logOut()
        
        let nonce = UUID().uuidString
        
        guard
            let configuration = LoginConfiguration(
                permissions: ["email", "public_profile"],
                tracking: .limited,
                nonce: nonce
            )
        else {
            completion(.failure(LoginError.unknown), nil)
            return
        }
    
        loginManager.logIn(
            viewController: controller,
            configuration: configuration
        ) { result in
            switch result {
            case .cancelled, .failed:
                completion(.failure(LoginError.unknown), nil)
            case .success:
                
                guard
                    let tokenString = AuthenticationToken.current?.tokenString
                else {
                    completion(.failure(LoginError.unknown), nil)
                    return
                }

                let credential = FacebookAuthProvider.credential(withAccessToken: tokenString)
                
                var overridingComponents = UserCreationOverridingComponents()
                if let facebookUserID = AccessToken.current?.userID {
                    overridingComponents.imageURL = Constants.facebookImageURLStart + facebookUserID + Constants.facebookImageURLEnd
                }
                
                self.firebaseAuthWithCredential(credential: credential, withOverridingComponents: overridingComponents, completion: completion)
            }
        }
    }

    // MARK: - Google Login
    func googleLogin(with credential: AuthCredential, overridingComponents components: UserCreationOverridingComponents? = nil, completion: @escaping UserLoginCompletion) {
        self.firebaseAuthWithCredential(credential: credential, withOverridingComponents: components, completion: completion)
    }

    // MARK: - Firebase Auth Flow
    private func firebaseAuthWithCredential(credential: AuthCredential,
                                            withOverridingComponents components: UserCreationOverridingComponents? = nil,
                                            completion: @escaping UserLoginCompletion) {

        Auth.auth().signIn(with: credential) { result, error in
            guard error == nil else {
                if let error = error {
                    print("ERROR: \(error.localizedDescription)")
                    print("ERROR: \(error)")

                    if error.localizedDescription.contains("exist") {
                        DispatchQueue.main.async {
                            completion(.failure(LoginError.accountAlreadyExistWithEmail), nil)
                        }
                    } else {
                        DispatchQueue.main.async {
                            completion(.failure(LoginError.unknown), nil)
                        }
                    }
                }
                return
            }

            guard let result = result else {
                DispatchQueue.main.async {
                    completion(.failure(LoginError.unknown), nil)
                }
                return
            }

            //
            //  At this point we know that the user is logged in with Firebase, from here we just verify we have the user in Firestore
            //

            Logger.event(.accountLogin)

            self.verifyUserExistInFirestore(firebaseUser: result.user, overridingComponents: components, completion: completion)
        }
    }

    private func verifyUserExistInFirestore(firebaseUser: User,
                                            overridingComponents: UserCreationOverridingComponents? = nil,
                                            completion: @escaping UserLoginCompletion) {

        // We need to check if a user still has old account from version 2 of the app.
        testFirestoreForVersion2Account(firebaseUser.uid) { (result) in

            switch result {
            case .failure(let error):
                Logger.log(level: .warn, "Did recieve error checking for version 2 account: \(error.localizedDescription)")
                completion(.failure(LoginError.unknown), nil)
            case .success(let version2AccountExist):
                if version2AccountExist {
                    completion(.failure(LoginError.version2AccountExist), nil)
                } else {

                    // No old account, now just verify the account exist
                    Server.update.doesUserExist(userID: firebaseUser.uid) { foundUser in
                        if let verifiedUser = foundUser {
                            completion(.success(verifiedUser), nil)
                        } else {
                            self.createNewUser(fromFirebaseUser: firebaseUser, overridingComponents: overridingComponents, completion: completion)
                        }
                    }
                }
            }
        }
    }

    private func createNewUser(fromFirebaseUser user: User,
                               overridingComponents: UserCreationOverridingComponents? = nil,
                               completion: @escaping UserLoginCompletion) {

        let components = overridingComponents ?? UserCreationOverridingComponents()
        let newUser = ThinkersUser.createNewUser(fromFirebaseUser: user, overridingComponents: components)

        Logger.event(.accountCreated)

        Server.update.addUser(newUser) { error in
            guard error == nil else {
                DispatchQueue.main.async {
                    completion(.failure(LoginError.unknown), nil)
                }
                return
            }

            DispatchQueue.main.async {
                completion(.success(newUser), true)
            }
        }
    }
}

// MARK: - Apple Login Helpers
extension AuthenticationManager {

    private func fullNameFromComponents(components: PersonNameComponents) -> String? {
        var name = ""
        name.append(components.givenName ?? "")
        name.append(" \(components.familyName ?? "")")
        return (name == "" || name == " ") ? nil : name
    }

    private func storeUserDataFromInitialUserResponse(authorization: ASAuthorization) {
        guard let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential else {
            return
        }

        if let nameComponents = appleIDCredential.fullName {
            if let name = fullNameFromComponents(components: nameComponents) {
                KeychainWrapper.standard.set(name, forKey: KeychainKey.appleSignInName)
            }
        }

        if let email = appleIDCredential.email {
            KeychainWrapper.standard.set(email, forKey: KeychainKey.appleSignInEmail)
        }
    }

    func fetchSignInMethods(for email: String?, completion: @escaping (Result<[String], Error>) -> Void) {

        guard let email = email else {
            completion(.failure(LoginError.unknown))
            return
        }

        Auth.auth().fetchSignInMethods(forEmail: email, completion: { providers, error in
            if let error = error {
                completion(.failure(error))
            } else if let providers = providers {
                completion(.success(providers))
            } else {
                completion(.success([]))
            }
        })
    }

    func testFirestoreForVersion2Account(_ userID: String, completion: @escaping (Result<Bool, Error>) -> Void) {

        Firestore.firestore().collection(FirebaseKeys.Collections.users).document(userID).getDocument { (snapshot, error) in

            if let error = error {
                completion(.failure(error))
                return
            }

            guard let snapshot = snapshot else {
                completion(.failure(LoginError.unknown))
                return
            }

            guard let data = snapshot.data() else {
                completion(.success(false))
                return
            }

            if data["uid"] != nil {
                completion(.success(true))
            } else {
                completion(.success(false))
            }
        }
    }

    func testLocalOldAppExisted() -> Bool {
        if UserDefaults.standard.value(forKey: "launchCount") != nil {
            return true
        }
        return false
    }
}

// MARK: - Firebase helper functions

extension AuthenticationManager {
    private func https(function: Function) -> HTTPSCallable {
        Functions.functions().httpsCallable(function.rawValue)
    }
}

// MARK: - Algolia functions

extension AuthenticationManager {
    func getSearchToken(_ completion: @escaping (Result<String, Error>) -> Void) {
        https(function: Function.getSearchKey).call { (result, error) in
            if let error = error as NSError? {
                if error.domain == FunctionsErrorDomain,
                    let code = FunctionsErrorCode(rawValue: error.code),
                    let details = error.userInfo[FunctionsErrorDetailsKey] {
                    
                    let message = error.localizedDescription
                    print("Error: \(code), \(message), \(details)")
                    completion(.failure(error))
                }
            }
            if let data = result?.data as? [String: String], let key = data["key"] {
                Logger.log(level: .info, "Algolia key: \(key)")
                completion(.success(key))
            }
        }
    }
}
