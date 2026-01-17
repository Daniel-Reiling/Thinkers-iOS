# Uncomment the next line to define a global platform for your project
platform :ios, '13.0'

# ignore all warnings from all pods
inhibit_all_warnings!

install! 'cocoapods', :deterministic_uuids => false

def google_utilites
  pod 'GoogleUtilities/AppDelegateSwizzler'
  pod 'GoogleUtilities/Environment'
  pod 'GoogleUtilities/ISASwizzler'
  pod 'GoogleUtilities/Logger'
  pod 'GoogleUtilities/MethodSwizzler'
  pod 'GoogleUtilities/NSData+zlib'
  pod 'GoogleUtilities/Network'
  pod 'GoogleUtilities/Reachability'
  pod 'GoogleUtilities/UserDefaults'
  pod 'GTMSessionFetcher'
end

def shared_pods
  pod 'Firebase/Auth'
  pod 'Firebase/Firestore'
end

target 'Thinkers Notebook' do

  google_utilites
  
  shared_pods
 
  # Firebase
  pod 'Firebase/Analytics'
  pod 'Firebase/Crashlytics'
  pod 'Firebase/Storage'
  pod 'Firebase/Messaging'
  pod 'Firebase/Functions'
  pod 'Firebase/DynamicLinks'
  pod 'Firebase/RemoteConfig'
  
  # Firebase ML
  pod 'Firebase/MLVision'
  
  # Facebook
  pod 'FBSDKCoreKit'
  pod 'FBSDKLoginKit'

  # Google
  pod 'GoogleSignIn'

  # Revenue Cat
  pod 'Purchases', '3.4.0'
  
  # Mixpanel
  pod 'Mixpanel-swift'

  # Misc
  pod 'SwiftLint'
  pod 'SwiftGen'
  pod 'IQKeyboardManager'
  pod 'UnsplashPhotoPicker', '~> 1.1'
  pod 'CropViewController', '2.5.3'
  pod 'IQKeyboardManagerSwift'
  pod 'OpenCV2'
  pod 'SwiftKeychainWrapper'
  pod 'WordPress-Aztec-iOS'
  pod 'SwipeCellKit'
  pod 'InstantSearchClient'
  pod 'Kingfisher'
  pod 'Kingfisher/SwiftUI'
  pod 'ImageSlideshow'
  pod 'MessageInputBar'
  pod 'SwiftyGif'

  use_frameworks!
end

target 'WidgetsExtension' do
  google_utilites
  shared_pods
  use_frameworks!
end


post_install do |installer|
    installer.pods_project.targets.each do |target|
      target.build_configurations.each do |config|
        config.build_settings.delete 'IPHONEOS_DEPLOYMENT_TARGET'
      end
    end
  end
