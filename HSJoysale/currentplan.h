//
//  AdvertiseDetails.h
//  HSJoysale
//  srinivas
//  Created by HTS-Product on 23/07/19.
//  Copyright © 2019 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "IDMPhotoBrowser/IDMPhotoBrowser.h"

NS_ASSUME_NONNULL_BEGIN

@interface currentplan : UIViewController <IDMPhotoBrowserDelegate>
{
    AppDelegate * delegate;
    UILabel * galleryCountLbl;
    IBOutlet UILabel *lbl;
    IBOutlet UIImageView *noimg;
    UILabel * Noitemlbl;
    NSString *one;
    NSString *two;
    NSString *three;
    NSString *four;
    NSString *remainFree;
    NSString *remainPaid;
    NSString *remainFreeNewUser;
    NSString *totPaid;
    NSMutableArray *taxArray;
    NSMutableArray *productDetail;
    CGFloat promotionPrice;
    UILabel *overallLabel;
    UILabel *overallAmtlbl;
    CGFloat totpriceFloat;
    NSString *totPrice;
    NSString *subscriptionplan;
    NSString *currency;
    NSMutableArray * subscriptionArray;
    NSString *email;
    UIView * bottomView;
    UIView *loadingErrorViewBG;



}
@property (nonatomic,assign) NSDictionary * adDict;
@property (nonatomic) BOOL newUserFlag;
@property (nonatomic) CGFloat taxvalFloat;
@property (nonatomic,strong) UIScrollView *SubscriptionScrollView;
@property (retain, nonatomic) IBOutlet BLMultiColorLoader *multiColorLoader;


@end

NS_ASSUME_NONNULL_END
