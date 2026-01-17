//
//  LoggingEvent.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 10/9/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

enum LoggingEvent: String {

    // MARK: - Onboarding

    /// When a user hits the second option on the very first screen and bypasses the onboarding
    case onboardingSkipped = "onboarding_skipped"

    /// When a user starts the onboarding process
    case onboardingStarted = "onboarding_started"

    /// When a user initiats a note capture during onboarding
    case onboardingStartedNoteCapture = "onboarding_started_note_capture"

    /// When a user completes the note capture during onboarding
    case onboardingCompletedNoteCapture = "onboarding_completed_note_capture"

    /// When the onboarding is completed
    case onboardingCompleted = "onboarding_completed"

    /// When a folder/note is created from the onboarding process
    case onboardingContentCreated = "onboarding_content_created"
    
    /// When the user has answered the ATT tracking permission request
    case answered_ATT_request = "answered_app_tracking"

    // MARK: - Account Signup/Login

    /// When a user logs into an existing account
    case accountLogin = "account_login"

    /// When a new account is created
    case accountCreated = "account_created"

    // MARK: - Sharing

    /// When a folder is marked as shared
    case sharingFolderMarkedShared = "sharing_folder_marked_shared"

    /// When a note is marked as shared
    case sharingNoteMarkedShared = "sharing_note_marked_shared"

    /// When a sharable link is tapped
    case sharingShareableLinkedTapped = "sharing_shareable_link_tapped"

    /// When a note sharing action is initiated
    case sharingNoteShareInitiated = "sharing_note_share_initiated"

    /// when a folder sharing action is initiated
    case sharingFolderShareInitiated = "sharing_folder_share_initiated"

    /// When a note is successfully shared
    case sharingNoteShared = "sharing_note_shared"

    /// When a folder is successfully shared
    case sharingFolderShared = "sharing_folder_shared"

    // MARK: - Commenting

    /// When a comment is created in-app
    case commentCreated = "comments_comment_created"

    /// When a notification is tapped in messages
    case commentTapped = "comments_message_tapped"

    // MARK: - Notes

    /// When a user creates their first note
    case firstNoteCreated = "notes_first_note_created"

    /// When a user creates a new note
    case noteCreated = "notes_note_created"

    // MARK: - Folders

    /// When the user creates their first folder
    case firstFolderCreated = "folders_first_folder_created"

    /// When the user creates a new folder
    case folderCreated = "folders_folder_created"

    // MARK: - Subscriptions

    /// When a user selects the continue without subscribing button the first time they see the choices
    case subscriptionsFirstActionContinue = "subscriptions_first_choice_continue"

    /// When a user selects the subscribe button the first time they see the choices
    case subscriptionsFirstChoiceSubscribe = "subscriptions_first_choice_subscribe"

    /// When a user views the subscription screen
    case subscriptionsPaywallViewed = "subscriptions_viewed_paywall"

    // MARK: - Settings

    /// When a user enables notifications
    case enabledNotifications = "settings_enabled_notifications"

    /// When a user enables location
    case enabledLocation = "settings_enabled_location"

    /// When a user selects the data sync option
    case selectedDataSync = "settings_selected_data_sync"

    /// When a user disables machine learning
    case disabledMachineLearning = "settings_disabled_machine_learning"

    /// When a user enables machine learning
    case enabledMachineLearning = "settings_enabled_machine_learning"

    /// When a user selects app guide
    case selectedAppGuide = "settings_selected_app_guide"

    // MARK: - Searching
    case searchingSearchExecuted = "searching_search_executed"
}
