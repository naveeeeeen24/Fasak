//
//  ParentFilterPage.h
//  HSJoysale
//
//  Created by HTS-Product on 17/07/19.
//  Copyright © 2019 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface ParentFilterPage : UIViewController<UITableViewDataSource,UITableViewDelegate,UIGestureRecognizerDelegate>{
    //Class declaration
    AppDelegate * delegate;
    
    //UI Declaration
    IBOutlet UIView *MainView;
    IBOutlet UITableView * listTableview;
    
    NSMutableArray * listArray;
    NSMutableArray *listMainArray;
    NSMutableArray *listTempArray;
    NSString * filterType;
    NSMutableDictionary * filterParams;
    NSString * selected_parent_id;
    NSString * selected_child_id;
    NSString* selectedCategoryIndex;
    NSString* viesstyp;
    
}
@property (nonatomic, strong) NSDictionary * filterDict;
@property (nonatomic) int selectedIndex;
@property (nonatomic, strong) NSString * viewType;
@property (nonatomic, strong) NSString * selectionType;
@property (nonatomic, assign) NSInteger selectedSection;
@property (nonatomic, assign) NSInteger selectedRow;

NS_ASSUME_NONNULL_END
@end
