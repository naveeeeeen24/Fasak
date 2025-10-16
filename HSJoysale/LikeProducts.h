//
//  LikeProducts.h
//  HSJoysale
//
//  Created by HiatsoftMac1 on 27/06/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "ASIFormDataRequest.h"
#import "BLLoader.h"
#import "BLMultiColorLoader.h"
#import "CHTCollectionViewWaterfallLayout.h"

@class AppDelegate;

@interface LikeProducts : UIViewController<UITableViewDataSource,UITableViewDelegate,UICollectionViewDataSource, UICollectionViewDelegate, CHTCollectionViewDelegateWaterfallLayout>
{
    //class declaration
    ASIFormDataRequest * requestASI;
    AppDelegate * delegate;

    //Variable declaration
    NSMutableArray *userIDValue;
    NSMutableArray *likeProductsArray;
    UIRefreshControl * refreshControl;
    NSString *tempUserId;
    BOOL pulltoRefresh;
    NSString * pageFrom;
    //UI declaration
    IBOutlet UIView *MainView;
    IBOutlet UITableView *likedProductTableView;
    UIView *loadingErrorViewBG;
    NSDateFormatter * dateFormatter;

    //modified-AR
    BOOL taptouch; //for onetime navigation
    CHTCollectionViewWaterfallLayout *fallLayout; //for collectionView
    CHTCollectionViewWaterfallLayout *layout;
    int likeindex;
}

@property (retain, nonatomic) IBOutlet BLMultiColorLoader *multiColorLoader;
@property (nonatomic, strong) IBOutlet UICollectionView *collectionView;

-(void)pageFrom :(NSString*)fromPage;
@end
