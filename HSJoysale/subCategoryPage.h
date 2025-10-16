//
//  subCategoryPage.h
//  HSJoysale
//
//  Created by HTS-Product on 25/07/19.
//  Copyright © 2019 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>
//#import <GoogleMobileAds/GADBannerView.h>
//#import <GoogleMobileAds/GADInterstitial.h>
//#import <GoogleMobileAds/GoogleMobileAds.h>

NS_ASSUME_NONNULL_BEGIN

@interface subCategoryPage : UIViewController<UITableViewDataSource,UITableViewDelegate,UIGestureRecognizerDelegate,UITextFieldDelegate,GADFullScreenContentDelegate>{
    //Class declaration
    AppDelegate * delegate;
    //UI Declaration
    
    IBOutlet UIView *View;
    IBOutlet UIView *MainView;
    IBOutlet UITableView *listTableview;
    //Variable Declaration
    NSMutableArray * listArray;
    NSMutableArray *listMainArray;
    NSMutableArray *listTempArray;
    NSMutableDictionary * filterParams;
    NSString * selected_child_id;
    NSMutableArray * filterArray;
    NSMutableArray * subcategoryArray;
    NSMutableArray * childcategoryArray;

}
@property (nonatomic) int selectedIndex;
@property (nonatomic, strong) NSDictionary * categoryDict;
@property (nonatomic, strong) NSString * viewType;
@property(nonatomic, strong) GADInterstitialAd *interstitial;
@property(nonatomic, strong) GADInterstitialAd *interstitia;


@end

NS_ASSUME_NONNULL_END
