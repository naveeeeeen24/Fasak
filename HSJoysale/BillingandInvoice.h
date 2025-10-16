//
//  BillingandInvoice.h
//  HSJoysale
//
//  Created by APPLE on 30/05/20.
//  Copyright © 2020 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "AppDelegate.h"
NS_ASSUME_NONNULL_BEGIN

@interface BillingandInvoice : UIViewController<UIGestureRecognizerDelegate,UITableViewDelegate,UITableViewDataSource>
{
    AppDelegate * delegate;

    //UI Declaration
    UITableView *billingInvoiceTable;
    UIView *loadingErrorViewBG;
    
    NSMutableArray *billingListArray;
}
@end

NS_ASSUME_NONNULL_END
