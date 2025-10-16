//
//  ProfileDetailPage.h
//  HSJoysale
//
//  Created by HTS-Product on 12/08/19.
//  Copyright © 2019 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "KOPopupView/KOPopupView.h"
#import "MyListingPage.h"
#import "LikeProducts.h"
#import "Followers.h"
#import "following.h"
#import "ReviewDetailPage.h"
#import "MXSegmentedPager/MXSegmentedPagerController.h"
#import "TPFloatRatingView.h"
#import "MXParallaxHeader/MXParallaxHeader.h"
#import <WebKit/WebKit.h>
#import "EditProfile.h"

NS_ASSUME_NONNULL_BEGIN
@class AppDelegate;

@interface ProfileDetailPage : MXSegmentedPagerController <MXSegmentedPagerDataSource,MXSegmentedPagerDelegate,MXParallaxHeaderDelegate,WKNavigationDelegate,EditNewNumberDelegate>
{
    IBOutlet UILabel * headerLbl;
    IBOutlet UILabel * msgLbl;
    IBOutlet UILabel * alertLbl;
    IBOutlet UILabel *safetyLbl;
    int headerheight;
    BOOL tapTouch;
    NSString * pageFrom;
    AppDelegate * delegate;
    MyListingPage * myListingPageObj;
    LikeProducts * myLikesPageObj;
    Followers * followerPageObj;
    following * followingPageObj;
    ReviewDetailPage * reviewDetailPageObj;
    TPFloatRatingView * ratingView;
    BOOL blockedProduct;
    NSMutableArray * userIDValue;
    NSMutableDictionary * userInfoDict;
    NSString * tapAns;
    UILabel * nameLbl;
    UILabel * ratingcountLbl;
    UIImageView * userImg;
    UIImageView * phoneIcon;
    UIImageView * facebookIcon;
    UIImageView * emailIcon;
    UIButton * settingBtn;
    UIButton * followBtn;
    UIView *PopupView;
    WKWebView *webView;
    UIButton *backBtn;
    UIView * headerView;
    UIView * topView;
    UILabel * barFullnameLbl;
    UILabel * barUsernameLbl;
    UILabel * phoneLbl;
    UIImageView * barUserImg;
    BOOL isOwnProfile;
    UILabel * remainFreetxt;
    UILabel * remainPaidtxt;
    NSString * wish;
    NSString * backAlert;
    NSString * viewtype;
}
-(void) loadingUserDetails:(NSString *)userId;
@property (nonatomic, strong) KOPopupView *popup;
//@property (strong, nonatomic) WKWebView *webView;

@end

NS_ASSUME_NONNULL_END
