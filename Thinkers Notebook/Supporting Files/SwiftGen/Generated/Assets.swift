// swiftlint:disable all
// Generated using SwiftGen — https://github.com/SwiftGen/SwiftGen

#if os(macOS)
  import AppKit
#elseif os(iOS)
  import UIKit
#elseif os(tvOS) || os(watchOS)
  import UIKit
#endif

// Deprecated typealiases
@available(*, deprecated, renamed: "ColorAsset.Color", message: "This typealias will be removed in SwiftGen 7.0")
internal typealias AssetColorTypeAlias = ColorAsset.Color
@available(*, deprecated, renamed: "ImageAsset.Image", message: "This typealias will be removed in SwiftGen 7.0")
internal typealias AssetImageTypeAlias = ImageAsset.Image

// swiftlint:disable superfluous_disable_command file_length implicit_return

// MARK: - Asset Catalogs

// swiftlint:disable identifier_name line_length nesting type_body_length type_name
internal enum Asset {
  internal static let leftArrow = ImageAsset(name: "left_arrow")
  internal static let rightArrow = ImageAsset(name: "right_arrow")
  internal static let captureAudio = ImageAsset(name: "capture_audio")
  internal static let captureAudioGray = ImageAsset(name: "capture_audio_gray")
  internal static let captureDocument = ImageAsset(name: "capture_document")
  internal static let captureDocumentGray = ImageAsset(name: "capture_document_gray")
  internal static let captureNotebook = ImageAsset(name: "capture_notebook")
  internal static let capturePhoto = ImageAsset(name: "capture_photo")
  internal static let capturePhotoGray = ImageAsset(name: "capture_photo_gray")
  internal static let captureText = ImageAsset(name: "capture_text")
  internal static let captureTextGray = ImageAsset(name: "capture_text_gray")
  internal static let captureThinkers = ImageAsset(name: "capture_thinkers")
  internal static let captureThinkersGray = ImageAsset(name: "capture_thinkers_gray")
  internal static let captureVideo = ImageAsset(name: "capture_video")
  internal static let captureVideoGray = ImageAsset(name: "capture_video_gray")
  internal static let captureWhiteboard = ImageAsset(name: "capture_whiteboard")
  internal static let captureWhiteboardGray = ImageAsset(name: "capture_whiteboard_gray")
  internal static let audioWaveBackground = ColorAsset(name: "audio_wave_background")
  internal static let audioWaveScaleText = ColorAsset(name: "audio_wave_scale_text")
  internal static let backgroundOverlay = ColorAsset(name: "background_overlay")
  internal static let controlColor = ColorAsset(name: "control_color")
  internal static let customDarkGray = ColorAsset(name: "custom_dark_gray")
  internal static let customGreen = ColorAsset(name: "custom_green")
  internal static let customLightGray = ColorAsset(name: "custom_light_gray")
  internal static let customRed = ColorAsset(name: "custom_red")
  internal static let customSystemBackground = ColorAsset(name: "custom_system_background")
  internal static let customTintControl = ColorAsset(name: "custom_tint_control")
  internal static let elevatedButtonBackground = ColorAsset(name: "elevated_button_background")
  internal static let emailGray = ColorAsset(name: "email_gray")
  internal static let facebookBlue = ColorAsset(name: "facebook_blue")
  internal static let fullWidthButtonBottom = ColorAsset(name: "full_width_button_bottom")
  internal static let fullWidthButtonTop = ColorAsset(name: "full_width_button_top")
  internal static let googleRed = ColorAsset(name: "google_red")
  internal static let gradientButtonEnd = ColorAsset(name: "gradient_button_end")
  internal static let gradientButtonStart = ColorAsset(name: "gradient_button_start")
  internal static let noteContentBorder = ColorAsset(name: "note_content_border")
  internal static let orange = ColorAsset(name: "orange")
  internal static let searchbarText = ColorAsset(name: "searchbar_text")
  internal static let secondaryText = ColorAsset(name: "secondary_text")
  internal static let shareableLinkBackground = ColorAsset(name: "shareable_link_background")
  internal static let tagTextColor = ColorAsset(name: "tag_text_color")
  internal static let textColor = ColorAsset(name: "text_color")
  internal static let thinkersPrimary = ColorAsset(name: "thinkers_primary")
  internal static let unreadNotificationBackground = ColorAsset(name: "unread_notification_background")
  internal static let audioThumb = ImageAsset(name: "audio_thumb")
  internal static let exampleDocument = ImageAsset(name: "example_document")
  internal static let examplePhoto = ImageAsset(name: "example_photo")
  internal static let exampleThinkers = ImageAsset(name: "example_thinkers")
  internal static let exampleWhiteboard = ImageAsset(name: "example_whiteboard")
  internal static let videoThumb = ImageAsset(name: "video_thumb")
  internal static let folderCompactMask = ImageAsset(name: "folder_compact_mask")
  internal static let folderCompactOverlayColorPrivate = ImageAsset(name: "folder_compact_overlay_color_private")
  internal static let folderCompactOverlayColorPublic = ImageAsset(name: "folder_compact_overlay_color_public")
  internal static let folderCompactOverlayImagePrivate = ImageAsset(name: "folder_compact_overlay_image_private")
  internal static let folderCompactOverlayImagePublic = ImageAsset(name: "folder_compact_overlay_image_public")
  internal static let folderMask = ImageAsset(name: "folder_mask")
  internal static let folderOverlayColorPrivate = ImageAsset(name: "folder_overlay_color_private")
  internal static let folderOverlayColorPublic = ImageAsset(name: "folder_overlay_color_public")
  internal static let folderOverlayImagePrivate = ImageAsset(name: "folder_overlay_image_private")
  internal static let folderOverlayImagePublic = ImageAsset(name: "folder_overlay_image_public")
  internal static let placeholder = ImageAsset(name: "placeholder")
  internal static let share = ImageAsset(name: "share")
  internal static let guideHeader = ImageAsset(name: "guide_header")
  internal static let blackandwhiteFilter = ImageAsset(name: "blackandwhite_filter")
  internal static let colorFilter = ImageAsset(name: "color_filter")
  internal static let filterHighlightedBackground = ImageAsset(name: "filter_highlighted_background")
  internal static let filterHighlightedIcon = ImageAsset(name: "filter_highlighted_icon")
  internal static let grayscaleFilter = ImageAsset(name: "grayscale_filter")
  internal static let photoFilter = ImageAsset(name: "photo_filter")
  internal static let back = ImageAsset(name: "Back")
  internal static let buttonBg = ImageAsset(name: "button_bg")
  internal static let emailIcon = ImageAsset(name: "email_icon")
  internal static let emailLogin = ImageAsset(name: "email_login")
  internal static let facebookIcon = ImageAsset(name: "facebook_icon")
  internal static let facebookLogin = ImageAsset(name: "facebook_login")
  internal static let googleIcon = ImageAsset(name: "google_icon")
  internal static let googleLogin = ImageAsset(name: "google_login")
  internal static let hiddenPassword = ImageAsset(name: "hidden_password")
  internal static let loginLogo = ImageAsset(name: "login_logo")
  internal static let signInOptions = ImageAsset(name: "sign_in_options")
  internal static let thinkersBanner = ImageAsset(name: "thinkers_banner")
  internal static let visiblePassword = ImageAsset(name: "visible_password")
  internal static let audioWave = ImageAsset(name: "audio_wave")
  internal static let commentReply = ImageAsset(name: "comment_reply")
  internal static let locationPin = ImageAsset(name: "location_pin")
  internal static let videoPlayButton = ImageAsset(name: "video_play_button")
  internal static let captureIcon = ImageAsset(name: "capture_icon")
  internal static let captureIconSelected = ImageAsset(name: "capture_icon_selected")
  internal static let thinkersHeader = ImageAsset(name: "thinkers_header")
  internal static let notificationBanner = ImageAsset(name: "notification_banner")
  internal static let audioNoteBadge = ImageAsset(name: "audio_note_badge")
  internal static let documentNoteBadge = ImageAsset(name: "document_note_badge")
  internal static let notebookNoteBadge = ImageAsset(name: "notebook_note_badge")
  internal static let photoNoteBadge = ImageAsset(name: "photo_note_badge")
  internal static let textNoteBadge = ImageAsset(name: "text_note_badge")
  internal static let thinkersNoteBadge = ImageAsset(name: "thinkers_note_badge")
  internal static let videoNoteBadge = ImageAsset(name: "video_note_badge")
  internal static let whiteboardNoteBadge = ImageAsset(name: "whiteboard_note_badge")
  internal static let filterIcon = ImageAsset(name: "filter_icon")
  internal static let audioNoteIcon = ImageAsset(name: "audio_note_icon")
  internal static let documentNoteIcon = ImageAsset(name: "document_note_icon")
  internal static let notebookNoteIcon = ImageAsset(name: "notebook_note_icon")
  internal static let photoNoteIcon = ImageAsset(name: "photo_note_icon")
  internal static let textNoteIcon = ImageAsset(name: "text_note_icon")
  internal static let thinkersNoteIcon = ImageAsset(name: "thinkers_note_icon")
  internal static let videoNoteIcon = ImageAsset(name: "video_note_icon")
  internal static let whiteboardNoteIcon = ImageAsset(name: "whiteboard_note_icon")
  internal static let onboardingHeader = ImageAsset(name: "onboarding_header")
  internal static let onboarding1 = ImageAsset(name: "onboarding_1")
  internal static let onboarding2 = ImageAsset(name: "onboarding_2")
  internal static let onboarding3 = ImageAsset(name: "onboarding_3")
  internal static let onboarding4 = ImageAsset(name: "onboarding_4")
  internal static let onboarding5 = ImageAsset(name: "onboarding_5")
  internal static let onboarding6 = ImageAsset(name: "onboarding_6")
  internal static let appRatingBanner = ImageAsset(name: "app_rating_banner")
  internal static let appReviews = ImageAsset(name: "app_reviews")
  internal static let mockup1 = ImageAsset(name: "mockup_1")
  internal static let mockup2 = ImageAsset(name: "mockup_2")
  internal static let mockup3 = ImageAsset(name: "mockup_3")
  internal static let mockup4 = ImageAsset(name: "mockup_4")
  internal static let mockup5 = ImageAsset(name: "mockup_5")
  internal static let mockup6 = ImageAsset(name: "mockup_6")
  internal static let notesCreatedBanner = ImageAsset(name: "notes_created_banner")
  internal static let promo1 = ImageAsset(name: "promo_1")
  internal static let promo2 = ImageAsset(name: "promo_2")
  internal static let promo3 = ImageAsset(name: "promo_3")
  internal static let promo4 = ImageAsset(name: "promo_4")
  internal static let promo5 = ImageAsset(name: "promo_5")
  internal static let autoCaptureOff = ImageAsset(name: "auto_capture_off")
  internal static let autoCaptureOn = ImageAsset(name: "auto_capture_on")
  internal static let autoShutterIcon = ImageAsset(name: "auto_shutter_icon")
  internal static let cancelIcon = ImageAsset(name: "cancel_icon")
  internal static let handCapture = ImageAsset(name: "hand_capture")
  internal static let manualShutterIcon = ImageAsset(name: "manual_shutter_icon")
  internal static let notebookCover = ImageAsset(name: "notebook_cover")
  internal static let scanButton = ImageAsset(name: "scan_button")
  internal static let scanExample = ImageAsset(name: "scan_example")
  internal static let scanInfoHeader = ImageAsset(name: "scan_info_header")
  internal static let cloud = ImageAsset(name: "Cloud")
  internal static let data = ImageAsset(name: "Data")
  internal static let premium = ImageAsset(name: "Premium")
  internal static let tags = ImageAsset(name: "Tags")
  internal static let nonPremium = ImageAsset(name: "non_premium")
  internal static let bulbLogo = ImageAsset(name: "bulb_logo")
  internal static let splash = ImageAsset(name: "splash")
  internal static let headerImage = ImageAsset(name: "header_image")
  internal static let messages = ImageAsset(name: "messages")
  internal static let notes = ImageAsset(name: "notes")
  internal static let testOnboardingHeader = ImageAsset(name: "test_onboarding_header")
  internal static let testOne = ImageAsset(name: "test_one")
  internal static let testTwo = ImageAsset(name: "test_two")
}
// swiftlint:enable identifier_name line_length nesting type_body_length type_name

// MARK: - Implementation Details

internal final class ColorAsset {
  internal fileprivate(set) var name: String

  #if os(macOS)
  internal typealias Color = NSColor
  #elseif os(iOS) || os(tvOS) || os(watchOS)
  internal typealias Color = UIColor
  #endif

  @available(iOS 11.0, tvOS 11.0, watchOS 4.0, macOS 10.13, *)
  internal private(set) lazy var color: Color = Color(asset: self)

  fileprivate init(name: String) {
    self.name = name
  }
}

internal extension ColorAsset.Color {
  @available(iOS 11.0, tvOS 11.0, watchOS 4.0, macOS 10.13, *)
  convenience init!(asset: ColorAsset) {
    let bundle = BundleToken.bundle
    #if os(iOS) || os(tvOS)
    self.init(named: asset.name, in: bundle, compatibleWith: nil)
    #elseif os(macOS)
    self.init(named: NSColor.Name(asset.name), bundle: bundle)
    #elseif os(watchOS)
    self.init(named: asset.name)
    #endif
  }
}

internal struct ImageAsset {
  internal fileprivate(set) var name: String

  #if os(macOS)
  internal typealias Image = NSImage
  #elseif os(iOS) || os(tvOS) || os(watchOS)
  internal typealias Image = UIImage
  #endif

  internal var image: Image {
    let bundle = BundleToken.bundle
    #if os(iOS) || os(tvOS)
    let image = Image(named: name, in: bundle, compatibleWith: nil)
    #elseif os(macOS)
    let name = NSImage.Name(self.name)
    let image = (bundle == .main) ? NSImage(named: name) : bundle.image(forResource: name)
    #elseif os(watchOS)
    let image = Image(named: name)
    #endif
    guard let result = image else {
      fatalError("Unable to load image named \(name).")
    }
    return result
  }
}

internal extension ImageAsset.Image {
  @available(macOS, deprecated,
    message: "This initializer is unsafe on macOS, please use the ImageAsset.image property")
  convenience init!(asset: ImageAsset) {
    #if os(iOS) || os(tvOS)
    let bundle = BundleToken.bundle
    self.init(named: asset.name, in: bundle, compatibleWith: nil)
    #elseif os(macOS)
    self.init(named: NSImage.Name(asset.name))
    #elseif os(watchOS)
    self.init(named: asset.name)
    #endif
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
