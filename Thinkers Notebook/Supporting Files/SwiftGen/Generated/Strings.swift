// swiftlint:disable all
// Generated using SwiftGen — https://github.com/SwiftGen/SwiftGen

import Foundation

// swiftlint:disable superfluous_disable_command file_length implicit_return

// MARK: - Strings

// swiftlint:disable explicit_type_interface function_parameter_count identifier_name line_length
// swiftlint:disable nesting type_body_length type_name vertical_whitespace_opening_braces
internal enum Strings {
  /// Account already exist with email
  internal static let accountAlreadyExistWithEmail = Strings.tr("Localizable", "Account already exist with email")
  /// Account Exist
  internal static let accountExist = Strings.tr("Localizable", "Account Exist")
  /// Audio
  internal static let audio = Strings.tr("Localizable", "Audio")
  /// By signing in you accept our Terms of Use and Privacy Policy.
  internal static let bySigningInYouAcceptOurTermsOfUseAndPrivacyPolicy = Strings.tr("Localizable", "By signing in you accept our Terms of Use and Privacy Policy.")
  /// Cancel
  internal static let cancel = Strings.tr("Localizable", "Cancel")
  /// Check Network Connection
  internal static let checkNetworkConnection = Strings.tr("Localizable", "Check Network Connection")
  /// Choose a password to create a new account.
  internal static let chooseAPasswordToCreateANewAccount = Strings.tr("Localizable", "Choose a password to create a new account.")
  /// Continue
  internal static let `continue` = Strings.tr("Localizable", "Continue")
  /// Document
  internal static let document = Strings.tr("Localizable", "Document")
  /// Email Login
  internal static let emailLogin = Strings.tr("Localizable", "Email Login")
  /// Email not verified
  internal static let emailNotVerified = Strings.tr("Localizable", "Email not verified")
  /// Enter your email address
  internal static let enterYourEmailAddress = Strings.tr("Localizable", "Enter your email address")
  /// Enter your full name
  internal static let enterYourFullName = Strings.tr("Localizable", "Enter your full name")
  /// Enter your password below to access your account.
  internal static let enterYourPasswordBelowToAccessYourAccount = Strings.tr("Localizable", "Enter your password below to access your account.")
  /// Error
  internal static let error = Strings.tr("Localizable", "Error")
  /// Your email is already associated with %s
  internal static func errorProviders(_ p1: UnsafePointer<CChar>) -> String {
    return Strings.tr("Localizable", "Error providers", p1)
  }
  /// Facebook Login
  internal static let facebookLogin = Strings.tr("Localizable", "Facebook Login")
  /// Forgot Password?
  internal static let forgotPassword = Strings.tr("Localizable", "Forgot Password?")
  /// Google Login
  internal static let googleLogin = Strings.tr("Localizable", "Google Login")
  /// Let’s Get Started!
  internal static let letSGetStarted = Strings.tr("Localizable", "Let’s Get Started!")
  /// Login
  internal static let login = Strings.tr("Localizable", "Login")
  /// Please check your internet connection and try again.
  internal static let noInternetDescription = Strings.tr("Localizable", "No Internet Description")
  /// OK
  internal static let ok = Strings.tr("Localizable", "OK")
  /// Password
  internal static let password = Strings.tr("Localizable", "Password")
  /// Email with password reset instructions has been sent sucessfully
  internal static let passwordResetSuccess = Strings.tr("Localizable", "Password reset success")
  /// Photo
  internal static let photo = Strings.tr("Localizable", "Photo")
  /// Please go back and login with it
  internal static let pleaseGoBackAndLoginWithIt = Strings.tr("Localizable", "Please go back and login with it")
  /// Privacy Policy
  internal static let privacyPolicy = Strings.tr("Localizable", "Privacy Policy")
  /// Search
  internal static let search = Strings.tr("Localizable", "Search")
  /// Sign in with Email
  internal static let signInWithEmail = Strings.tr("Localizable", "Sign in with Email")
  /// Sign in with Facebook
  internal static let signInWithFacebook = Strings.tr("Localizable", "Sign in with Facebook")
  /// Sign in with Google
  internal static let signInWithGoogle = Strings.tr("Localizable", "Sign in with Google")
  /// Sign Up
  internal static let signUp = Strings.tr("Localizable", "Sign Up")
  /// Sign up or login and start scanning your notes.
  internal static let signUpOrLoginAndStartScanningYourNotes = Strings.tr("Localizable", "Sign up or login and start scanning your notes.")
  /// Sign Up Today
  internal static let signUpToday = Strings.tr("Localizable", "Sign Up Today")
  /// Success
  internal static let success = Strings.tr("Localizable", "Success")
  /// Terms of Use
  internal static let termsOfUse = Strings.tr("Localizable", "Terms of Use")
  /// Text
  internal static let text = Strings.tr("Localizable", "Text")
  /// Thinkers Notebook
  internal static let thinkersNotebook = Strings.tr("Localizable", "Thinkers Notebook")
  /// An internal error occurred during the login process. Please try again or contact support.
  internal static let uknownErrorDescription = Strings.tr("Localizable", "Uknown Error Description")
  /// Unknown Error
  internal static let unknownError = Strings.tr("Localizable", "Unknown Error")
  /// Video
  internal static let video = Strings.tr("Localizable", "Video")
  /// View other sign in options
  internal static let viewOtherSignInOptions = Strings.tr("Localizable", "View other sign in options")
  /// Warning
  internal static let warning = Strings.tr("Localizable", "Warning")
  /// We will send a reset password link to your email.
  internal static let weWillSendAResetPasswordLinkToYourEmail = Strings.tr("Localizable", "We will send a reset password link to your email.")
  /// Welcome Back
  internal static let welcomeBack = Strings.tr("Localizable", "Welcome Back")
  /// What's Your Name?
  internal static let whatSYourName = Strings.tr("Localizable", "What's Your Name?")
  /// Whiteboard
  internal static let whiteboard = Strings.tr("Localizable", "Whiteboard")
  /// Your name will be used when you share notes with others.
  internal static let yourNameWillBeUsedWhenYouShareNotesWithOthers = Strings.tr("Localizable", "Your name will be used when you share notes with others.")

  internal enum AccountSettings {
    /// Apple
    internal static let apple = Strings.tr("Localizable", "AccountSettings.Apple")
    /// Are You Sure?
    internal static let areYouSure = Strings.tr("Localizable", "AccountSettings.AreYouSure")
    /// Camera Roll
    internal static let cameraRoll = Strings.tr("Localizable", "AccountSettings.Camera Roll")
    /// Cancel
    internal static let cancel = Strings.tr("Localizable", "AccountSettings.Cancel")
    /// Change Password
    internal static let changePassword = Strings.tr("Localizable", "AccountSettings.Change Password")
    /// Delete
    internal static let delete = Strings.tr("Localizable", "AccountSettings.Delete")
    /// Delete Account
    internal static let deleteAccount = Strings.tr("Localizable", "AccountSettings.Delete Account")
    /// Are you sure you would like to permenantly delete your account forever?
    internal static let deleteConfirmationMessage = Strings.tr("Localizable", "AccountSettings.DeleteConfirmationMessage")
    /// We will completely erase all informaiton and notes associated with your account. YOU CAN NOT UNDO THIS!
    internal static let doubleDeleteConfirmationMessage = Strings.tr("Localizable", "AccountSettings.DoubleDeleteConfirmationMessage")
    /// EMAIL ADDRESS
    internal static let emailAddress = Strings.tr("Localizable", "AccountSettings.EMAIL ADDRESS")
    /// Facebook
    internal static let facebook = Strings.tr("Localizable", "AccountSettings.Facebook")
    /// Google
    internal static let google = Strings.tr("Localizable", "AccountSettings.Google")
    /// LINKED ACCOUNTS
    internal static let linkedAccounts = Strings.tr("Localizable", "AccountSettings.LINKED ACCOUNTS")
    /// PASSWORD
    internal static let password = Strings.tr("Localizable", "AccountSettings.PASSWORD")
    /// SUBSCRIPTION
    internal static let subscription = Strings.tr("Localizable", "AccountSettings.SUBSCRIPTION")
    /// Take Image
    internal static let takeImage = Strings.tr("Localizable", "AccountSettings.Take Image")
    /// Your Account
    internal static let yourAccount = Strings.tr("Localizable", "AccountSettings.Your Account")
  }

  internal enum Activity {
    /// Dismiss
    internal static let dismiss = Strings.tr("Localizable", "Activity.Dismiss")
    /// Messages
    internal static let messages = Strings.tr("Localizable", "Activity.Messages")
    /// Share your notes with others to get comments and feedback on your ideas!
    internal static let noCommentsSubtitle = Strings.tr("Localizable", "Activity.noCommentsSubtitle")
    /// No Comments
    internal static let noCommentsTitle = Strings.tr("Localizable", "Activity.noCommentsTitle")
    /// You have no unread comments. Time to share more ideas for feedback!
    internal static let noUnreadCommentsSubtitle = Strings.tr("Localizable", "Activity.noUnreadCommentsSubtitle")
    /// No Unread Comments
    internal static let noUnreadCommentsTitle = Strings.tr("Localizable", "Activity.noUnreadCommentsTitle")
    /// What's New
    internal static let whatSNew = Strings.tr("Localizable", "Activity.What's New")
  }

  internal enum ChangeName {
    /// Change Name
    internal static let changeName = Strings.tr("Localizable", "ChangeName.ChangeName")
    /// Enter new name
    internal static let enterNewName = Strings.tr("Localizable", "ChangeName.Enter new name")
    /// Okay
    internal static let okay = Strings.tr("Localizable", "ChangeName.Okay")
    /// Success
    internal static let success = Strings.tr("Localizable", "ChangeName.Success")
    /// Your name has been successfully updated.
    internal static let successMessage = Strings.tr("Localizable", "ChangeName.SuccessMessage")
  }

  internal enum ChangePassword {
    /// Change Password
    internal static let changePassword = Strings.tr("Localizable", "ChangePassword.ChangePassword")
    /// Confirm new password
    internal static let confirmNewPassword = Strings.tr("Localizable", "ChangePassword.Confirm new password")
    /// Enter new password
    internal static let enterNewPassword = Strings.tr("Localizable", "ChangePassword.Enter new password")
    /// Enter old Password
    internal static let enterOldPassword = Strings.tr("Localizable", "ChangePassword.Enter old password")
    /// Okay
    internal static let okay = Strings.tr("Localizable", "ChangePassword.Okay")
    /// Success
    internal static let success = Strings.tr("Localizable", "ChangePassword.Success")
    /// Your password has been successfully updated.
    internal static let successMessage = Strings.tr("Localizable", "ChangePassword.SuccessMessage")
    /// Update
    internal static let update = Strings.tr("Localizable", "ChangePassword.Update")
  }

  internal enum CropAudio {
    /// Crop
    internal static let crop = Strings.tr("Localizable", "CropAudio.Crop")
    /// Delete
    internal static let delete = Strings.tr("Localizable", "CropAudio.Delete")
    /// Crop Audio
    internal static let title = Strings.tr("Localizable", "CropAudio.Title")
    internal enum Delete {
      /// Are you sure you want to delete this audio file?
      internal static let confimration = Strings.tr("Localizable", "CropAudio.Delete.Confimration")
    }
  }

  internal enum FolderDetails {
    /// Bulk Select Notes
    internal static let bulkSelectNotes = Strings.tr("Localizable", "FolderDetails.BulkSelectNotes")
    /// Comments
    internal static let comments = Strings.tr("Localizable", "FolderDetails.Comments")
    /// Date Created
    internal static let dateCreated = Strings.tr("Localizable", "FolderDetails.DateCreated")
    /// Date Modified
    internal static let dateModified = Strings.tr("Localizable", "FolderDetails.DateModified")
    /// Delete Folder
    internal static let deleteFolder = Strings.tr("Localizable", "FolderDetails.DeleteFolder")
    /// Make Public
    internal static let makePublic = Strings.tr("Localizable", "FolderDetails.MakePublic")
    /// Name
    internal static let name = Strings.tr("Localizable", "FolderDetails.Name")
    /// New Note
    internal static let newNote = Strings.tr("Localizable", "FolderDetails.NewNote")
    /// New Subfolder
    internal static let newSubfolder = Strings.tr("Localizable", "FolderDetails.NewSubfolder")
    /// Search
    internal static let search = Strings.tr("Localizable", "FolderDetails.Search")
    /// Sort by
    internal static let sortBy = Strings.tr("Localizable", "FolderDetails.SortBy")
    /// Tags
    internal static let tags = Strings.tr("Localizable", "FolderDetails.Tags")
    /// Type
    internal static let type = Strings.tr("Localizable", "FolderDetails.Type")
  }

  internal enum FolderEdit {
    /// Cancel
    internal static let cancel = Strings.tr("Localizable", "FolderEdit.Cancel")
    /// Choose Image
    internal static let chooseImage = Strings.tr("Localizable", "FolderEdit.Choose Image")
    /// Color
    internal static let color = Strings.tr("Localizable", "FolderEdit.Color")
    /// Create
    internal static let create = Strings.tr("Localizable", "FolderEdit.Create")
    /// Edit Folder
    internal static let editFoler = Strings.tr("Localizable", "FolderEdit.Edit Foler")
    /// Enter a description (optional)
    internal static let enterADescription = Strings.tr("Localizable", "FolderEdit.Enter a description")
    /// Enter folder name
    internal static let enterFolderName = Strings.tr("Localizable", "FolderEdit.Enter folder name")
    /// Folder Description (optional)
    internal static let folderDescriptionOptional = Strings.tr("Localizable", "FolderEdit.Folder Description Optional")
    /// Image
    internal static let image = Strings.tr("Localizable", "FolderEdit.Image")
    /// New Folder
    internal static let newFoler = Strings.tr("Localizable", "FolderEdit.New Foler")
    /// Public Folder
    internal static let publicFolder = Strings.tr("Localizable", "FolderEdit.Public Folder")
    /// Set Color
    internal static let setColor = Strings.tr("Localizable", "FolderEdit.Set Color")
    /// Take Image
    internal static let takeImage = Strings.tr("Localizable", "FolderEdit.Take Image")
    /// Unsplash
    internal static let unsplash = Strings.tr("Localizable", "FolderEdit.Unsplash")
    /// Update
    internal static let update = Strings.tr("Localizable", "FolderEdit.Update")
  }

  internal enum Main {
    /// Cancel
    internal static let cancel = Strings.tr("Localizable", "Main.Cancel")
    /// Capture
    internal static let capture = Strings.tr("Localizable", "Main.Capture")
    /// Confirm
    internal static let confirm = Strings.tr("Localizable", "Main.Confirm")
    /// Delete
    internal static let delete = Strings.tr("Localizable", "Main.Delete")
    /// Are you sure you would like to delete this folder? Everything within this folder will be deleted.
    internal static let deleteFolderConfirmation = Strings.tr("Localizable", "Main.DeleteFolderConfirmation")
    /// Are you sure you would like to delete this note?
    internal static let deleteNoteConfirmation = Strings.tr("Localizable", "Main.DeleteNoteConfirmation")
    /// Folders
    internal static let folders = Strings.tr("Localizable", "Main.Folders")
    /// Messages
    internal static let messages = Strings.tr("Localizable", "Main.Messages")
    /// Move Notes
    internal static let moveNotes = Strings.tr("Localizable", "Main.MoveNotes")
    /// New
    internal static let new = Strings.tr("Localizable", "Main.New")
    /// Notes
    internal static let notes = Strings.tr("Localizable", "Main.Notes")
    /// Recent
    internal static let recent = Strings.tr("Localizable", "Main.Recent")
    /// Rename
    internal static let rename = Strings.tr("Localizable", "Main.Rename")
    /// See All
    internal static let seeAll = Strings.tr("Localizable", "Main.SeeAll")
  }

  internal enum ManageTags {
    /// Add Tag
    internal static let addTag = Strings.tr("Localizable", "ManageTags.Add Tag")
    /// Cancel
    internal static let cancel = Strings.tr("Localizable", "ManageTags.Cancel")
    /// Delete
    internal static let delete = Strings.tr("Localizable", "ManageTags.Delete")
    /// Are you sure you would like to delete %@?
    internal static func deleteTagConfirmationMessage(_ p1: Any) -> String {
      return Strings.tr("Localizable", "ManageTags.DeleteTagConfirmationMessage", String(describing: p1))
    }
    /// Edit
    internal static let edit = Strings.tr("Localizable", "ManageTags.Edit")
    /// Manage Tags
    internal static let manageTags = Strings.tr("Localizable", "ManageTags.Manage Tags")
  }

  internal enum Note {
    /// Cancel
    internal static let cancel = Strings.tr("Localizable", "Note.Cancel")
    /// This not is set to private. Would you like to set this note to public to enable sharing?
    internal static let changeToPublicConfirmation = Strings.tr("Localizable", "Note.ChangeToPublicConfirmation")
    /// Comments
    internal static let comments = Strings.tr("Localizable", "Note.Comments")
    /// Delete
    internal static let delete = Strings.tr("Localizable", "Note.Delete")
    /// Are you sure you would like to delete this note?
    internal static let deleteNoteConfirmation = Strings.tr("Localizable", "Note.DeleteNoteConfirmation")
    /// Last Change
    internal static let lastChange = Strings.tr("Localizable", "Note.Last Change")
    /// Make Public
    internal static let makePublic = Strings.tr("Localizable", "Note.Make Public")
    /// Open Shared Note
    internal static let openSharedNote = Strings.tr("Localizable", "Note.OpenSharedNote")
    /// Share
    internal static let share = Strings.tr("Localizable", "Note.Share")
  }

  internal enum NoteEdit {
    /// Add
    internal static let add = Strings.tr("Localizable", "NoteEdit.Add")
    /// Add Tag
    internal static let addTag = Strings.tr("Localizable", "NoteEdit.Add Tag")
    /// Back
    internal static let back = Strings.tr("Localizable", "NoteEdit.Back")
    /// Enter a description
    internal static let descriptionPlaceholder = Strings.tr("Localizable", "NoteEdit.descriptionPlaceholder")
    /// Edit Note
    internal static let editNote = Strings.tr("Localizable", "NoteEdit.Edit Note")
    /// Enter note title
    internal static let namePlaceholder = Strings.tr("Localizable", "NoteEdit.NamePlaceholder")
    /// No Folder
    internal static let noFolder = Strings.tr("Localizable", "NoteEdit.noFolder")
    /// Note Description (optional)
    internal static let noteDescriptionInfoTitle = Strings.tr("Localizable", "NoteEdit.noteDescriptionInfoTitle")
    /// Public Note
    internal static let publicNote = Strings.tr("Localizable", "NoteEdit.publicNote")
    /// Enter tag name
    internal static let tagNamePlaceholder = Strings.tr("Localizable", "NoteEdit.tagNamePlaceholder")
    /// Tags
    internal static let tags = Strings.tr("Localizable", "NoteEdit.Tags")
    /// Update
    internal static let update = Strings.tr("Localizable", "NoteEdit.Update")
  }

  internal enum Settings {
    /// App Introduction
    internal static let appIntroduction = Strings.tr("Localizable", "Settings.App Introduction")
    /// Are you sure you would like to logout?
    internal static let areYouSureYouWouldLikeToLogout = Strings.tr("Localizable", "Settings.Are you sure you would like to logout?")
    /// Cancel
    internal static let cancel = Strings.tr("Localizable", "Settings.Cancel")
    /// Developer Website
    internal static let developerWebsite = Strings.tr("Localizable", "Settings.Developer Website")
    /// Help & Support
    internal static let helpSupport = Strings.tr("Localizable", "Settings.Help & Support")
    /// Logout
    internal static let logout = Strings.tr("Localizable", "Settings.Logout")
    /// Privacy Policy
    internal static let privacyPolicy = Strings.tr("Localizable", "Settings.Privacy Policy")
    /// Settings
    internal static let settings = Strings.tr("Localizable", "Settings.Settings")
    /// THINKERS Notebook
    internal static let thinkersNotebook = Strings.tr("Localizable", "Settings.THINKERS Notebook")
    /// THINKERS Workshop
    internal static let thinkersWorkshop = Strings.tr("Localizable", "Settings.THINKERS Workshop")
  }

  internal enum Subscriptions {
    /// *Terms of Use* and *Privacy Policy*
    internal static let bottomText = Strings.tr("Localizable", "Subscriptions.BottomText")
    /// Close
    internal static let close = Strings.tr("Localizable", "Subscriptions.Close")
    /// Privacy Policy
    internal static let privacyPolicy = Strings.tr("Localizable", "Subscriptions.PrivacyPolicy")
    /// Start your 3 day free trial.
    internal static let subtitle = Strings.tr("Localizable", "Subscriptions.Subtitle")
    /// Terms of Use
    internal static let termsOfUse = Strings.tr("Localizable", "Subscriptions.TermsOfUse")
    /// Unlock Every Feature
    internal static let title = Strings.tr("Localizable", "Subscriptions.Title")
  }

  internal enum TagEdit {
    /// Add
    internal static let add = Strings.tr("Localizable", "TagEdit.Add")
    /// Add Tag
    internal static let addTag = Strings.tr("Localizable", "TagEdit.Add Tag")
    /// Cancel
    internal static let cancel = Strings.tr("Localizable", "TagEdit.Cancel")
    /// Edit Tag
    internal static let editTag = Strings.tr("Localizable", "TagEdit.Edit Tag")
    /// Enter Tag Name
    internal static let enterTagName = Strings.tr("Localizable", "TagEdit.Enter Tag Name")
    /// Update
    internal static let update = Strings.tr("Localizable", "TagEdit.Update")
  }
}
// swiftlint:enable explicit_type_interface function_parameter_count identifier_name line_length
// swiftlint:enable nesting type_body_length type_name vertical_whitespace_opening_braces

// MARK: - Implementation Details

extension Strings {
  private static func tr(_ table: String, _ key: String, _ args: CVarArg...) -> String {
    let format = BundleToken.bundle.localizedString(forKey: key, value: nil, table: table)
    return String(format: format, locale: Locale.current, arguments: args)
  }
}

// swiftlint:disable convenience_type
private final class BundleToken {
  static let bundle: Bundle = {
    #if SWIFT_PACKAGE
    return Bundle.module
    #else
    return Bundle(for: BundleToken.self)
    #endif
  }()
}
// swiftlint:enable convenience_type
