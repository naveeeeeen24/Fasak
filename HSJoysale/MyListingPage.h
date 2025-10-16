//
//  MyListingPage.h
//  HSJoysale
//
//  Created by BTMani on 23/06/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//


#import <UIKit/UIKit.h>
#import "ASIFormDataRequest.h"
#import "BLLoader.h"
#import "BLMultiColorLoader.h"
#import "CHTCollectionViewWaterfallLayout.h"

@class AppDelegate;

@interface MyListingPage : UIViewController<UITableViewDataSource,UITableViewDelegate,UICollectionViewDataSource, UICollectionViewDelegate, CHTCollectionViewDelegateWaterfallLayout>
{
    //Class Declaration
    ASIFormDataRequest * requestASI;
    AppDelegate * delegate;
    UIRefreshControl * refreshControl;

    //Variable declaration
    NSMutableArray *userIDValue;
    NSMutableArray *mylistingArray;
    NSString *tempUserId;
    BOOL pulltoRefresh;
    BOOL isOpenEnabled;

    //UI Declaration
    IBOutlet UIView *MainView;
    IBOutlet UITableView *listProductTableView;
    UIView *loadingErrorViewBG;
    NSDateFormatter * dateFormatter;
    //modified-AR
    UIButton * LikedProductBtnOne;
    UIButton * LikedProductBtntwo;
    int likeindex;
    BOOL taptouch;
    BOOL tabPage;
    
    CHTCollectionViewWaterfallLayout *fallLayout; //for collectionView
    CHTCollectionViewWaterfallLayout *layout;

}

@property (retain, nonatomic) IBOutlet BLMultiColorLoader *multiColorLoader;
@property (nonatomic, strong) IBOutlet UICollectionView *collectionView;

@end
