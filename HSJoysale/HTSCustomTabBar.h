//
//  HTSCustomTabBar.h
//  
//
//  Created by Hitasoft on 19/06/2010.
//  Copyright 2010 Hitasoft IT All rights reserved.
//

#import <UIKit/UIKit.h>
#import <GoogleMobileAds/GoogleMobileAds.h>
#import <GoogleMobileAds/GADInterstitialAd.h>

@class AppDelegate;
@class PKImagePickerViewController;

@interface HTSCustomTabBar : UITabBarController<UINavigationControllerDelegate,UIImagePickerControllerDelegate,
UINavigationBarDelegate,GADFullScreenContentDelegate> {
    
    //Class Declaration
    AppDelegate *theApp;
    NSMutableArray *promoteArray;
    UIView *PopupView;

    //UI Declaration
    UIButton *buttonOne;
	UIButton *buttonTwo;
	UIButton *buttonThree;
	UIButton *buttonFour;
    UIButton *buttonFive;
    
    UILabel *labelOne;
    UILabel *labelTwo;
    UILabel *labelThree;
    UILabel *labelFour;
    UILabel *labelFive;

    
    UIImageView *footerBackG;
    int count1;
    BOOL toggle;
    //modified-AR
    BOOL tabPage;

}
@property (nonatomic, strong) PKImagePickerViewController *imagePicker;
@property (nonatomic, retain) UIButton *buttonOne;
@property (nonatomic, retain) UIButton *buttonTwo;
@property (nonatomic, retain) UIButton *buttonThree;
@property (nonatomic, retain) UIButton *buttonFour;
@property (nonatomic, retain) UIButton *buttonFive;
@property (nonatomic, retain) UIImageView *footerBackG;
@property (nonatomic, retain) UILabel * labelNoti;
@property (nonatomic, retain) UILabel * labelProfile;
@property (nonatomic, retain) UILabel *labelOne;
@property (nonatomic, retain) UILabel *labelTwo;
@property (nonatomic, retain) UILabel *labelThree;
@property (nonatomic, retain) UILabel *labelFour;
@property (nonatomic, retain) UILabel *labelFive;
- (void)hideTabBar;
- (void)addCustomElements;
- (void)selectTab:(int)tabID;
- (void)clearCountsLbl;
- (void)hideNewTabBar;
- (void)showNewTabBar;
- (void)countUpdate;
//modified-AR
-(void)chageValue :(BOOL*)setValue;

@property(nonatomic, strong) GADInterstitialAd *interstitial;
@property(nonatomic, strong) GADInterstitialAd *interstitia;
@end
