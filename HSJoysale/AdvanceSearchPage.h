//
//  AdvanceSearchPage.h
//  HSJoysale
//
//  Created by BTMANI on 17/12/14.
//  Copyright © 2016 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "TTRangeSlider.h"

@class AppDelegate;

@interface AdvanceSearchPage : UIViewController<UISearchBarDelegate,UITextFieldDelegate,UITableViewDataSource, UITableViewDelegate, UISearchDisplayDelegate, UISearchBarDelegate,UIGestureRecognizerDelegate>
{
    
    //Class object Declaration
    AppDelegate * delegate;
   
    //Variable Declaration
    NSMutableArray *postwithinArray;
    NSMutableArray *shortbyArray;
    NSMutableArray * subcategoryArray;

    //UI Declaration
    IBOutlet UITableView * advanceSearchPageTabel;
    IBOutlet UIView *FilterView;
    IBOutlet UIButton *SaveFilter;

    //For Slider distance
    UIImageView *homeimg;
    UIImageView *designimg;
    UIImageView *mileimg;
    UILabel *milelable;
    UILabel *minPrice;
    UILabel *maxPrice;
    long long minimumPrice;
    long long maximumPrice;
    long long minimumPricess;
    long long maximumPricess;
    long long minimumPricetwo;
    long long maximumPricetwo;
    
    UITextField *minPriceTextField;
    UITextField *maxPriceTextField;
    BOOL alertPrice;
    BOOL nearby_change;
    BOOL updateZero;
    NSString *filterminprice;
}
@property (nonatomic, assign) NSInteger defaultValue;
@property (nonatomic, strong) NSString *sort_id;
@property (nonatomic, assign) NSInteger selectedIndex;  // Selected index
- (IBAction)saveBtnTapped:(id)sender;

@end
