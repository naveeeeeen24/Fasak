//
//  ExchangeDetailPage.h
//  HSJoysale
//
//  Created by BTMANI on 24/08/15.
//  Copyright (c) 2015 BTMANI. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "ASIFormDataRequest.h"
#import "PTSMessagingCell.h"
#import "IDMPhotoBrowser/IDMPhotoBrowser.h"
#import "BLMultiColorLoader.h"
#import "PickLocation.h"
#import <WebKit/WebKit.h>

@class AppDelegate;
@import SocketIO;

@interface ExchangeDetailPage : UIViewController<UITextViewDelegate,UITableViewDataSource,UITableViewDelegate,IDMPhotoBrowserDelegate,UIImagePickerControllerDelegate,UINavigationControllerDelegate,locationDelegate>
{
    //Class Declaration
    AppDelegate * delegate;
    SocketIOClient* socket;
    
    //Variable Declaration
    NSMutableArray * getChatMessageArray;
    NSMutableArray * previousString;
    NSDateFormatter *dateFormatter;
    NSMutableArray * chatIDValue;
    NSTimer * textFieldTimer;
    CGRect kKeyBoardFrame;
    int exchangeBtnType;
    NSMutableArray * itemDetailArray;
    BOOL deleted_user;
    
    //UI Declaration
    IBOutlet UIView * chatView;
    IBOutlet UITableView * chatTableView;
    IBOutlet UIView * messageView;
    IBOutlet UITextView * messageTextField;
    IBOutlet UIButton * messageButton;
    IBOutlet UIView * typingView;
    IBOutlet UILabel * typingLabel;
    UIButton * failedBtn;
    UIButton * successBtn;
    UIView *PopupView;
    WKWebView *webView;
    
    BOOL LocationShareFlag;
    
}
@property (nonatomic, strong) NSString *item_id;
- (IBAction)messageBtnTapped:(id)sender;
@property (retain, nonatomic) IBOutlet BLMultiColorLoader *multiColorLoader;

@end
