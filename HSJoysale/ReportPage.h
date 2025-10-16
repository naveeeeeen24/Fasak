//
//  ReportPage.h
//  HSJoysale
//
//  Created by HTS-Product on 25/07/19.
//  Copyright © 2019 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <GoogleMobileAds/GADBannerView.h>
#import <GoogleMobileAds/GADInterstitialAd.h>
#import <GoogleMobileAds/GoogleMobileAds.h>

NS_ASSUME_NONNULL_BEGIN

@interface ReportPage : UIViewController<UITableViewDataSource,UITableViewDelegate,UIGestureRecognizerDelegate,UITextViewDelegate>{
    //Class declaration
    AppDelegate * delegate;
    //UI Declaration
    IBOutlet UIView *MainView;
    IBOutlet UITableView *listTableview;
    //Variable Declaration
    UITextView * commentTxtView;
    UILabel *othercommentlabel;
    UIButton * submitBtn;
    UIButton * cancelBtn;
    NSMutableArray * listArray;
    NSMutableArray *listMainArray;
    NSMutableArray *listTempArray;
    NSMutableDictionary * filterParams;
    NSString * selected_child_id;
    NSMutableArray * filterArray;
    UIView *commentlineview;
    UIView *otherCommentview;
    UIView * bottomView;
    UIImageView * checkiconimg;
    UILabel *subcategoryLbl;
    NSString * pagefrom;
    NSUInteger selectedcheck;
    NSString * deselect;
    NSString * content;
    NSMutableArray * productArray;
}

@property (nonatomic) int selectedIndex;
@property (nonatomic, strong) NSDictionary * categoryDict;
@property (nonatomic, strong) NSString * viewType;
@property(nonatomic, strong) GADInterstitialAd *interstitial;
@property(nonatomic, strong) GADInterstitialAd *interstitia;

-(void)pageFromMethod :(NSString*) page_from  itemArray:(NSMutableArray*)itemArray;
@end

NS_ASSUME_NONNULL_END
