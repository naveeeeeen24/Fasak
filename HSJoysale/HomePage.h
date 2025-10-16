//
//  HomePage.h
//  HSJoysale
//
//  Created by BTMANI on 01/09/14.
//  Copyright (c) 2014 BTMANI. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <CoreLocation/CoreLocation.h>
#import "UINavigationBar+Helper.h"
#import "ASIFormDataRequest.h"
#import "CHTCollectionViewWaterfallLayout.h"
#import "GridView.h"
#import "SMPageControl.h"
#import "BLMultiColorLoader.h"
#import "JOLImageSlider.h"
#import <FlexiblePageControl/FlexiblePageControl-Swift.h>
#import <GoogleMobileAds/GoogleMobileAds.h>
#import <GoogleMobileAds/GADInterstitialAd.h>
#import <GoogleMobileAds/GADBannerView.h>
#import <GoogleMobileAds/GADInterstitialAd.h>
#import <GoogleMobileAds/GADAdLoader.h>
#import <GoogleMobileAds/GADNativeAdDelegate.h>
#import <GoogleMobileAds/GoogleMobileAds.h>


@class AppDelegate;
@interface HomePage : UIViewController<UITableViewDataSource, UITableViewDelegate, UISearchBarDelegate, CLLocationManagerDelegate, UICollectionViewDataSource, UICollectionViewDelegate, CHTCollectionViewDelegateWaterfallLayout, UIGestureRecognizerDelegate, UIScrollViewDelegate, JOLImageSliderDelegate,GADBannerViewDelegate,GADFullScreenContentDelegate,GADFullScreenContentDelegate>
{
    //ClassDeclaration
    AppDelegate * delegate; //Access Appdelegate Datas
    CHTCollectionViewWaterfallLayout *fallLayout; //for collectionView
    CLLocationManager * locationManager;
    JOLImageSlider *imageSlider;
    FlexiblePageControl * pageIndicator;
    //UI Declaration
    IBOutlet UITableView * homePageHeaderTable; // to Show Selected or currentLocation
    IBOutlet UITableView * homeTableview; // to Show Selected or currentLocation
    UILabel *noitemLbl;  // Its used to display home page list
    UIScrollView *filterScroll;
    UIButton *searchbarBtn; // Navigation Search button
    //modified-AR
    UIButton *locImgView; //Navigation mapPage
    UIButton *advanceSearch; //Navigation Filter search
    UIButton * likeButton;
    BOOL buttonFlashing;

    UIView *loadingErrorViewBG; // No Data Alert view
    UIView *headerview;
    UIView *headerview1;
    UIView *statusBarView;
    UIView *bannerMainView;
 
    
    //Its used to store refresh control datas
    UIRefreshControl * refreshControl;
    UIRefreshControl * bottomrefreshControl;
    
    //Variable declaration
    NSDateFormatter * dateFormatter; // Date formater for format unix time stamp to date
    NSMutableArray * filterArray;  // For Filter Selection
    NSMutableArray * homePageArray; // Its used to store home page datas
    
    
    int count; // for filter scroll
    float latituted;
    int headerWidth; //for sortby view
    UIScrollView * bannerScrollView;
    UIScrollView * categoryScrollView;
    CHTCollectionViewWaterfallLayout *layout;
    
    BOOL isBannerEnable;
    BOOL isCategoryAnimated;
    BOOL isApiCalled;
    BOOL taptouch;
    BOOL isLocationShow;
    BOOL hideLocation;
    UIView * filterAppliedDot;
    NSArray * promotionsIDs;
    NSString * mobileAdID;
    BOOL NoMoreItem;
    int count1;
    CGFloat headerheight;
    GADBannerView * _bannerViewcell;
    int offsetinteger;
    BOOL Likeflag;
    BOOL itemEnableFlag;
    int likeindex;
    NSString * distancetype;
    NSString * distance_length;
    NSString * issubcat;
    BOOL locationapiflag;
   CLLocationCoordinate2D current_location;
   
}
/**
 To parse advance search datas in the home page
 */
-(void) detailPageArray:(NSMutableArray*)locdetailPageArray selectedIndex:(int)selectedIndex;

-(void) searchDatasparsing;
@property (nonatomic, strong) IBOutlet UICollectionView *collectionView;
@property (nonatomic,retain) TabViewController * tabViewControllerObj;
@property (assign, nonatomic) NSUInteger pagesCount;
@property (strong, nonatomic) IBOutlet GADBannerView *bannerView1;
@property(nonatomic, strong) GADInterstitialAd *interstitial;
@property(nonatomic, strong) GADInterstitialAd *interstitia;

@property (retain, nonatomic) IBOutlet BLMultiColorLoader *multiColorLoader;
@property(nonatomic, weak) IBOutlet UIView *nativeAdPlaceholder;
@property(nonatomic, strong) GADAdLoader *adLoader;
@property(nonatomic, strong) GADNativeAdView *nativeAdView;
@property(nonatomic, strong) GADNativeAdView *nativeAdView1;


@end

