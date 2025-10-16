//
//  NotificationPage.h
//  HSJoysale
//
//  Created by BTMANI on 16/09/14.
//  Copyright (c) 2014 BTMANI. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "BLLoader.h"
#import "BLMultiColorLoader.h"
#import "WebKit/WebKit.h"

@interface NotificationPage : UIViewController<UITableViewDataSource,UITableViewDelegate,UIGestureRecognizerDelegate>
{
    //Class Declaration
    AppDelegate * delegate;
    
    //UI Declaration
    IBOutlet UITableView * notificationTable;
    UIView *loadingErrorViewBG;
    UIRefreshControl * refreshControl;
    UIView *PopupView;
    //Variable Declaration
    NSMutableArray * notificationArray;
    NSMutableArray * itemDetailArray;
    BOOL activeSelect;
    BOOL deleted_user;
    NSString * chatIDValue;
    WKWebView *webView;
}
@property (retain, nonatomic) IBOutlet BLMultiColorLoader *multiColorLoader;
@property (nonatomic, strong) KOPopupView *popup;

@end
