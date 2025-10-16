//
//  SideBarMenu.h
//  HSJoysale
//
//  Created by BTMani on 28/11/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "AppDelegate.h"
#import "KOPopupView/KOPopupView.h"
#import <MobileCoreServices/MobileCoreServices.h>
#import <MessageUI/MessageUI.h>
#import <FBSDKCoreKit/FBSDKCoreKit.h>
#import <FBSDKLoginKit/FBSDKLoginKit.h>
#import <FBSDKShareKit/FBSDKShareKit.h>
#import "TPFloatRatingView.h"
#import "BLMultiColorLoader.h"
#import <GoogleMobileAds/GoogleMobileAds.h>
#import <GoogleMobileAds/GADInterstitialAd.h>
#import <GoogleMobileAds/GADBannerView.h>

@interface SideBarMenu : UIViewController<UITableViewDelegate,UITableViewDataSource,MFMailComposeViewControllerDelegate,TPFloatRatingViewDelegate,GADBannerViewDelegate,GADFullScreenContentDelegate>
{
    IBOutlet UITableView * sideMenuTable;
    AppDelegate * delegate;
    NSMutableArray * sideMenuArray,*userDetailArray;
    UIView * moreViewPopup;
    UIView *statusBarView;
    UIView *bannerMainView;
    BOOL allowCallsflag;
    BOOL alertShow;
    NSString *phoneNumber;
    NSString * AdTapped;

}
@property (nonatomic, strong) KOPopupView *popup;
@property (retain, nonatomic) IBOutlet BLMultiColorLoader *multiColorLoader;
@property (strong, nonatomic) IBOutlet GADBannerView *bannerView1;
@property(nonatomic, strong) GADInterstitialAd *interstitial;

@end
