//
//  LikeProducts.m
//  HSJoysale
//
//  Created by HiatsoftMac1 on 27/06/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//
/*
 * Like shows particular users Liked product, It may b own product or other user products
 * profile page> My listing Tab
 */

#import "LikeProducts.h"
#import "ItemDetailPage.h"
#import "NSDate+DateMath.h"
#import "welcomeScreen.h"
#import "CHTCollectionViewWaterfallCell.h"
#import "CHTCollectionViewWaterfallHeader.h"
#import "CHTCollectionViewWaterfallFooter.h"
#define CELL_IDENTIFIER @"WaterfallCell"
#define CELL_IDENTIFIERR @"WaterfallCells"
#define HEADER_IDENTIFIER @"WaterfallHeader"
#define FOOTER_IDENTIFIER @"WaterfallFooter"

@interface LikeProducts ()<itemBackDelegate>
@property (nonatomic, strong) NSMutableArray *cellSizes;
@property (nonatomic) CGRect originalFrame;


@end

@implementation LikeProducts
@synthesize collectionView;

#pragma mark - View Load
- (void)viewDidLoad {
    
    //    modified-AR
        taptouch = YES;
    [[NSNotificationCenter defaultCenter] addObserver:self
            selector:@selector(changeValue:)
            name:@"change_tab_value"
            object:nil];
    
    //initialization
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    likeProductsArray = [[NSMutableArray alloc] init];
    
    refreshControl = [[UIRefreshControl alloc] init];
    [self.view addSubview:self.collectionView];
    dateFormatter=[[NSDateFormatter alloc]init];
    [dateFormatter setLocale:[NSLocale currentLocale]];
    [dateFormatter setDateFormat:@"EEE, dd MMM yy HH:mm:ss VVVV"];


    //Appearance
    
    if (isAboveiOSVersion7)
    {
        self.edgesForExtendedLayout = UIRectEdgeNone;
    }
    [self.view setBackgroundColor:BackGroundColor];
    
    //Properties
    [MainView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-165)];
    MainView.layer.masksToBounds=YES;

    loadingErrorViewBG = [[UIView alloc]init];
    loadingErrorViewBG.frame = CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight);
    [loadingErrorViewBG setBackgroundColor:[UIColor clearColor]];
    [loadingErrorViewBG setHidden:YES];
    
    [likedProductTableView reloadData];
    [likedProductTableView setBackgroundColor:BackGroundColor];
    likedProductTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    likedProductTableView.separatorColor = [UIColor clearColor];
//    if (is_iPhoneX) {
//        [likedProductTableView setFrame:CGRectMake(0, 0, delegate.windowWidth,  delegate.windowHeight-220)];
//    }else{
//        [likedProductTableView setFrame:CGRectMake(0, 0, delegate.windowWidth,  delegate.windowHeight-185)];
//    }
//    likedProductTableView.alwaysBounceVertical = YES;

    refreshControl = [[UIRefreshControl alloc] init];
    refreshControl.tintColor = [UIColor grayColor];
    [collectionView addSubview:refreshControl];
    [refreshControl addTarget:self action:@selector(refreshTable) forControlEvents:UIControlEventValueChanged];
    
    if([delegate.userIDArray count]==0 || [pageFrom isEqualToString:@"menu"]){
        [delegate.userIDArray addObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]];
    }
    tempUserId = [delegate.userIDArray objectAtIndex:0];

    //FunctionCall
    [self noItemFindFunction];
    [self performSelectorOnMainThread:@selector(loadingIndicator) withObject:nil waitUntilDone:YES];
    [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
    [self performSelectorOnMainThread:@selector(loadingLikedData) withObject:nil waitUntilDone:NO];
    if([pageFrom isEqualToString:@"menu"]){
        [self barButtonFunction];
        
    }
    [super viewDidLoad];
}


//controll naviation for one time tab
- (void) changeValue:(NSNotification *) notification
{
    // [notification name] should always be @"TestNotification"
    // unless you use this method for observation of other notifications
    // as well.
    taptouch = YES;
}

#pragma mark - barButtonFunctions
-(void) barButtonFunction
{
    UIView * leftNaviNaviButtonView = [[UIView alloc] initWithFrame:CGRectMake(0, 0,delegate.windowWidth, 44)];
    [leftNaviNaviButtonView setBackgroundColor:AppThemeColor];
    self.navigationController.view.backgroundColor = AppThemeColor;

    UIBarButtonItem * negativeSpacer = [[[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFixedSpace target:nil action:nil]autorelease];
    if (isAboveiOSVersion7)
    {
        negativeSpacer.width = -20;
    }
    else
    {
        negativeSpacer.width = -16;
    }
    UIButton *backBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [backBtn setBackgroundColor:[UIColor clearColor]];
    [backBtn setTag:1000];
    [backBtn setFrame:CGRectMake(0+[HSUtility adjustablePadding],2,45,40)];
    backBtn.imageEdgeInsets = UIEdgeInsetsMake(8, 0, 8, 0);
    [backBtn setImage:[UIImage imageNamed:@"back_btnitem.png"] forState:UIControlStateNormal];
    [backBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [backBtn addTarget:self action:@selector(backBtnTapped) forControlEvents:UIControlEventTouchUpInside];
    [leftNaviNaviButtonView addSubview:backBtn];
    
    
    UILabel * titleLabel = [[[UILabel alloc]init]autorelease];
    [titleLabel setText:[delegate.languageDict objectForKey:@"Wishlist"]];
    [titleLabel setTextColor:[UIColor blackColor]];
    [titleLabel setFont:[UIFont fontWithName:appFontRegular size:delegate.titleSize]];
    [titleLabel setFrame:CGRectMake(50+[HSUtility adjustablePadding],7,delegate.windowWidth-100,30)];
    [leftNaviNaviButtonView addSubview:titleLabel];
    [titleLabel setTextAlignment:NSTextAlignmentCenter];
    
    [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:leftNaviNaviButtonView]autorelease], nil]];
    [leftNaviNaviButtonView release];
}
#pragma mark goto previous page

-(void)backBtnTapped
{
    [self.navigationController popViewControllerAnimated:YES];
}


#pragma mark View Will Appear

- (UIStatusBarStyle)preferredStatusBarStyle
{
    
    return UIStatusBarStyleLightContent;
}
-(void) viewWillAppear:(BOOL)animated
{
    taptouch = YES;
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }else{
    [self setNeedsStatusBarAppearanceUpdate];
        
    if([pageFrom isEqualToString:@"menu"]){
        [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleLightContent;
        [self setNeedsStatusBarAppearanceUpdate];
        [self barButtonFunction];
        [self.tabBarController.tabBar setHidden:YES];
        [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
        [self.navigationController setNavigationBarHidden:NO];
        if (is_iPhoneX) {
            [MainView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-105)];

            [likedProductTableView setFrame:CGRectMake(0, 0, delegate.windowWidth,  delegate.windowHeight-105)];
        }else{
            [MainView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-70)];

            [likedProductTableView setFrame:CGRectMake(0, 0, delegate.windowWidth,  delegate.windowHeight-70)];
        }
    }else{
        [self.tabBarController.tabBar setHidden:NO];
        [delegate.tabViewControllerObj.tabBarController showNewTabBar];
        [self.navigationController setNavigationBarHidden:YES];
    }
   

    //Appearance
   
    [collectionView reloadData];
    pulltoRefresh = YES;
    [super viewWillAppear:animated];
    }
}

- (void)viewDidAppear:(BOOL)animated{
    //    modified-AR
        taptouch = YES;
}

-(void)pageFrom :(NSString*)fromPage{
    pageFrom = fromPage;
}
#pragma mark - If no data in parsing it show alert

-(void) noItemFindFunction
{
    UIImageView *loadingErrorImageView = [[UIImageView alloc]init];
    loadingErrorImageView.frame = CGRectMake(delegate.windowWidth/2-100, 50, 200, 150);
    [loadingErrorImageView setBackgroundColor:[UIColor clearColor]];
    [loadingErrorImageView setContentMode:UIViewContentModeScaleAspectFit];
    [loadingErrorImageView setImage:[UIImage imageNamed:@"noItemImg.png"]];
    [loadingErrorViewBG addSubview:loadingErrorImageView];
    
    UILabel * sorryTextLabel = [[[UILabel alloc]init]autorelease];
    [sorryTextLabel setText:[delegate.languageDict objectForKey:@"sorry"]];
    [sorryTextLabel setTextColor:NoItemFindColor];
    [sorryTextLabel setFont:[UIFont fontWithName:appFontBold size:16]];
    [loadingErrorViewBG addSubview:sorryTextLabel];
    sorryTextLabel.frame = CGRectMake(delegate.windowWidth/2-100,loadingErrorImageView.frame.size.height+loadingErrorImageView.frame.origin.y, 200,30);
    [sorryTextLabel setTextAlignment:NSTextAlignmentCenter];
    
    UILabel * noItemFindLabel = [[[UILabel alloc]init]autorelease];
    [noItemFindLabel setText:[delegate.languageDict objectForKey:@"noItemfound"]];
    [noItemFindLabel setTextColor:NoItemFindColor];
    [noItemFindLabel setFont:[UIFont fontWithName:appFontBold size:16]];
    [loadingErrorViewBG addSubview:noItemFindLabel];
    noItemFindLabel.frame = CGRectMake(delegate.windowWidth/2-125,sorryTextLabel.frame.size.height+sorryTextLabel.frame.origin.y,250,30);
    [noItemFindLabel setTextAlignment:NSTextAlignmentCenter];
    [collectionView addSubview:loadingErrorViewBG];

}


#pragma mark - show and hide noitemfound

-(void)checkIfhavsData
{
    if ([likeProductsArray count]==0)
    {
        [loadingErrorViewBG setHidden:NO];
    }
    else
    {
        [loadingErrorViewBG setHidden:YES];
    }
    
}

#pragma mark - Loading Progresswheel Initialize

-(void) loadingIndicator
{
    _multiColorLoader=[[BLMultiColorLoader alloc]init];
    _multiColorLoader.lineWidth = 4.0;
    _multiColorLoader.colorArray = [NSArray arrayWithObjects:JoysaleColor, nil];
    [_multiColorLoader setFrame:CGRectMake((delegate.windowWidth-15)/2, 50, 30, 30)];
    [_multiColorLoader startAnimation];
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
    [self.view addSubview:_multiColorLoader];
}

-(void) startLoadig
{
    [likedProductTableView setUserInteractionEnabled:NO];
    [_multiColorLoader setHidden:NO];
    [_multiColorLoader startAnimation];
}

-(void) stopLoading
{
    [likedProductTableView setUserInteractionEnabled:YES];
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
    [collectionView finishInfiniteScroll];

}



#pragma mark - CallingApiModal
-(void) loadingLikedData
{
        
        [self apiCallingFunction:apiusername api_password:apipassword type:@"liked" price:@"" search_key:@"" category_id:@"" subcategory_id:@"" user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] item_id:@"" seller_id:@"" sorting_id:@"" offset:@"0" limit:@"100" lat:@"" lon:@"" posted_within:@"" distance:@"" distance_type:delegate.distancestring lang_type:[delegate languageSelected]];
}
#pragma mark - scroll
- (void)scrollViewDidScroll:(UIScrollView *)scrollView
{
    //    NSLog(@"scrollView.contentOffset.y:%f",scrollView.contentOffset.y);
    if (scrollView.contentOffset.y < -60 && ![refreshControl isRefreshing]) {
        [refreshControl beginRefreshing];
        if(pulltoRefresh){
            [self refreshTable];
        }
    }
}
#pragma mark - PullDown Refresh
- (void)bottomrefreshTable:(void(^)(void))completion
{
    if([likeProductsArray count]%100==0 && [likeProductsArray count]>=100){

    [self apiCallingFunction:apiusername api_password:apipassword type:@"liked" price:@"" search_key:@"" category_id:@"" subcategory_id:@"" user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] item_id:@"" seller_id:@"" sorting_id:@"" offset:[NSString stringWithFormat:@"%d",(int)[likeProductsArray count]] limit:@"100" lat:@"" lon:@"" posted_within:@"" distance:@"" distance_type:delegate.distancestring lang_type:[delegate languageSelected]];
    if(completion)
    {
        completion();
    }
    }else{
        [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
        
    }
}

- (void)refreshTable
{
//    [delegate adminchecking];
    pulltoRefresh = NO;
    
//    [likedProductTableView reloadData];
    [self apiCallingFunction:apiusername api_password:apipassword type:@"liked" price:@"" search_key:@"" category_id:@"" subcategory_id:@"" user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] item_id:@"" seller_id:@"" sorting_id:@"" offset:@"0" limit:@"100" lat:@"" lon:@"" posted_within:@"" distance:@"" distance_type:delegate.distancestring lang_type:[delegate languageSelected]];
    [self checkIfhavsData];

}

#pragma mark - CallingApiModal

-(void) apiCallingFunction:(NSString*)api_username api_password:(NSString*)api_password type:(NSString *)type price:(NSString *)price search_key:(NSString *)search_key category_id:(NSString *)category_id subcategory_id:(NSString *)subcategory_id user_id:(NSString *)user_id item_id:(NSString *)item_id seller_id:(NSString *)seller_id sorting_id:(NSString *)sorting_id offset:(NSString *)offset limit:(NSString *)limit lat:(NSString *)lat lon:(NSString *)lon posted_within:(NSString *)posted_within distance:(NSString *)distance distance_type:(NSString *)distance_type lang_type:(NSString*)lang_type
{
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@getItems",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate ;
        if ([[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]!=nil)
        {
            userUpdate =[NSString stringWithFormat:@"%@&type=%@&price=%@&search_key=%@&category_id=%@&subcategory_id=%@&user_id=%@&item_id=%@&seller_id%@&sorting_id=%@&offset=%@&limit=%@&lat=%@&lon=%@&posted_within=%@&distance=%@&distance_type=%@&lang_type=%@&seller_id=%@",restAuth,type,price,search_key,category_id,subcategory_id,user_id,item_id,seller_id,sorting_id,offset,limit,lat,lon,posted_within,distance,distance_type,lang_type,tempUserId];
        }
        else
        {
            userUpdate =[NSString stringWithFormat:@"%@&type=%@&price=%@&search_key=%@&category_id=%@&subcategory_id=%@&user_id=&item_id=%@&seller_id%@&sorting_id=%@&offset=%@&limit=%@&lat=%@&lon=%@&posted_within=%@&distance=%@&distance_type=%@&lang_type=%@&seller_id=%@",restAuth,type,price,search_key,category_id,subcategory_id,item_id,seller_id,sorting_id,offset,limit,lat,lon,posted_within,distance,distance_type,lang_type,tempUserId];
        }
        
        
        //create the Method "GET" or "POST"
        [urlRequest setHTTPMethod:@"POST"];
        [urlRequest setURL:url];
        //Convert the String to Data
        NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
        
        //Apply the data to the body
        [urlRequest setHTTPBody:data1];
        
        NSURLSession *session = [NSURLSession sharedSession];
        NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
            if(data!=nil){
                if ([offset  isEqual: @"0"]) {
                    [likeProductsArray removeAllObjects];
                }
                NSError *parseError = nil;
                NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                NSMutableDictionary * defaultDict = [[NSMutableDictionary alloc]init];
                [defaultDict addEntriesFromDictionary:responseDictionary];
                [defaultDict addEntriesFromDictionary:[delegate.defensiveClassObj testingHomePageData:defaultDict type:@""]];
                
                [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                
                if ([[defaultDict objectForKey:@"status"] isEqualToString:@"true"])
                {
                    
                    dispatch_async(dispatch_get_main_queue(), ^{
                        
                    [likeProductsArray addObjectsFromArray:[[defaultDict objectForKey:@"result"] objectForKey:@"items"]];
                
                if([likeProductsArray count]%100==0 && [likeProductsArray count]>=100){
                    // Add infinite scroll handler
                    typeof(self) weakSelf = self;
                    [collectionView addInfiniteScrollWithHandler:^(UICollectionView *collectionView) {
                        [weakSelf bottomrefreshTable:^{
                            // Finish infinite scroll animations
                        }];
                    }];
                    
                }
                
                    dispatch_async(dispatch_get_main_queue(), ^{
                pulltoRefresh = YES;
                [collectionView reloadData];
                [self checkIfhavsData];
                [refreshControl endRefreshing];
                [collectionView finishInfiniteScroll];
                    });
                    
                    });
                }
                
                
                else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                }
                else
                {
                    dispatch_async(dispatch_get_main_queue(), ^{

                    pulltoRefresh = YES;
                    [self checkIfhavsData];
                    [refreshControl endRefreshing];
                    [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
//                    [self refreshTable];
                    });

                }
            }
        }];
        [dataTask resume];
}


#pragma mark - UITable datasource and delegate

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 1;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    if(indexPath.row!=([likeProductsArray count]/2)+([likeProductsArray count]%2)){
        return (delegate.windowWidth/2)-5;
    }else{
        return (delegate.windowWidth/2)+5;
    }
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    return ([likeProductsArray count]/2)+([likeProductsArray count]%2);
}

//UITableViewCell

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString *identifier = @"Cell";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:identifier];
    
    if (cell == nil)
    {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:identifier];
    }
    
    [[cell.contentView subviews] makeObjectsPerformSelector:@selector(removeFromSuperview)];
    [cell setSelectionStyle:UITableViewCellSelectionStyleNone];

    [cell setSelectionStyle:UITableViewCellSelectionStyleNone];
    [cell.contentView setBackgroundColor:[UIColor clearColor]];
    [cell setBackgroundColor:[UIColor clearColor]];
    @try {
        int indexrow = (int) indexPath.row * 2;
        
        UIView * contentview = [[[UIView alloc]init]autorelease];
        [contentview setBackgroundColor:BackGroundColor];
        [contentview setFrame:CGRectMake(0,0,delegate.windowWidth,((delegate.windowWidth/2))-5)];
        contentview.layer.masksToBounds=YES;
        
        UIImageView * LikedProductImgView = [[[UIImageView alloc]init]autorelease];
        [LikedProductImgView setFrame:CGRectMake(10,10,((contentview.frame.size.width/2))-15,((contentview.frame.size.width/2))-15)];
        [LikedProductImgView setBackgroundColor:[UIColor clearColor]];
        LikedProductImgView.layer.borderWidth = 0;
        LikedProductImgView.layer.borderColor = AdvanceSearchPageColor.CGColor;
        [LikedProductImgView setUserInteractionEnabled:YES];
        [LikedProductImgView setContentMode:UIViewContentModeScaleAspectFill];
        LikedProductImgView.layer.masksToBounds=YES;
        LikedProductImgView.layer.cornerRadius = 5.0f;
        LikedProductImgView.clipsToBounds = YES;
        if([[[likeProductsArray objectAtIndex:indexrow]objectForKey:@"photos"] count]>0){
            [LikedProductImgView sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[[[likeProductsArray objectAtIndex:indexrow]objectForKey:@"photos"] objectAtIndex:0] objectForKey:@"item_url_main_350"]]] placeholderImage:[UIImage imageNamed:@"applogo.png"]];
            
        }else{
            [LikedProductImgView setImage:[UIImage imageNamed:@"applogo.png"]];
        }
        [contentview addSubview:LikedProductImgView];
        
        UIButton * LikedProductBtnOne = [UIButton buttonWithType:UIButtonTypeCustom];
        [LikedProductBtnOne setFrame:CGRectMake(0,0,contentview.frame.size.width/2,150)];
        [LikedProductBtnOne addTarget:self action:@selector(selectedExchange:) forControlEvents:UIControlEventTouchUpInside];
        [LikedProductBtnOne setTag:(int)indexrow];
        [contentview addSubview:LikedProductBtnOne];
        
        
        UILabel * productType = [[UILabel alloc] init];
        [productType setFont:[UIFont fontWithName:appFontRegular size:12]];
        [productType setTextColor:whitecolor];
        [productType setBackgroundColor:clearcolor];
        [productType setTextAlignment:NSTextAlignmentCenter];
        productType.layer.cornerRadius=2;
        productType.layer.masksToBounds=YES;
        productType.numberOfLines=2;
        if([[NSString stringWithFormat:@"%@",[[likeProductsArray objectAtIndex:indexrow]objectForKey:@"item_status"]] isEqualToString:@"onsale"]){
            if(![[NSString stringWithFormat:@"%@",[[likeProductsArray objectAtIndex:indexrow] objectForKey:@"promotion_type"]] isEqualToString:@"Normal"]&&delegate.promotionModuleFlag){
                [productType setText:[NSString stringWithFormat:@"%@",[[likeProductsArray objectAtIndex:indexrow]objectForKey:@"promotion_type"]]];
                if([[NSString stringWithFormat:@"\n%@",[[likeProductsArray objectAtIndex:indexrow]objectForKey:@"promotion_type"]] isEqualToString:@"\nUrgent"]){
                    [productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"urgent"]]];
                    [productType setBackgroundColor:redcolor];
                }else if([[NSString stringWithFormat:@"\n%@",[[likeProductsArray objectAtIndex:indexrow]objectForKey:@"promotion_type"]] isEqualToString:@"\nAd"]){
                    [productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"ad"]]];
                    [productType setBackgroundColor:NameColor];
                }
                
            }else{
                [productType setText:@""];
                [productType setBackgroundColor:clearcolor];
                
            }
        }
        
        if([[NSString stringWithFormat:@"%@",[[likeProductsArray objectAtIndex:indexrow]objectForKey:@"item_status"]] isEqualToString:@"sold"]){
            [productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"sold"]]];
            [productType setBackgroundColor:soldOutColor];
            
        }
        if([[NSString stringWithFormat:@"%@",[[likeProductsArray objectAtIndex:indexrow]objectForKey:@"item_status"]] isEqualToString:@"Expired"])
        {
            [productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"expired"]]];
            [productType setBackgroundColor:[UIColor blackColor]];
                
        }
        
        [productType setFrame:CGRectMake(LikedProductImgView.frame.size.width-productType.intrinsicContentSize.width-15, 10, productType.intrinsicContentSize.width+10, 20)];
        [contentview addSubview:productType];
        
        
        if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
            [LikedProductImgView setTransform:CGAffineTransformMakeScale(-1, 1)];
        }
        
        UIImageView * LikedProductImgViewOne = [[[UIImageView alloc]init]autorelease];
        [LikedProductImgViewOne setFrame:CGRectMake(((contentview.frame.size.width/2))+5,10,((contentview.frame.size.width/2))-15,((contentview.frame.size.width/2))-15)];
        [LikedProductImgViewOne setBackgroundColor:[UIColor clearColor]];
        LikedProductImgViewOne.layer.borderWidth = 0;
        LikedProductImgViewOne.layer.borderColor = AdvanceSearchPageColor.CGColor;
        [LikedProductImgViewOne setUserInteractionEnabled:YES];
        [LikedProductImgViewOne setContentMode:UIViewContentModeScaleAspectFill];
        LikedProductImgViewOne.layer.masksToBounds=YES;
        LikedProductImgViewOne.layer.cornerRadius = 5.0f;
        LikedProductImgViewOne.clipsToBounds = YES;
        
        UIButton * LikedProductBtntwo = [[UIButton alloc] init];
        [LikedProductBtntwo setFrame:CGRectMake((contentview.frame.size.width/2),0,contentview.frame.size.width/2,150)];
        if(([likeProductsArray count]/2)+([likeProductsArray count]%2)-1==indexPath.row){
            if([likeProductsArray count]%2==0){
                if([[[likeProductsArray objectAtIndex:indexrow+1]objectForKey:@"photos"] count]>0){
                    [LikedProductImgViewOne sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[[[likeProductsArray objectAtIndex:indexrow+1]objectForKey:@"photos"] objectAtIndex:0] objectForKey:@"item_url_main_350"]]] placeholderImage:[UIImage imageNamed:@"applogo.png"]];
                    
                }else{
                    [LikedProductImgViewOne setImage:[UIImage imageNamed:@"applogo.png"]];
                }
                [LikedProductBtntwo setTag:indexrow+1];
                [LikedProductBtntwo addTarget:self action:@selector(selectedExchange:) forControlEvents:UIControlEventTouchUpInside];
                
                [contentview addSubview:LikedProductImgViewOne];
                [contentview addSubview:LikedProductBtntwo];
                
                
                UILabel * productType = [[UILabel alloc] init];
                [productType setFont:[UIFont fontWithName:appFontRegular size:12]];
                [productType setTextColor:whitecolor];
                [productType setBackgroundColor:clearcolor];
                [productType setTextAlignment:NSTextAlignmentCenter];
                productType.layer.cornerRadius=2;
                productType.layer.masksToBounds=YES;
                productType.numberOfLines=2;
                if([[NSString stringWithFormat:@"%@",[[likeProductsArray objectAtIndex:indexrow+1]objectForKey:@"item_status"]] isEqualToString:@"onsale"]){
                    if(![[NSString stringWithFormat:@"%@",[[likeProductsArray objectAtIndex:indexrow+1] objectForKey:@"promotion_type"]] isEqualToString:@"Normal"]&&delegate.promotionModuleFlag){
                        [productType setText:[NSString stringWithFormat:@"%@",[[likeProductsArray objectAtIndex:indexrow+1]objectForKey:@"promotion_type"]]];
                        if([[NSString stringWithFormat:@"\n%@",[[likeProductsArray objectAtIndex:indexrow+1]objectForKey:@"promotion_type"]] isEqualToString:@"\nUrgent"]){
                            [productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"urgent"]]];
                            [productType setBackgroundColor:redcolor];
                        }else if([[NSString stringWithFormat:@"\n%@",[[likeProductsArray objectAtIndex:indexrow+1]objectForKey:@"promotion_type"]] isEqualToString:@"\nAd"]){
                            [productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"ad"]]];
                            [productType setBackgroundColor:NameColor];
                        }
                        
                    }else{
                        [productType setText:@""];
                        [productType setBackgroundColor:clearcolor];
                        
                    }
                }else{
                    [productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"sold"]]];
                    [productType setBackgroundColor:soldOutColor];
                    
                }
                [productType setFrame:CGRectMake(LikedProductImgViewOne.frame.origin.x+LikedProductImgViewOne.frame.size.width-productType.intrinsicContentSize.width-25, 10, productType.intrinsicContentSize.width+10, 30)];
                [contentview addSubview:productType];
                
            }else{
            }
        }else{
            if([[[likeProductsArray objectAtIndex:indexrow+1]objectForKey:@"photos"] count]>0){
                [LikedProductImgViewOne sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[[[likeProductsArray objectAtIndex:indexrow+1]objectForKey:@"photos"] objectAtIndex:0] objectForKey:@"item_url_main_350"]]] placeholderImage:[UIImage imageNamed:@"applogo.png"]];
                
            }else{
                [LikedProductImgViewOne setImage:[UIImage imageNamed:@"applogo.png"]];
            }
            [LikedProductBtntwo setTag:indexrow+1];
            [LikedProductBtntwo addTarget:self action:@selector(selectedExchange:) forControlEvents:UIControlEventTouchUpInside];
            [contentview addSubview:LikedProductImgViewOne];
            [contentview addSubview:LikedProductBtntwo];
            UILabel * productType = [[UILabel alloc] init];
            [productType setFont:[UIFont fontWithName:appFontRegular size:12]];
            [productType setTextColor:whitecolor];
            [productType setBackgroundColor:clearcolor];
            [productType setTextAlignment:NSTextAlignmentCenter];
            productType.layer.cornerRadius=2;
            productType.layer.masksToBounds=YES;
            productType.numberOfLines=2;
            if([[NSString stringWithFormat:@"%@",[[likeProductsArray objectAtIndex:indexrow+1]objectForKey:@"item_status"]] isEqualToString:@"onsale"]){
                if(![[NSString stringWithFormat:@"%@",[[likeProductsArray objectAtIndex:indexrow+1] objectForKey:@"promotion_type"]] isEqualToString:@"Normal"]&&delegate.promotionModuleFlag){
                    [productType setText:[NSString stringWithFormat:@"%@",[[likeProductsArray objectAtIndex:indexrow+1]objectForKey:@"promotion_type"]]];
                    if([[NSString stringWithFormat:@"\n%@",[[likeProductsArray objectAtIndex:indexrow+1]objectForKey:@"promotion_type"]] isEqualToString:@"\nUrgent"]){
                        [productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"urgent"]]];
                        [productType setBackgroundColor:redcolor];
                    }else if([[NSString stringWithFormat:@"\n%@",[[likeProductsArray objectAtIndex:indexrow+1]objectForKey:@"promotion_type"]] isEqualToString:@"\nAd"]){
                        [productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"ad"]]];
                        [productType setBackgroundColor:NameColor];
                    }
                    
                }else{
                    [productType setText:@""];
                    [productType setBackgroundColor:clearcolor];
                    
                }
            }else{
                [productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"sold"]]];
                [productType setBackgroundColor:soldOutColor];
                
            }
            [productType setFrame:CGRectMake(LikedProductImgViewOne.frame.origin.x+LikedProductImgViewOne.frame.size.width-productType.intrinsicContentSize.width-15, 10, productType.intrinsicContentSize.width+10, 30)];
            [contentview addSubview:productType];
        }
        
        if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
            [productType setTransform:CGAffineTransformMakeScale(-1, 1)];
            [LikedProductImgView setTransform:CGAffineTransformMakeScale(-1, 1)];
        }
        [cell.contentView addSubview:contentview];
        [cell.contentView setBackgroundColor:[UIColor clearColor]];
        [cell setBackgroundColor:[UIColor clearColor]];
        
    }
    
    @catch (NSException *exception) {
    } @finally {
        
    }
    return cell;
}
-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
}

#pragma  mark - select Product

-(void) selectedExchange:(id) sender
{
    int tag =0;
    int viewCount =[[[likeProductsArray objectAtIndex:tag]objectForKey:@"views_count"]intValue];
    viewCount = viewCount+1;
    if ([NSString stringWithFormat:@"%d",viewCount] != (NSString*)[NSNull null])
    {
        if ([[likeProductsArray objectAtIndex:tag]isKindOfClass:[NSDictionary class]])
        {
            NSMutableDictionary * dict = [[NSMutableDictionary alloc]init];
            [dict addEntriesFromDictionary:[likeProductsArray objectAtIndex:tag]];
            [dict setObject:[NSString stringWithFormat:@"%d",viewCount] forKey:@"views_count"];
            [likeProductsArray replaceObjectAtIndex:tag withObject:dict];
            [dict release];
        }
    }
    //modified-AR
    if (taptouch){
        taptouch = NO;
    UINavigationController * vc = [delegate.tabViewControllerObj.tabBarController.viewControllers objectAtIndex:delegate.tabID];
    ItemDetailPage * itemDetailPageObj = [[ItemDetailPage alloc]initWithNibName:@"ItemDetailPage" bundle:nil];
    [itemDetailPageObj detailPageArray:likeProductsArray selectedIndex:(int)[sender tag]];
    [vc pushViewController:itemDetailPageObj animated:YES];
    [itemDetailPageObj release];
    }
}




#pragma  mark - Dealloc and memory Warning

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
}

- (void)dealloc {
    [MainView release];
    [likedProductTableView release];
    [super dealloc];
}
#pragma mark - UICollectionViewDefinition

- (UICollectionView *)collectionView {
    /** Definition for CollectionView  **/
    if (!collectionView) {
        layout = [[CHTCollectionViewWaterfallLayout alloc] init];
        layout.sectionInset = UIEdgeInsetsMake(15,10, 10,10);
        layout.minimumColumnSpacing = 5;
        layout.minimumInteritemSpacing = 5;
        collectionView = [[UICollectionView alloc] initWithFrame:self.view.bounds collectionViewLayout:layout];
        [collectionView addSubview:loadingErrorViewBG];
        collectionView.dataSource = self;
        collectionView.delegate = self;
        collectionView.frame = CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-120);
        
        collectionView.backgroundColor = [UIColor clearColor];
        [collectionView registerClass:[CHTCollectionViewWaterfallCell class]
           forCellWithReuseIdentifier:CELL_IDENTIFIER];
        [collectionView registerClass:[CHTCollectionViewWaterfallCell class] forCellWithReuseIdentifier:CELL_IDENTIFIERR];
        [self.view addSubview:collectionView];
    }
    return collectionView;
}
- (NSArray *)cellSizes {
    
    /** Here we mentioned the code for size of collection view cells  **/
    _cellSizes = [NSMutableArray array];
  //  [self configHomePageAd];
    if ([likeProductsArray count] != 0 )
    {
        _cellSizes = [NSMutableArray array];
        [_cellSizes removeAllObjects];
       
        for (NSInteger i = 0; i < [likeProductsArray count]; i++)
        {
//            if ([[likeProductsArray objectAtIndex:i]isKindOfClass:[NSString class]])
//            {
//                NSLog(@"------------------>>>>>>>>>>>> %@ aadaaa",[likeProductsArray objectAtIndex:i]);
//                CGSize size;
//                size=CGSizeMake(delegate.windowWidth,300);
//                _cellSizes[i] =[NSValue valueWithCGSize:size];
//
//
//            }
//            else
//            {
                CGSize size;
                UIImageView *sampleImage = [[[UIImageView alloc]init]autorelease];
                [sampleImage setFrame:CGRectMake(0,0,(delegate.windowWidth-30)/2,150)];
                CGSize size1 = [self aspectScaledImageSizeForImageView:sampleImage width:150 height:150];

                        size=CGSizeMake(size1.width, size1.height+95);
                        _cellSizes[i] =[NSValue valueWithCGSize:size];
                      //  [cell setBackgroundColor:[UIColor greenColor]];
                   
         //   }

            }
    }
    return _cellSizes;
}

- (CGSize) aspectScaledImageSizeForImageView:(UIImageView *)iv width:(float)wid height:(float)hgth
{
    
    float x,y;
    float a,b;
    x = iv.frame.size.width;
    y = iv.frame.size.height;
    a = wid;
    b = hgth;
    
    if ( x == a && y == b ) {           // image fits exactly, no scaling required
        // return iv.frame.size;
    }
    else if ( x > a && y > b ) {         // image fits completely within the imageview frame
        if ( x-a > y-b ) {              // image height is limiting factor, scale by height
            a = y/b * a;
            b = y;
        } else {
            b = x/a * b;                // image width is limiting factor, scale by width
            a = x;
        }
    }
    else if ( x < a && y < b ) {        // image is wider and taller than image view
        if ( a - x > b - y ) {          // height is limiting factor, scale by height
            a = y/b * a;
            b = y;
        } else {                        // width is limiting factor, scale by width
            b = x/a * b;
            a = x;
        }
    }
    else if ( x < a && y > b ) {        // image is wider than view, scale by width
        b = x/a * b;
        a = x;
    }
    else if ( x > a && y < b ) {        // image is taller than view, scale by height
        a = y/b * a;
        b = y;
    }
    else if ( x == a ) {
        a = y/b * a;
        b = y;
    } else if ( y == b ) {
        b = x/a * b;
        a = x;
    }
    
    
    return CGSizeMake(a,b);
    
}
#pragma mark  UICollectionViewDataSource

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return [likeProductsArray count];
}


- (NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView {
    return 1;
}

-(NSInteger)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout columnCountForSection:(NSInteger)section
{

        return 2;
}

- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath {
    if([likeProductsArray count]!=0)
        return [self.cellSizes[indexPath.item] CGSizeValue];
    else
        return CGSizeMake(0, 0);
}


- (UICollectionViewCell *)collectionView:(UICollectionView *)loccollectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    
    CHTCollectionViewWaterfallCell *cell =
    (CHTCollectionViewWaterfallCell *)[loccollectionView dequeueReusableCellWithReuseIdentifier:CELL_IDENTIFIER                                                                                   forIndexPath:indexPath];
    
    
    
    @try {
        int indexpathrow = (int)indexPath.row;
        [cell.bannerView setHidden:YES];
        UITapGestureRecognizer *singleTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(itemgestureAction:)];
        [cell addGestureRecognizer:singleTap];
        
        
        cell.tag=indexpathrow+10000;
        
        
        if ([[[likeProductsArray objectAtIndex:indexpathrow]objectForKey:@"photos"]count]!=0)
        {
            [cell.ItemImage sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[[[likeProductsArray objectAtIndex:indexpathrow]objectForKey:@"photos"]objectAtIndex:0] objectForKey:@"item_url_main_350"]]]];
        }else{
            [cell.ItemImage setImage:[UIImage imageNamed:@"applogo.png"]];
            
        }
//        double unixTimeStamp =[[[likeProductsArray objectAtIndex:indexpathrow]objectForKey:@"posted_time"] doubleValue];
//        NSTimeInterval timeInterval=unixTimeStamp;
//        NSDate *date = [NSDate dateWithTimeIntervalSince1970:timeInterval];
//        NSString *dateString=[dateFormatter stringFromDate:date];
//        [cell.PostedTime setText:[NSDate dateDiff:dateString]];
        [cell.PostedTime setText:[NSString stringWithFormat:@"%@",[[likeProductsArray objectAtIndex:indexpathrow]objectForKey:@"posted_time"]]];
        
        // [cell.PostedTime setText:[NSString stringWithFormat:@"%@",[[[likeProductsArray objectAtIndex:indexpathrow]objectForKey:@"posted_time"] uppercaseString]]];
        if([[NSString stringWithFormat:@"%@",[[likeProductsArray objectAtIndex:indexpathrow]objectForKey:@"item_status"]] isEqualToString:@"onsale"])
        {
            
            if(![[NSString stringWithFormat:@"%@",[[likeProductsArray objectAtIndex:indexpathrow]objectForKey:@"promotion_type"]] isEqualToString:@"Normal"]&&delegate.promotionModuleFlag)
            {
                
                [cell.productType setText:[NSString stringWithFormat:@"%@",[[likeProductsArray objectAtIndex:indexpathrow]objectForKey:@"promotion_type"]]];
                
                if([[NSString stringWithFormat:@"\n%@",[[likeProductsArray objectAtIndex:indexpathrow]objectForKey:@"promotion_type"]] isEqualToString:@"\nUrgent"])
                {
                    [cell.productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"urgent"]]];
                    
                    [cell.productType setBackgroundColor:redcolor];
                }
                else if([[NSString stringWithFormat:@"\n%@",[[likeProductsArray objectAtIndex:indexpathrow]objectForKey:@"promotion_type"]] isEqualToString:@"\nAd"]){
                    
                    [cell.productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"ad"]]];
                    
                    [cell.productType setBackgroundColor:NameColor];
                }
                //expired display
                else if([[NSString stringWithFormat:@"\n%@",[[likeProductsArray objectAtIndex:indexpathrow]objectForKey:@"item_status"]] isEqualToString:@"\nonsale"]){
                    
                    [cell.productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"onsale"]]];
                    
                    [cell.productType setBackgroundColor:graycolor];
                    
                }
            }else{
                [cell.productType setText:@""];
                [cell.productType setBackgroundColor:clearcolor];
            }
            
        }
        
        else if([[NSString stringWithFormat:@"%@",[[likeProductsArray objectAtIndex:indexpathrow]objectForKey:@"item_status"]] isEqualToString:@"sold"])
        {
            [cell.productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"sold"]]];
            [cell.productType setBackgroundColor:soldOutColor];
        }
        
        else if([[NSString stringWithFormat:@"%@",[[likeProductsArray objectAtIndex:indexpathrow]objectForKey:@"item_status"]] isEqualToString:@"Expired"])
        {
            [cell.productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"expired"]]];
            [cell.productType setBackgroundColor:[UIColor blackColor]];
        }
        
        
        NSArray * currency =[[[likeProductsArray objectAtIndex:indexpathrow]objectForKey:@"currency_code"] componentsSeparatedByString:@"-"];
        NSString * currencyformat = [NSString stringWithFormat:@"%@ ",[currency objectAtIndex:0]];
        
        if([[[likeProductsArray objectAtIndex:indexpathrow]objectForKey:@"price"]floatValue]!=0)
        {
            BOOL formatFlag;
            formatFlag = false;
            NSString *price = [NSString stringWithFormat:@"%@",[[likeProductsArray objectAtIndex:indexpathrow]objectForKey:@"price"]];
            NSUInteger characterCount = [price length];
            NSNumberFormatter *formatter = [[NSNumberFormatter new] autorelease];
            [formatter setNumberStyle:NSNumberFormatterDecimalStyle];
            // this line is important!
            
            [cell.priceLbl setText:[NSString stringWithFormat:@"%@%@",currencyformat,[[likeProductsArray objectAtIndex:indexpathrow]objectForKey:@"price"]]];
            
            
            
            NSMutableString *formatted = [NSMutableString stringWithString:price];;
            if(characterCount>3){
                formatFlag = true;
                //                    formatted = [formatter stringFromNumber:[NSNumber numberWithDouble:[price doubleValue]]];
                //                    if(characterCount==10){
                //                        formatted = [formatted stringByReplacingCharactersInRange:NSMakeRange(1,1) withString:@""];
                //                    }
                //                    if(characterCount==11){
                //                        formatted = [formatted stringByReplacingCharactersInRange:NSMakeRange(2,1) withString:@""];
                //                    }
                //                    if(characterCount==12){
                //                        formatted = [formatted stringByReplacingCharactersInRange:NSMakeRange(1,1) withString:@""];
                //                        formatted = [formatted stringByReplacingCharactersInRange:NSMakeRange(3,1) withString:@""];
                //
                //                    }
                //
                //
                if(characterCount==4){
                    [formatted insertString:@"," atIndex:1];
                    NSLog(@"4 digit = %@",formatted);
                }else if (characterCount ==5){
                    [formatted insertString:@"," atIndex:2];
                    NSLog(@"5 digit = %@",formatted);
                }else if (characterCount ==6){
                    [formatted insertString:@"," atIndex:1];
                    [formatted insertString:@"," atIndex:4];
                    NSLog(@"6 digit = %@",formatted);
                }else if (characterCount ==7){
                    [formatted insertString:@"," atIndex:2];
                    [formatted insertString:@"," atIndex:5];
                    NSLog(@"7 digit = %@",formatted);
                    
                }else if (characterCount ==8){
                    [formatted insertString:@"," atIndex:1];
                    [formatted insertString:@"," atIndex:4];
                    [formatted insertString:@"," atIndex:7];
                    NSLog(@"8 digit = %@",formatted);
                    
                }else if (characterCount ==9){
                    [formatted insertString:@"," atIndex:2];
                    [formatted insertString:@"," atIndex:5];
                    [formatted insertString:@"," atIndex:8];
                    NSLog(@"9 digit = %@",formatted);
                    
                }else if (characterCount ==10){
                    [formatted insertString:@"," atIndex:3];
                    [formatted insertString:@"," atIndex:6];
                    [formatted insertString:@"," atIndex:9];
                    NSLog(@"10 digit = %@",formatted);
                    
                }else if (characterCount ==11){
                    [formatted insertString:@"," atIndex:4];
                    [formatted insertString:@"," atIndex:7];
                    [formatted insertString:@"," atIndex:10];
                    NSLog(@"11 digit = %@",formatted);
                    
                }else if (characterCount ==12){
                    [formatted insertString:@"," atIndex:5];
                    [formatted insertString:@"," atIndex:8];
                    [formatted insertString:@"," atIndex:11];
                    NSLog(@"12 digit = %@",formatted);
                    
                }
            }
            if(formatFlag){
                //    [cell.priceLbl setText:[NSString stringWithFormat:@"%@%@",currencyformat,formatted]];
                
                [cell.priceLbl setText:[NSString stringWithFormat:@"%@%@",currencyformat,[delegate currency_separation:[[likeProductsArray objectAtIndex:indexpathrow]objectForKey:@"price"] :@"editing"]]];
                
            }
            //                [formatter release];
            
            [cell.priceLbl setTextColor:headercolor];
        }
        else
        {
            [cell.priceLbl setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"giving_away"]]];
            [cell.priceLbl setTextColor:JoysaleColor];
        }
        
//        uiLabel.attributedText = attrString;
        
                NSString * itemtitle = [[likeProductsArray objectAtIndex:indexpathrow]objectForKey:@"item_title"];
//                NSString * itemtitle = @"skdjflak dfksdhfjkshdf jkhskdjf skdjf ajksdhfasjkd";

        NSMutableAttributedString *tittleattributedString = [[NSMutableAttributedString alloc]
                                                      initWithData: [itemtitle dataUsingEncoding:NSUnicodeStringEncoding]
                                                      options: @{ NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType }
                                                      documentAttributes: nil
                                                      error: nil
                                                      ];
        NSMutableParagraphStyle *style = [[NSMutableParagraphStyle alloc] init];
        [style setLineSpacing:1];
        [tittleattributedString addAttribute:NSFontAttributeName value:[UIFont fontWithName:appFontRegular size:12] range:NSMakeRange(0, tittleattributedString.string.length)];

        [tittleattributedString addAttribute:NSParagraphStyleAttributeName
            value:style
            range:NSMakeRange(0, tittleattributedString.string.length)];

//        return tittleattributedString.string;
        
//        [cell.productTitleLbl setText:[delegate attributestringtostring:[[likeProductsArray objectAtIndex:indexpathrow]objectForKey:@"item_title"]]];
        [cell.productTitleLbl setNumberOfLines:2];
        [cell.productTitleLbl setLineBreakMode:NSLineBreakByWordWrapping];
        [cell.productTitleLbl setAttributedText:tittleattributedString];

        //custom
        
        if (![[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]isEqualToString:[[likeProductsArray objectAtIndex:indexpathrow]objectForKey:@"seller_id"]]) {
            [cell.likeButton setHidden:NO];
            [cell.likeButton setImage:[UIImage imageNamed:@"unlike.png"] forState:UIControlStateNormal];
        }else{
            [cell.likeButton setHidden:YES];

        }
        
        if([[[likeProductsArray objectAtIndex:indexpathrow] objectForKey:@"liked"] isEqualToString:@"yes"]){
            [cell.likeButton setImage:[UIImage imageNamed:@"like.png"] forState:UIControlStateNormal];
        }
        else{
            [cell.likeButton setImage:[UIImage imageNamed:@"unlike.png"] forState:UIControlStateNormal];
        }
        [cell.likeButton.imageView setContentMode:UIViewContentModeScaleAspectFit];

        [cell.likeButton setTag:indexpathrow];
        [cell.likeButton addTarget:self action:@selector(likeButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
        
        
        
        
        
        
        
        if([[[likeProductsArray objectAtIndex:indexpathrow]objectForKey:@"show_location"] isEqualToString:@""]){
            [cell.productLocation setText:[[likeProductsArray objectAtIndex:indexpathrow]objectForKey:@"location"]];
        }else{
            NSString *show_location = [[likeProductsArray objectAtIndex:indexpathrow]objectForKey:@"location"];
            if(![show_location isEqualToString:@""]){
                NSArray * seperateArray = [show_location componentsSeparatedByString:@","];
                if([seperateArray count]!=0){
                    if(seperateArray.count>=4){
                        NSMutableArray * tempLocation = [[NSMutableArray alloc] init];
                        int countt = (int)seperateArray.count;
                        [tempLocation addObject:[NSString stringWithFormat:@"%@",[seperateArray objectAtIndex:countt-4]]];
                        [tempLocation addObject:[NSString stringWithFormat:@"%@",[seperateArray objectAtIndex:countt-3]]];
                        [tempLocation addObject:[NSString stringWithFormat:@"%@",[seperateArray objectAtIndex:countt-2]]];
                        [tempLocation addObject:[NSString stringWithFormat:@"%@",[seperateArray objectAtIndex:countt-1]]];
                        show_location = [NSString stringWithFormat:@"%@,%@,%@,%@",[tempLocation objectAtIndex:0] ,[tempLocation objectAtIndex:1],[tempLocation objectAtIndex:2],[tempLocation objectAtIndex:3]];
                    }else if(seperateArray.count<=3){
                        show_location = [[likeProductsArray objectAtIndex:indexpathrow]objectForKey:@"show_location"];
                    }
                }
            }
            [cell.productLocation setText:show_location];
        }

        CGSize nicknameLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:cell.productTitleLbl.text font:[UIFont fontWithName:appFontRegular size:12] lableWidth:cell.frame.size.width-5 lableHeight:FLT_MAX];
        int labelheight = 25;
        if(nicknameLblSuggestedSize.height>20){
            labelheight=40;
        }
        
        
        [cell.ItemImage setFrame:CGRectMake(0, 0, cell.frame.size.width, cell.frame.size.height-78-10)];
        [cell.PlaceholderImage setFrame:CGRectMake(0, cell.frame.size.height-128-10, cell.frame.size.width,50 )];
        [cell.PostedTime setFrame:CGRectMake(0, cell.frame.size.height-113-10,  cell.frame.size.width-5,30)];
        [cell.priceLbl setFrame:CGRectMake(10, cell.frame.size.height-78-10, cell.frame.size.width-15, 30)];
        [cell.productTitleLbl setFrame:CGRectMake(10, cell.frame.size.height-55-10, cell.frame.size.width-15,labelheight )];//55 - 60
        [cell.productType setFrame:CGRectMake(cell.frame.size.width-(cell.productType.intrinsicContentSize.width+15), -1, cell.productType.intrinsicContentSize.width+10, 20)];
        //custom
        //        if (![[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]isEqualToString:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"seller_id"]]) {
        
        [cell.likeButton setFrame:CGRectMake(75, cell.frame.size.height-73-10, cell.frame.size.width-15, 20)];
        // }
        [cell.productLocation setFrame:CGRectMake(10, cell.frame.size.height-25, cell.frame.size.width-15,30 )];//30 - 25
        [cell.lineView setFrame:CGRectMake(0, cell.frame.size.height-25, cell.frame.size.width, 1)];//30 - 25
        
        [cell.lineView setBackgroundColor:BackGroundColor];
        
        
        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [cell.priceLbl setTextAlignment:NSTextAlignmentRight];
            [cell.productTitleLbl setTextAlignment:NSTextAlignmentRight];
            [cell.productLocation setTextAlignment:NSTextAlignmentRight];
            [cell.productType setFrame:CGRectMake(15, -2, cell.productType.intrinsicContentSize.width+10, 20)];
        }else{
            [cell.priceLbl setTextAlignment:NSTextAlignmentLeft];
            [cell.productTitleLbl setTextAlignment:NSTextAlignmentLeft];
            [cell.productLocation setTextAlignment:NSTextAlignmentLeft];
        }
        return cell;
        
    } @catch (NSException *exception) {
        NSLog(@"exception %@",exception);
    } @finally {
        
    }
    
    return cell;
    
}
-(void) likeButtonTapped:(id)sender
{
    int index=(int)[sender tag];
    NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
    
    if ([defaultuser objectForKey:@"USERID"]!=NULL)
    {
        int likecount = [[[likeProductsArray objectAtIndex:index] objectForKey:@"likes_count"] intValue];
            if([[[likeProductsArray objectAtIndex:index] objectForKey:@"liked"] isEqualToString:@"yes"]){
                [[likeProductsArray objectAtIndex:index] setObject:@"no" forKey:@"liked"];
                likecount = likecount -1;
             
            }
            else
            {
                likecount = likecount +1;

                [[likeProductsArray objectAtIndex:index] setObject:@"yes" forKey:@"liked"];
              
            }
        [[likeProductsArray objectAtIndex:index] setObject:[NSString stringWithFormat:@"%d",likecount] forKey:@"likes_count"];

        [collectionView reloadData];
        likeindex = index;
        [self performSelectorOnMainThread:@selector(LikeItemAPI) withObject:nil waitUntilDone:YES];
        }
//        else
//        {
//            [self performSelectorOnMainThread:@selector(        showPendingapprovalAlert) withObject:nil waitUntilDone:YES];
//
//        }
//
//    }
    else
    {
        delegate.hideBarFromDetailpage = YES;
        welcomeScreen * pageObj = [[welcomeScreen alloc]initWithNibName:@"welcomeScreen" bundle:nil];
        [pageObj setModalPresentationStyle:UIModalPresentationFullScreen];
        
        [self.view.window.rootViewController presentViewController:pageObj animated:YES completion:nil];
        //        [self.navigationController pushViewController:pageObj animated:YES];
        //        [pageObj release];
    }
}
-(void)itemgestureAction:(UITapGestureRecognizer *) sender
{
    
    if (!_multiColorLoader.isAnimating) {
        
        delegate.favHomeFlag = YES;
        int tag =(int)(UIGestureRecognizer*)[sender.view tag]-10000;
        int viewCount =[[[likeProductsArray objectAtIndex:tag]objectForKey:@"views_count"]intValue];
        viewCount = viewCount+1;
        
        //    if ([NSString stringWithFormat:@"%d",viewCount] != [NSNull null])
        //    {
        
        if(viewCount!=0)
        {
            
            [[likeProductsArray objectAtIndex:tag]setObject:[NSString stringWithFormat:@"%d",viewCount] forKey:@"views_count"];
        }
        
        if (taptouch) {
            taptouch = NO;
            UINavigationController * vc = [delegate.tabViewControllerObj.tabBarController.viewControllers objectAtIndex:delegate.tabID];

            ItemDetailPage * itemDetailPageObj = [[ItemDetailPage alloc]initWithNibName:@"ItemDetailPage" bundle:nil];
            [itemDetailPageObj detailPageArray:likeProductsArray selectedIndex:tag];
            itemDetailPageObj.itemdelegate = self;
//            [self.navigationController pushViewController:itemDetailPageObj animated:YES];
            [vc pushViewController:itemDetailPageObj animated:NO];
            [itemDetailPageObj release];
        }
    }
    
}
-(void) LikeItemAPI
{

    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@Itemlike",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&item_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[likeProductsArray objectAtIndex:likeindex]objectForKey:@"id"]];
    
    //create the Method "GET" or "POST"
    [urlRequest setHTTPMethod:@"POST"];
    [urlRequest setURL:url];
    //Convert the String to Data
    NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
    
    //Apply the data to the body
    [urlRequest setHTTPBody:data1];
    
    NSURLSession *session = [NSURLSession sharedSession];
    NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        if(data!=nil){
            NSError *parseError = nil;
            NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
            int likecount=[[[likeProductsArray objectAtIndex:0] objectForKey:@"likes_count"] intValue];
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
//                if([[responseDictionary objectForKey:@"result"]isEqualToString:@"Item Liked Successfully"])
//                {
//                    likecount=likecount+1;
//                    dispatch_async(dispatch_get_main_queue(), ^{
//
//                        [[likeProductsArray objectAtIndex:0]setObject:@"yes" forKey:@"liked"];
//                        [[likeProductsArray objectAtIndex:0]setObject:[NSString stringWithFormat:@"%d",likecount] forKey:@"likes_count"];
////                        if([[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"likes_count"]intValue]==0){
////                            [likeCountLbl setText:[NSString stringWithFormat:@"%@ %@",[self abbreviateNumber:[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"likes_count"]intValue] withDecimal:2],[delegate.languageDict objectForKey:@"likes"]]];
////                        }else{
////                            [likeCountLbl setText:[NSString stringWithFormat:@"%@ %@",[self abbreviateNumber:[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"likes_count"]intValue] withDecimal:2],[delegate.languageDict objectForKey:@"likes"]]];
////                        }
//                        //[likeButton setImage:[UIImage imageNamed:@"like.png"] forState:UIControlStateNormal];
//
//
//                    });
//
//                }else{
//                    likecount=likecount-1;
//                    dispatch_async(dispatch_get_main_queue(), ^{
//                        [[likeProductsArray objectAtIndex:0]setObject:@"no" forKey:@"liked"];
//                        [[likeProductsArray objectAtIndex:0]setObject:[NSString stringWithFormat:@"%d",likecount] forKey:@"likes_count"];
//
//
//
////                        if([[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"likes_count"]intValue]==0){
////                            [likeCountLbl setText:[NSString stringWithFormat:@"%@ %@",[self abbreviateNumber:[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"likes_count"]intValue] withDecimal:2],[delegate.languageDict objectForKey:@"likes"]]];
////                        }else{
////                            [likeCountLbl setText:[NSString stringWithFormat:@"%@ %@",[self abbreviateNumber:[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"likes_count"]intValue] withDecimal:2],[delegate.languageDict objectForKey:@"likes"]]];
////                        }
//
//
//                        [collectionView reloadData];
//
//                    });
//                }
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
//                [HSUtility adminDisable];
                if ([responseDictionary objectForKey:@"deleted_user"] != nil) {
                                   BOOL deleted_user = [responseDictionary objectForKey:@"deleted_user"];
                                   if (deleted_user) {
                                       [HSUtility DeletedAccount];
                                   }
                                   
                               }else{
                                   [HSUtility adminDisable];
                               }
            }
        }
    }];
    [dataTask resume];
}
- (void)dismisspage {
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }else{
    [self setNeedsStatusBarAppearanceUpdate];
        taptouch = YES;

        if (delegate.favHomeFlag)
        {
            if ([likeProductsArray count]==[delegate.detailPageArray count])
            {
                delegate.favHomeFlag = NO;
                [likeProductsArray removeAllObjects];
                [likeProductsArray addObjectsFromArray:delegate.detailPageArray];
                [collectionView reloadData];
            }
        }
        if([likeProductsArray count]!=0)
        {
            //   [collectionView reloadData];
            [collectionView layoutIfNeeded];// Force layout so things are updated before resetting the contentOffset.
        }
    //Appearance
    
    if ([delegate.userIDArray count]==0)
    {
        [delegate.userIDArray removeAllObjects];
        [delegate.userIDArray addObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]];
    }
    pulltoRefresh = YES;
    [self.tabBarController.tabBar setHidden:NO];
    [delegate.tabViewControllerObj.tabBarController showNewTabBar];
    [self.navigationController setNavigationBarHidden:YES];
    [collectionView reloadData];
//    [super viewWillAppear:animated];
    }
}

@end
