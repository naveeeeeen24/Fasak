//
//  SubscriptionHistroy.h
//  HSJoysale
//
//  Created by APPLE on 04/08/21.
//  Copyright © 2021 Hitasoft. All rights reserved.
//

#import "ViewController.h"
#import "BLLoader.h"
#import "BLMultiColorLoader.h"

NS_ASSUME_NONNULL_BEGIN

@interface SubscriptionHistroy : ViewController<UITableViewDataSource,UITableViewDelegate>
{
    //Class Declaration
    AppDelegate * delegate;
    
    //UI Declaration
    IBOutlet UITableView * subscriptionTable;
    UIView *loadingErrorViewBG;
    UIRefreshControl * refreshControl;
//adding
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
    //send invoice
    NSString *email;


    //Variable Declaration
    NSMutableArray * subscriptionArray;
}
@property (retain, nonatomic) IBOutlet BLMultiColorLoader *multiColorLoader;

@end

NS_ASSUME_NONNULL_END
