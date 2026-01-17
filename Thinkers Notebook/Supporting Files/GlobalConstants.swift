//
//  Constants.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 09/04/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

struct GlobalConstants {

    // MARK: - Types

    /// Type of build for determining if susbcription is required for captures, etc.
    enum BuildType {
        case production
        case subscriptionIgnoring
    }

    // MARK: - Values

    struct AppConfiguration {
        static let buildType = BuildType.production
        static let appStoreID = "REMOVED"
        static let freeCaptureLimit = -1
        static let appGroupID = "REMOVED"
        static let keychainSharingGroupID = "REMOVED"
    }

    struct WidgetKind {
        static let quickCaptureWidget = "QuickCaptureWidget"
        static let quickCaptureGridWidget = "QuickCaptureGridWidget"
        static let recentNotesWidget = "RecentNotesWidget"
        static let commentsWidget = "CommentsWidget"
    }

    struct MainFolderInformation {
        static let name = "INBOX"
        static let description = "This is your Inbox. New notes will show up here and this folder will never be sharable."
    }

    struct UniversalLinks {
        static let mainPage = "https://mythinkers.app/notes"
        static let appGuide = "https://mythinkers.app/appguide"
        static let subscriptionPage = "https://mythinkers.app/thinkersplus"
        static let messagesPage = "https://mythinkers.app/messages"
        static let captureThinkers = "https://mythinkers.app"
        static let capturePhoto = "https://mythinkers.app/photocapture"
        static let captureWhiteboard = "https://mythinkers.app/whiteboardcapture"
        static let captureDocument = "https://mythinkers.app/documentcapture"
        static let captureAudio = "https://mythinkers.app/audiocapture"
        static let captureVideo = "https://mythinkers.app/videocapture"
        static let captureText = "https://mythinkers.app/textcapture"
        static let newFolder = "https://mythinkers.app/newfolder"
    }

    struct OnboardingInformation {
        static let newFolderName = "My First Folder"
        static let newNoteName = "My First Capture"
    }

    struct Links {
        static let help = "https://support.mythinkers.app"
        static let privacyPolicy = "https://mythinkers.app/privacy"
        static let termsOfService = "https://mythinkers.app/tos"
        static let developerWebsite = "https://mythinkers.app"
        static let workshop = "https://www.thinkers-workshop.com"
        static let notebook = "https://thinkersnotebook.com/discount/VY9NBF4CSZ3W"
        static let reportBetaBug = "https://zfrmz.com/u11TnMBcKAGaSQ2yNJmX"

        static let paywallVideo = "https://firebasestorage.googleapis.com/v0/b/thinkersnotebook.appspot.com/o/paywall-video%2Fpaywall_header_video.mp4?alt=media&token=cb66c3a5-465d-45a9-9362-3702204271b3"
    }

    struct DefaultSocialMetadataImageURLs {
        static let primaryDefault = "https://firebasestorage.googleapis.com/v0/b/thinkersnotebook.appspot.com/o/social_metadata_og_default_images%2FTHINKERS.jpg?alt=media&token=e2b9ee66-701a-47a1-b95f-92acd6c4df43"

        static let thinkers = "https://firebasestorage.googleapis.com/v0/b/thinkersnotebook.appspot.com/o/social_metadata_og_default_images%2FTHINKERS.jpg?alt=media&token=e2b9ee66-701a-47a1-b95f-92acd6c4df43"
        static let photo = "https://firebasestorage.googleapis.com/v0/b/thinkersnotebook.appspot.com/o/social_metadata_og_default_images%2FPhoto.jpg?alt=media&token=08cedd77-726f-45ce-a67d-768021936929"
        static let document = "https://firebasestorage.googleapis.com/v0/b/thinkersnotebook.appspot.com/o/social_metadata_og_default_images%2FDocument.jpg?alt=media&token=e4348c83-bea6-45bc-92d7-7184754fe189"
        static let whiteboard = "https://firebasestorage.googleapis.com/v0/b/thinkersnotebook.appspot.com/o/social_metadata_og_default_images%2FWhiteboard.jpg?alt=media&token=311885b4-795c-4238-a12a-765f4b4fedb3"
        static let audio = "https://firebasestorage.googleapis.com/v0/b/thinkersnotebook.appspot.com/o/social_metadata_og_default_images%2FAudio.jpg?alt=media&token=18853fa7-3849-4a7b-99fe-a5d4ea9db032"
        static let video = "https://firebasestorage.googleapis.com/v0/b/thinkersnotebook.appspot.com/o/social_metadata_og_default_images%2FVideo.jpg?alt=media&token=642d7e54-f8f9-4ade-b8e6-7637e0cb7ab9"
        static let text = "https://firebasestorage.googleapis.com/v0/b/thinkersnotebook.appspot.com/o/social_metadata_og_default_images%2FText.jpg?alt=media&token=ac539922-fcb4-46c0-aa90-80ed7a0b8413"

        static let red = "https://firebasestorage.googleapis.com/v0/b/thinkersnotebook.appspot.com/o/social_metadata_og_default_images%2FRed.jpg?alt=media&token=b0265e70-1999-494a-ae99-63a034ba87d1"
        static let blue = "https://firebasestorage.googleapis.com/v0/b/thinkersnotebook.appspot.com/o/social_metadata_og_default_images%2FBlue.jpg?alt=media&token=4e75c013-11ee-430a-bb2d-3949a07649f7"
        static let green = "https://firebasestorage.googleapis.com/v0/b/thinkersnotebook.appspot.com/o/social_metadata_og_default_images%2FGreen.jpg?alt=media&token=3ae9d88d-a865-4dc1-b658-fe26ad6616f7"
        static let purple = "https://firebasestorage.googleapis.com/v0/b/thinkersnotebook.appspot.com/o/social_metadata_og_default_images%2FPurple.jpg?alt=media&token=9eea23a3-c3bd-4270-8a5f-6824a4b607a6"
        static let orange = "https://firebasestorage.googleapis.com/v0/b/thinkersnotebook.appspot.com/o/social_metadata_og_default_images%2FOrange.jpg?alt=media&token=9064e04f-375d-476e-9361-e24b04742578"
        static let yellow = "https://firebasestorage.googleapis.com/v0/b/thinkersnotebook.appspot.com/o/social_metadata_og_default_images%2FYellow.jpg?alt=media&token=5c7f8dbc-b6a1-4b57-9a6d-57beaf5add3d"
        static let indego = "https://firebasestorage.googleapis.com/v0/b/thinkersnotebook.appspot.com/o/social_metadata_og_default_images%2FIndego.jpg?alt=media&token=df39be49-4072-4e01-b497-bb8c6b98829f"
        static let teal = "https://firebasestorage.googleapis.com/v0/b/thinkersnotebook.appspot.com/o/social_metadata_og_default_images%2FTeal.jpg?alt=media&token=0b3e0fd2-c560-41be-bb6e-b1424af7385c"
        static let gray = "https://firebasestorage.googleapis.com/v0/b/thinkersnotebook.appspot.com/o/social_metadata_og_default_images%2FGray.jpg?alt=media&token=011bee86-e24b-46b6-8f1e-3c70873b2b3c"
    }

    struct RevenueCat {
        static let publicSDKKey = "REMOVED"
    }

    struct Unsplash {
        static let accessKey = "REMOVED"
        static let secretKey = "REMOVED"
    }

    struct UserDefaultKeys {
        static let lastAnnouncementDismissDate = "lastAnnouncementDismissDate"
        static let lastNotificationDismissDate = "lastNotificationDismissDate"
        static let notificationDismissList = "notificationDismissList"
        static let interfaceListMode = "interfaceListMode"
        static let hasShownWhatsNext = "hasShownWhatsNext"
        static let hasShownInitialPaywall = "hasShownInitialPaywall"
        static let largerThan6Folders = "largerThanSixFolders"
        static let queuedUploads = "queuedUploads"
        static let hasSelectedLearnMore = "hasSelectedLearnMore"
        static let hasDismissedNotificationPromt = "hasDismissedNotificationPromt"
        static let showOnlyUnreadComments = "showOnlyUnreadComments"
        static let thinkersCaptureType = "thinkersCaptureType"
        static let autoCaptureEnabled = "autoCaptureEnabled"
        static let shouldShowTHINKERSCaptureInfo = "shouldShowTHINKERSCaptureInfo"
        static let displayedInitialPaywall = "displayedInitialPaywall"
    }

    struct Keychain {
        static let limitedTimeOfferStart = "limitedTimeOfferStart"
        static let noteCaptureCount = "noteCaptureCount"
        static let machineLearningEnabled = "machineLearningEnabled"
        static func algoliaToken(with userID: String) -> String { "agoliaToken:\(userID)"}
        static func kloudlessAuthToken(with userID: String) -> String { "kloudlessAuthToken:\(userID)" }
    }

    struct NotificationKey {
        static let openCamera = "openCamera"
        static let openedPushNotification = "opendedPushNotification"
        static let FCMToken = "FCMToken"
    }

    struct Algolia {
        static let appID = "REMOVED"
    }

    struct Debug {
        static let subscriptionOverride = "subscriptionOverride"
    }

    struct Misc {
        static let loggedLocationEnabled = "loggedLocationEnabled"
    }

    struct FirebaseLoggingKeys {
        static let onboardingOptionSelected = "onboarding_option_selected"
        static let skipOnboardingOptionSelected = "skip_onboarding_option_selected"
        static let createdOnboardingFolderAndNote = "created_onboarding_folder_and_note"
    }
}
