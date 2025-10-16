//
//  AddproductCategory.h
//  HSJoysale
//
//  Created by HiatsoftMac1 on 04/07/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <GoogleMobileAds/GADInterstitialAd.h>
#import <GoogleMobileAds/GoogleMobileAds.h>

@class AppDelegate;
@interface AddproductCategory : UIViewController<UITableViewDataSource,UITableViewDelegate,UIGestureRecognizerDelegate>
{
    //Class declaration
    AppDelegate * delegate;
    
    //UI Declaration
    IBOutlet UIView *MainView;
    IBOutlet UITableView *CategoryTableview;
    IBOutlet UITableView *subCategoryTableView;
    
    //Variable Declaration
    NSMutableArray * subcategoryArray;
    NSMutableArray * childcategoryArray;
    NSString * product_subcatID;
    NSMutableArray * filterArray;
    BOOL subCategorySelected;
    BOOL childCategorySelected;
    NSString * didsel;
}
@property(nonatomic, strong) GADInterstitialAd *interstitial;
@property(nonatomic, strong) GADInterstitialAd *interstitia;
@property (nonatomic, strong) NSString *viewType;
@property (nonatomic, strong) NSString * view_froms;
@property (nonatomic, strong) NSString * view_fromtwo;

@end
