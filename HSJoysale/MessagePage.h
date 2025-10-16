//
//  MessagePage.h
//  HSJoysale
//
//  Created by BTMANI on 11/09/14.
//  Copyright (c) 2014 BTMANI. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "BLMultiColorLoader.h"
#import "MessageDetailPage.h"
#import <GoogleMobileAds/GADBannerView.h>
#import <WebKit/WebKit.h>
#import "KOPopupView/KOPopupView.h"


@interface MessagePage : UIViewController<UITableViewDataSource,UITableViewDelegate,MessagePageReload,GADBannerViewDelegate,NSLayoutManagerDelegate,WKNavigationDelegate>
{

    //Class Declaration
    AppDelegate * delegate;

    //Variable Declaration
    NSDateFormatter * dateFormatter;
    NSMutableArray * messagePageArray;
    UIView *bannerMainView;
    UIView *PopupView;
    NSMutableDictionary * userInfoDict;
    BOOL productblocked;


    //UI Declaration
    IBOutlet UITableView * messageTableView;
    UIView *loadingErrorViewBG;
    UIRefreshControl * refreshControl;
    WKWebView *webView;
    
    
}
//@property (strong, nonatomic) WKWebView *webView;
@property (retain, nonatomic) IBOutlet BLMultiColorLoader *multiColorLoader;
@property (strong, nonatomic) IBOutlet GADBannerView *bannerView1;
@property (nonatomic, strong) KOPopupView *popup;

@end
