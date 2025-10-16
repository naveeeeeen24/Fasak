//
//  CategoryTab.h
//  HSJoysale
//
//  Created by HiatsoftMac1 on 27/05/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "ASIFormDataRequest.h"
#import <GoogleMobileAds/GADBannerView.h>
#import <GoogleMobileAds/GADInterstitialAd.h>
#import <GoogleMobileAds/GoogleMobileAds.h>
@class AppDelegate;

@interface CategoryTab : UIViewController<UITableViewDataSource,UITableViewDelegate,UIGestureRecognizerDelegate,GADBannerViewDelegate, GADFullScreenContentDelegate>
{
    //Class object declaration
    AppDelegate * delegate;
    ASIFormDataRequest * requestASI;
    UIView *bannerMainView;
    
    //Variable declaration
    NSMutableArray * categorPageArray;
    BOOL categorySelected;
    //UI Declaration
    IBOutlet UITableView * categoryTable;
    UIView *loadingErrorViewBG;
    
    //modified-AR
    UIButton * CategoryBtnOne;
    UIButton * CategoryBtntwo;
}
@property (strong, nonatomic) IBOutlet GADBannerView *bannerView1;
@property(nonatomic, strong) GADInterstitialAd *interstitial;
@property(nonatomic, strong) GADInterstitialAd *interstitia;

@end
