//
//  AdvertiseDetails.h
//  HSJoysale
//
//  Created by HTS-Product on 23/07/19.
//  Copyright © 2019 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "IDMPhotoBrowser/IDMPhotoBrowser.h"

NS_ASSUME_NONNULL_BEGIN

@interface AdvertiseDetails : UIViewController <IDMPhotoBrowserDelegate>
{
    AppDelegate * delegate;
    UILabel * galleryCountLbl;
    UIScrollView *scrlView;
    UIView * contentView;
    NSArray *taxArray;

}
@property (nonatomic,assign) NSDictionary * adDict;
@property (nonatomic,assign) NSArray * adTaxOne;
@property (nonatomic,assign) NSArray * adTaxTwo;
@property (nonatomic,assign) NSArray * adTaxThree;
@property (nonatomic,assign) NSDictionary * adTaxDictTwo;
@property (nonatomic,assign) NSDictionary * adTaxDictThree;
@end

NS_ASSUME_NONNULL_END
