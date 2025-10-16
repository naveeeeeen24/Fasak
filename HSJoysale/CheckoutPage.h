//
//  CheckoutPage.h
//  HSJoysale
//
//  Created by HiatsoftMac1 on 01/10/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "AppDelegate.h"
#import "BLMultiColorLoader.h"
#import "KOPopupView/KOPopupView.h"
//#import "Braintree/BraintreeCore.h"
//#import "BraintreeDropIn/BraintreeDropIn.h"


@interface CheckoutPage : UIViewController<UITableViewDelegate,UITableViewDataSource,UIGestureRecognizerDelegate>{
    //class declaration
    AppDelegate * delegate;
    
    //UI declaration
    IBOutlet UIView *MainView;
    IBOutlet UITableView *checkoutTableview;
    IBOutlet UIView *footerView;
    IBOutlet UIButton *payButton;
    UIButton *backBtn;
    UIView *statusBarView;

    //Variable declaration
    BOOL paymentFlag;

}
- (IBAction)payBtnTapped:(id)sender;
@property (nonatomic, strong) NSString *braintreeClient;
@property (retain, nonatomic) IBOutlet BLMultiColorLoader *multiColorLoader;
@property (nonatomic, strong) KOPopupView *popup;


@end
