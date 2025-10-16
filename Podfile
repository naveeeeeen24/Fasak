# Uncomment this line to define a global platform for your project
 platform :ios, '14.0'
# Uncomment this line if you're using Swift
use_frameworks!

target 'HSJoysale' do
  
pod 'KOPopupView'
pod 'IDMPhotoBrowser'
pod 'AHKNavigationController', '~> 1.3'
pod 'EZRatingView'
pod 'FirebaseCore'
pod 'FirebaseMessaging'
pod 'BraintreeDropIn'
pod 'Braintree/PayPal'
pod 'CTAssetsPickerController',  '~> 3.3.0'
pod 'Socket.IO-Client-Swift','15.1.0'
pod 'IQKeyboardManager'
pod 'YoutubePlayer-in-WKWebView'
pod 'FBSDKCoreKit','17.0.0'
pod 'FBSDKLoginKit','17.0.0'
pod 'FBSDKShareKit','17.0.0'
pod 'FlexiblePageControl','1.0.8'
pod 'GoogleMaps','3.5.0'
pod 'GooglePlaces','3.5.0'
pod 'MXSegmentedPager','4.0.0'
pod 'FirebaseUI/Phone'
pod 'FirebaseUI/Auth'
pod 'FirebaseUI/Google'
#pod 'PayUmoney_PnP'
pod 'Google-Mobile-Ads-SDK','8.13.0'
pod 'KILabel', '1.0.0'
pod 'Firebase/Crashlytics'
pod 'Firebase/Analytics'
pod 'Firebase/DynamicLinks'
pod 'Firebase/Auth'
pod 'FLAnimatedImage', '~> 1.0'
pod 'PayUIndia-CheckoutPro','8.2.2'
pod 'VerifyKit', '0.6.1'
pod 'razorpay-pod', '1.3.8'
pod 'TrueSDK'
pod ‘Reachability'

end

target 'HSJoysaleTests' do

end

target 'HSJoysaleUITests' do

end

# Disable Bitcode for all Pods
post_install do |installer|
  installer.pods_project.targets.each do |target|
    target.build_configurations.each do |config|
      config.build_settings['ENABLE_BITCODE'] = 'NO'
    end
  end
end
