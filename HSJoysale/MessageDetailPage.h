//
//  MessageDetailPage.h
//  HSJoysale
//
//  Created by BTMANI on 11/09/14.
//  Copyright (c) 2014 BTMANI. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "ASIFormDataRequest.h"
#import "PTSMessagingCell.h"
#import "BLMultiColorLoader.h"
#import "IDMPhotoBrowser/IDMPhotoBrowser.h"
#import "KOPopupView/KOPopupView.h"
#import "PickLocation.h"
#import <GoogleMobileAds/GADInterstitialAd.h>
#import <GoogleMobileAds/GoogleMobileAds.h>
#import <WebKit/WebKit.h>

@import SocketIO;
@protocol MessagePageReload <NSObject>
@end
@class AppDelegate;
@interface MessageDetailPage : UIViewController<UITableViewDataSource,UITableViewDelegate,UITextFieldDelegate,UITextViewDelegate,UINavigationControllerDelegate,UIImagePickerControllerDelegate,IDMPhotoBrowserDelegate,locationDelegate,GADFullScreenContentDelegate,UIGestureRecognizerDelegate>
{
    //UI Declaration
    IBOutlet UIView *MainView;
    IBOutlet UITableView * chatTableView;
    IBOutlet UIView * messageView;
    IBOutlet UITextView * messageTextField;
    IBOutlet UIButton * messageButton;
    IBOutlet UIView * typingView;
    IBOutlet UILabel * typingLabel;
    IBOutlet UILabel * msgLbl;
    IBOutlet UILabel * headerLbl;
    IBOutlet UILabel * alertLbl;
    IBOutlet UILabel *safetyLbl;
    UIView *statusBarView;
//    UIView *securityAlertView;
    

    WKWebView *webView;
    UILabel * blockNameLbl;
    NSMutableArray * itemDetailArray;
    NSMutableArray * productArray;
    UIButton * templateBtn;
    //Class Declaration
    AppDelegate * delegate;
    //SocketIO *socketIO;
    SocketIOClient* socket;
    BOOL reportBool;
    UIScrollView *templateScrollview;
    
    //Variable Declaration
    NSDateFormatter *dateFormatter;
    UIRefreshControl * refreshControl;
    NSTimer * textFieldTimer;
    CGRect kKeyBoardFrame;
    NSString * otherUserID;
    NSMutableArray * getChatMessageArray;
    NSMutableArray * chatUserDetails;
    NSMutableArray * previousString;
    
    NSMutableArray * chatIDValue;
    
    BOOL refreshTableFlag;
    BOOL beforeSend; //for about type send second message as normal
    BOOL goBackAfterLoad;
    BOOL afterAppendFlag;
    BOOL aftersendMsgFlag;
    BOOL itemEnable;
    BOOL productblocked;
    BOOL deleted_user;
    
    int keyboardHeight;
    UIView * MoreViewPopup;
    NSMutableDictionary *otherChatDetails;
    
    UIView *blockView;
    
    BOOL ImgChatFlag;
    BOOL LocationShareFlag;
    BOOL ifUserBlock;
    BOOL aboutMsg;
    CGRect chatTableFrame;
    CGRect oldTableFrame;
    NSString *offerStr;
    NSMutableDictionary * offerProductDetailDict;
    NSString *viewType;
    UIView * leftNaviNaviButtonView;
    UIButton * callBtn;
    NSDictionary * profileDict;
    UIView *PopupView;
    NSMutableArray *tempSecurityKey;
    NSMutableArray *tempSecurityValue;
    int indNumber;

}
@property (nonatomic, strong) NSString *item_id;

-(IBAction)messageBtnTapped:(id)sender;

-(void) getChatId:(NSMutableArray*)chatMessageArray  index:(int)index pageFrom:(NSString *)pagefrom;
-(void) getChatId1:(NSMutableArray*)chatMessageArray  index:(int)index pageFrom:(NSString *)pagefrom;


-(void) getChatMessage:(NSMutableArray*)chatMessageArray  index:(int)index pageFrom:(NSString *)pagefrom;
@property (retain, nonatomic) IBOutlet BLMultiColorLoader *multiColorLoader;
@property (nonatomic,strong) id<MessagePageReload> messagedelegate;
@property (nonatomic, strong) KOPopupView *popup;
@property(nonatomic, strong) GADInterstitialAd *interstitial;
@property(nonatomic, strong) GADInterstitialAd *interstitia;
@property(nonatomic, strong) NSString * view_from;
//@property (strong, nonatomic) WKWebView *webView;

@end
