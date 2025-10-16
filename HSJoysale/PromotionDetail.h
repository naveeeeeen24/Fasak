//
//  PromotionDetail.h
//  HSJoysale
//
//  Created by HiatsoftMac1 on 27/06/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "AppDelegate.h"
#import "BLMultiColorLoader.h"

@interface PromotionDetail : UIViewController<UITableViewDelegate,UITableViewDataSource,UIGestureRecognizerDelegate>{
    
    AppDelegate * delegate;

    IBOutlet UIView *MainView;
    IBOutlet UITableView *promoteDetailTableview;
    IBOutlet UIView *footerView;
    IBOutlet UIButton *repromoteBtn;
    UIButton *backBtn;
    UIView *igstlineview;
    UILabel *igstLabel;
    UILabel *igstAmtlbl;
    UIView *overalllineview;
    UILabel *overallLabel;
    UILabel *overallAmtlbl;
    CGFloat totpriceFloat;
    CGFloat promotionPrice;
    NSMutableArray *productDetail;
    NSMutableArray *taxArray;
    NSMutableArray *Transid;
    NSString *igstName;
    NSString *sgstName;
    NSString *exName;
    NSString *igstVal;
    NSString *sgstVal;
    NSString *exVal;
    NSString * type;
    NSString * productexpirydate;

   // CGFloat *taxvalFloat;
//    NSString *promotionPrice;
    NSString *totPrice;
    //send invoice
    UIView * bottomView;
    NSString * email;
    UIView *loadingErrorViewBG;
    NSDateFormatter *dateFormatter;

    
}
- (IBAction)repromoteBtnTapped:(id)sender;

-(void)loadPromoteDetailValues:(NSMutableArray*)promoteDetailArray :(NSString*)pro_type;
-(void)loadPromoteValues:(NSString*)itemid;

@property (retain, nonatomic) IBOutlet BLMultiColorLoader *multiColorLoader;
@property (nonatomic) CGFloat taxvalFloat;

@end
