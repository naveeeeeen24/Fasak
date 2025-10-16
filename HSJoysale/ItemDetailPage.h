//
//  ItemDetailPage.h
//  HSJoysale
//
//  Created by BTMANI on 02/09/14.
//  Copyright (c) 2014 BTMANI. All rights reserved.
//
// solai
#import <UIKit/UIKit.h>
#import "OmniGrid.h"
#import "CreateExchangePage.h"
#import "SMPageControl.h"
#import "KOPopupView/KOPopupView.h"
#import "IDMPhotoBrowser/IDMPhotoBrowser.h"
#import "BLMultiColorLoader.h"
//#import <youtube_ios_player_helper/YTPlayerView.h>
#import <YoutubePlayer_in_WKWebView/WKYTPlayerView.h>
#import <GoogleMobileAds/GADInterstitialAd.h>
#import <GoogleMobileAds/GoogleMobileAds.h>
#import <WebKit/WebKit.h>

@import SocketIO;
@protocol itemBackDelegate <NSObject>
- (void)dismisspage;
@end
@interface ItemDetailPage : UIViewController<UIScrollViewDelegate,OmniGridViewDelegate,UITableViewDataSource,UITableViewDelegate,UITextViewDelegate,UITextFieldDelegate, UIGestureRecognizerDelegate,IDMPhotoBrowserDelegate,UINavigationControllerDelegate,UITextViewDelegate,WKYTPlayerViewDelegate,UIDocumentInteractionControllerDelegate,GADBannerViewDelegate, WKNavigationDelegate,GADFullScreenContentDelegate>{
    
    //Class object declaration
    
    AppDelegate * delegate;
    //SocketIO *socketIO; //Socket IO is used of chatting
//    OmniGridView * moreItemsgridView; //For display more from this user items
//    OmniGridView * relatedItemsgridView; //For display more from this user items
    IBOutlet UIView *makeanOfferBorderView;
    
    
    //Variable declaration
    
    NSMutableArray * locationnameArray; //Store location Details
    NSMutableArray * moreItemsArray; //store more from this user items
    NSMutableArray * relatedItemsArray; //related products
    NSMutableArray * detailItemsArray; //store current item details
    NSDateFormatter *dateFormatter;
    NSDateFormatter *dateFormatter1;
    NSString * chatIDValue;
    int selectedIndexvalue; //for selected index in homearray
    int detailSelectedIndex; //for selected index in homearray
    int pagenumber;
    float itemimageHeight;
    BOOL reloadFlag;
    BOOL isValidYoutubeLink;
    BOOL ProfilePopUp;
    BOOL buttonFlashing;
    BOOL buyNowFlag;
    BOOL itemEnableFlag;
    BOOL callSimilarDataFunction;
    BOOL morePopUpEnable;
    BOOL moreItemDetailEnable;
    BOOL insightPromotion;
    BOOL sold;
    BOOL itemEnable;
    BOOL deleted_user;
    BOOL Interestialad;
    UILabel * itemNameLabel;
    UIView *bannerMainView;
    UIView *bannerSubView;
    
    WKWebView *webView;
    //UI Declaration
    
    IBOutlet UIView *makeAnView;
    IBOutlet UIScrollView * mainPageScrollView; // Main page scroll view
    IBOutlet UIView *makeAnOfferBG;
    IBOutlet UIImageView *makeAnOffUserImageView;
    IBOutlet UIButton *makeOffbgBtn;
    IBOutlet UIButton *makeoffersendBtn;
    IBOutlet UILabel *makeANOfferUserNameLabel;
    IBOutlet UITextView *makeAnOfferTxtView;
    IBOutlet UITextField *typeYourOfferTxtView;
    IBOutlet UILabel * lblPlaceholder;
    IBOutlet UILabel * headerLbl;
    IBOutlet UILabel * msgLbl;
    IBOutlet UILabel * alertLbl;
    IBOutlet UILabel *safetyLbl;
    UIScrollView * itemImageScrollView; //Item Image scroll view
    UILabel * likeCountLbl;
    UILabel * reportItemLabel;
    UILabel * galleryCountLbl;
    UILabel * callLbl;
    UILabel * detailLbl;
    UIButton * callButton;
    UIButton * ContactButton;
    UIButton * likeButton;
    UIButton * reportUsButton;
    UIButton * reportBtn;
    UIButton * reportButton;
    UIButton * backBtn;
    UIView * moreItemsView;
    UIView * relatedItemsView;
    UIView * itemDescribtionView;
    UIView * ItemTitleView;
    UIView * buttonsView;
    UIView * timeDisplayView;
    UIView * locationView;
    UIView * UserView;
    UIView * itemDetailsView;
    UIView * MoreViewPopup;
    UIView * contactSellerView;
    UIView *alertView;
    UIView *PopupView;
    UIView *detailheaderView;
    UIView *alertPopupView;
    UILabel *itemTimeDetailsLabel;
    int morelikeindex;
    int relatedlikeindex;
    BOOL Likeflag;
    BOOL productBlocked;
    NSUInteger dotLocation;
    UIView *hidechatView;
    NSString * Pendingcount;
    NSString * admin_interstial;
    NSString * admin_viewmap;
    NSString * allow_user;
    NSString * view_on_mapads;
    
    BOOL ifchatButtonTapped;
    BOOL ifcallButtonTapped;
}
-(void) detailPageArray:(NSMutableArray*)locdetailPageArray selectedIndex:(int)selectedIndex;
@property (retain, nonatomic) IBOutlet WKYTPlayerView *playerView;
@property(nonatomic, strong) UIDocumentInteractionController *docController;

- (IBAction)closeMakeOffPopupButton:(id)sender;
- (IBAction)makeOfferSendButton:(id)sender;
@property (retain, nonatomic) IBOutlet UIView *offerCustomView;

@property (nonatomic, strong) KOPopupView *popup;
@property (nonatomic, strong) KOPopupView *popupShow;
@property (retain, nonatomic) IBOutlet BLMultiColorLoader *multiColorLoader;
@property (retain, nonatomic) IBOutlet BLMultiColorLoader *buyNowmultiColorLoader;
@property (retain, nonatomic) IBOutlet BLMultiColorLoader *moreItemLoader;
@property (retain, nonatomic) IBOutlet BLMultiColorLoader *relatedItemLoader;
@property (strong, nonatomic) IBOutlet GADBannerView *bannerView1;
@property (strong, nonatomic) IBOutlet GADBannerView *bannerView2;
@property (strong, nonatomic) IBOutlet GADBannerView *makeanofferView;

@property(nonatomic, strong) GADInterstitialAd *interstitial;
@property(nonatomic, strong) GADInterstitialAd *interstitia;
//@property (strong, nonatomic) WKWebView *webView;
@property (nonatomic, strong) NSString *item_id;
@property (nonatomic,strong)id<itemBackDelegate> itemdelegate;
@property (nonatomic,assign) NSString * view_from;
@property (nonatomic, assign) double latitude;
@property (nonatomic, assign) double longitude;


@property (nonatomic, strong) OmniGridView * moreItemsgridView;
@property (nonatomic, strong) OmniGridView * relatedItemsgridView;

@end
