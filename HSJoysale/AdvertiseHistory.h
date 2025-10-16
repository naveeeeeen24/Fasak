//
//  AdvertiseHistory.h
//  HSJoysale
//
//  Created by HTS-Product on 12/07/19.
//  Copyright © 2019 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "BLMultiColorLoader.h"

NS_ASSUME_NONNULL_BEGIN

@interface AdvertiseHistory : UIViewController
{
    AppDelegate * delegate;
    NSMutableArray * historyArray;
    NSMutableArray *taxArray;
    NSMutableDictionary *taxDictionary;
    UITableView * adHistoryTableView;
    UIView *loadingErrorViewBG;
    
    CGFloat totpriceFloat;
    NSString *promotionPrice;
    NSString *igstName;
    NSString *sgstName;
    NSString *exName;
    NSString *igstVal;
    NSString *sgstVal;
    NSString *exVal;
    NSString *bannerPrice;
    NSString *email;
}
@property (retain, nonatomic) IBOutlet BLMultiColorLoader *multiColorLoader;
@property (nonatomic, strong) NSString * view_from;
@end

NS_ASSUME_NONNULL_END
