
//
//  HomePage.m
//  HSJoysale
//
//  Created by BTMANI on 01/09/14.
//  Copyright (c) 2014 BTMANI. All rights reserved.
//

#import "HomePage.h"
#import "AppDelegate.h"
#import "DefensiveClass.h"
#import "Reachability.h"
#import "ItemDetailPage.h"
#import "AdvanceSearchPage.h"
#import "CommentPage.h"
#import "SearchResult.h"
#import "welcomeScreen.h"
#import "NotificationPage.h"
#import "CHTCollectionViewWaterfallCell.h"
#import "CHTCollectionViewWaterfallHeader.h"
#import "CHTCollectionViewWaterfallFooter.h"
#import "SBJson.h"
#import "NSString+FontAwesome.h"
#import "UIImage+FontAwesome.h"
#import "NSDate+DateMath.h"
#import "subCategoryPage.h"
#import "PickLocation.h"
#import "LocationPickerViewController.h"
#import <PayUCheckoutProKit/PayUCheckoutProKit.h>
#import <PayUCheckoutProBaseKit/PayUCheckoutProBaseKit.h>
#import <PayUParamsKit/PayUParamsKit.h>


#define CELL_IDENTIFIER @"WaterfallCell"
#define CELL_IDENTIFIERR @"WaterfallCells"
#define HEADER_IDENTIFIER @"WaterfallHeader"
#define FOOTER_IDENTIFIER @"WaterfallFooter"


@interface HomePage ()<locationDelegate,GADAdLoaderDelegate,GADVideoControllerDelegate,GADNativeAdDelegate,GADVideoControllerDelegate,GADNativeAdLoaderDelegate>



//for CollectionViewCell
@property (nonatomic, strong) NSMutableArray *cellSizes;
@property (nonatomic) CGRect originalFrame;

/**
 To identify the reachability of the network
 */
@property (nonatomic) Reachability *hostReachability;
@property (nonatomic) Reachability *internetReachability;
@property (nonatomic) Reachability *wifiReachability;

@end

@implementation HomePage

//CollectionView to Show Datas
@synthesize collectionView;

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
    }
    return self;
}

- (void)viewDidLoad
{
    
    
    [super viewDidLoad];
    
    [[NSUserDefaults standardUserDefaults]setObject:@"" forKey:@"get_last_location"] ;

    delegate.backtap = NO;
    headerheight = 0;
    NoMoreItem = false;
    isLocationShow = true;
    hideLocation = true;
    isCategoryAnimated = false;
    offsetinteger = 0;
    //obj Intialization
    [delegate.tabViewControllerObj.tabBarController.view setFrame:CGRectMake(0,0, delegate.windowWidth, delegate.windowHeight)];
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    filterArray = [[NSMutableArray alloc] init];
    homePageArray = [[NSMutableArray alloc]initWithCapacity:0];
    delegate.tempItemsArray = [[NSMutableArray alloc]initWithCapacity:0];
    refreshControl = [[UIRefreshControl alloc]init];
    //Ads
    self.nativeAdView = [[NSBundle mainBundle] loadNibNamed:@"NativeAdView" owner:nil options:nil].firstObject;
    self.nativeAdView.tag = 30;
    self.nativeAdView1 = [[NSBundle mainBundle] loadNibNamed:@"NativeAdView" owner:nil options:nil].firstObject;
    self.nativeAdView1.tag = 31;
    
    
    [self configLocationManager];
    taptouch = YES;
    delegate.langchangeFlag = NO;
    
    
    homePageHeaderTable = [[UITableView alloc]init];
    homeTableview = [[UITableView alloc]init];
    [homeTableview setScrollEnabled:NO];
    filterScroll=[[UIScrollView alloc] init];
    loadingErrorViewBG = [[UIView alloc]init];
    //NSLog(@"location:%@",[[NSUserDefaults standardUserDefaults]objectForKey:@"location"]);
    //NSLog(@"maplocation:%@",delegate.mapLocationArray);
    //appearance and subviews
    if (isAboveiOSVersion7)
    {
        self.edgesForExtendedLayout = UIRectEdgeNone;
    }
    [self.view setTranslatesAutoresizingMaskIntoConstraints:NO];
    
    [self.view setBackgroundColor:BackGroundColor];
    //     [self.view addSubview:homeTableview];
    [self.view addSubview:self.collectionView];
//    [self.view bringSubviewToFront:homePageHeaderTable];
    // [self.view sendSubviewToBack:homeTableview];
    [self.view sendSubviewToBack:self.collectionView];
    [self.view addSubview:homePageHeaderTable];
    //[self.view setBackgroundColor:[UIColor greenColor]];
    
    //Properties
    
    [homePageHeaderTable setScrollEnabled:NO];
    [homePageHeaderTable setDelegate:self];
    [homePageHeaderTable setDataSource:self];
    
    [homePageHeaderTable setBackgroundColor:clearcolor];
//    [homePageHeaderTable setFrame:CGRectMake((delegate.windowWidth/2)-103,11,206,44)];
    
    [homePageHeaderTable setFrame:CGRectMake(0, 0, delegate.windowWidth-105, 44)];
    [homePageHeaderTable setSeparatorColor:[UIColor clearColor]];
    homePageHeaderTable.translatesAutoresizingMaskIntoConstraints = NO;
    [homePageHeaderTable setTag:100];
    //    [homePageHeaderTable setHidden:YES];
    
    [homeTableview setDelegate:self];
    [homeTableview setDataSource:self];
    [homeTableview setBackgroundColor:clearcolor];
    [homeTableview setFrame:CGRectMake(0,0,delegate.windowWidth,285+60)];//285
    [homeTableview setSeparatorColor:[UIColor clearColor]];
    homeTableview.translatesAutoresizingMaskIntoConstraints = NO;
    [homeTableview setTag:101];
    
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 2 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
        if (delegate.bannerEnable) {
            [homeTableview setFrame:CGRectMake(0,0,delegate.windowWidth,285+60)];//285
            //NSLog(@"bannerenable yes");
        }else if(!delegate.bannerEnable && delegate.admobModuleFlag){
            [homeTableview setFrame:CGRectMake(0,0,delegate.windowWidth,285+60)];//285
            //banner disable & native ad enable
        }else{
            [homeTableview setFrame:CGRectMake(0,40,delegate.windowWidth,90)];//90
            //NSLog(@"bannerenable not");
        }
    });
    
    [loadingErrorViewBG setBackgroundColor:[UIColor clearColor]];
    [loadingErrorViewBG setHidden:YES];
    
    dateFormatter=[[NSDateFormatter alloc]init];
    [dateFormatter setLocale:[NSLocale currentLocale]];
    [dateFormatter setDateFormat:@"EEE, dd MMM yy HH:mm:ss VVVV"];
    
    //Functionalities
    
    
    if([[[[NSUserDefaults standardUserDefaults]objectForKey:@"location"]objectAtIndex:6] isEqualToString:[delegate.languageDict valueForKey:@"WorldWide"]]){
        [delegate.HomeSearchArray replaceObjectAtIndex:0 withObject:@""];//latitude 0
        [delegate.HomeSearchArray replaceObjectAtIndex:1 withObject:@""];//longitude 1
        [delegate.HomeSearchArray replaceObjectAtIndex:2 withObject:[delegate.languageDict valueForKey:@"WorldWide"]];//longitude 1
        [delegate.selectedLocationArray replaceObjectAtIndex:0 withObject:@""];
        [delegate.selectedLocationArray replaceObjectAtIndex:1 withObject:@""];
    }else if([[[[NSUserDefaults standardUserDefaults]objectForKey:@"location"]objectAtIndex:6] isEqualToString:@"setLocation"]){
        [delegate.HomeSearchArray replaceObjectAtIndex:0 withObject:[[[NSUserDefaults standardUserDefaults]objectForKey:@"location"]objectAtIndex:0]];//latitude 0
        [delegate.HomeSearchArray replaceObjectAtIndex:1 withObject:[[[NSUserDefaults standardUserDefaults]objectForKey:@"location"]objectAtIndex:1]];//longitude 1
        [delegate.HomeSearchArray replaceObjectAtIndex:2 withObject:[[[NSUserDefaults standardUserDefaults]objectForKey:@"location"]objectAtIndex:2]];//longitude 1
        
        //        [delegate.selectedLocationArray replaceObjectAtIndex:0 withObject:[[[NSUserDefaults standardUserDefaults]objectForKey:@"location"]objectAtIndex:0]];
        //        [delegate.selectedLocationArray replaceObjectAtIndex:1 withObject:[[[NSUserDefaults standardUserDefaults]objectForKey:@"location"]objectAtIndex:1]];
    }
    
    [delegate.HomeSearchArray replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%f",delegate.home_lat]];//latitude 0
    [delegate.HomeSearchArray replaceObjectAtIndex:1 withObject:[NSString stringWithFormat:@"%f",delegate.home_lng]];//longitude 1
    [delegate.HomeSearchArray replaceObjectAtIndex:2 withObject:delegate.home_address];//longitude 1
    
    [self performSelectorOnMainThread:@selector(defaultDataParsing) withObject:nil waitUntilDone:NO];
    
    [self performSelectorOnMainThread:@selector(reloadHeaderTabel) withObject:nil waitUntilDone:YES];
    
    
    //Bools and initializeValue
    
    delegate.advancesearchFlag = NO;
    
    //Change the host name here to change the server you want to monitor.
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(reachabilityChanged:) name:kReachabilityChangedNotification object:nil];
    NSString *remoteHostName = @"www.apple.com";
    
    self.hostReachability = [Reachability reachabilityWithHostName:remoteHostName];
    [self.hostReachability startNotifier];
    [self updateInterfaceWithReachability:self.hostReachability];
    
    self.internetReachability = [Reachability reachabilityForInternetConnection];
    [self.internetReachability startNotifier];
    [self updateInterfaceWithReachability:self.internetReachability];
    
    self.wifiReachability = [Reachability reachabilityForLocalWiFi];
    [self.wifiReachability startNotifier];
    [self updateInterfaceWithReachability:self.wifiReachability];
    
    
    refreshControl = [[UIRefreshControl alloc] init];
    refreshControl.tintColor = [UIColor grayColor];
    [self.collectionView addSubview:refreshControl];
    [refreshControl addTarget:self action:@selector(refreshTable) forControlEvents:UIControlEventValueChanged];
    self.collectionView.alwaysBounceVertical = YES;
    
    [collectionView addInfiniteScrollWithHandler:^(UICollectionView *collectionView) {
        [self bottomrefreshTable:^{
        }];
    }];
    
    //Functions
    // [self getLocationnonvoid];
    [self barButtonItems];
    [self loadingIndicator];
    [self noItemFindFunction];
    [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
    
    //NSLog(@"check initial");
    if ([[NSUserDefaults standardUserDefaults] valueForKey:@"initial_setup_address"]==NULL) {
        //NSLog(@"got initial %@",[[NSUserDefaults standardUserDefaults] valueForKey:@"initial_address"]);
        if ([[NSUserDefaults standardUserDefaults] valueForKey:@"initial_address"] != NULL) {
            //NSLog(@"done %@",[[NSUserDefaults standardUserDefaults] valueForKey:@"initial_address"]);
            
            delegate.search_address = [[NSUserDefaults standardUserDefaults] valueForKey:@"initial_address"];
            delegate.search_lat = [[[NSUserDefaults standardUserDefaults] valueForKey:@"initial_lat"]floatValue];
            delegate.search_lng = [[[NSUserDefaults standardUserDefaults] valueForKey:@"initial_lng"]floatValue];
            [[NSUserDefaults  standardUserDefaults] setValue:@"true" forKey:@"initial_setup_address"];
            [[NSUserDefaults standardUserDefaults] synchronize];
        }
    }
    
    
    
    isBannerEnable = YES;
    [self.view addSubview:self.collectionView];
    [self.view bringSubviewToFront:homePageHeaderTable];
    [self.view sendSubviewToBack:self.collectionView];
    // hidetemp
    [collectionView setHidden:NO];
    //  [self.collectionView reloadData];
    //[collectionView reloadData];
    //  [homeTableview setHidden:NO];
    //[homeTableview reloadData];
    
    [self termsAndPrivacy];
    [self headerSortbyView];
    [headerview1 removeFromSuperview];
    //NSLog(@"address2%f",delegate.search_lat);

}

-(void)configureBannerView{
    //Banner view
    
    [bannerMainView setHidden:NO];
    bannerMainView = [[[UIView alloc] init] autorelease];
    
    if (is_iPhoneX){
        [bannerMainView setFrame:CGRectMake(0, delegate.windowHeight - 225, delegate.windowWidth, 50)];
    }else{
        [bannerMainView setFrame:CGRectMake(0, delegate.windowHeight - 170, delegate.windowWidth, 50)];
    }
    
    [bannerMainView setBackgroundColor:[UIColor whiteColor]];
    [self.view addSubview:bannerMainView];
    CGFloat width = delegate.windowWidth;
    _bannerView1 = [[GADBannerView alloc]initWithFrame:CGRectMake(0, 0, width, 50)];
    //NSString *admob = [[NSUserDefaults standardUserDefaults] objectForKey:@"admob_banner_id"];
    NSString *admob = delegate.mobileAdID;
    //NSLog(@"valuesssadmob:%@",admob);
    self.bannerView1.adUnitID = admob;//adsenseKey;
    _bannerView1.rootViewController = self;
    self.bannerView1.delegate = self;
    [bannerMainView addSubview:_bannerView1];
    [_bannerView1 loadRequest:[GADRequest request]];
}

-(void)showLocationTip:(BOOL)status{
    
    
    if (status) {
        if (!isLocationShow) {
            isLocationShow = true;
            [UIView animateWithDuration:0.5 delay:0 options:UIViewAnimationOptionCurveLinear  animations:^{
                //code with animation
                if (delegate.bannerEnable) {
                    if ([homePageArray count]<4) {
//                        [homePageHeaderTable setAlpha:0.0];
                    }else{
                        [homePageHeaderTable setAlpha:1.0];
                    }
                }
                
            } completion:nil];
        }
    }else{
        dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2 * NSEC_PER_SEC));
        dispatch_after(popTime, dispatch_get_main_queue(), ^(void){
            [UIView animateWithDuration:0.5 delay:0 options:UIViewAnimationOptionCurveLinear  animations:^{
                //code with animation
//                [homePageHeaderTable setAlpha:0.0];
            } completion:^(BOOL finished) {
                //code for completion
                isLocationShow = FALSE;
            }];
        });
    }
}
#pragma mark - image slider with automatic scroll
-(void)configureImageSlider{
    imageSlider = [[JOLImageSlider alloc] initWithFrame:CGRectMake(0,0,delegate.windowWidth, 250) andSlides: delegate.bannerDetailsArray];//height 200
    
    [imageSlider setBackgroundColor:BackGroundColor];
    imageSlider.delegate = self;
    [imageSlider setAutoSlide: YES];
    [imageSlider setPlaceholderImage:@"placeholder.png"];
    [imageSlider setContentMode: UIViewContentModeScaleAspectFill];
}



- (void)imagePager:(JOLImageSlider *)imagePager didSelectImageAtIndex:(NSUInteger)index {
    [[UIApplication sharedApplication] openURL:[NSURL URLWithString:[[delegate.bannerDetailsArray objectAtIndex:index]objectForKey:@"bannerURL"]] options:@{} completionHandler:nil];
}


-(void)bannerGestureTapped:(UIGestureRecognizer*) sender{
    int tag =(int)(UIGestureRecognizer*)[sender.view tag];
    [[UIApplication sharedApplication] openURL:[NSURL URLWithString:[[delegate.bannerDetailsArray objectAtIndex:tag]objectForKey:@"bannerURL"]] options:@{} completionHandler:nil];
}


-(void) categorysetting1{
    categoryScrollView = [UIScrollView new];
    [categoryScrollView setBackgroundColor:BackGroundColor];
    // delegate.bannerEnable = NO;
    if (delegate.bannerEnable) {
        [categoryScrollView setFrame:CGRectMake(0,155,delegate.windowWidth, 85)];
    }else if(!delegate.bannerEnable && delegate.admobModuleFlag){
        [categoryScrollView setFrame:CGRectMake(0,155,delegate.windowWidth, 85)];
        //banner disable & native ad enable
    }else{
        [categoryScrollView setFrame:CGRectMake(0,0,delegate.windowWidth, 85)];
    }
    
    //[categoryScrollView setPagingEnabled:YES];
    [categoryScrollView setContentSize:CGSizeMake([[delegate.getcategoryDict objectForKey:@"category"]count]*101, 0)];
    categoryScrollView.userInteractionEnabled = YES;
    
    [categoryScrollView setScrollEnabled:YES];
    [categoryScrollView setShowsVerticalScrollIndicator:NO];
    categoryScrollView.showsHorizontalScrollIndicator=NO;
    
    for(int i=0;i<[[delegate.getcategoryDict objectForKey:@"category"]count];i++)
    {
        UIImageView * imageView = [UIImageView new];
        [imageView setFrame:CGRectMake((i*100)+25,10,50,50)];
        NSString *cat_imgstr = [NSString stringWithFormat:@"%@",[[[delegate.getcategoryDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"category_img"]];
        cat_imgstr = [cat_imgstr stringByReplacingOccurrencesOfString:@"resized/40" withString:@"resized/200"];
        [imageView sd_setImageWithURL:[NSURL URLWithString:cat_imgstr]placeholderImage:[UIImage imageNamed:@"applogo.png"]];
        
        //  [imageView sd_setImageWithURL:[NSURL URLWithString:[[[delegate.getcategoryDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"category_img"]]];
//        imageView.layer.cornerRadius = 0;
        imageView.layer.masksToBounds=YES;
        //        [imageView setBackgroundColor:[UIColor greenColor]];
        
        [imageView setContentMode:UIViewContentModeScaleAspectFit];
        // [imageView.layer setMasksToBounds:YES];
        [imageView setUserInteractionEnabled:YES];
        [imageView setTag:i];
        [categoryScrollView addSubview:imageView];
        
        UILabel * contentLable = [[[UILabel alloc]init]autorelease];
        [contentLable setFrame:CGRectMake((i*100)+10,imageView.frame.origin.y+imageView.frame.size.height,80,30)];
        [contentLable setBackgroundColor:[UIColor clearColor]];
        [contentLable setFont:[UIFont fontWithName:appFontRegular size:15]];
        [contentLable setText:[[[delegate.getcategoryDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"category_name"]];
        [contentLable setTextColor:[UIColor clearColor]];
        [contentLable setTextAlignment:NSTextAlignmentCenter];
        [categoryScrollView addSubview:contentLable];
        [contentLable setNumberOfLines:2];
        
        UITapGestureRecognizer *imageTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(gotocategorypage:)];
        [imageView addGestureRecognizer:imageTap];
        
    }
    
}
//-(void)gotocategorypage:(UIGestureRecognizer*) sender
//{
//
//    //    [self loadAdMobIntersBanner];
//    if (count1 == 0) {
//        count1 = 1;
//        //        [self loadAdMobIntersBanner];
//    }
//    int tag =(int)(UIGestureRecognizer*)[sender.view tag];
//
//    delegate.advancesearchFlag = YES;
//    [delegate.filterSubcategoryDic addEntriesFromDictionary:[[delegate.getcategoryDict objectForKey:@"category"] objectAtIndex:tag]];
//    if ([[delegate.filterSubcategoryDic objectForKey:@"product_condition"] isEqualToString:@"enable"]){
//        [delegate.HomeSearchArray replaceObjectAtIndex:15 withObject:@"true"];
//    }else{
//        [delegate.HomeSearchArray replaceObjectAtIndex:15 withObject:@"false"];
//    }
//
//    if ([[[[delegate.getcategoryDict objectForKey:@"category"] objectAtIndex:tag]objectForKey:@"subcategory"] count]==0) {
//        [delegate.HomeSearchArray replaceObjectAtIndex:6 withObject:[[[delegate.getcategoryDict objectForKey:@"category"] objectAtIndex:tag] objectForKey:@"category_id"]];
//        [delegate.HomeSearchArray replaceObjectAtIndex:13 withObject:[[[delegate.getcategoryDict objectForKey:@"category"] objectAtIndex:tag] objectForKey:@"category_name"]];
//        [self arrangeFilterArray:[[[delegate.getcategoryDict objectForKey:@"category"] objectAtIndex:tag]objectForKey:@"filters"]];
//
//    }else{
//
//        if(taptouch){
//            taptouch = NO;
//            [delegate.HomeSearchtempArray replaceObjectAtIndex:7 withObject:[[[delegate.getcategoryDict objectForKey:@"category"] objectAtIndex:tag] objectForKey:@"category_id"]];
//            [delegate.HomeSearchtempArray replaceObjectAtIndex:8 withObject:[[[delegate.getcategoryDict objectForKey:@"category"] objectAtIndex:tag] objectForKey:@"category_name"]];
//        subCategoryPage * pageObj = [[subCategoryPage alloc]initWithNibName:@"subCategoryPage" bundle:nil];
//        [pageObj setCategoryDict:[[delegate.getcategoryDict objectForKey:@"category"] objectAtIndex:tag]];
//            pageObj.viewType = @"search";
//
//        [self.navigationController pushViewController:pageObj animated:YES];
//        [pageObj release];
//        }
//    }
//
//}


-(void)gotocategorypage:(UIGestureRecognizer*) sender
{
    
    //    [self loadAdMobIntersBanner];
    if (count1 == 0) {
        count1 = 1;
        //        [self loadAdMobIntersBanner];
    }
    int tag =(int)(UIGestureRecognizer*)[sender.view tag];
    
    delegate.advancesearchFlag = YES;
//    [delegate.filterSubcategoryDic addEntriesFromDictionary:[[delegate.getcategoryDict objectForKey:@"category"] objectAtIndex:tag]];
    
    NSDictionary *selectedCategory = [[delegate.getcategoryDict objectForKey:@"category"] objectAtIndex:tag];
    [delegate.filterSubcategoryDic addEntriesFromDictionary:selectedCategory];
    
    if ([[delegate.filterSubcategoryDic objectForKey:@"product_condition"] isEqualToString:@"enable"]){
        [delegate.HomeSearchArray replaceObjectAtIndex:15 withObject:@"true"];
    }else{
        [delegate.HomeSearchArray replaceObjectAtIndex:15 withObject:@"false"];
    }
    
    NSString *adsType = [selectedCategory objectForKey:@"category_ads_type"];
    NSString *adsURL = [selectedCategory objectForKey:@"category_ads_url"];

    if ([adsType isEqualToString:@"ads"] && adsURL.length > 0) {
        // Redirect to category_ads_url
        [[UIApplication sharedApplication] openURL:[NSURL URLWithString:adsURL] options:@{} completionHandler:nil];
    } else {
        
        if ([[[[delegate.getcategoryDict objectForKey:@"category"] objectAtIndex:tag]objectForKey:@"subcategory"] count]==0) {
            [delegate.HomeSearchArray replaceObjectAtIndex:6 withObject:[[[delegate.getcategoryDict objectForKey:@"category"] objectAtIndex:tag] objectForKey:@"category_id"]];
            [delegate.HomeSearchArray replaceObjectAtIndex:7 withObject:@""];
            [delegate.HomeSearchArray replaceObjectAtIndex:24 withObject:@""];
            [delegate.HomeSearchArray replaceObjectAtIndex:13 withObject:[[[delegate.getcategoryDict objectForKey:@"category"] objectAtIndex:tag] objectForKey:@"category_name"]];
            [delegate.HomeSearchArray replaceObjectAtIndex:14 withObject:@""];
            [delegate.HomeSearchArray replaceObjectAtIndex:25 withObject:@""];
            [delegate.HomeSearchArray replaceObjectAtIndex:12 withObject:@""];
            [self arrangeFilterArray:[[[delegate.getcategoryDict objectForKey:@"category"] objectAtIndex:tag]objectForKey:@"filters"]];
            
        }else{
            if(taptouch){
                taptouch = NO;
                [delegate.HomeSearchtempArray replaceObjectAtIndex:7 withObject:[[[delegate.getcategoryDict objectForKey:@"category"] objectAtIndex:tag] objectForKey:@"category_id"]];
                [delegate.HomeSearchtempArray replaceObjectAtIndex:8 withObject:[[[delegate.getcategoryDict objectForKey:@"category"] objectAtIndex:tag] objectForKey:@"category_name"]];
                subCategoryPage * pageObj = [[subCategoryPage alloc]initWithNibName:@"subCategoryPage" bundle:nil];
                [pageObj setCategoryDict:[[delegate.getcategoryDict objectForKey:@"category"] objectAtIndex:tag]];
                pageObj.viewType = @"search";
                [self.navigationController pushViewController:pageObj animated:YES];
                [pageObj release];
            }
        }
    }
}



- (void)loadAdMobIntersBanner
{
//    //    admob1 = [[NSUserDefaults standardUserDefaults] objectForKey:@"interstitial_key"];
//    NSString *admob1 = @"ca-app-pub-3940256099942544/1033173712";
//    _interstitia = [[GADInterstitialAd alloc] initWithAdUnitID:admob1];
//    _interstitia.delegate = self;
//    GADRequest *request = [GADRequest request];
//    [_interstitia loadRequest:request];
}
- (void)interstitialDidReceiveAd:(GADInterstitialAd *)ad
{
    [_interstitia presentFromRootViewController:self];
}
- (void)interstitialDidDismissScreen:(GADInterstitialAd *)interstitial {
    //NSLog(@"interstitialWillDismissScreen");
}


#pragma mark - Data parsing
- (void) loadUserProfile
{
    
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@profile",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSLog(@"url:%@",url);
    NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&user_name=",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]];
    NSLog(@"userUpdate:%@",userUpdate);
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
            NSLog(@"responseDictionary:%@",responseDictionary);
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                dispatch_async(dispatch_get_main_queue(), ^{
                    [delegate.UserDetailArray removeAllObjects];
                    [delegate.UserDetailArray addObjectsFromArray:[delegate.defensiveClassObj profileParsing:[responseDictionary objectForKey:@"result"]]];
                    [delegate.userDetailTempArray removeAllObjects];
                    [delegate.userDetailTempArray addObjectsFromArray:[delegate.defensiveClassObj profileParsing:[responseDictionary objectForKey:@"result"]]];
                [[NSUserDefaults standardUserDefaults]setObject:[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"city"] forKey:@"profile_city"];
                [[NSUserDefaults standardUserDefaults]setObject:[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"state"] forKey:@"profile_state"];
                [[NSUserDefaults standardUserDefaults]setObject:[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"country"] forKey:@"profile_country"];
                [[NSUserDefaults standardUserDefaults]setObject:[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"location"] forKey:@"profile_location"];
                [[NSUserDefaults standardUserDefaults]setObject:[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"billing_address"] forKey:@"profile_billing_address"];

                    [[NSUserDefaults standardUserDefaults]setObject:[[responseDictionary objectForKey:@"result"]valueForKey:@"remaining_paid_post"] forKey:@"remaining_paid_post"];
                [[NSUserDefaults standardUserDefaults] synchronize];
                
                    [[NSUserDefaults standardUserDefaults]setObject:[[delegate.UserDetailArray objectAtIndex:0]objectForKey:@"mobile_no"] forKey:@"mobile_no"];
                    [[NSUserDefaults standardUserDefaults]setObject:[[delegate.UserDetailArray objectAtIndex:0]objectForKey:@"user_img"] forKey:@"photo"];
                    
                    delegate.delegate_profile_billing_address = [[responseDictionary objectForKey:@"result"]objectForKey:@"billing_address"];
                    delegate.payU_billing_address = [[responseDictionary objectForKey:@"result"]objectForKey:@"billing_address"];
                    if([delegate.payU_billing_address isEqual:[NSNull null]]){
                        delegate.payU_billing_address = @"";
                    }
                    //NSLog(@"%@",delegate.delegate_profile_billing_address);
                    delegate.userMobileNumber = [[responseDictionary objectForKey:@"result"]objectForKey:@"mobile_no"];
                   
                    if (delegate.userMobileNumber.length >10) {
                        delegate.userMobileNumber = [delegate.userMobileNumber stringByReplacingCharactersInRange:NSMakeRange(0,3) withString:@""];
                    }
                    if ([delegate.userMobileNumber containsString:@"+91+91"]){
                        delegate.userMobileNumber = [delegate.userMobileNumber stringByReplacingOccurrencesOfString:@"+91+91" withString:@"+91"];
                    }
                });
                
                
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                [HSUtility adminDisable];
            }
        }
    }];
    [dataTask resume];
}
#pragma mark - viewWillAppear

-(void) viewWillAppear:(BOOL)animated{
    
    //    promotionsIDs = [[NSArray alloc] init];
    [self barButtonItems];
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }else{
        if(delegate.advancesearchFlag && delegate.cancelAction){
            delegate.cancelAction = NO;
            delegate.advancesearchFlag = NO;
            return;
        }
        
        if([[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]!=NULL){
            [self loadUserProfile];
        }
        [self loadingHomePageData];
        //NSLog(@"currtlati==%@",  [[NSUserDefaults standardUserDefaults] objectForKey:@"current_latitude"] );
        //NSLog(@"currtlongi==%@",  [[NSUserDefaults standardUserDefaults] objectForKey:@"current_longitude"] );
        //NSLog(@"currtAddress==%@",  [[NSUserDefaults standardUserDefaults] objectForKey:@"current_address"] );
        delegate.currentlatitude = [[[NSUserDefaults standardUserDefaults] objectForKey:@"current_latitude"]floatValue];
        delegate.currentlongitude = [[[NSUserDefaults standardUserDefaults] objectForKey:@"current_longitude"]floatValue];
        delegate.currentaddress = [[NSUserDefaults standardUserDefaults] objectForKey:@"current_address"];
        
        NoMoreItem = FALSE;
        if (!delegate.searchtap){
            delegate.searchtap = YES;
//            [self performSelectorOnMainThread:@selector(defaultDataParsing) withObject:nil waitUntilDone:NO];
        }
        
        [self setNeedsStatusBarAppearanceUpdate];
        [delegate.tabViewControllerObj.tabBarController.view setFrame:CGRectMake(0,0, delegate.windowWidth, delegate.windowHeight)];
        
        //Appearance
        [self.navigationController setNavigationBarHidden:NO];
        [self.tabBarController.tabBar setHidden:NO];
        [delegate.tabViewControllerObj.tabBarController showNewTabBar];
        [self.navigationController.navigationBar setBottomBorderColor:[UIColor clearColor] height:0];
        if([delegate.search_address isEqualToString:@"WorldWide"]){
            if([[delegate.HomeSearchArray objectAtIndex:5] isEqualToString:[delegate.languageDict objectForKey:@"near_me"]]){
                [delegate.HomeSearchArray replaceObjectAtIndex:5 withObject:@""];
            }
        }
        //    [delegate adminchecking];
        //[collectionView reloadData];
        //functionality
        [searchbarBtn setEnabled:YES];
//        [locImgView setEnabled:YES];
        [advanceSearch setEnabled:YES];
        count=0;
        CGPoint offset = collectionView.contentOffset;
        
        @try
        {
            if (delegate.favHomeFlag)
            {
                if ([homePageArray count]==[delegate.detailPageArray count])
                {
                    delegate.favHomeFlag = NO;
                    [homePageArray removeAllObjects];
                    [homePageArray addObjectsFromArray:delegate.detailPageArray];
                    dispatch_async(dispatch_get_main_queue(), ^{
                        [collectionView reloadData];
                    });
                }
            }
            if([homePageArray count]!=0)
            {
                //   [collectionView reloadData];
                dispatch_async(dispatch_get_main_queue(), ^{

                [collectionView layoutIfNeeded];// Force layout so things are updated before resetting the contentOffset.
                [collectionView setContentOffset:offset];
                });
            }
            if(delegate.advancesearchFlag || [delegate.deleteProduct isEqualToString:@"YES"] || [delegate.promoteProduct isEqualToString:@"YES"] || !taptouch)
            {
                taptouch = YES;
//                delegate.advancesearchFlag = NO;
                delegate.deleteProduct=@"";
                delegate.promoteProduct =@"";
                [self filterscroll];
                if(delegate.searchtap){
                    delegate.searchtap = NO;
                }else{
                    [self searchDatasparsing];
                }
            }
            if (delegate.langchangeFlag == YES) {
                [filterArray removeAllObjects];
                [self loadingHomePageData];
                [self advertisementBannerAPI];
            }
            
            [self performSelectorOnMainThread:@selector(reloadHeaderTabel) withObject:nil waitUntilDone:YES];
        }
        @catch (NSException * e) {
            //NSLog(@"Exception: %@", e);
        }
        //NSLog(@"location:%@",[[NSUserDefaults standardUserDefaults]objectForKey:@"location"]);
        //NSLog(@"maplocation:%@",delegate.mapLocationArray);
        [self noItemFindFunction];
        
        taptouch = YES;

        
        NSUserDefaults * defaults = [NSUserDefaults standardUserDefaults];
        if (![defaults objectForKey:@"appfirsttime"]){
            [UIApplication sharedApplication].statusBarHidden = YES;
        }else{
            [UIApplication sharedApplication].statusBarHidden = NO;
        }
        if ([[[NSUserDefaults standardUserDefaults] valueForKey:@"page_redirection"] isEqualToString:@"notification"]){
            //modified-AR
            if (taptouch){
                taptouch = NO;
            NotificationPage * NotificationPageObj = [[NotificationPage alloc]initWithNibName:@"NotificationPage" bundle:nil];
            [self.navigationController pushViewController:NotificationPageObj animated:YES];
            [[NSUserDefaults standardUserDefaults] removeObjectForKey:@"page_redirection"];
            }
        }else if([[[NSUserDefaults standardUserDefaults] valueForKey:@"page_redirection"] isEqualToString:@"message"]){
            [self.tabViewControllerObj.tabBarController selectTab:3];
            [[NSUserDefaults standardUserDefaults] removeObjectForKey:@"page_redirection"];
        }
        [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleLightContent;
        //modified-AR replace from did appear to will appear
        [self advertisementBannerAPI];
        
        [super viewWillAppear:animated];
        delegate.backact = YES;
//        NSUserDefaults * defaults = [NSUserDefaults standardUserDefaults];
        if (![defaults objectForKey:@"appfirsttime"]){
            [UIApplication sharedApplication].statusBarHidden = YES;
            if(delegate.advancesearchFlag){
                delegate.advancesearchFlag = NO;
            }else{
            [self refresh_table];
            }
        }else{
            [UIApplication sharedApplication].statusBarHidden = NO;
        }
        [self headerSortbyView];
        if(filterArray.count == 0){
            [headerview1 setFrame:CGRectMake((delegate.windowWidth/2) - (headerview1.frame.size.width/2), 0,headerWidth,34)];
            [headerview1 setFrame:CGRectMake((delegate.windowWidth/2) - (headerview1.frame.size.width/2), 0,headerWidth,34)];
        }else{
            [headerview1 setFrame:CGRectMake((delegate.windowWidth/2) - (headerview1.frame.size.width/2), 45,headerWidth,34)];
            [headerview1 setFrame:CGRectMake((delegate.windowWidth/2) - (headerview1.frame.size.width/2), 45,headerWidth,34)];
        }
        [super viewDidAppear:animated];
        
        
    }
}

- (void)viewDidAppear:(BOOL)animated {
    
}

-(void)viewDidDisappear:(BOOL)animated
{
    //NSLog(@"viewDidDisappear home");
[headerview1 removeFromSuperview];
}

-(void)viewWillDisappear:(BOOL)animated
{
    //NSLog(@"viewWillDisappear home");
    [self.navigationController.navigationBar setBarTintColor:AppThemeColor];
    [self.navigationController.navigationBar setTranslucent:NO];
}

- (UIStatusBarStyle)preferredStatusBarStyle{
    return UIStatusBarStyleLightContent;
}


#pragma mark - Refresh if banner or category is empty
-(void)refresh_table{
//    if (![delegate.bannerDetailsArray count]>=0 && ![delegate.getcategoryDict count]>=0) {
//
//    }
    //NSLog(@"countenStarted*******************************************************************************");
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 3 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
        if ([delegate.bannerDetailsArray count] == nil){
            [self advertisementBannerAPI];
            [self refreshTable];
        }
        if ([homeTableview numberOfSections] != [[homeTableview visibleCells] count]){
//            [self refreshTable];
            [homeTableview reloadData];
        }
        if ([delegate.getcategoryDict count] == nil){
            [self getcategory];
        }
    });
}

-(void) getcategory
{
    
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@getcategory",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&lang_type=%@",restAuth,[self gettingLanguageCode]];
    
    //create the Method "GET" or "POST"
    [urlRequest setHTTPMethod:@"POST"];
    [urlRequest setURL:url];
    //NSLog(@"BASE URL %@",url);
    //NSLog(@"PARAMETERS %@",userUpdate);
    //Convert the String to Data
    NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
    
    //Apply the data to the body
    [urlRequest setHTTPBody:data1];
    
    NSURLSession *session = [NSURLSession sharedSession];
    NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        NSError *parseError = nil;
        
        if(data!=nil){
            
        NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
        //NSLog(@"PRINT category %@",responseDictionary);
        if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
        {
            dispatch_async(dispatch_get_main_queue(), ^{
                [delegate.getcategoryDict removeAllObjects];
                [delegate.getcategoryDict addEntriesFromDictionary:[responseDictionary objectForKey:@"result"]];
//                categoryAdded = YES;
            });
        }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
            [HSUtility adminDisable];
//            categoryAdded = YES;
        }
            [self refreshTable];
        }
    }];
    [dataTask resume];
}

-(NSString*)gettingLanguageCode
{
    NSString * languageCode = @"en";
    NSString * languageSelected = [[NSUserDefaults standardUserDefaults] objectForKey:@"language"];
    if([languageSelected isEqualToString:@"English"]){
        languageCode = @"en";
    }else if([languageSelected isEqualToString:@"French"]){
        languageCode = @"fr";
    }else if([languageSelected isEqualToString:@"Arabic"]){
        languageCode = @"ar";
    }else{
        languageCode = @"en";
    }

    
    return languageCode;
    
}

#pragma mark - Navigation bar button items function

-(void) barButtonItems{
    UIView * leftNaviNaviButtonView = [[UIView alloc] initWithFrame:CGRectMake(0, 0,delegate.windowWidth, 44)];
//    [leftNaviNaviButtonView setBackgroundColor:AppThemeColor];
    [leftNaviNaviButtonView setBackgroundColor:whitecolor];
    UIBarButtonItem * negativeSpacer = [[[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFixedSpace target:nil action:nil]autorelease];
    negativeSpacer.width = -18;
    self.navigationController.view.backgroundColor = whitecolor;
    if (@available(iOS 13.0, *)) {
        self.navigationController.navigationBar.standardAppearance.backgroundColor = whitecolor;
    } else {
        // Fallback on earlier versions
    }
    [self.navigationController.navigationBar setBarTintColor:[UIColor whiteColor]];
    [self.navigationController.navigationBar setTranslucent:NO];

   UIImageView * logoImageView = [UIImageView new];
//    [logoImageView setFrame:CGRectMake(((delegate.windowWidth-150)/2)+[HSUtility adjustablePadding],7,150,30)];
    [logoImageView setFrame:CGRectMake(10,7,45,30)];
    [logoImageView setBackgroundColor:[UIColor clearColor]];
    [logoImageView setImage:[UIImage imageNamed:@"app_headerlogo.png"]];
    [logoImageView setContentMode:UIViewContentModeScaleAspectFit];
//    [leftNaviNaviButtonView addSubview:logoImageView];
    
    [leftNaviNaviButtonView bringSubviewToFront:homePageHeaderTable];
    [leftNaviNaviButtonView addSubview:homePageHeaderTable];

    
    searchbarBtn = [UIButton buttonWithType:UIButtonTypeCustom];
//    [searchbarBtn setBackgroundColor:BackGroundColor];
    [searchbarBtn setTag:1000];
//    [searchbarBtn setFrame:CGRectMake(delegate.windowWidth-85+[HSUtility adjustablePadding]-60,0,50,44)];
    [searchbarBtn setFrame:CGRectMake(delegate.windowWidth-85+[HSUtility adjustablePadding]-5, 0, 50, 44)];
    [searchbarBtn setImage:[UIImage imageNamed:@"newsearch.png"] forState:UIControlStateNormal];
    searchbarBtn.imageView.image = [[UIImage imageNamed:@"newsearch.png"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
    searchbarBtn.tintColor = AppThemeColor;

    [searchbarBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [searchbarBtn addTarget:self action:@selector(searchPageTapped) forControlEvents:UIControlEventTouchUpInside];
    [leftNaviNaviButtonView addSubview:searchbarBtn];
    


    //modified-AR
//    UIButton *advanceSearch = [UIButton buttonWithType:UIButtonTypeCustom];
    advanceSearch = [UIButton buttonWithType:UIButtonTypeCustom];
//    [advanceSearch setBackgroundColor:[UIColor clearColor]];
    [advanceSearch setTag:1000];
    [advanceSearch setFrame:CGRectMake(delegate.windowWidth-50+[HSUtility adjustablePadding],0,50,44)];
    [advanceSearch setImage:[UIImage imageNamed:@"search_adv_b@2x.png"] forState:UIControlStateNormal];
    advanceSearch.imageView.image = [[UIImage imageNamed:@"search_adv_b@2x.png"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
    advanceSearch.tintColor = AppThemeColor;
    [advanceSearch addTarget:self action:@selector(advanceSearchTapped) forControlEvents:UIControlEventTouchUpInside];
    [advanceSearch.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [leftNaviNaviButtonView addSubview:advanceSearch];
    
    
    filterAppliedDot = [[UIView alloc] initWithFrame:CGRectMake(delegate.windowWidth-50,18,8,8)];
    filterAppliedDot.layer.cornerRadius = 4;
    filterAppliedDot.clipsToBounds = true;
    filterAppliedDot.backgroundColor = [UIColor greenColor];
    [leftNaviNaviButtonView addSubview:filterAppliedDot];
    filterAppliedDot.hidden = true;
    
    [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:leftNaviNaviButtonView]autorelease], nil]];
    
    [leftNaviNaviButtonView release];
}

#pragma mark  redirect to Searchpage

-(void) searchPageTapped
{
    
    [searchbarBtn setEnabled:NO];
    SearchResult* pageObj = [[SearchResult alloc]initWithNibName:@"SearchResult" bundle:nil];
    [self.navigationController pushViewController:pageObj animated:YES];
    [pageObj release];
}

#pragma mark  redirect to AdvanceSearchPage

-(void)advanceSearchTapped
{
    NSLog(@"advanceSearchTapped: %@", [delegate.HomeSearchArray objectAtIndex:5]);

    NSLog(@"advanceSearchTapped: %@", [delegate.HomeSearchtempArray objectAtIndex:5]);

    [advanceSearch setEnabled:NO];
    delegate.advancesearchFlag = YES;
    AdvanceSearchPage * advanceSearchPageObj = [[AdvanceSearchPage alloc]initWithNibName:@"AdvanceSearchPage" bundle:nil];
    delegate.sortbyFlag = false;
    advanceSearchPageObj.sort_id = [delegate.adminDict objectForKey:@"location_sort"];
//    [headerview1 removeFromSuperview];
    [self.navigationController pushViewController:advanceSearchPageObj animated:YES];
    [advanceSearchPageObj release];
}

#pragma mark - LocationManager

-(void) getLocationnonvoid
{
    
    locationManager=[[CLLocationManager alloc] init];
    if(IS_OS_8_OR_LATER)
    {
        if ([locationManager respondsToSelector:@selector(requestWhenInUseAuthorization)])
        {
            [locationManager requestWhenInUseAuthorization];
        }
        else
        {
            [locationManager requestAlwaysAuthorization];
        }
    }
    [locationManager setDelegate:self];
    locationManager.distanceFilter = 100.0; //whenever we move
    locationManager.desiredAccuracy = kCLLocationAccuracyBest;
    [locationManager startUpdatingLocation];
    [locationManager startUpdatingHeading];
}

/*- (void)locationManager:(CLLocationManager *)manager
    didUpdateToLocation:(CLLocation *)newLocation
           fromLocation:(CLLocation *)oldLocation
{
    
    CLLocationCoordinate2D location=newLocation.coordinate;
    if ([[delegate.selectedLocationArray objectAtIndex:1]floatValue]==0)
    {
        [delegate.selectedLocationArray replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%f",location.latitude]];
        [delegate.selectedLocationArray replaceObjectAtIndex:1 withObject:[NSString stringWithFormat:@"%f",location.longitude]];
        
        [delegate.HomeSearchArray replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%f",location.latitude]];
        [delegate.HomeSearchArray replaceObjectAtIndex:1 withObject:[NSString stringWithFormat:@"%f",location.longitude]];
        [self performSelectorOnMainThread:@selector(getLocationName) withObject:nil waitUntilDone:YES];
    }
}*/

- (void)locationManager:(CLLocationManager *)manager didUpdateLocations:(NSArray *)locations
{
    if (locations == nil)
        return;
    CLLocation *location = [manager location];
    CLLocationCoordinate2D coordinate = [location coordinate];
    
    //Current location's lati long
    delegate.defaultlongitude = coordinate.longitude;
    delegate.defaultlatitude = coordinate.latitude;
    if ([[delegate.selectedLocationArray objectAtIndex:1]floatValue]==0)
    {
        [delegate.selectedLocationArray replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%f",coordinate.latitude]];
        [delegate.selectedLocationArray replaceObjectAtIndex:1 withObject:[NSString stringWithFormat:@"%f",coordinate.longitude]];
        [delegate.HomeSearchArray replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%f",coordinate.latitude]];
        [delegate.HomeSearchArray replaceObjectAtIndex:1 withObject:[NSString stringWithFormat:@"%f",coordinate.longitude]];
        [self performSelectorOnMainThread:@selector(getLocationName) withObject:nil waitUntilDone:YES];
    }
}

-(void) getLocationName
{
    
    CLGeocoder *ceo = [[CLGeocoder alloc]init];
    CLLocation *loc = [[CLLocation alloc]initWithLatitude:[[delegate.selectedLocationArray objectAtIndex:0]floatValue] longitude:[[delegate.selectedLocationArray objectAtIndex:1]floatValue]];
    [ceo reverseGeocodeLocation:loc
              completionHandler:^(NSArray *placemarks, NSError *error) {
                  CLPlacemark *placemark = [placemarks objectAtIndex:0];
                  //String to hold address
                  NSString *locatedAt = [[placemark.addressDictionary valueForKey:@"FormattedAddressLines"] componentsJoinedByString:@","];
                  //Print the location to console
                  if (locatedAt!=NULL)
                  {
                      //                      [delegate.selectedLocationArray replaceObjectAtIndex:2 withObject:locatedAt];
                      //                      [delegate.HomeSearchArray replaceObjectAtIndex:2 withObject:locatedAt];
                      [delegate.selectedLocationArray replaceObjectAtIndex:2 withObject:[NSString stringWithFormat:@"%@",locatedAt]];
                      [delegate.HomeSearchArray replaceObjectAtIndex:2 withObject:[NSString stringWithFormat:@"%@",locatedAt]];
                      
                  }
                  if ([[NSUserDefaults standardUserDefaults]objectForKey:@"choosedDataArray"]!=NULL)
                  {
                      [delegate.HomeSearchArray replaceObjectAtIndex:0 withObject:[[[NSUserDefaults standardUserDefaults]objectForKey:@"choosedDataArray"]objectAtIndex:0]];//latitude 0
                      [delegate.HomeSearchArray replaceObjectAtIndex:1 withObject:[[[NSUserDefaults standardUserDefaults]objectForKey:@"choosedDataArray"]objectAtIndex:1]];//longitude 1
                      [delegate.HomeSearchArray replaceObjectAtIndex:2 withObject:[[[NSUserDefaults standardUserDefaults]objectForKey:@"choosedDataArray"]objectAtIndex:2]];//Current Placemark 2
                  }
                  [self performSelectorOnMainThread:@selector(reloadHeaderTabel) withObject:nil waitUntilDone:YES];
              }
     ];
}
/*
-(void) defaultDataParsing1
{
    [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@productbeforeadd",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&lang_type=%@",restAuth,[delegate gettingLanguageCode]];
    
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
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                dispatch_async(dispatch_get_main_queue(), ^{
//                    [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                    distance_length = [[responseDictionary objectForKey:@"result"] objectForKey:@"distance"];
                    if (delegate.currentlatitude!=0)
                    {
                        NSUserDefaults * defaults = [NSUserDefaults standardUserDefaults];
                        if ([defaults objectForKey:@"appfirsttime"]){
                            [self performSelector:@selector(loadDataAfterFewSecond) withObject:nil afterDelay:2];
                        }
                    }
                    else
                    {
                        [self loadingHomePageData];
                        [self advertisementBannerAPI];
                    }
                });
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                [HSUtility adminDisable];
            }else{
                [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
            }
        }
    }];
    [dataTask resume];
}
*/
#pragma mark - Sort value

-(int) sortFunc:(NSString *)sort{
    
    if([sort isEqualToString:[delegate.languageDict valueForKey:@"near_me"]]){
        return 0;
    }
    else if([sort isEqualToString:[delegate.languageDict valueForKey:@"recent"]]){
        return 6;
    }
    else if([sort isEqualToString:[delegate.languageDict valueForKey:@"popular"]]){
        return 2;
    }else if([sort isEqualToString:[delegate.languageDict valueForKey:@"hightolow"]]){
        return 3;
    }else if([sort isEqualToString:[delegate.languageDict valueForKey:@"lowtohigh"]]){
        return 4;
    }else if([sort isEqualToString:[delegate.languageDict valueForKey:@"urgent"]]){
        return 5;
    }else{
        return 1;
    }
}
-(NSString *)categorySort:(NSString *)type{
    NSLog(@"solairavitype%@",type);
    NSString * category_id = @"";
    NSString * subcategory_id = @"";
    NSString * childcategory_id = @"";
    if([type isEqualToString:@"category"]){
        category_id =[NSString stringWithFormat:@"%@",[delegate.HomeSearchArray objectAtIndex:6]];
        NSLog(@"%@checkthemain61", [delegate.HomeSearchArray objectAtIndex:6]);
        NSLog(@"%@checkthemain71", [delegate.HomeSearchArray objectAtIndex:7]);
        NSLog(@"solairavi1");
        return category_id;
    }else if([type isEqualToString:@"subcategory"]){
        NSLog(@"%@checkthemain6", [delegate.HomeSearchArray objectAtIndex:6]);
        NSLog(@"%@checkthemain7", [delegate.HomeSearchArray objectAtIndex:7]);
        if(![[NSString stringWithFormat:@"%@",[delegate.HomeSearchArray objectAtIndex:7]] isEqualToString:[NSString stringWithFormat:@"%@",[delegate.HomeSearchArray objectAtIndex:6]]]){
            // no need to send child ID & subcategory id
           subcategory_id =[NSString stringWithFormat:@"%@",[delegate.HomeSearchArray objectAtIndex:7]];
            NSLog(@"solairavi2");
        }else   if ([[delegate.HomeSearchArray objectAtIndex:7] isEqual: @""] )  {

            subcategory_id = @"";
        }
        return subcategory_id;
    }else{
        if(![[NSString stringWithFormat:@"%@",[delegate.HomeSearchArray objectAtIndex:24]] isEqualToString:[NSString stringWithFormat:@"%@",[delegate.HomeSearchArray objectAtIndex:7]]]){ // no need to send child ID
            childcategory_id = [NSString stringWithFormat:@"%@",[delegate.HomeSearchArray objectAtIndex:24]];
            NSLog(@"solairavi3");
        }
        return childcategory_id;
    }
}

-(NSString *)distanceFunc:(NSString *)distance
{
    NSString* noSpaces;
    noSpaces = distance;
    noSpaces = [noSpaces stringByReplacingOccurrencesOfString:@" "withString:@""];
    noSpaces = [noSpaces stringByReplacingOccurrencesOfString:@"within"withString:@""];
    noSpaces = [noSpaces stringByReplacingOccurrencesOfString:delegate.distancestring withString:@""];
    
    
    return noSpaces;
}
-(NSString *) postWithinFunc:(NSString *)sort
{
    
    //selectedIndexValue = 1 for mostRecent , 2 for most popular, 3 for high to low, 4 for low to high
    if([sort isEqualToString:[delegate.languageDict objectForKey:@"last24h"]]){
        return @"last24h";
    }else if([sort isEqualToString:[delegate.languageDict objectForKey:@"last7d"]]){
        return @"last7d";
    }else if([sort isEqualToString:[delegate.languageDict objectForKey:@"last30d"]]){
        return @"last30d";
    }else{
        return @"";
    }
}


#pragma mark - Loading Progresswheel Initialize

-(void) loadingIndicator
{
    _multiColorLoader=[[BLMultiColorLoader alloc]init];
    _multiColorLoader.lineWidth = 4.0;
    _multiColorLoader.colorArray = [NSArray arrayWithObjects:JoysaleColor, nil];
    [_multiColorLoader setFrame:CGRectMake((delegate.windowWidth/2)-15, (delegate.windowHeight-150)/2, 30, 30)];
    [_multiColorLoader startAnimation];
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
    [self.view addSubview:_multiColorLoader];
}
-(void) startLoadig
{
    _multiColorLoader.colorArray = [NSArray arrayWithObjects:JoysaleColor, nil];

    [_multiColorLoader setHidden:NO];
    [_multiColorLoader startAnimation];
    [loadingErrorViewBG setHidden:YES];
}
-(void) stopLoading
{
    dispatch_async(dispatch_get_main_queue(), ^{

    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
    [bottomrefreshControl endRefreshing];
    [refreshControl endRefreshing];
    [collectionView finishInfiniteScroll];
    });
}
                   

-(void)termsAndPrivacy{

    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@termsandpolicy",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate =[NSString stringWithFormat:@"%@",restAuth];
    
    //NSLog(@"%@", url);
    //NSLog(@"%@", userUpdate);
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
         if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                dispatch_async(dispatch_get_main_queue(), ^{
                    
                    [delegate.termsAndPrivacyArray addObject:[[responseDictionary objectForKey:@"result"]objectForKey:@"tos"]];
                    [delegate.termsAndPrivacyArray addObject:[[responseDictionary objectForKey:@"result"]objectForKey:@"privacy_policy"]];
                    [delegate.termsAndPrivacyArray addObject:[[responseDictionary objectForKey:@"result"]objectForKey:@"cookie_policy"]];

                });
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                [HSUtility adminDisable];
            }
            else
            {
                //[HelpArray addObjectsFromArray:[[responseDictionary objectForKey:@"result"] objectForKey:@"helpdata"]];
            }
        }
    }];
    [dataTask resume];
}


#pragma mark - Reachablity
/**
 To check the network reachablity of the device we are using this function
 */
- (void) reachabilityChanged:(NSNotification *)note
{
    
    Reachability* curReach = [note object];
    NSParameterAssert([curReach isKindOfClass:[Reachability class]]);
    [self updateInterfaceWithReachability:curReach];
}

- (void)updateInterfaceWithReachability:(Reachability *)reachability
{
    
    if (reachability == self.hostReachability)
    {
    }
    if (reachability == self.internetReachability)
    {
        [self configureTextField:@"" imageView:@"" reachability:reachability];
    }
    if (reachability == self.wifiReachability)
    {
        [self configureTextField:@"" imageView:@"" reachability:reachability];
    }
}

- (void)configureTextField:(NSString *)textField imageView:(NSString *)imageView reachability:(Reachability *)reachability
{
    
    NetworkStatus netStatus = [reachability currentReachabilityStatus];
    BOOL connectionRequired = [reachability connectionRequired];
    
    switch (netStatus)
    {
        case NotReachable:        {
            /*
             Minor interface detail- connectionRequired may return YES even when the host is unreachable. We cover that up here...
             */
            connectionRequired = NO;
            break;
        }
        case ReachableViaWWAN:
        {
            break;
        }
        case ReachableViaWiFi:
        {
            break;
        }
    }
    if (connectionRequired)
    {
    }
}


#pragma  mark - filterscroll


-(void) filterscroll
{
    
    [filterScroll setFrame:CGRectMake(0, 0, delegate.windowWidth, 45)];
    [filterScroll setShowsVerticalScrollIndicator:YES];
    [filterScroll setScrollEnabled:YES];
    [filterScroll setBackgroundColor:whitecolor];
    for (UIView *subview in filterScroll.subviews) {
        [subview removeFromSuperview];
    }
    [self.view addSubview:filterScroll];
    
    
    count=0;
    float width=5;

    [filterArray removeAllObjects];
    BOOL categorySelected = FALSE;

    if(![[delegate.HomeSearchArray objectAtIndex:13] isEqualToString:@""]){
        
        if(![[delegate.HomeSearchArray objectAtIndex:14] isEqualToString:@""]){
            if(![[NSString stringWithFormat:@"%@",[delegate.HomeSearchArray objectAtIndex:25]] isEqualToString:@""]){
                [filterArray addObject:[NSString stringWithFormat:@"%@",[delegate.HomeSearchArray objectAtIndex:25]]];
            }else{
            [filterArray addObject:[NSString stringWithFormat:@"%@",[delegate.HomeSearchArray objectAtIndex:14]]];
            }
        }else{
            [filterArray addObject:[delegate.HomeSearchArray objectAtIndex:13]];
        }
        categorySelected = TRUE;
        count+=1;
    }
    
    if (categorySelected) {
        
        if ([[delegate.HomeSearchArray objectAtIndex:10] count] != 0) {
            
        NSArray * filterScrollArray = [delegate.HomeSearchArray objectAtIndex:10];
        for (NSDictionary * filterDict in filterScrollArray) {
            NSString * filter_type = [filterDict valueForKey:@"type"];
            if ([filter_type isEqualToString:@"range"]) {
                if (![[NSString stringWithFormat:@"%@",[filterDict valueForKey:@"sel_max_value"]] isEqualToString:@""] && ![[NSString stringWithFormat:@"%@",[filterDict valueForKey:@"sel_max_value"]]isEqualToString:@""]) {
                   
                    if (([[filterDict valueForKey:@"sel_min_value"] floatValue] != [[filterDict valueForKey:@"min_value"]floatValue]) || ([[filterDict valueForKey:@"sel_max_value"] floatValue] != [[filterDict valueForKey:@"max_value"]floatValue])) {
                      
                        [filterArray addObject:[NSString stringWithFormat:@"%@ : %@-%@",[filterDict valueForKey:@"parent_label"],[filterDict valueForKey:@"sel_min_value"],[filterDict valueForKey:@"sel_max_value"]]];
                        count+=1;
                        
                    }
                }
            }
            else if ([filter_type isEqualToString:@"dropdown"]){
                if (![[NSString stringWithFormat:@"%@",[filterDict valueForKey:@"child_id"]]isEqualToString:@""]) {
                    NSString *childLabel = [filterDict valueForKey:@"child_label"];
                    // Check if child_label contains multiple values (comma-separated)
                    NSArray *childLabels = [childLabel componentsSeparatedByString:@","];
                    
                    if (childLabels.count > 1) {
                        // Multiple values selected - add each one separately
                        for (NSString *label in childLabels) {
                            NSString *trimmedLabel = [label stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
                            if (trimmedLabel.length > 0) {
                                [filterArray addObject:trimmedLabel];
                                count += 1;
                            }
                        }
                    } else {
                        // Single value selected
                        [filterArray addObject:childLabel];
                        count += 1;
                    }
                }
            }
            else{
                if (![[NSString stringWithFormat:@"%@",[filterDict valueForKey:@"child_id"]]isEqualToString:@""]) {
                    [filterArray addObject:[NSString stringWithFormat:@"%@ : %@",[filterDict valueForKey:@"parent_label"],[filterDict valueForKey:@"child_label"]]];
                    count+=1;
                }
            }
        }
        }
    }
    
    if(![[delegate.HomeSearchArray objectAtIndex:16] isEqualToString:@""]){
        [filterArray addObject:[delegate.HomeSearchArray objectAtIndex:16]];
        count+=1;
    }
    if(![[delegate.HomeSearchArray objectAtIndex:4] isEqualToString:@""]){
        [filterArray addObject:[delegate.HomeSearchArray objectAtIndex:4]];
        count+=1;
    }
    if(![[delegate.HomeSearchArray objectAtIndex:5] isEqualToString:@""]){
        if([delegate.FilterFromFlag isEqualToString:@"Home"]){
            delegate.FilterFromFlag = @"";
        }else{
            [filterArray addObject:[delegate.HomeSearchArray objectAtIndex:5]];
            count+=1;
        }
    }
    //100
    if(delegate.distance_slider_enable){
        if(![[delegate.HomeSearchArray objectAtIndex:3] isEqualToString:@""] && ![[delegate.HomeSearchArray objectAtIndex:3] isEqualToString:[NSString stringWithFormat:@"%@",[delegate.addcategoryFilterDict objectForKey:@"distance"]]]){
            [filterArray addObject:[delegate.HomeSearchArray objectAtIndex:3]];
            NSLog(@"cdcdcdcdc",[delegate.addcategoryFilterDict objectForKey:@"distance"]);
            count+=1;
        }
    }
    if(![[delegate.HomeSearchArray objectAtIndex:8]isEqualToString:@""])
    {
        [filterArray addObject:[delegate.HomeSearchArray objectAtIndex:8]];
        count+=1;
    }
    if(![[delegate.HomeSearchArray objectAtIndex:9]isEqualToString:@""] && ![[delegate.HomeSearchArray objectAtIndex:9]isEqualToString:@"0-999999999999"])
    {
        NSArray *arr = [[delegate.HomeSearchArray objectAtIndex:9] componentsSeparatedByString:@"-"];

        NSMutableString *formatted = [NSMutableString stringWithString:[arr objectAtIndex:0]];
        NSMutableString *maxformatted = [NSMutableString stringWithString:[arr objectAtIndex:1]];
        NSUInteger characterCount = [formatted length];
        NSUInteger charactermaxCount = [maxformatted length];

        BOOL formatFlag;
        BOOL formatmaxFlag;

                        if(characterCount>3){
                            formatFlag = true;
                        if(characterCount==4){
                            [formatted insertString:@"," atIndex:1];
                            //NSLog(@"4 digit = %@",formatted);
                        }else if (characterCount ==5){
                            [formatted insertString:@"," atIndex:2];
                            //NSLog(@"5 digit = %@",formatted);
                        }else if (characterCount ==6){
                            [formatted insertString:@"," atIndex:1];
                            [formatted insertString:@"," atIndex:4];
                            //NSLog(@"6 digit = %@",formatted);
                        }else if (characterCount ==7){
                            [formatted insertString:@"," atIndex:2];
                            [formatted insertString:@"," atIndex:5];
                            //NSLog(@"7 digit = %@",formatted);

                        }else if (characterCount ==8){
                            [formatted insertString:@"," atIndex:1];
                            [formatted insertString:@"," atIndex:4];
                            [formatted insertString:@"," atIndex:7];
                            //NSLog(@"8 digit = %@",formatted);

                        }else if (characterCount ==9){
                            [formatted insertString:@"," atIndex:2];
                            [formatted insertString:@"," atIndex:5];
                            [formatted insertString:@"," atIndex:8];
                            //NSLog(@"9 digit = %@",formatted);

                        }else if (characterCount ==10){
                            [formatted insertString:@"," atIndex:3];
                            [formatted insertString:@"," atIndex:6];
                            [formatted insertString:@"," atIndex:9];
                            //NSLog(@"10 digit = %@",formatted);

                        }else if (characterCount ==11){
                            [formatted insertString:@"," atIndex:4];
                            [formatted insertString:@"," atIndex:7];
                            [formatted insertString:@"," atIndex:10];
                            //NSLog(@"11 digit = %@",formatted);

                        }else if (characterCount ==12){
                            [formatted insertString:@"," atIndex:5];
                            [formatted insertString:@"," atIndex:8];
                            [formatted insertString:@"," atIndex:11];
                            //NSLog(@"12 digit = %@",formatted);

                        }
                        }
        
                        if(charactermaxCount>3){
                            formatmaxFlag = true;
                        if(charactermaxCount==4){
                            [maxformatted insertString:@"," atIndex:1];
                            //NSLog(@"4 digit = %@",formatted);
                        }else if (charactermaxCount ==5){
                            [maxformatted insertString:@"," atIndex:2];
                            //NSLog(@"5 digit = %@",formatted);
                        }else if (charactermaxCount ==6){
                            [maxformatted insertString:@"," atIndex:1];
                            [maxformatted insertString:@"," atIndex:4];
                            //NSLog(@"6 digit = %@",formatted);
                        }else if (charactermaxCount ==7){
                            [maxformatted insertString:@"," atIndex:2];
                            [maxformatted insertString:@"," atIndex:5];
                            //NSLog(@"7 digit = %@",formatted);

                        }else if (charactermaxCount ==8){
                            [maxformatted insertString:@"," atIndex:1];
                            [maxformatted insertString:@"," atIndex:4];
                            [maxformatted insertString:@"," atIndex:7];
                            //NSLog(@"8 digit = %@",formatted);

                        }else if (charactermaxCount ==9){
                            [maxformatted insertString:@"," atIndex:2];
                            [maxformatted insertString:@"," atIndex:5];
                            [maxformatted insertString:@"," atIndex:8];
                            //NSLog(@"9 digit = %@",formatted);

                        }else if (charactermaxCount ==10){
                            [maxformatted insertString:@"," atIndex:3];
                            [maxformatted insertString:@"," atIndex:6];
                            [maxformatted insertString:@"," atIndex:9];
                            //NSLog(@"10 digit = %@",formatted);

                        }else if (charactermaxCount ==11){
                            [maxformatted insertString:@"," atIndex:4];
                            [maxformatted insertString:@"," atIndex:7];
                            [maxformatted insertString:@"," atIndex:10];
                            //NSLog(@"11 digit = %@",maxformatted);

                        }else if (charactermaxCount ==12){
                            [maxformatted insertString:@"," atIndex:5];
                            [maxformatted insertString:@"," atIndex:8];
                            [maxformatted insertString:@"," atIndex:11];
                            //NSLog(@"12 digit = %@",maxformatted);
                        }
                        }
        delegate.filterPrice = [NSString stringWithFormat:@"%@-%@",formatted,maxformatted];
        [filterArray addObject:[NSString stringWithFormat:@"%@-%@",formatted,maxformatted]];
        count+=1;
    }
    
    if ([filterArray count] == 0) {
        if ([[delegate.search_address uppercaseString] isEqualToString: [[delegate.languageDict valueForKey:@"WorldWide"]uppercaseString]] || [[delegate.search_address uppercaseString] isEqualToString: @"WORLDWIDE"]){
            filterAppliedDot.hidden = true;
        }
    }else{
            filterAppliedDot.hidden = false;
    }
    
    if(count==0){
        //NSLog(@"THIS IS THE ERROR");
        collectionView.frame = CGRectMake(0, 0, delegate.windowWidth-0, delegate.windowHeight-120);
        [filterScroll setBackgroundColor:clearcolor];
//        [homePageHeaderTable setFrame:CGRectMake((delegate.windowWidth/2)-103,11,206,44)];
//        [homePageHeaderTable setFrame:CGRectMake(10, 0, delegate.windowWidth-100, 44)];

    }else{
        collectionView.frame = CGRectMake(0,45, delegate.windowWidth, delegate.windowHeight-160);
//        [homePageHeaderTable setFrame:CGRectMake((delegate.windowWidth/2)-103,51,206,44)];
//        [homePageHeaderTable setFrame:CGRectMake(10, 0, delegate.windowWidth-100, 44)];

        [filterScroll setBackgroundColor:whitecolor];

    }
    [self.view addSubview:self.collectionView];
    [self.view bringSubviewToFront:homePageHeaderTable];
    [self.view sendSubviewToBack:self.collectionView];
    for(int i=0;i<count;i++){
        
        UIView *Filterview =[[UIView alloc] init];
        [Filterview setBackgroundColor:BackGroundColor];
        Filterview.layer.cornerRadius=14.5;
        Filterview.layer.masksToBounds=YES;
        
        UILabel * filterlable = [[UILabel alloc] init];
        NSString * filterText = [NSString stringWithFormat:@"%@",[filterArray objectAtIndex:i]];
        if ([filterText isEqualToString:@"0-0"]) {
//            [filterlable setText:[delegate.languageDict valueForKey:@"giving_away"]];
            [filterlable setText:@"Free Item"];
        }else{
            [filterlable setText:filterText];
        }
        [filterlable setFont:[UIFont fontWithName:appFontRegular size:14]];
        [Filterview addSubview:filterlable];
        
        UIButton * filtercloseBtn = [[UIButton alloc] init];
        [filtercloseBtn setBackgroundImage:[UIImage imageNamed:@"crossImg1.png"] forState:UIControlStateNormal];
        [filtercloseBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
        [filtercloseBtn setTag:i];
        [filtercloseBtn addTarget:self action:@selector(removeFilter:) forControlEvents:UIControlEventTouchUpInside];
        [Filterview addSubview:filtercloseBtn];
        
        [filterScroll addSubview:Filterview];
        
        [Filterview setFrame:CGRectMake(width, 6, filterlable.intrinsicContentSize.width+42, 29)];
        [filterlable setFrame:CGRectMake(10, 0, filterlable.intrinsicContentSize.width, 29)];
        [filtercloseBtn setFrame:CGRectMake(filterlable.frame.size.width+filterlable.frame.origin.x+5, 5, 20, 20)];
        
        width=Filterview.frame.size.width+Filterview.frame.origin.x+5;
        
    }
    [filterScroll setContentSize:CGSizeMake(width, 45)];
}

-(void)headerSortbyView{
    /*headerview1 = [[[UIView alloc] init] autorelease];*/
    headerview1 = [[UIView alloc] init];
    // delegate.bannerEnable = NO;
//    [headerview1 setFrame:CGRectMake(delegate.windowWidth/4, 38,200,34)];
    [headerview1 setBackgroundColor:whitecolor];
    headerview1.layer.cornerRadius=17;
    headerview1.layer.masksToBounds=YES;
    headerview1.layer.shadowColor = appblackcolor.CGColor;
    headerview1.layer.shadowOffset = CGSizeMake(0.0, 0.0);
    headerview1.layer.shadowRadius = 2.0;
    headerview1.layer.shadowOpacity = 0.5;
    headerview1.alpha = 0.9;
    headerview1.layer.masksToBounds = NO;
    headerview1.userInteractionEnabled = YES;
    UITapGestureRecognizer *singleFingerTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(redirecttoadvPage)];
    [headerview1 addGestureRecognizer:singleFingerTap];
    [self.view addSubview:headerview1];
    [self.view bringSubviewToFront:headerview1];
    UIImageView * Locationimg1 = [[[UIImageView alloc]init]autorelease];
    [Locationimg1 setImage:[UIImage imageNamed:@"search_adv_b.png"]];
    [Locationimg1 setTintColor:headercolor];
    [Locationimg1 setContentMode:UIViewContentModeScaleAspectFit];
    [headerview1 addSubview:Locationimg1];
    
    UILabel * headerTextLbl1 = [[[UILabel alloc]init]autorelease];
    [headerTextLbl1 setTextColor:headercolor];
    [headerTextLbl1 setBackgroundColor:clearcolor];
    [headerTextLbl1 setTextAlignment:NSTextAlignmentCenter];
    [headerTextLbl1 setFont:[UIFont fontWithName:appFontRegular size:14]];
    [headerTextLbl1 setBackgroundColor:[UIColor whiteColor]];
    [Locationimg1 setFrame:CGRectMake(10,5,15,24)];
//    if(![[delegate.HomeSearchArray objectAtIndex:5] isEqualToString:@""]){
//        [headerTextLbl1 setText:[NSString stringWithFormat:@"%@",[delegate.HomeSearchArray objectAtIndex:5]]];
//    }else{
//        [headerTextLbl1 setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"Sort_by"]]];
//    }
    [headerTextLbl1 setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"Sort_by"]]];
    [headerTextLbl1 setFrame:CGRectMake(32,0,headerTextLbl1.intrinsicContentSize.width,34)];

    headerTextLbl1.layer.cornerRadius=17;
    headerTextLbl1.layer.masksToBounds=YES;
    
    [headerview1 addSubview:headerTextLbl1];
    
    if([delegate.languageSelected isEqualToString:@"Arabic"]){
        [Locationimg1 setFrame:CGRectMake(175,5,15,24)];
        [headerTextLbl1 setTextAlignment:NSTextAlignmentRight];
    }else{
        // [Locationimg setFrame:CGRectMake(10,5,15,24)];
        // [DropDownLbl setFrame:CGRectMake(170,8,15,20)];
    }
    headerWidth = headerTextLbl1.intrinsicContentSize.width+Locationimg1.frame.size.width +30;
}

#pragma mark - Redirect to Advance Search Page
-(void) redirecttoadvPage{
    
    [advanceSearch setEnabled:NO];
    delegate.advancesearchFlag = YES;
    AdvanceSearchPage * advanceSearchPageObj = [[AdvanceSearchPage alloc]initWithNibName:@"AdvanceSearchPage" bundle:nil];
    delegate.sortbyFlag = true;
//    [headerview1 removeFromSuperview];
    [self.navigationController pushViewController:advanceSearchPageObj animated:YES];
    [advanceSearchPageObj release];
}

-(void) removeFilter:(id) sender
{

    //NSLog(@"filter %@ object %@",[filterArray objectAtIndex:(long)[sender tag]],[delegate.HomeSearchArray objectAtIndex:13]);

    if(![[delegate.HomeSearchArray objectAtIndex:13] isEqualToString:@""]){
            if([[NSString stringWithFormat:@"%@",[delegate.HomeSearchArray objectAtIndex:14]] isEqualToString:[filterArray objectAtIndex:(long)[sender tag]]] || [[delegate.HomeSearchArray objectAtIndex:13] isEqualToString:[filterArray objectAtIndex:(long)[sender tag]]] || [[NSString stringWithFormat:@"%@",[delegate.HomeSearchArray objectAtIndex:25]] isEqualToString:[filterArray objectAtIndex:(long)[sender tag]]]){
                [delegate.HomeSearchArray replaceObjectAtIndex:14 withObject:@""];
                [delegate.HomeSearchArray replaceObjectAtIndex:13 withObject:@""];
                [delegate.HomeSearchArray replaceObjectAtIndex:6 withObject:@""];
                [delegate.HomeSearchArray replaceObjectAtIndex:7 withObject:@""];
                [delegate.HomeSearchArray replaceObjectAtIndex:12 withObject:@""];
                [delegate.HomeSearchArray replaceObjectAtIndex:16 withObject:@""];
                [delegate.HomeSearchArray replaceObjectAtIndex:18 withObject:@""];
                [delegate.HomeSearchArray replaceObjectAtIndex:19 withObject:@""];
                [delegate.HomeSearchArray replaceObjectAtIndex:20 withObject:@""];
                [delegate.HomeSearchArray replaceObjectAtIndex:21 withObject:@""];
                [delegate.HomeSearchArray replaceObjectAtIndex:22 withObject:@""];
                [delegate.HomeSearchArray replaceObjectAtIndex:23 withObject:@""];
                [delegate.HomeSearchArray replaceObjectAtIndex:24 withObject:@""];
                [delegate.HomeSearchArray replaceObjectAtIndex:25 withObject:@""];
                [delegate.HomeSearchArray replaceObjectAtIndex:9 withObject:@""];
                [delegate.HomeSearchArray replaceObjectAtIndex:15 withObject:@"false"];
                NSMutableArray * emptyArray = [[NSMutableArray alloc] init];
                if ([[delegate.HomeSearchArray objectAtIndex:10] count]!=0) {
                    [delegate.HomeSearchArray replaceObjectAtIndex:10 withObject:emptyArray];
                }
                if ([[delegate.HomeSearchArray objectAtIndex:11] count]!=0) {
                    [delegate.HomeSearchArray replaceObjectAtIndex:11 withObject:emptyArray];
                }
            }
    }
    
    
    if ([[delegate.HomeSearchArray objectAtIndex:10] count] != 0) {
      
        [self processRemoveFilter:[filterArray objectAtIndex:(long)[sender tag]]];
    }
    if([[delegate.HomeSearchArray objectAtIndex:16] isEqualToString:[filterArray objectAtIndex:(long)[sender tag]]]){
        [delegate.HomeSearchArray replaceObjectAtIndex:16 withObject:@""];
    }
    if([[delegate.HomeSearchArray objectAtIndex:4] isEqualToString:[filterArray objectAtIndex:(long)[sender tag]]]){
        [delegate.HomeSearchArray replaceObjectAtIndex:4 withObject:@""];
    }
    if([[delegate.HomeSearchArray objectAtIndex:3] isEqualToString:[filterArray objectAtIndex:(long)[sender tag]]]){
        [delegate.HomeSearchArray replaceObjectAtIndex:3 withObject:@""];
        delegate.sliderChange = NO;
    }
    if ([[delegate.HomeSearchArray objectAtIndex:8]isEqualToString:[filterArray objectAtIndex:(long)[sender tag]]])
    {
        [delegate.HomeSearchArray replaceObjectAtIndex:8 withObject:@""];
    }
    
    NSString * currencyText = [[NSString stringWithFormat:@"%@",[filterArray objectAtIndex:(long)[sender tag]]] stringByReplacingOccurrencesOfString:@"," withString:@""];
        if ([[delegate.HomeSearchArray objectAtIndex:9]isEqualToString:currencyText])
        {
            [delegate.HomeSearchArray replaceObjectAtIndex:9 withObject:@""];
            [delegate.HomeSearchArray replaceObjectAtIndex:18 withObject:@""];
            [delegate.HomeSearchArray replaceObjectAtIndex:19 withObject:@""];
            [delegate.HomeSearchArray replaceObjectAtIndex:20 withObject:@""];
            [delegate.HomeSearchArray replaceObjectAtIndex:21 withObject:@""];
            [delegate.HomeSearchArray replaceObjectAtIndex:22 withObject:@""];
            [delegate.HomeSearchArray replaceObjectAtIndex:23 withObject:@""];

        }
    if([[delegate.HomeSearchArray objectAtIndex:5] isEqualToString:[filterArray objectAtIndex:(long)[sender tag]]]){
        [delegate.HomeSearchArray replaceObjectAtIndex:5 withObject:@""];
    }
    
    NSString * filterstring = [NSString stringWithFormat:@"%@",[filterArray objectAtIndex:(long)[sender tag]]];

    if([delegate.filterPrice isEqualToString:filterstring]){
        [delegate.HomeSearchArray replaceObjectAtIndex:9 withObject:@""];
    }
    [self filterscroll];
    [headerview1 removeFromSuperview];
    [self headerSortbyView];
    if(filterArray.count == 0){
        [headerview1 setFrame:CGRectMake((delegate.windowWidth/2) - (headerview1.frame.size.width/2), 0,headerWidth,34)];
        [headerview1 setFrame:CGRectMake((delegate.windowWidth/2) - (headerview1.frame.size.width/2), 0,headerWidth,34)];
    }else{
        [headerview1 setFrame:CGRectMake((delegate.windowWidth/2) - (headerview1.frame.size.width/2), 45,headerWidth,34)];
        [headerview1 setFrame:CGRectMake((delegate.windowWidth/2) - (headerview1.frame.size.width/2), 45,headerWidth,34)];
    }
    [self searchDatasparsing];
}


-(void)processRemoveFilter:(NSString *)searchStr{
        NSArray * filterScrollArray = [delegate.HomeSearchArray objectAtIndex:10];
        for (int i=0; i<filterScrollArray.count; i++) {
          
            NSDictionary * filterDict = [filterScrollArray objectAtIndex:i];
            NSString * filter_type = [filterDict valueForKey:@"type"];
            NSMutableDictionary * filterParams;
            filterParams = [[NSMutableDictionary alloc] initWithDictionary:filterDict];
            if ([filter_type isEqualToString:@"range"]) {
               
                if (![[NSString stringWithFormat:@"%@",[filterDict valueForKey:@"sel_max_value"]] isEqualToString:@""] && ![[NSString stringWithFormat:@"%@",[filterDict valueForKey:@"sel_max_value"]] isEqualToString:@""]) {
                   
                    if (([[filterDict valueForKey:@"sel_min_value"] floatValue] != [[filterDict valueForKey:@"min_value"]floatValue]) || ([[filterDict valueForKey:@"sel_max_value"] floatValue] != [[filterDict valueForKey:@"max_value"]floatValue])) {
                      
                        NSString * rangeStr = [NSString stringWithFormat:@"%@ : %@-%@",[filterDict valueForKey:@"parent_label"],[filterDict valueForKey:@"sel_min_value"],[filterDict valueForKey:@"sel_max_value"]];
                        
                        if ([rangeStr isEqualToString:searchStr]) {
                          
                            NSString * minimumRange = [NSString stringWithFormat:@"%.0f",[[filterDict valueForKey:@"min_value"]floatValue]];
                            NSString * maximumRange = [NSString stringWithFormat:@"%.0f",[[filterDict valueForKey:@"max_value"]floatValue]];
                            [filterParams removeObjectForKey:@"sel_max_value"];
                            [filterParams removeObjectForKey:@"sel_min_value"];
                            [filterParams setObject:maximumRange forKey:@"sel_max_value"];
                            [filterParams setObject:minimumRange forKey:@"sel_min_value"];
                            [[delegate.HomeSearchArray objectAtIndex:10] replaceObjectAtIndex:i withObject:filterParams];
                            [HSUtility processFilterArray];
                            break;
                        }
                    }
            }
            }
            else if ([filter_type isEqualToString:@"dropdown"]) {
                NSString *childId = [filterDict valueForKey:@"child_id"];
                NSString *childLabel = [filterDict valueForKey:@"child_label"];
                NSArray *childLabels = [childLabel componentsSeparatedByString:@","];
                
                if (childLabels.count > 1) {
                    NSArray *childLabels = [childLabel componentsSeparatedByString:@","];
                    NSArray *childIds = [childId componentsSeparatedByString:@","];
                    
                    // Ensure we have matching counts
                    if (childLabels.count == childIds.count) {
                        NSMutableArray *updatedLabels = [NSMutableArray array];
                        NSMutableArray *updatedIds = [NSMutableArray array];
                        BOOL found = NO;
                        
                        // Iterate through all values
                        for (NSInteger i = 0; i < childLabels.count; i++) {
                            NSString *currentLabel = [childLabels[i] stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
                            
                            if (![currentLabel isEqualToString:searchStr]) {
                                // Keep values that don't match
                                [updatedLabels addObject:childLabels[i]];
                                [updatedIds addObject:childIds[i]];
                            } else {
                                found = YES;
                            }
                        }
                        
                        if (found) {
                            NSString *newChildLabel = @"";
                            NSString *newChildId = @"";
                            
                            if (updatedLabels.count > 0) {
                                newChildLabel = [updatedLabels componentsJoinedByString:@","];
                                newChildId = [updatedIds componentsJoinedByString:@","];
                            }
                            
                            // Update the parameters
                            [filterParams setObject:newChildLabel forKey:@"child_label"];
                            [filterParams setObject:newChildId forKey:@"child_id"];
                            
                            // Update the main array
                            [[delegate.HomeSearchArray objectAtIndex:10] replaceObjectAtIndex:i withObject:filterParams];
                            [HSUtility processFilterArray];
                        }
                    }
                } else if ([childLabel isEqualToString:searchStr]) {
                    // Handle single value case
                    [filterParams removeObjectForKey:@"child_label"];
                    [filterParams removeObjectForKey:@"child_id"];
                    [filterParams setObject:@"" forKey:@"child_label"];
                    [filterParams setObject:@"" forKey:@"child_id"];
                    [[delegate.HomeSearchArray objectAtIndex:10] replaceObjectAtIndex:i withObject:filterParams];
                    [HSUtility processFilterArray];
                }
            }
//                    NSString * rangeStr = [NSString stringWithFormat:@"%@ : %@",[filterDict valueForKey:@"parent_label"],[filterDict valueForKey:@"child_label"]];
//                    if ([rangeStr isEqualToString:searchStr]) {
//                        [filterParams removeObjectForKey:@"child_label"];
//                        [filterParams removeObjectForKey:@"child_id"];
//                        [filterParams setObject:@"" forKey:@"child_label"];
//                        [filterParams setObject:@"" forKey:@"child_id"];
//                        [[delegate.HomeSearchArray objectAtIndex:10] replaceObjectAtIndex:i withObject:filterParams];
//                        [HSUtility processFilterArray];
//                        break;
//                    }

//                }
//            }
            else{
            if (![[NSString stringWithFormat:@"%@",[filterDict valueForKey:@"child_id"]] isEqualToString:@""]) {
                NSString * rangeStr = [NSString stringWithFormat:@"%@ : %@",[filterDict valueForKey:@"parent_label"],[filterDict   valueForKey:@"child_label"]];
                if ([rangeStr isEqualToString:searchStr]) {
                    [filterParams removeObjectForKey:@"subparent_label"];
                    [filterParams removeObjectForKey:@"subparent_id"];
                    [filterParams removeObjectForKey:@"child_label"];
                    [filterParams removeObjectForKey:@"child_id"];
                    [filterParams setObject:@"" forKey:@"child_label"];
                    [filterParams setObject:@"" forKey:@"child_id"];
                    [filterParams setObject:@"" forKey:@"subparent_label"];
                    [filterParams setObject:@"" forKey:@"subparent_id"];
                    [[delegate.HomeSearchArray objectAtIndex:10] replaceObjectAtIndex:i withObject:filterParams];
                    [HSUtility processFilterArray];
                    break;
                }
            }
        }
        }
    }


#pragma mark - If no data in parsing it show alert

-(void) noItemFindFunction
{
    
    [[loadingErrorViewBG subviews]makeObjectsPerformSelector:@selector(removeFromSuperview)];
    UIImageView *loadingErrorImageView = [[UIImageView alloc]init];
    loadingErrorImageView.frame = CGRectMake(delegate.windowWidth/2-50, (loadingErrorViewBG.frame.size.height-165)/2, 100, 100);
    [loadingErrorImageView setBackgroundColor:[UIColor clearColor]];
    [loadingErrorImageView setContentMode:UIViewContentModeScaleAspectFit];
    [loadingErrorImageView setImage:[UIImage imageNamed:@"no-product_image.png"]];
    [loadingErrorViewBG addSubview:loadingErrorImageView];
    
    UILabel * sorryTextLabel = [[[UILabel alloc]init]autorelease];
    [sorryTextLabel setText:[delegate.languageDict objectForKey:@"sorry"]];
    [sorryTextLabel setTextColor:NoItemFindColor];
    [sorryTextLabel setFont:[UIFont fontWithName:appFontBold size:16]];
    [loadingErrorViewBG addSubview:sorryTextLabel];
    sorryTextLabel.frame = CGRectMake(delegate.windowWidth/2-100,loadingErrorImageView.frame.size.height+loadingErrorImageView.frame.origin.y-15, 200,25);
    [sorryTextLabel setTextAlignment:NSTextAlignmentCenter];
    
    UILabel * noItemFindLabel = [[[UILabel alloc]init]autorelease];
    [noItemFindLabel setText:[delegate.languageDict objectForKey:@"noItemfound"]];
    [noItemFindLabel setTextColor:NoItemFindColor];
    [noItemFindLabel setFont:[UIFont fontWithName:appFontBold size:16]];
    [loadingErrorViewBG addSubview:noItemFindLabel];
    noItemFindLabel.frame = CGRectMake(delegate.windowWidth/2-125,sorryTextLabel.frame.size.height+sorryTextLabel.frame.origin.y,250,25);
    [noItemFindLabel setTextAlignment:NSTextAlignmentCenter];
    //    [self.view addSubview:loadingErrorViewBG];
}


#pragma mark  show and hide noitemfound

-(void)checkIfhavsData
{
    if ([homePageArray count] == 0)
    {
        [loadingErrorViewBG setHidden:NO];
        //        [collectionView setHidden:YES];
        [collectionView setBackgroundColor:[UIColor clearColor]];
        [homeTableview setHidden:false];
    }
    else
    {
        [loadingErrorViewBG setHidden:YES];
        [homeTableview setHidden:false];
    }
}

#pragma mark - Data parsing


#pragma mark  CallingApiModal
-(void) apiCallingFunction:(NSString*)api_username api_password:(NSString*)api_password type:(NSString *)type price:(NSString *)price search_key:(NSString *)search_key category_id:(NSString *)category_id subcategory_id:(NSString *)subcategory_id user_id:(NSString *)user_id item_id:(NSString *)item_id seller_id:(NSString *)seller_id sorting_id:(NSString *)sorting_id offset:(NSString *)offset limit:(NSString *)limit lat:(CGFloat)lat lon:(CGFloat)lon posted_within:(NSString *)posted_within distance:(NSString *)distance distance_type:(NSString *)distance_type lang_type:(NSString*)lang_type filters:(NSString *)filters product_condition:(NSString *)product_condition
{

    
    //Add
    [self.view setUserInteractionEnabled:YES];
    distance = [distance stringByReplacingOccurrencesOfString:@"0-" withString:@""];

    
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }else{
        if([sorting_id isEqualToString:@"Near by me"]){
            sorting_id = @"nearby";
        }
        NSLog(@"Home lat: %f & lon: %f", delegate.home_lat, delegate.home_lng);
        NSLog(@"Default lat: %f & lon: %f", delegate.defaultlatitude, delegate.defaultlongitude);
        NSString * location_info;
        if (lat == 0 || lat == 0.000000) {
            location_info = [NSString stringWithFormat:@"&lat=&lon="];
        }else{
            location_info = [NSString stringWithFormat:@"&lat=%f&lon=%f",lat,lon];
        }
        NSString * search_type;
        if (([[delegate.search_address uppercaseString] isEqualToString: [[delegate.languageDict valueForKey:@"WorldWide"]uppercaseString]] || [[delegate.search_address uppercaseString] isEqualToString: @"WORLDWIDE"])&&([filterArray count] == 0)){
            if (promotionsIDs !=nil && ![promotionsIDs isKindOfClass:[NSNull class]]) {
                if ([promotionsIDs count] == 0) {
                    promotionsIDs = [[NSArray alloc] init];
                }
            }
            if (promotionsIDs ==nil || [promotionsIDs isKindOfClass:[NSNull class]]) {
                promotionsIDs = [[NSArray alloc] init];
            }
            if ([[self previousPromotionsIDs] isEqualToString:@""]) {
                search_type = [NSString stringWithFormat:@"&search_type=all"];
            }
            else {
                search_type = [NSString stringWithFormat:@"&search_type=all&ads=%@",[self previousPromotionsIDs]];
            }
        }else{
            if (!(lat == 0 || lat == 0.000000)) {
//                distance = @"&distance=500";
            }
            if (promotionsIDs !=nil && ![promotionsIDs isKindOfClass:[NSNull class]]) {
                if ([promotionsIDs count] == 0) {
                    promotionsIDs = [[NSArray alloc] init];
                }
            }
            if (promotionsIDs ==nil || [promotionsIDs isKindOfClass:[NSNull class]]) {
                promotionsIDs = [[NSArray alloc] init];
            }
            if ([[self previousPromotionsIDs] isEqualToString:@""]) {
                if(![sorting_id isEqualToString:@"1"]){
                    search_type = [NSString stringWithFormat:@"&search_type=all"];
                }else{
                search_type = [NSString stringWithFormat:@"&search_type="];
                }
            }
            else {
                if(![sorting_id isEqualToString:@"1"]){
                    search_type = [NSString stringWithFormat:@"&search_type=all&ads=%@",[self previousPromotionsIDs]];
                }else{
                    search_type = [NSString stringWithFormat:@"&search_type=&ads=%@",[self previousPromotionsIDs]];
                }
            }

            
        }
        if([[NSString stringWithFormat:@"%@",offset] isEqualToString:@"0"]){
//            search_type = [search_type stringByReplacingOccurrencesOfString:@"&ads=" withString:@""];
//            if ([location_info isEqualToString:@""]){
//                if (lat == 0.000000 && lon == 0.000000){
                if ([delegate.search_address isEqualToString:@"WorldWide"]){
                        search_type = [NSString stringWithFormat:@"&search_type=all"];
                }
                else {
                    if(![sorting_id isEqualToString:@"1"]){
                        search_type = [NSString stringWithFormat:@"&search_type=all"];
                    }else{
                        search_type = [NSString stringWithFormat:@"&search_type="];
                    }
                }
            
        }else{
            if (lat == 0.000000 && lon == 0.000000){
//                    search_type = [NSString stringWithFormat:@"&search_type=all"];
                if (![[self previousPromotionsIDs] isEqualToString:@""]) {
                        search_type = [NSString stringWithFormat:@"&search_type=all&ads=%@",[self previousPromotionsIDs]];
                }else{
                    search_type = [NSString stringWithFormat:@"&search_type=all"];
                }
            }
            else{
//                search_type = @"&search_type=all";
                if (![[self previousPromotionsIDs] isEqualToString:@""]) {
                    if(![sorting_id isEqualToString:@"1"]){
                    search_type = [NSString stringWithFormat:@"&search_type=all&ads=%@",[self previousPromotionsIDs]];
                    }else{
                        search_type = [NSString stringWithFormat:@"&search_type=&ads=%@",[self previousPromotionsIDs]];
                    }
                }
                    else{
                        if(![sorting_id isEqualToString:@"1"]){
                            search_type = [NSString stringWithFormat:@"&search_type="];
                        }else{
                            search_type = [NSString stringWithFormat:@"&search_type="];
                        }
                    }
            }
            }
        if([distance isEqualToString:@"nill"]){
            distance = @"";
        }
        if([distance isEqualToString:@""] || [distance isEqualToString:@"null"] || [distance isEqualToString:@"(null)"] || [distance isEqualToString:@"50"]){  //Sathish
            if (!(lat == 0.000000 && lon == 0.000000)){
                NSArray * tempArray = [delegate.search_address componentsSeparatedByString:@","];
                if ([sorting_id isEqualToString:@"nearby"]){
                    if ([distance isEqualToString:@""]){
                        if ((tempArray.count == 1) || (tempArray == nil)){
                            distance = delegate.countryDistance;
                        }else if (tempArray.count == 2){
                            distance = delegate.stateDistance;
                        }else{
                            distance = delegate.admin_filterdistance;
                        }
                        /*
                        else if (tempArray.count == 3){
                            distance = @"200";
                        }else if (tempArray.count == 4){
                            distance = delegate.admin_filterdistance;//[NSString stringWithFormat:@"%@", delegate.admin_filterdistance];
                        }else{
                            distance = distance_length;
                        }
                        */ // 30 JAn
                    }else{
                        distance = distance;
                    }
                }else{
                    if ((tempArray.count == 1) || (tempArray == nil)){
                        distance = delegate.countryDistance;
                    }else if (tempArray.count == 2){
                        distance = delegate.stateDistance;
                    }else{
                        distance = delegate.admin_filterdistance;
                    }
                    
                    /*
                     else if (tempArray.count == 3){
                        distance = @"200";
                    }else if (tempArray.count == 4){
                        distance = delegate.admin_filterdistance;//[NSString stringWithFormat:@"%@", delegate.admin_filterdistance];
                    }else{
                        distance = delegate.cityDistance;
                    }
                     */
                }
            }
        }else{
            if (delegate.sliderChange){
                distance = distance;
            }else{
                NSArray * tempArray = [delegate.search_address componentsSeparatedByString:@","];
                if ((tempArray.count == 1) || (tempArray.count == 0) || (tempArray == nil)){
                    distance = delegate.countryDistance;
                }else if (tempArray.count == 2){
                    distance = delegate.stateDistance;
                }else{
                    distance = delegate.admin_filterdistance;
                }
                
                /*else if (tempArray.count == 3){
                    distance = @"200";
                }else if (tempArray.count == 4){
                    distance = delegate.admin_filterdistance;//[NSString stringWithFormat:@"%@", delegate.admin_filterdistance];
                }else{
                    distance = distance;
                }*/
                
            }
        }
        if([distance_type isEqualToString:@""]){
            distance_type = distancetype;
        }
        if(delegate.nearbyHomePage){
            if(![[delegate.search_address uppercaseString] isEqualToString: @"WORLDWIDE"]){
                //distance = @"50";
            }
        }
        NSLog(@"sorting_id : %@",sorting_id);
        if([sorting_id isEqualToString:@"1"]){
            if ([[delegate.search_address uppercaseString] isEqualToString: @"WORLDWIDE"]){
                sorting_id = @"recent";
                
                [delegate.HomeSearchtempArray replaceObjectAtIndex:5 withObject: [delegate.languageDict objectForKey:@"recent"]];
                //[delegate.HomeSearchArray replaceObjectAtIndex:5 withObject:[delegate.HomeSearchtempArray objectAtIndex:5]];
            }else{
                //                if([[delegate.adminDict objectForKey:@"location_sort"] isEqualToString:@"true"]){
                //                    sorting_id = @"nearby";
                //
                //                    [delegate.HomeSearchtempArray replaceObjectAtIndex:5 withObject: [delegate.languageDict objectForKey:@"near_me"]];
                //                    //[delegate.HomeSearchArray replaceObjectAtIndex:5 withObject:[delegate.HomeSearchtempArray objectAtIndex:5]];
                //                }else{
                //                    sorting_id = @"recent";
                //
                //                    [delegate.HomeSearchtempArray replaceObjectAtIndex:5 withObject: [delegate.languageDict objectForKey:@"recent"]];
                //                    //[delegate.HomeSearchArray replaceObjectAtIndex:5 withObject:[delegate.HomeSearchtempArray objectAtIndex:5]];
                //                }
                if([[delegate.adminDict objectForKey:@"location_sort"] isEqualToString:@"1"]){
                    NSString *searchLocation = delegate.HomeSearchArray[2];
                    NSArray *locationComponents = [searchLocation componentsSeparatedByString:@","];
                    if (locationComponents.count <= 2) {
                        sorting_id = delegate.languageDict[@"recent"];
                    }else{
                        sorting_id = @"nearby";
                        [delegate.HomeSearchtempArray replaceObjectAtIndex:5 withObject: [delegate.languageDict objectForKey:@"near_me"]];
                    }
                }else if (([[delegate.adminDict objectForKey:@"location_sort"] isEqualToString:@"2"]) || ([[delegate.adminDict objectForKey:@"location_sort"] isEqualToString:@"3"])){
                    if ([[delegate.adminDict objectForKey:@"location_sort"] isEqualToString:@"2"]){
                        sorting_id = @"recent";
                    }else{
                        if([[delegate.HomeSearchArray objectAtIndex:5] isEqualToString:@""]){
                            sorting_id = @"recent";
                        }else{
                            sorting_id = @"no_recent_nearby";
                        }
                    }
                    [delegate.HomeSearchtempArray replaceObjectAtIndex:5 withObject: [delegate.languageDict objectForKey:@"recent"]];
                }else{
                    sorting_id = @"no_recent_nearby";
                    NSString *replacementValue = [delegate.languageDict objectForKey:@"no_recent_nearby"];
                    if (replacementValue) {
                        [delegate.HomeSearchtempArray replaceObjectAtIndex:5 withObject:replacementValue];
                    } else {
                        NSLog(@"Value for key 'no_recent_nearby' is nil. Cannot update HomeSearchtempArray.");
                    }
                }
            }
        }
        
        NSArray * tempArray = [delegate.search_address componentsSeparatedByString:@","];
        if (!([[delegate.search_address uppercaseString] isEqualToString: @"WORLDWIDE"])){
            if ((tempArray.count == 1) || (tempArray.count == 2) || (tempArray == nil)){
                [delegate.HomeSearchtempArray replaceObjectAtIndex:5 withObject: [delegate.languageDict objectForKey:@"recent"]];
            }else if (tempArray.count == 3){
                [delegate.HomeSearchtempArray replaceObjectAtIndex:5 withObject: [delegate.languageDict objectForKey:@"near_me"]];
            }
        }
        
        /*else{
            sorting_id = [NSString stringWithFormat:@"%d",[self sortFunc:[delegate.HomeSearchArray objectAtIndex:5]]];
        }*/
        NSLog(@"distance %@",distance);
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@getItems",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSLog(@"GET ITEMS Url==> %@", urlString);
       
        NSString *userUpdate;
        
        if([[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]!=NULL)
        {
            
            userUpdate =[NSString stringWithFormat:@"%@&type=%@&price=%@&search_key=%@&category_id=%@&subcategory_id=%@&user_id=%@&item_id=%@&seller_id=%@&sorting_id=%@&offset=%@&limit=%@&posted_within=%@&distance=%@&distance_type=%@&lang_type=%@&product_type=%@&filters=%@&product_condition=%@%@%@&child_category_id=%@&search_location=%@",restAuth,type,price,search_key,[self categorySort:@"category"],[self categorySort:@"subcategory"],user_id,item_id,seller_id,sorting_id,offset,limit,posted_within,distance,distance_type,lang_type,@"Active",filters,product_condition,location_info,search_type,[self categorySort:@"childcategory"],delegate.home_address];
            NSLog(@"GET ITEMS Parm1==> %@", userUpdate);
        }
        else
        {
            userUpdate =[NSString stringWithFormat:@"%@&type=%@&price=%@&search_key=%@&category_id=%@&subcategory_id=%@&user_id=&item_id=%@&seller_id=%@&sorting_id=%@&offset=%@&limit=%@&posted_within=%@&distance=%@&distance_type=%@&lang_type=%@&product_type=%@&filters=%@&product_condition=%@%@%@&child_category_id=%@&search_location=%@",restAuth,type,price,search_key,[self categorySort:@"category"],[self categorySort:@"subcategory"],item_id,seller_id,sorting_id,offset,limit,posted_within,distance,distance_type,lang_type,@"Active",filters,product_condition,location_info,search_type,[self categorySort:@"childcategory"],delegate.home_address];
            NSLog(@"GET ITEMS Param2==> %@", userUpdate);
        }
        //NSLog(@"GET ITEMS PARAMS ==> %@",userUpdate);
        
        //create the Method "GET" or "POST"
        [urlRequest setHTTPMethod:@"POST"];
        [urlRequest setURL:url];
        //Convert the String to Data
        NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
        
        //Apply the data to the body
        [urlRequest setHTTPBody:data1];
        
        NSURLSession *session = [NSURLSession sharedSession];
        NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error){
            
            if(data!=nil){
                NSError *parseError = nil;
                NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                //NSLog(@"GET ITEMS RESPONSE==> %@", responseDictionary);
                dispatch_async(dispatch_get_main_queue(), ^{
                    [self.view setUserInteractionEnabled:YES];
                    if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"]){
                        if ([offset  isEqual: @"0"]) {
                            [homePageArray removeAllObjects];
                            [self.collectionView setContentOffset:CGPointZero];
                            //                        [self.view layoutIfNeeded];
                        }
                        
                        //                    NSMutableDictionary *unexpiredDict = [[NSMutableDictionary alloc]init];
                        //                    [unexpiredDict addEntriesFromDictionary:[responseDictionary objectForKey:@"result"]];
                        //
                        //                    //NSLog(@"unexpiry=> %@", [unexpiredDict objectForKey:@"items"] );
                        //
                        
                        NSMutableDictionary *tempDict = [[NSMutableDictionary alloc]init];
                        [tempDict addEntriesFromDictionary:responseDictionary];
                        NSMutableDictionary * defaultDict = [[NSMutableDictionary alloc]init];
                        [defaultDict addEntriesFromDictionary:[delegate.defensiveClassObj testingHomePageData:tempDict type:@"home"]];
                        
                        //NSLog(@"count: %lu",(unsigned long)[[[defaultDict objectForKey:@"result"]objectForKey:@"items"] count]);
                        
                        
                        if([[defaultDict objectForKey:@"status"] isEqualToString:@"true"]){
                            //
                            //                        if ([[[defaultDict objectForKey:@"result"]objectForKey:@"items"] count] < 20) {
                            //                            NoMoreItem = TRUE;
                            //                        }
                            
                            
                            /* -----mycode
                             
                             NSMutableDictionary *getdict = [[NSMutableDictionary alloc]init];
                             NSMutableArray *getitemsArray = [[NSMutableArray alloc]init];
                             getitemsArray = [[responseDictionary objectForKey:@"result"]objectForKey:@"items"];
                             
                             for(int i=0;i<[getitemsArray count]; i++)
                             {
                             if(![[getitemsArray valueForKey:@"item_status"]isEqualToString:@"Expired"])
                             {
                             [getdict addEntriesFromDictionary:[[getitemsArray objectAtIndex:i] mutableCopy]];
                             [homePageArray addObject:getitemsArray];
                             [getdict removeAllObjects];
                             }
                             }
                             
                             */
                            [self admin_distanceStringUpdateWithFilterChange:delegate.filter_distance_change andFilterDistance:distance];
                            
                            [homePageArray addObjectsFromArray:[[defaultDict objectForKey:@"result"]objectForKey:@"items"]];
                            delegate.tempItemsArray = [[defaultDict objectForKey:@"result"]objectForKey:@"items"];
                            //  [[[homePageArray objectAtIndex:indexPath.row] valueForKey:@"item_status"]isEqualToString:@"Expired"]
                            
                            //                        [homePageArray insertObject:@"Ads" atIndex:4];
                            
                            if (([defaultDict objectForKey:@"ads"] != NULL) || [defaultDict objectForKey:@"ads"] != [NSNull class]) {
                                promotionsIDs = [[NSArray alloc] init];
                                promotionsIDs = [defaultDict objectForKey:@"ads"];
                            }
                            
                            NSUInteger count = [[[defaultDict objectForKey:@"result"]objectForKey:@"items"] count];
                            //NSLog(@"counting issue:%lu",(unsigned long)count);
                            NoMoreItem = false;
                            
                            if(count<20)
                            {
                                
                                NoMoreItem = true;
                                //NSLog(@"counterfr:%lu",(unsigned long)[homePageArray count]);
                                
                            }
                            
                        }
                        if(delegate.bannerEnable)
                        {
                            dispatch_async(dispatch_get_main_queue(), ^{
                                //setheaderheight
                                layout.headerHeight = 345;//200
                                // [self layoutHeaderHeight];
                                if (isBannerEnable)
                                {
                                    [self performSelectorOnMainThread:@selector(configureImageSlider) withObject:nil waitUntilDone:YES];
                                    isBannerEnable = NO;
                                }
                            });
                        }else if(!delegate.bannerEnable && delegate.admobModuleFlag){
                            dispatch_async(dispatch_get_main_queue(), ^{
                                layout.headerHeight = 250-80;//200
                                //  [self layoutHeaderHeight];
                            });
                            //banner disable & native ad enable
                        }
                        else
                        {
                            //setheaderheight
                            dispatch_async(dispatch_get_main_queue(), ^{
                                layout.headerHeight = 85;//200//250-80
                                //  [self layoutHeaderHeight];
                            });
                        }
                                                    [collectionView reloadData];
                        dispatch_async(dispatch_get_main_queue(), ^{
                            //         [self.collectionView reloadData];
                            [homeTableview reloadData];
                            [self checkIfhavsData];
                            [self stopLoading];
                        });
                    }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                        [HSUtility adminDisable];
                        
                    }else{
                        dispatch_async(dispatch_get_main_queue(), ^{
                            if ([offset  isEqual: @"0"]) {
                                [self stopLoading];
                                [homePageArray removeAllObjects];
                                [self checkIfhavsData];
                                [collectionView reloadData];
                                [bottomrefreshControl endRefreshing];
                                [refreshControl endRefreshing];
                                [collectionView finishInfiniteScroll];
                            }
                            else {
                                [self stopLoading];
                                [bottomrefreshControl endRefreshing];
                                [collectionView finishInfiniteScroll];
                                NoMoreItem = TRUE;
                            }
                        });
                    }
                    if (hideLocation) {
                        hideLocation = false;
                        [self showLocationTip:false];
                    }
                });
            }
        }];
        [dataTask resume];
    }
}
- (NSString*)previousPromotionsIDs
{
    NSString* json = nil;
    NSError* error = nil;
    if (promotionsIDs.count > 0) {
        NSData *data = [NSJSONSerialization dataWithJSONObject:promotionsIDs options:NSJSONWritingPrettyPrinted error:&error];
        json = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
        
        return (error ? nil : json);
    }
    else {
        return @"";
    }
}
#pragma mark - Data parsing
-(void) defaultDataParsing
{
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }
    else
    {
        
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@admindatas",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSLog(@"url1",url);
        NSString * userUpdate;
        if ([[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] != NULL){
            userUpdate = [NSString stringWithFormat:@"%@&lang_type=%@&user_id=%@",restAuth,[delegate gettingLanguageCode],[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]];
        }else{
            userUpdate = [NSString stringWithFormat:@"%@&lang_type=%@&user_id=",restAuth,[delegate gettingLanguageCode]];
        }
        NSLog(@"userUpdate1",userUpdate);
        //create the Method "GET" or "POST"
        [urlRequest setHTTPMethod:@"POST"];
        [urlRequest setURL:url];
        //Convert the String to Data
        NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
        NSLog(@"data1",data1);
        //Apply the data to the body
        [urlRequest setHTTPBody:data1];
        
        NSURLSession *session = [NSURLSession sharedSession];
        NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
            NSError *parseError = nil;
            if(data!=nil)
            {
            NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                NSLog(@"responseDictionary1",responseDictionary);
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                dispatch_async(dispatch_get_main_queue(), ^{
//                    delegate.home_address = @"";
                    delegate.distancestring = [[responseDictionary objectForKey:@"result"] objectForKey:@"distance_type"];
                    
                    NSString *admin_filterdistance = [[responseDictionary objectForKey:@"result"] objectForKey:@"admin_filterdistance"];
                    float filterDistance = [admin_filterdistance floatValue];
                    
                    delegate.admin_filterdistance = [NSString stringWithFormat:@"%.0f", filterDistance];
                    
                    [self admin_distanceStringUpdate];
                    
                    distance_length = [NSString stringWithFormat:@"%@", [[responseDictionary objectForKey:@"result"]  objectForKey:@"distance"]];
                    [[NSUserDefaults standardUserDefaults] setValue:[NSString stringWithFormat:@"%@", [[responseDictionary objectForKey:@"result"]  objectForKey:@"ios_furl"]] forKey:@"ios_furl"];
                    [[NSUserDefaults standardUserDefaults] setValue:[NSString stringWithFormat:@"%@", [[responseDictionary objectForKey:@"result"]  objectForKey:@"ios_surl"]] forKey:@"ios_surl"];
                    [[NSUserDefaults standardUserDefaults] setValue:[[responseDictionary objectForKey:@"result"]  objectForKey:@"privacy_content"] forKey:@"privacy_content"];
                    //NSLog(@"result:%@",[responseDictionary objectForKey:@"result"]);
                    //NSLog(@"promotion:%@",[[responseDictionary objectForKey:@"result"] objectForKey:@"promotion"]);
                    delegate.free_post_limit = [NSString stringWithFormat:@"%@", [[responseDictionary objectForKey:@"result"] objectForKey:@"free_post_limit"]];
                    delegate.paid_post_limit = [NSString stringWithFormat:@"%@", [[responseDictionary objectForKey:@"result"] objectForKey:@"paid_post_limit"]];
                    mobileAdID = [NSString stringWithFormat:@"%@", [[responseDictionary objectForKey:@"result"]  objectForKey:@"admob_banner_id"]];
                    delegate.mobileAdID = mobileAdID;
                    //NSLog(@"mobileAd==>%@", mobileAdID);
                    if([[[responseDictionary objectForKey:@"result"]  objectForKey:@"posted_time_enable"] isEqualToString:@"false"]){
                        delegate.posted_time_enable= NO;
                    }else{
                        delegate.posted_time_enable= YES;
                    }
                    
                    NSString * show_location_pop =[[responseDictionary objectForKey:@"result"] objectForKey:@"show_location_pop"];
                    
                    NSLog(@"%@",[responseDictionary objectForKey:@"result"]);
                    
                    if (show_location_pop != NULL){
                        if ([show_location_pop isEqualToString:@"on"]){
                            NSLog(@"show_location_popissuces13333:");
                            dispatch_async(dispatch_get_main_queue(), ^{
                                [self showAlert];
                            });
                            
                        }else if (([show_location_pop isEqualToString:@"both"]) && ([delegate.home_address isEqualToString:@"WorldWide"])){
                            NSLog(@"++ Condition Got Succeeded");
                            dispatch_async(dispatch_get_main_queue(), ^{
                                [self showAlert];
                            });
                        }
                    }
                    if([[[responseDictionary objectForKey:@"result"] objectForKey:@"add_product_interstitial_ads"] isEqualToString:@"enable"]){
                        delegate.showedit_product_interstitial_adsFlag = YES;
                        delegate.edit_product_interstitial_ads_key = [[responseDictionary objectForKey:@"result"] objectForKey:@"add_product_interstitial_ads_key"];
                    }else{
                        delegate.showedit_product_interstitial_adsFlag = NO;
                        delegate.edit_product_interstitial_ads_key = @"";
                    }
                    if([[[responseDictionary objectForKey:@"result"] objectForKey:@"posting_new_ad_interstitial_ads"] isEqualToString:@"enable"]){
                        delegate.showadd_product_interstitial_adsFlag = YES;
                        delegate.add_product_interstitial_ads_key = [[responseDictionary objectForKey:@"result"] objectForKey:@"add_product_interstitial_ads_key"];
                    }else{
                        delegate.showadd_product_interstitial_adsFlag = NO;
                        delegate.add_product_interstitial_ads_key = @"";
                    }
                    if([[[responseDictionary objectForKey:@"result"] objectForKey:@"nearbyme_homepage"] isEqualToString:@"true"]){
                        delegate.nearbyHomePage = true;
                    }else{
                        delegate.nearbyHomePage = false;
                    }
                    if([[[responseDictionary objectForKey:@"result"] objectForKey:@"distance_slider_enable"] isEqualToString:@"true"]){
                        delegate.distance_slider_enable = true;
                    }else{
                        delegate.distance_slider_enable = false;
                    }
                    delegate.CountryList = [[responseDictionary objectForKey:@"result"] objectForKey:@"whitelisted_countries"];
                    delegate.redirectURL = [[responseDictionary objectForKey:@"result"] objectForKey:@"redirect_url"];
                    delegate.payment_type = [[responseDictionary objectForKey:@"result"] objectForKey:@"payment_type"];
                    delegate.payment_key = [[responseDictionary objectForKey:@"result"] objectForKey:@"razorpayment_key"];
                    delegate.facebooklogin = [[responseDictionary objectForKey:@"result"] objectForKey:@"facebooklogin"];
                    delegate.googlelogin = [[responseDictionary objectForKey:@"result"] objectForKey:@"googlelogin"];
                    delegate.default_phonenumber = [[responseDictionary objectForKey:@"result"] objectForKey:@"default_phonenumber"];
//                    delegate.adsencesflagforitemdetails = [[responseDictionary objectForKey:@"result"] objectForKey:@"adsenseEnable"];
                    
                    delegate.adsencesflagforitemdetails = delegate.adsencesflagforitemdetails = [[[responseDictionary objectForKey:@"result"] objectForKey:@"adsenseEnable"] intValue];

                    NSLog(@"adsenseEnable1133: %d", delegate.adsencesflagforitemdetails);

                    NSLog(@"google_key:%@",delegate.googlelogin);
                    NSLog(@"face_key:%@",delegate.facebooklogin);
                    NSLog(@"payment_type:%@",[[responseDictionary objectForKey:@"result"] objectForKey:@"payment_type"]);
                    if([[[responseDictionary objectForKey:@"result"] objectForKey:@"buynow"] isEqualToString:@"disable"]){
                        delegate.buynowModuleFlag = NO;
                    }else{
                        delegate.buynowModuleFlag = YES;
                    }
                    if([[[responseDictionary objectForKey:@"result"] objectForKey:@"exchange"] isEqualToString:@"disable"]){
                        delegate.exchangeModuleFlag = NO;
                    }else{
                        delegate.exchangeModuleFlag = YES;
                    }
                    
//                    if([[[responseDictionary objectForKey:@"result"] objectForKey:@"banner"] isEqualToString:@"disable"]){
//                        delegate.bannerEnable = NO;
//                        [homeTableview setFrame:CGRectMake(0,40,delegate.windowWidth,90)];
//                        //NSLog(@"res bannerenable not");
//
//                    }else{
//                        delegate.bannerEnable = YES;
//                        [homeTableview setFrame:CGRectMake(0,0,delegate.windowWidth,285)];
//                        //NSLog(@"res bannerenable yes");
//                        @try {
//                            [delegate.bannerDetailsArray removeAllObjects];
//                            [delegate.bannerDetailsArray addObjectsFromArray:[[responseDictionary objectForKey:@"result"] objectForKey:@"bannerData"]];
//
//                        } @catch (NSException *exception) {
//                            //NSLog(@"exception %@",exception);
//                        } @finally {
//
//                        }
//
//                    }
                  
                    if([[[responseDictionary objectForKey:@"result"] objectForKey:@"adsenseEnable"] isEqualToNumber:[NSNumber numberWithInt:0]]){
                                                                   delegate.addSenseFlag = NO;
                                                               }else{
                                                                   delegate.addSenseFlag = YES;

                                                               }
                    if(delegate.addSenseFlag){
//                        [self configureBannerView];
                    }
                    else{
                        [bannerMainView setHidden:YES];
                    }
                    
                    [self bannerForCollectionView];
                    
                    if([[[responseDictionary objectForKey:@"result"] objectForKey:@"promotion"] isEqualToString:@"disable"]){
                        delegate.promotionModuleFlag = NO;
                    }else{
                        delegate.promotionModuleFlag = YES;
                    }
                    NSUserDefaults * defaults = [NSUserDefaults standardUserDefaults];
                    if ([defaults objectForKey:@"appfirsttime"]){
                        if (delegate.currentlatitude!=0)
                        {
                            
                            
                            [self performSelector:@selector(loadDataAfterFewSecond) withObject:nil afterDelay:0.5];
//                            [self loadDataAfterFewSecond];
                        }
                        else
                        {
                            [self loadingHomePageData];
                            [self advertisementBannerAPI];
                        }
                    }
//                    [self stopLoading];
                });
                
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                [HSUtility adminDisable];
            }
            }
        }];
        [dataTask resume];
    }
}

- (void)admin_distanceStringUpdateWithFilterChange:(BOOL)filterDistanceChange
                                andFilterDistance:(NSString *)adminFilterDistance {
    if (filterDistanceChange){
        [delegate.HomeSearchtempArray replaceObjectAtIndex:3 withObject: adminFilterDistance];
        delegate.filter_distance_change = NO;
    }else{
        
        NSString *homeAddress = delegate.home_address;
        
        // Split the string by ","
        NSArray *components = [homeAddress componentsSeparatedByString:@","];
        
        // Check if the count is exactly 4
        if (components.count == 4) { // MUNISH
            
            // Ensure the array is mutable
            if ([delegate.HomeSearchtempArray isKindOfClass:[NSMutableArray class]]) {
                if (delegate.HomeSearchtempArray.count > 3) {
                    // Replace the object at index 3
                    delegate.sliderChange = YES;
                    [delegate.HomeSearchtempArray replaceObjectAtIndex:3 withObject: delegate.admin_filterdistance];
                    NSLog(@"filterDistance: %@", delegate.admin_filterdistance);
                } else {
                    NSLog(@"Index out of bounds. Ensure the array has at least 4 elements.");
                }
            } else {
                NSLog(@"HomeSearchtempArray is not mutable. Convert it to NSMutableArray before modifying.");
            }
        }
    }
}

-(void)admin_distanceStringUpdate{
    
    delegate.filter_distance_change = NO;
    NSString *homeAddress = delegate.home_address;

    // Split the string by ","
    NSArray *components = [homeAddress componentsSeparatedByString:@","];
    
    // Check if the count is exactly 4
    if (components.count == 4) { // MUNISH
                
        // Ensure the array is mutable
        if ([delegate.HomeSearchtempArray isKindOfClass:[NSMutableArray class]]) {
            if (delegate.HomeSearchtempArray.count > 3) {
                // Replace the object at index 3
                delegate.sliderChange = YES;
                [delegate.HomeSearchtempArray replaceObjectAtIndex:3 withObject: delegate.admin_filterdistance];
                NSLog(@"filterDistance: %@", delegate.admin_filterdistance);
            } else {
                NSLog(@"Index out of bounds. Ensure the array has at least 4 elements.");
            }
        } else {
            NSLog(@"HomeSearchtempArray is not mutable. Convert it to NSMutableArray before modifying.");
        }
    }
    
}


// Create a method to display the alert popup
- (void)showAlert {
//    UIAlertController *alertController = [UIAlertController alertControllerWithTitle:@"Location Alert!"
//                                                                             message:@"Use GPS Location"
//                                                                      preferredStyle:UIAlertControllerStyleAlert];
//
//    // Create an action for the "OK" button
//    UIAlertAction *okAction = [UIAlertAction actionWithTitle:@"OK"
//                                                       style:UIAlertActionStyleDefault
//                                                     handler:^(UIAlertAction * _Nonnull action) {
        // Handle OK button action if needed
        CLLocationCoordinate2D loc;
        loc.latitude = delegate.defaultlatitude;
        loc.longitude = delegate.defaultlongitude;
        current_location = loc;
        [[GMSGeocoder geocoder] reverseGeocodeCoordinate:current_location completionHandler:^(GMSReverseGeocodeResponse* response, NSError* error) {
            NSLog(@"reverse geocoding results:");
            if ([[response results] count] != 0) {
                GMSAddress * addressObj = [[response results] firstObject];
                NSLog(@"coordinate.latitude=%.8f", addressObj.coordinate.latitude);
                NSLog(@"coordinate.longitude=%.8f", addressObj.coordinate.longitude);
                NSLog(@"thoroughfare=%@", addressObj.thoroughfare);
                NSLog(@"locality=%@", addressObj.locality);
                NSLog(@"subLocality=%@", addressObj.subLocality);
                NSLog(@"administrativeArea=%@", addressObj.administrativeArea);
                NSLog(@"postalCode=%@", addressObj.postalCode);
                NSLog(@"country=%@", addressObj.country);
                NSLog(@"lines=%@", addressObj.lines);
                NSString * lat = [NSString stringWithFormat:@"%f",current_location.latitude];
                NSString * lon = [NSString stringWithFormat:@"%f",current_location.longitude];
//                [[NSUserDefaults standardUserDefaults]setObject:lat forKey:@"home_lat"];
//                [[NSUserDefaults standardUserDefaults]setObject:lon forKey:@"home_lng"];
//                [[NSUserDefaults standardUserDefaults]setObject:addressObj.locality forKey:@"home_address"];
                delegate.home_lat = current_location.latitude;
                delegate.home_lng = current_location.longitude;
                delegate.home_address = addressObj.locality;
 
                
                NSString * filt;
                if ([self sortFunc:[delegate.HomeSearchArray objectAtIndex:5]] == 0){
                    filt = @"nearby";
                }
                else if ([self sortFunc:[delegate.HomeSearchArray objectAtIndex:5]] == 6){
                    filt = @"recent";
                }
                else{
                    filt = [NSString stringWithFormat:@"%d",[self sortFunc:[delegate.HomeSearchArray objectAtIndex:5]]];
                }
                //    int selectedIndexValue = [self sortFunc:[delegate.HomeSearchArray objectAtIndex:5]];
                NSString * postwithin = [self postWithinFunc:[delegate.HomeSearchArray objectAtIndex:4]];
                
                NSString * distanceStr;
                if ([filt isEqualToString:@"nearby"]){
                    NSString * filtDistance;
                    filtDistance = [[self distanceFunc:[delegate.HomeSearchArray objectAtIndex:3]] stringByReplacingOccurrencesOfString:@"0-" withString:@""];
                    if ([filtDistance isEqualToString:distance_length]){
                        distanceStr = [NSString stringWithFormat:@"0-%@",distance_length];
                    }else{
                        distanceStr = [self distanceFunc:[delegate.HomeSearchArray objectAtIndex:3]];
                    }
                }else{
                    if (![[delegate.search_address uppercaseString] isEqualToString: @"WORLDWIDE"]) {
                        if ([[delegate.HomeSearchArray objectAtIndex:3]isEqualToString:@""]) {
                            //100
                            [delegate.HomeSearchArray replaceObjectAtIndex:3 withObject:[NSString stringWithFormat:@"%@",[delegate.addcategoryFilterDict objectForKey:@"distance"]]];
                            distanceStr = [self distanceFunc:[delegate.HomeSearchArray objectAtIndex:3]];
                        }else{
                            distanceStr = [self distanceFunc:[delegate.HomeSearchArray objectAtIndex:3]];
                        }
                    }else{
                        distanceStr = [self distanceFunc:[delegate.HomeSearchArray objectAtIndex:3]];
                    }
                }
                if([filt isEqualToString:@"1"]){
                    if(delegate.nearbyHomePage){
                        if(delegate.home_lat != 0.0 && delegate.home_lng != 0.0){
                            filt = @"nearby";
                            [delegate.HomeSearchtempArray replaceObjectAtIndex:5 withObject: [delegate.languageDict objectForKey:@"near_me"]];
                        }
                    }
                }
                
                //    For Reference
                //    -(void)getItems:(NSString *)api_username :(NSString *)api_password :(NSString *)type :(NSString *)price :(NSString *)search_key :(NSString *)category_id :(NSString *)user_id :(NSString *)item_id :(NSString *)seller_id :(NSString *)sorting_id :(NSString *)offset :(NSString *)limit :(NSString *)lat :(NSString *)lon :(NSString *)distance {
                
                //    [homePageArray removeAllObjects];
                NSLog(@"finduser defaultlongitude:%f",delegate.defaultlongitude);
                NSLog(@"finduser defaultlatitude:%f",delegate.defaultlatitude);
                NSString * filterDataArray;
                locationapiflag = true;
                filterDataArray = [NSString stringWithFormat:@"%@",[delegate.HomeSearchArray objectAtIndex:12]];
                [self apiCallingFunction:apiusername api_password:apipassword type:@"search" price:[delegate.HomeSearchArray objectAtIndex:9] search_key:[delegate.HomeSearchArray objectAtIndex:8] category_id:[delegate.HomeSearchArray objectAtIndex:6] subcategory_id:[delegate.HomeSearchArray objectAtIndex:7] user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] item_id:@"" seller_id:@"" sorting_id:filt offset:@"0" limit:@"20" lat:delegate.defaultlatitude lon:delegate.defaultlongitude posted_within:postwithin distance:@"15" distance_type:delegate.distancestring lang_type:[delegate languageSelected] filters:filterDataArray product_condition:[delegate.HomeSearchArray objectAtIndex:16]];
            
                

                NSString * tempLocation = @"";
                if (addressObj.subLocality!=NULL)
                {
                    NSString * temp = tempLocation;
                    if(temp.length!=0)
                    {
                        tempLocation = [NSString stringWithFormat:@"%@,%@",temp,addressObj.subLocality];
                    }
                    else
                    {
                        tempLocation = addressObj.subLocality;
                    }

                }
                if (addressObj.locality!=NULL)
                {
                    NSString * temp = tempLocation;
                    if(temp.length!=0)
                    {
                        tempLocation = [NSString stringWithFormat:@"%@,%@",temp,addressObj.locality];
                    }
                    else
                    {
                        tempLocation = addressObj.locality;
                    }
                    
                }
                if (addressObj.administrativeArea!=NULL)
                {
                    NSString * temp = tempLocation;
                    if(temp.length!=0)
                    {
                        tempLocation = [NSString stringWithFormat:@"%@,%@",temp,addressObj.administrativeArea];
                    }
                    else
                    {
                        tempLocation = addressObj.administrativeArea;
                    }

                }
                if (addressObj.country!=NULL)
                {
                    NSString * temp = tempLocation;
                    if(temp.length!=0)
                    {
                        tempLocation = [NSString stringWithFormat:@"%@,%@",temp,addressObj.country];
                    }
                    else
                    {
                        tempLocation = addressObj.country;
                    }

                }

                
                // Assuming addressObj is an instance of some class
                delegate.home_address = tempLocation;

                
                
                [homePageHeaderTable reloadData];
                NSLog(@"home_address=%@", [NSString stringWithFormat:@"%@",addressObj.lines]);
            }
        }];
        
        ///solai
//    }];
//    // Add the "OK" action to the alert controller
//    [alertController addAction:okAction];
//    // Present the alert controller
//    [self presentViewController:alertController animated:YES completion:nil];
}


-(void)configLocationManager{
    
    
    locationManager = [[CLLocationManager alloc] init];
    
    locationManager.delegate = self;
    locationManager.distanceFilter = kCLDistanceFilterNone;
    locationManager.desiredAccuracy = kCLLocationAccuracyHundredMeters;
    //getting location
    [locationManager startUpdatingLocation];
    if ([[[UIDevice currentDevice] systemVersion] floatValue] >= 8.0)
        [locationManager requestWhenInUseAuthorization];
    
    
}

// Banner display API call
-(void) advertisementBannerAPI
{
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }
    else
    {
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@finduserbanner",restSiteURL];
        NSLog(@"finduserbannerapi:%@",urlString);
        NSURL *url = [NSURL URLWithString:urlString];
       // %@&user_id=%@&user_name=
        //NSLog(@"banner url%@",url);
        NSString *userUpdate = nil;
        
     //   if((delegate.currentlatitude!=0) && (delegate.currentlongitude!=0))
       
        if((delegate.home_lng!=0) && (delegate.home_lat!=0))
        {
            /* //Sathish
            if([[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]!=NULL)
            {
                */
                userUpdate =[NSString stringWithFormat:@"%@&lat=%f&lon=%f&user_id=%@",restAuth,delegate.home_lat,delegate.home_lng,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]];
           
            /* //Sathish
            }
            else
            {

                userUpdate =[NSString stringWithFormat:@"%@&lat=%f&lon=%f&user_id=",restAuth,delegate.search_lat,delegate.search_lng];
            }
             */
        }
        else
        {
            //lat=0 longi=0

            if([[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]!=NULL)
            {
                
                //userUpdate =[NSString stringWithFormat:@"%@&lat=%s&lon=%s&user_id=%@",restAuth,"null","null",[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]];
                userUpdate =[NSString stringWithFormat:@"%@&lat=%s&lon=%s&user_id=%@",restAuth,"0","0",[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]];
                NSLog(@"finduserbannerapipram2:%@",userUpdate);
            }
            else
            {
                
                //userUpdate =[NSString stringWithFormat:@"%@&lat=%s&lon=%s&user_id=",restAuth,"null","null"];
                userUpdate =[NSString stringWithFormat:@"%@&lat=%s&lon=%s&user_id=",restAuth,"0","0"];
                NSLog(@"finduserbannerapipram3:%@",userUpdate);
            }
           
        }
        
        //NSLog(@"Banner userupdate==>%@",userUpdate);
        //create the Method "GET" or "POST"
        [urlRequest setHTTPMethod:@"POST"];
        [urlRequest setURL:url];
        //Convert the String to Data
        NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
        
        //Apply the data to the body
        [urlRequest setHTTPBody:data1];
        
        NSURLSession *session = [NSURLSession sharedSession];
        NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
            NSError *parseError = nil;
            if(data!=nil)
            {
            NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                dispatch_async(dispatch_get_main_queue(), ^{
                    
                    //NSLog(@"Banner response:%@",responseDictionary);
                   
                    
                     if([[responseDictionary objectForKey:@"banner"] isEqualToString:@"enable"]){
                        
                        delegate.bannerEnable = YES;
                        isBannerEnable = YES;
                        [homeTableview setFrame:CGRectMake(0,0,delegate.windowWidth,345)];//285
                        //NSLog(@"Banner enable");
                        @try {
                            [delegate.bannerDetailsArray removeAllObjects];
                            [delegate.bannerDetailsArray addObjectsFromArray:[responseDictionary objectForKey:@"bannerData"]];
                            
                            
                            NSLog(@"valuesssadmob123:%@",responseDictionary);
                        } @catch (NSException *exception) {
                            //NSLog(@"exception %@",exception);
                        } @finally {

                        }

                    }else if([[responseDictionary objectForKey:@"banner"] isEqualToString:@"disable"] && delegate.admobModuleFlag){
                        delegate.bannerEnable = NO;
                        isBannerEnable = NO;
                        [homeTableview setFrame:CGRectMake(0,0,delegate.windowWidth,345)];//285
                        //NSLog(@"Banner disable");
                    }else{
                            delegate.bannerEnable = NO;
                            isBannerEnable = NO;
                            [homeTableview setFrame:CGRectMake(0,40,delegate.windowWidth,90)];
                            //NSLog(@"Banner disable");
                    }
//                             [collectionView reloadData];
                             [homeTableview reloadData];
                             [self checkIfhavsData];
//                    [self stopLoading];
                });
                
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                //NSLog(@"Something went wrong");
            }
            }
        }];
        [dataTask resume];
    }
}

#pragma mark  load Data after few second

//Load Home Page Data because of GettingCurrent location need Some Time




-(void) loadDataAfterFewSecond
{
    
    [self loadingHomePageData];
    [self advertisementBannerAPI];
}

#pragma mark  Home page ParsingFunction

-(void) loadingHomePageData
{
    
    latituted = [[delegate.HomeSearchArray objectAtIndex:0] floatValue];
    delegate.langchangeFlag = NO;
    
    NSString * filt;
    if ([self sortFunc:[delegate.HomeSearchArray objectAtIndex:5]] == 0){
        filt = @"nearby";
        [delegate.HomeSearchtempArray replaceObjectAtIndex:5 withObject: [delegate.languageDict objectForKey:@"near_me"]];
    }
    else if ([self sortFunc:[delegate.HomeSearchArray objectAtIndex:5]] == 6){
        filt = @"recent";
        [delegate.HomeSearchtempArray replaceObjectAtIndex:5 withObject: [delegate.languageDict objectForKey:@"recent"]];
    }
    else{
        filt = [NSString stringWithFormat:@"%d",[self sortFunc:[delegate.HomeSearchArray objectAtIndex:5]]];
    }
    if([filt isEqualToString:@"1"]){
        if(delegate.nearbyHomePage){
            if(delegate.home_lat != 0.0 && delegate.home_lng != 0.0){
                filt = @"nearby";

                NSString *searchLocation = delegate.home_address;
                NSArray *locationComponents = [searchLocation componentsSeparatedByString:@","];
                NSString *replacementValue = nil;
                if (locationComponents.count <= 2 || locationComponents == nil) {
                        replacementValue = delegate.languageDict[@"recent"];
                } else if (locationComponents.count == 3) {
                    replacementValue = delegate.languageDict[@"near_me"];
                } else {
                    NSString *locationSort = delegate.adminDict[@"location_sort"];
                    if ([locationSort isEqualToString:@"1"]) {
                        
                        replacementValue = delegate.languageDict[@"near_me"];
                    } else if ([locationSort isEqualToString:@"2"] || [locationSort isEqualToString:@"3"]) {
                        if([[delegate.HomeSearchArray objectAtIndex:5] isEqualToString:@""]){
                            replacementValue = delegate.languageDict[@"recent"];}
                        else{
                            replacementValue = delegate.HomeSearchArray[5];
                        }
                    } else {
                        replacementValue = delegate.languageDict[@"no_recent_nearby"] ?: nil;
                        if (!replacementValue) {
                            NSLog(@"Value for key 'no_recent_nearby' is nil. Cannot update HomeSearchtempArray.");
                        }
                    }
                }
                
                if (replacementValue) {
                    delegate.HomeSearchArray[5] = replacementValue;
                }
                filt = replacementValue;

//                [delegate.HomeSearchtempArray replaceObjectAtIndex:5 withObject: [delegate.languageDict objectForKey:@"near_me"]];
            }
        }
    }
//    int selectedIndexValue = [self sortFunc:[delegate.HomeSearchArray objectAtIndex:5]];
    NSString * postwithin = [self postWithinFunc:[delegate.HomeSearchArray objectAtIndex:4]];
    
    NSString * distanceStr;
    if ([filt isEqualToString:@"nearby"]){
        NSString * filtDistance;
        filtDistance = [[self distanceFunc:[delegate.HomeSearchArray objectAtIndex:3]] stringByReplacingOccurrencesOfString:@"0-" withString:@""];
        if ([filtDistance isEqualToString:distance_length]){
            distanceStr = [NSString stringWithFormat:@"0-%@",distance_length];
        }else{
            distanceStr = [self distanceFunc:[delegate.HomeSearchArray objectAtIndex:3]];
        }
    }else{
        if (![[delegate.search_address uppercaseString] isEqualToString: @"WORLDWIDE"]) {
            if ([[delegate.HomeSearchArray objectAtIndex:3]isEqualToString:@""]) {
                //100
                if([delegate.addcategoryFilterDict objectForKey:@"distance"]==nil){
                    [delegate.HomeSearchArray replaceObjectAtIndex:3 withObject:@""];
                    
                }else{
                    [delegate.HomeSearchArray replaceObjectAtIndex:3 withObject:[NSString stringWithFormat:@"%@",[delegate.addcategoryFilterDict objectForKey:@"distance"]]];
                    
                }
                distanceStr = [self distanceFunc:[delegate.HomeSearchArray objectAtIndex:3]];
            }else{
                distanceStr = [self distanceFunc:[delegate.HomeSearchArray objectAtIndex:3]];
            }
        }else{
            distanceStr = [self distanceFunc:[delegate.HomeSearchArray objectAtIndex:3]];
        }
    }
    NSLog(@"apicallchkone");
    if([delegate.Homepageyes isEqualToString:@"Yes"]){
        NSLog(@"nounchk");
        delegate.Homepageyes = @"";
       
    }else{
        [self apiCallingFunction:apiusername api_password:apipassword type:@"search" price:[delegate.HomeSearchArray objectAtIndex:9] search_key:[delegate.HomeSearchArray objectAtIndex:8] category_id:[delegate.HomeSearchArray objectAtIndex:6] subcategory_id:[delegate.HomeSearchArray objectAtIndex:7] user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] item_id:@"" seller_id:@"" sorting_id:filt offset:@"0" limit:@"20" lat:delegate.home_lat lon:delegate.home_lng posted_within:postwithin distance:distanceStr distance_type:delegate.distancestring lang_type:[delegate languageSelected] filters:[delegate.HomeSearchArray objectAtIndex:12] product_condition:[delegate.HomeSearchArray objectAtIndex:16]];
    }
}
#pragma mark  search result page ParsingFunction
/**
 Loading search datas under this funtion
 */

-(void) searchDatasparsing
{
    
    [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
    
    //selectedIndexValue = 1 for mostRecent , 2 for most popular, 3 for high to low, 4 for low to high
    
    NSString * filt;
    if ([self sortFunc:[delegate.HomeSearchArray objectAtIndex:5]] == 0){
        filt = @"nearby";
    }
    else if ([self sortFunc:[delegate.HomeSearchArray objectAtIndex:5]] == 6){
        filt = @"recent";
    }
    else{
        filt = [NSString stringWithFormat:@"%d",[self sortFunc:[delegate.HomeSearchArray objectAtIndex:5]]];
    }
//    int selectedIndexValue = [self sortFunc:[delegate.HomeSearchArray objectAtIndex:5]];
    NSString * postwithin = [self postWithinFunc:[delegate.HomeSearchArray objectAtIndex:4]];
    
    NSString * distanceStr;
    if ([filt isEqualToString:@"nearby"]){
        NSString * filtDistance;
        filtDistance = [[self distanceFunc:[delegate.HomeSearchArray objectAtIndex:3]] stringByReplacingOccurrencesOfString:@"0-" withString:@""];
        if ([filtDistance isEqualToString:distance_length]){
            distanceStr = [NSString stringWithFormat:@"0-%@",distance_length];
        }else{
            distanceStr = [self distanceFunc:[delegate.HomeSearchArray objectAtIndex:3]];
        }
    }else{
        if (![[delegate.search_address uppercaseString] isEqualToString: @"WORLDWIDE"]) {
            if ([[delegate.HomeSearchArray objectAtIndex:3]isEqualToString:@""]) {
                //100
                [delegate.HomeSearchArray replaceObjectAtIndex:3 withObject:[NSString stringWithFormat:@"%@",[delegate.addcategoryFilterDict objectForKey:@"distance"]]];
                distanceStr = [self distanceFunc:[delegate.HomeSearchArray objectAtIndex:3]];
            }else{
                distanceStr = [self distanceFunc:[delegate.HomeSearchArray objectAtIndex:3]];
            }
        }else{
            distanceStr = [self distanceFunc:[delegate.HomeSearchArray objectAtIndex:3]];
        }
    }
    if([filt isEqualToString:@"1"]){
        if(delegate.nearbyHomePage){
            if(delegate.home_lat != 0.0 && delegate.home_lng != 0.0){
                filt = @"nearby";
            }
        }
    }
    
    //    For Reference
    //    -(void)getItems:(NSString *)api_username :(NSString *)api_password :(NSString *)type :(NSString *)price :(NSString *)search_key :(NSString *)category_id :(NSString *)user_id :(NSString *)item_id :(NSString *)seller_id :(NSString *)sorting_id :(NSString *)offset :(NSString *)limit :(NSString *)lat :(NSString *)lon :(NSString *)distance {
    
//    [homePageArray removeAllObjects];
    NSString * filterDataArray;
    filterDataArray = [NSString stringWithFormat:@"%@",[delegate.HomeSearchArray objectAtIndex:12]];
    NSLog(@"apicallchktwo");
    [self apiCallingFunction:apiusername api_password:apipassword type:@"search" price:[delegate.HomeSearchArray objectAtIndex:9] search_key:[delegate.HomeSearchArray objectAtIndex:8] category_id:[delegate.HomeSearchArray objectAtIndex:6] subcategory_id:[delegate.HomeSearchArray objectAtIndex:7] user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] item_id:@"" seller_id:@"" sorting_id:filt offset:@"0" limit:@"20" lat:delegate.home_lat lon:delegate.home_lng posted_within:postwithin distance:distanceStr distance_type:delegate.distancestring lang_type:[delegate languageSelected] filters:filterDataArray product_condition:[delegate.HomeSearchArray objectAtIndex:16]];
}
#pragma mark  pulltoRefresh and loadmore ParsingFunction

/**
 Reload functions
 */

- (void)refreshTable
{
    
    //    [delegate adminchecking];
//    [homePageArray removeAllObjects];
//    [collectionView reloadData];
//    headerview.hidden = YES;
    //selectedIndexValue = 1 for mostRecent , 2 for most popular, 3 for high to low, 4 for low to high
    
    NSString * filt;
    if ([self sortFunc:[delegate.HomeSearchArray objectAtIndex:5]] == 0){
        filt = @"nearby";
    }
    else if ([self sortFunc:[delegate.HomeSearchArray objectAtIndex:5]] == 6){
        filt = @"recent";
    }
    else{
        filt = [NSString stringWithFormat:@"%d",[self sortFunc:[delegate.HomeSearchArray objectAtIndex:5]]];
    }
    if([filt isEqualToString:@"1"]){
        if(delegate.nearbyHomePage){
            if(delegate.home_lat != 0.0 && delegate.home_lng != 0.0){
                filt = @"nearby";
            }
        }
    }
//    int selectedIndexValue = [self sortFunc:[delegate.HomeSearchArray objectAtIndex:5]];
    NSString * postwithin = [self postWithinFunc:[delegate.HomeSearchArray objectAtIndex:4]];
    NSString * distanceStr;
    if ([filt isEqualToString:@"nearby"]){
        NSString * filtDistance;
        filtDistance = [[self distanceFunc:[delegate.HomeSearchArray objectAtIndex:3]] stringByReplacingOccurrencesOfString:@"0-" withString:@""];
        if ([filtDistance isEqualToString:distance_length]){
            distanceStr = [NSString stringWithFormat:@"0-%@",distance_length];
        }else{
            distanceStr = [self distanceFunc:[delegate.HomeSearchArray objectAtIndex:3]];
        }
    }else{
        if (![[delegate.search_address uppercaseString] isEqualToString: @"WORLDWIDE"]) {
            if ([[delegate.HomeSearchArray objectAtIndex:3]isEqualToString:@""]) {
                //100
                [delegate.HomeSearchArray replaceObjectAtIndex:3 withObject:[NSString stringWithFormat:@"%@",[delegate.addcategoryFilterDict objectForKey:@"distance"]]];
                distanceStr = [self distanceFunc:[delegate.HomeSearchArray objectAtIndex:3]];
            }else{
                distanceStr = [self distanceFunc:[delegate.HomeSearchArray objectAtIndex:3]];
            }
        }else{
            distanceStr = @"15";
        }
    }
    
//    if ( locationapiflag == true); {
//
//    } else {
//
//    }

    promotionsIDs = [[NSArray alloc] init];
    NSLog(@"apicallchkthree");
    [self apiCallingFunction:apiusername api_password:apipassword type:@"search" price:[delegate.HomeSearchArray objectAtIndex:9] search_key:[delegate.HomeSearchArray objectAtIndex:8] category_id:[delegate.HomeSearchArray objectAtIndex:6] subcategory_id:[delegate.HomeSearchArray objectAtIndex:7] user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] item_id:@"" seller_id:@"" sorting_id:filt offset:@"0" limit:@"20" lat:delegate.home_lat lon:delegate.home_lng posted_within:postwithin distance:distanceStr distance_type:delegate.distancestring lang_type:[delegate languageSelected] filters:[delegate.HomeSearchArray objectAtIndex:12] product_condition:[delegate.HomeSearchArray objectAtIndex:16]];

    [homeTableview setContentOffset:CGPointZero];

}
/**
 Load more functions
 */

- (void)bottomrefreshTable:(void(^)(void))completion
{
    
    //selectedIndexValue = 1 for mostRecent , 2 for most popular, 3 for high to low, 4 for low to high, 5 for urgent
    
    //-(void)getItems:(NSString *)api_username :(NSString *)api_password :(NSString *)type :(NSString *)price :(NSString *)search_key :(NSString *)category_id :(NSString *)user_id :(NSString *)item_id :(NSString *)seller_id :(NSString *)sorting_id :(NSString *)offset :(NSString *)limit :(NSString *)lat :(NSString *)lon :(NSString *)distance {
    
    NSString * filt;
    if ([self sortFunc:[delegate.HomeSearchArray objectAtIndex:5]] == 0){
        filt = @"nearby";
    }
    else if ([self sortFunc:[delegate.HomeSearchArray objectAtIndex:5]] == 6){
        filt = @"recent";
    }
    else{
        filt = [NSString stringWithFormat:@"%d",[self sortFunc:[delegate.HomeSearchArray objectAtIndex:5]]];
    }
    if([filt isEqualToString:@"1"]){
        if(delegate.nearbyHomePage){
            if(delegate.home_lat != 0.0 && delegate.home_lng != 0.0){
                filt = @"nearby";
            }
        }
    }
//    int selectedIndexValue = [self sortFunc:[delegate.HomeSearchArray objectAtIndex:5]];
    NSString * postwithin = [self postWithinFunc:[delegate.HomeSearchArray objectAtIndex:4]];
    NSString * distanceStr;
    if ([filt isEqualToString:@"nearby"]){
        NSString * filtDistance;
        filtDistance = [[self distanceFunc:[delegate.HomeSearchArray objectAtIndex:3]] stringByReplacingOccurrencesOfString:@"0-" withString:@""];
        if ([filtDistance isEqualToString:distance_length]){
            distanceStr = [NSString stringWithFormat:@"0-%@",distance_length];
        }else{
            distanceStr = [self distanceFunc:[delegate.HomeSearchArray objectAtIndex:3]];
        }
    }else{
        if (![[delegate.search_address uppercaseString] isEqualToString: @"WORLDWIDE"]) {
            if ([[delegate.HomeSearchArray objectAtIndex:3]isEqualToString:@""]) {
                //100
                [delegate.HomeSearchArray replaceObjectAtIndex:3 withObject:[NSString stringWithFormat:@"%@",[delegate.addcategoryFilterDict objectForKey:@"distance"]]];
                distanceStr = [self distanceFunc:[delegate.HomeSearchArray objectAtIndex:3]];
            }else{
                distanceStr = [self distanceFunc:[delegate.HomeSearchArray objectAtIndex:3]];
            }
        }else{
            distanceStr = [self distanceFunc:[delegate.HomeSearchArray objectAtIndex:3]];
        }
    }
    if(!NoMoreItem)
    {
        offsetinteger = offsetinteger + 20;
        NSLog(@"apicallchkfour");
        [self apiCallingFunction:apiusername api_password:apipassword type:@"search" price:[delegate.HomeSearchArray objectAtIndex:9] search_key:[delegate.HomeSearchArray objectAtIndex:8] category_id:[delegate.HomeSearchArray objectAtIndex:6] subcategory_id:[delegate.HomeSearchArray objectAtIndex:7] user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] item_id:@"" seller_id:@"" sorting_id:filt offset:[NSString stringWithFormat:@"%d",offsetinteger] limit:@"20" lat:delegate.home_lat lon:delegate.home_lng posted_within:postwithin distance:distanceStr distance_type:delegate.distancestring lang_type:[delegate languageSelected] filters:[delegate.HomeSearchArray objectAtIndex:12] product_condition:[delegate.HomeSearchArray objectAtIndex:16]];
    }
    else
    {
        offsetinteger = 0;
        [self performSelectorInBackground:@selector(stopLoading) withObject:nil];
    }
    if(completion) {
        completion();
    }
}



#pragma mark - TableViewDelagate

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    if(tableView.tag==100)
        return 1;
    else
        return 2;
}


-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    if(tableView.tag==100)
        return 44;
    else{
        if(indexPath.section==0){
            if (delegate.bannerEnable) {
                return 260;//200
            }else if(!delegate.bannerEnable && delegate.admobModuleFlag){
                return 260;//200

                //banner disable & native ad enable
            }else{
                return 0; //0//250
            }
        }
        if(indexPath.section==1){
            return 90;
        }
//        if(indexPath.section==2)
//        {
//           return 345;
//        }
        return 70;
    }
    return 0;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    if(tableView.tag==100)
        return 1;
    else{
        if(section==0){
            if (delegate.bannerEnable) {
                return 1;
            }else if(!delegate.bannerEnable && delegate.admobModuleFlag){
                return 1;

                //banner disable & native ad enable
            }else{
                return 0;//0
            }
        }
        if(section==1){
            return 1;
        }

        return 1;
        return 1;
    }
}



- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{

    static NSString *cellIdentifier = @"cellIdentifier";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
    if (cell == nil)
    {
        cell = [[[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault
                                       reuseIdentifier:cellIdentifier] autorelease];
    }
    [[cell.contentView subviews] makeObjectsPerformSelector:@selector(removeFromSuperview)];
    [cell setSelectionStyle:UITableViewCellSelectionStyleNone];
    //To show current Location
    @try {
        
        if(tableView.tag==100){
            headerview = [[[UIView alloc] init] autorelease];
            // delegate.bannerEnable = NO;
            [headerview setFrame:CGRectMake(2,7,delegate.windowWidth-110,30)];
            [headerview setBackgroundColor:BackGroundColor];
            headerview.layer.cornerRadius=15;
            headerview.layer.masksToBounds=YES;
            headerview.layer.shadowColor = appblackcolor.CGColor;
            headerview.layer.shadowOffset = CGSizeMake(0.0, 0.0);
            headerview.layer.shadowRadius = 1.0;
            headerview.layer.shadowOpacity = 0.5;
//            headerview.alpha = 0.9;
            headerview.layer.masksToBounds = NO;
            headerview.userInteractionEnabled = YES;
            [cell.contentView addSubview:headerview];
            
            
            UIImageView * Locationimg = [[[UIImageView alloc]init]autorelease];
            [Locationimg setImage:[UIImage imageNamed:@"locationGreens.png"]];
            [Locationimg setContentMode:UIViewContentModeScaleAspectFit];
            [headerview addSubview:Locationimg];
            //    Locationimg.image = [Locationimg.image imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
            //    [Locationimg setTintColor:AppThemeColor];
            
            UILabel * headerTextLbl = [[[UILabel alloc]init]autorelease];
            [headerTextLbl setTextColor:headercolor];
//            [headerTextLbl setBackgroundColor:clearcolor];
            [headerTextLbl setTextAlignment:NSTextAlignmentLeft];
            [headerTextLbl setFont:[UIFont fontWithName:appFontRegular size:14]];
//            [headerTextLbl setBackgroundColor:[UIColor whiteColor]];
            [headerTextLbl setFrame:CGRectMake(32,0,headerview.frame.size.width-32-25,30)];
            [Locationimg setFrame:CGRectMake(10,3,15,24)];
            
            //NSLog(@"delegate.HomeSearchArray1 %@",delegate.HomeSearchArray);
            [headerTextLbl setText:[NSString stringWithFormat:@"%@",delegate.home_address]];
            NSLog(@"home_address123456=%@",headerTextLbl.text );
            
//            headerTextLbl.layer.cornerRadius=17;
            headerTextLbl.layer.masksToBounds=YES;
            
            [headerview addSubview:headerTextLbl];
            
            UIImageView * DropDownLbl = [[[UIImageView alloc]init]autorelease];
            [DropDownLbl setImage:[UIImage imageNamed:@"dropDownImg.png"]];
            [DropDownLbl setContentMode:UIViewContentModeScaleAspectFit];
            [DropDownLbl setFrame:CGRectMake(headerview.frame.size.width-25,5,15,20)];
            [headerview addSubview:DropDownLbl];
            
            if ([[delegate.search_address uppercaseString] isEqualToString: [[delegate.languageDict valueForKey:@"WorldWide"]uppercaseString]] || [[delegate.search_address uppercaseString] isEqualToString: @"WORLDWIDE"])
            {
//                [headerTextLbl setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:delegate.search_address]]];
//                [headerview setFrame:CGRectMake(34,5,140,34)];
//                [headerTextLbl setFrame:CGRectMake(32,2,81,32)];
//                [Locationimg setFrame:CGRectMake(10,5,15,24)];
//                [DropDownLbl setFrame:CGRectMake(115,5,15,24)];
                if ([filterArray count] == 0) {
                    filterAppliedDot.hidden = true;
                }
            }else{
                filterAppliedDot.hidden = false;
            
            }
            
            UIButton * filtermapBtn = [[UIButton alloc] init];
            filtermapBtn.layer.cornerRadius=17;
            filtermapBtn.layer.masksToBounds=YES;
            [filtermapBtn addTarget:self action:@selector(mapviewredirect) forControlEvents:UIControlEventTouchUpInside];
            [cell.contentView addSubview:filtermapBtn];
            
            
            if([delegate.languageSelected isEqualToString:@"Arabic"]){
                [Locationimg setFrame:CGRectMake(175,5,15,24)];
                [DropDownLbl setFrame:CGRectMake(10,5,15,24)];
                [headerTextLbl setTextAlignment:NSTextAlignmentRight];
                if ([[delegate.search_address uppercaseString] isEqualToString: [[delegate.languageDict valueForKey:@"WorldWide"]uppercaseString]] || [[delegate.search_address uppercaseString] isEqualToString: @"WORLDWIDE"])
                {
                    [Locationimg setFrame:CGRectMake(120,5,15,24)];
                }
            }else{
                // [Locationimg setFrame:CGRectMake(10,5,15,24)];
                // [DropDownLbl setFrame:CGRectMake(170,8,15,20)];
            }
            [filtermapBtn setFrame:CGRectMake(0,5,headerview.frame.size.width,34)];
        }
        else{
            
        //Banner SlideShow
            
                if(indexPath.section==0){
                    
                    if(delegate.bannerEnable){
                    bannerScrollView = [UIScrollView new];
                    [bannerScrollView setBackgroundColor:whitecolor];
                    [bannerScrollView setFrame:CGRectMake(0,0,delegate.windowWidth, 250)];//height 200
                    bannerScrollView.tag = 2000;
                    [bannerScrollView setPagingEnabled:YES];
                    bannerScrollView.showsVerticalScrollIndicator = NO;
                    bannerScrollView.showsHorizontalScrollIndicator = YES;
                    [bannerScrollView setBounces:NO];
                    bannerScrollView.delegate = self;
                    [bannerScrollView setContentSize:CGSizeMake([delegate.bannerDetailsArray count]*delegate.windowWidth, 0)];
     
                    pageIndicator = [[FlexiblePageControl alloc] initWithFrame:CGRectMake(20, 220, delegate.windowWidth-40, 30)];
                    pageIndicator.numberOfPages = [delegate.bannerDetailsArray count];
                    pageIndicator.pageIndicatorTintColor = whitecolor;
                    pageIndicator.currentPageIndicatorTintColor = AppThemeColor;

                    for(int i=0;i<[delegate.bannerDetailsArray count];i++)
                    {
                        UIImageView * imageView = [UIImageView new];
                        [imageView setFrame:CGRectMake(i*delegate.windowWidth,0,delegate.windowWidth,250)];//200
                        [imageView sd_setImageWithURL:[NSURL URLWithString:[[delegate.bannerDetailsArray objectAtIndex:i]objectForKey:@"bannerImage"]]];
//                        [imageView setContentMode:UIViewContentModeScaleAspectFill];
                        [imageView setContentMode:UIViewContentModeScaleToFill];
                        [imageView.layer setMasksToBounds:YES];
                        [imageView setUserInteractionEnabled:YES];
                        [imageView setTag:i];
                        [bannerScrollView addSubview:imageView];
                        
                        UITapGestureRecognizer *singleTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(bannerGestureTapped:)];
                        [imageView addGestureRecognizer:singleTap];
                        
                        [bannerScrollView setContentOffset:CGPointMake(0, 0)];
                    }
              
                 
                    if(delegate.isCalledFlag == NO){
                        delegate.isCalledFlag = YES;
                        [NSTimer scheduledTimerWithTimeInterval:3.0
                                                         target:self
                                                       selector:@selector(advanceSlide)
                                                       userInfo:nil
                                                        repeats:YES];
                        
                    }
                    
                    [cell.contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, 250)];//200
                    [cell.contentView addSubview:bannerScrollView];
                    [cell.contentView addSubview:pageIndicator];
                    [cell.contentView bringSubviewToFront:pageIndicator];
                    }
                    else if(!delegate.bannerEnable && delegate.admobModuleFlag){
                        UIView * bannerView = [[UIView alloc] init];

                        [bannerView setBackgroundColor:[UIColor whiteColor]];
                        [bannerView setFrame:CGRectMake(15, 2, delegate.windowWidth-30, 248)];
                        [bannerView.layer setCornerRadius:5];
                        [bannerView.layer setMasksToBounds:YES];



                       [self.nativeAdView1 removeFromSuperview];

                        GADVideoOptions *videoOptions = [[GADVideoOptions alloc] init];
                        self.adLoader = [[GADAdLoader alloc] initWithAdUnitID:[delegate.adminDict objectForKey:@"admob_native_id_ios"]
                                                           rootViewController:self
                                                                      adTypes:@[ GADAdLoaderAdTypeNative ]
                                                                      options:@[ videoOptions ]];
                        self.adLoader.delegate = self;
                        [self.adLoader loadRequest:[GADRequest request]];

                        [bannerView addSubview:self.nativeAdView1];
                        
                        [cell.contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, 250)];
                        [cell.contentView addSubview:bannerView];

                        
                    }
                }else if(indexPath.section==1){
    //All Categories
                    categoryScrollView = [UIScrollView new];
                    [categoryScrollView setBackgroundColor:whitecolor];
                    [categoryScrollView setContentSize:CGSizeMake([[delegate.getcategoryDict objectForKey:@"category"]count]*81, 0)];                categoryScrollView.userInteractionEnabled = YES;
                    [categoryScrollView setScrollEnabled:YES];
                    [categoryScrollView setShowsVerticalScrollIndicator:NO];
                    categoryScrollView.showsHorizontalScrollIndicator=NO;
                    [cell.contentView addSubview:categoryScrollView];
                    [categoryScrollView setFrame:CGRectMake(0,0,delegate.windowWidth, 83)];
                    
                    for(int i=0;i<[[delegate.getcategoryDict objectForKey:@"category"]count];i++)
                    {
                        UIImageView * imageView = [UIImageView new];
                        [imageView setFrame:CGRectMake((i*80)+20,5,40,40)];
                        NSString *cat_imgstr = [NSString stringWithFormat:@"%@",[[[delegate.getcategoryDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"category_img"]];
                        cat_imgstr = [cat_imgstr stringByReplacingOccurrencesOfString:@"resized/40" withString:@"resized/200"];
                        [imageView sd_setImageWithURL:[NSURL URLWithString:cat_imgstr]placeholderImage:[UIImage imageNamed:@"applogo.png"]];
//                        imageView.layer.cornerRadius = 20;
                        imageView.layer.masksToBounds=YES;
                        [imageView setContentMode:UIViewContentModeScaleAspectFit];
                        [imageView setUserInteractionEnabled:YES];
                        [imageView setTag:i];
                        [categoryScrollView addSubview:imageView];
                        
                        UILabel * contentLable = [[[UILabel alloc]init]autorelease];
                        [contentLable setFrame:CGRectMake((i*80),imageView.frame.origin.y+imageView.frame.size.height-5,80,50)];
                        [contentLable setBackgroundColor:[UIColor clearColor]];
                        [contentLable setFont:[UIFont fontWithName:appFontRegular size:14]];
                        [contentLable setText:[[[delegate.getcategoryDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"category_name"]];
                        [contentLable setTextColor:headercolor];
                        [contentLable setTextAlignment:NSTextAlignmentCenter];
                        [categoryScrollView addSubview:contentLable];
                        [contentLable setNumberOfLines:2];
                        [contentLable setLineBreakMode:NSLineBreakByWordWrapping];
                        UITapGestureRecognizer *imageTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(gotocategorypage:)];
                        [imageView addGestureRecognizer:imageTap];
                    }
                    
                }
            
//            else if(indexPath.section==2)
//            {
//              //  [bannerMainView setHidden:NO];
//                bannerMainView = [[[UIView alloc] init] autorelease];
//                if (is_iPhoneX){
//                    [bannerMainView setFrame:CGRectMake(0, 0, delegate.windowWidth, 250)];
//                }else{
//                    [bannerMainView setFrame:CGRectMake(0, 0, delegate.windowWidth, 250)];
//                }
//                [bannerMainView setBackgroundColor:whitecolor];
//                [cell.contentView addSubview:bannerMainView];
//                CGFloat width = delegate.windowWidth;
//                _bannerView1 = [[GADBannerView alloc]initWithFrame:CGRectMake(0, 0, width, 250)];
//              //  NSString *admob = @"ca-app-pub-3940256099942544/6300978111";
//                NSString *admob = delegate.mobileAdID;
//                //NSLog(@"valuesssadmob:%@",admob);
//
//                self.bannerView1.adUnitID = admob;//adsenseKey;
//                _bannerView1.rootViewController = self;
//                self.bannerView1.delegate = self;
//                [bannerMainView addSubview:_bannerView1];
//                [_bannerView1 loadRequest:[GADRequest request]];
//            }
                
        }
    } @catch (NSException *exception) {
        //NSLog(@"Exception in cell%@",exception);
    } @finally {
        
    }
    
    [cell setBackgroundColor:[UIColor clearColor]];
    return cell;
}


#pragma mark TableViewDataSource
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    
}
-(void) reloadHeaderTabel
{
    
    [homePageHeaderTable reloadData];
}
#pragma mark  Redirect to

-(void) mapviewredirect{
    
  /*  if(delegate.googlemapFlag)
    {
    CLAuthorizationStatus status = [CLLocationManager authorizationStatus];
    // If the status is denied or only granted for when in use, display an alert
    if ( status == kCLAuthorizationStatusDenied) {
        NSString *title;
        title = [delegate.languageDict valueForKey:@"alert"];
        NSString *message = [delegate.languageDict valueForKey:@"location_permission"];
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:title
                                     message:message
                                     preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:@"Settings"
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
                                        [[UIApplication sharedApplication] openURL:[NSURL  URLWithString:UIApplicationOpenSettingsURLString] options:@{} completionHandler:nil];
                                        
                                    }];
        [alert addAction:yesButton];
        
        UIAlertAction* noButton = [UIAlertAction
                                   actionWithTitle:[delegate.languageDict objectForKey:@"cancel"]
                                   style:UIAlertActionStyleDefault
                                   handler:^(UIAlertAction * action) {
                                       //Handle no, thanks button
                                   }];
        [alert addAction:noButton];
        
        [self.navigationController presentViewController:alert animated:true completion:nil];
        
    }else{
    delegate.advancesearchFlag = YES;
    delegate.FilterFromFlag=@"Home";
    PickLocation * pageObj = [[PickLocation alloc]initWithNibName:@"PickLocation" bundle:nil];
        pageObj.homepageFlag = YES;
    pageObj.view_from = @"search_home";
    pageObj.delegate = self;
    [self.navigationController pushViewController:pageObj animated:YES];
    [pageObj release];
    }
    }
    else{
        delegate.advancesearchFlag = YES;
        delegate.FilterFromFlag=@"Home";
        PickLocation * pageObj = [[PickLocation alloc]initWithNibName:@"PickLocation" bundle:nil];
        pageObj.homepageFlag = YES;
        pageObj.view_from = @"search_home";
        pageObj.delegate = self;
        [self.navigationController pushViewController:pageObj animated:YES];
        [pageObj release];
    }*/
//    [locImgView setEnabled:NO];
    delegate.advancesearchFlag = YES;
    delegate.FilterFromFlag=@"Home";
    PickLocation * pageObj = [[PickLocation alloc]initWithNibName:@"PickLocation" bundle:nil];
    pageObj.homepageFlag = YES;
    pageObj.view_from = @"search_home";
    pageObj.delegate = self;
    
    
//    LocationPickerViewController * locationpageObj = [[LocationPickerViewController alloc]initWithNibName:@"LocationPickerViewController" bundle:nil];
    [self.navigationController pushViewController:pageObj animated:YES];
    [pageObj release];
}

- (void)dismissWithLocation:(NSString *)address lat:(CGFloat)lat lng:(CGFloat)lng{
    [homePageHeaderTable reloadData];
}

- (CGFloat)imageWithImage:(CGFloat)width maxHeight:(CGFloat)height {
    
    CGFloat oldWidth = 1200;
    CGFloat oldHeight = 500;
    
    CGFloat scaleFactor = (oldWidth > oldHeight) ? width / oldWidth : height / oldHeight;
    
    CGFloat newHeight = oldHeight * scaleFactor;
//    CGFloat newWidth = oldWidth * scaleFactor;
    //    CGSize newSize = CGSizeMake(newWidth, newHeight);
    
    
    return newHeight;
}


#pragma mark - UICollectionViewDefinition

- (UICollectionView *)collectionView {
    
    /** Definition for CollectionView  **/
    NSLog(@"Definition for CollectionView");
    
    if (!collectionView) {
        NSLog(@"Definition for CollectionView in");

        layout = [[CHTCollectionViewWaterfallLayout alloc] init];
        layout.sectionInset = UIEdgeInsetsMake(10,10, 10,10);
        layout.minimumColumnSpacing = 5;//10
        layout.minimumInteritemSpacing = 5;//10
        
        // delegate.bannerEnable = NO;
         
        if(delegate.bannerEnable)
        {
           layout.headerHeight = 345;//285

           // [self layoutHeaderHeight];
        } else if(!delegate.bannerEnable && delegate.admobModuleFlag){
            layout.headerHeight = 345; //85//285

        }
        else
        {
            layout.headerHeight = 85; //85//285//285+50
           // [self layoutHeaderHeight];
        }
        loadingErrorViewBG.frame = CGRectMake(0, 345, delegate.windowWidth, delegate.windowHeight-345-140);

        [self noItemFindFunction];
        
        collectionView = [[UICollectionView alloc] initWithFrame:self.view.bounds collectionViewLayout:layout];
        [collectionView addSubview:loadingErrorViewBG];
        collectionView.dataSource = self;
        collectionView.delegate = self;
        collectionView.frame = CGRectMake(0, 0, delegate.windowWidth-0, delegate.windowHeight-120);
        
        collectionView.backgroundColor = [UIColor clearColor];
        [collectionView registerClass:[CHTCollectionViewWaterfallCell class]
           forCellWithReuseIdentifier:CELL_IDENTIFIER];
        [collectionView registerClass:[CHTCollectionViewWaterfallCell class] forCellWithReuseIdentifier:CELL_IDENTIFIERR];
        [collectionView registerClass:[CHTCollectionViewWaterfallHeader class]
           forSupplementaryViewOfKind:CHTCollectionElementKindSectionHeader
                  withReuseIdentifier:HEADER_IDENTIFIER];
    }
    return collectionView;
}


- (NSArray *)cellSizes {
    
    /** Here we mentioned the code for size of collection view cells  **/
    _cellSizes = [NSMutableArray array];
  //  [self configHomePageAd];
    if ([homePageArray count] != 0 )
    {
        _cellSizes = [NSMutableArray array];
        [_cellSizes removeAllObjects];
       
        for (NSInteger i = 0; i < [homePageArray count]; i++)
        {
//            if ([[homePageArray objectAtIndex:i]isKindOfClass:[NSString class]])
//            {
//                //NSLog(@"------------------>>>>>>>>>>>> %@ aadaaa",[homePageArray objectAtIndex:i]);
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


-(void)configHomePageAd{
    //Banner view
//    [bannerMainView setBackgroundColor:redcolor];
    [bannerMainView setHidden:NO];
    bannerMainView = [[[UIView alloc] init] autorelease];
    if (is_iPhoneX){
        [bannerMainView setFrame:CGRectMake(0,  0, delegate.windowWidth, 250)];
    }else{
        [bannerMainView setFrame:CGRectMake(0, 0, delegate.windowWidth, 250)];
    }
    [bannerMainView setBackgroundColor:whitecolor];
    [self.view addSubview:bannerMainView];
    CGFloat width = delegate.windowWidth;
    _bannerView1 = [[GADBannerView alloc]initWithFrame:CGRectMake(0, 0, width, 250)];
  //  NSString *admob = @"ca-app-pub-3940256099942544/6300978111";
    NSString *admob = delegate.mobileAdID;
    //NSLog(@"valuesssadmob:%@",admob);
  
    self.bannerView1.adUnitID = admob;//adsenseKey;
    _bannerView1.rootViewController = self;
    self.bannerView1.delegate = self;
    [bannerMainView addSubview:_bannerView1];
    [_bannerView1 loadRequest:[GADRequest request]];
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

#pragma mark  Life Cycle

/*

- (void)willAnimateRotationToInterfaceOrientation:(UIInterfaceOrientation)toInterfaceOrientation duration:(NSTimeInterval)duration {
    
    [super willAnimateRotationToInterfaceOrientation:toInterfaceOrientation duration:duration];
    [self updateLayoutForOrientation:toInterfaceOrientation];
}

- (void)updateLayoutForOrientation:(UIInterfaceOrientation)orientation {
    
    CHTCollectionViewWaterfallLayout *layout =
    (CHTCollectionViewWaterfallLayout *)self.collectionView.collectionViewLayout;
    layout.columnCount = UIInterfaceOrientationIsPortrait(orientation) ? 2 : 3;
}
*/
#pragma mark  UICollectionViewDataSource

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    
    //Add
    if(homePageArray.count>0){
        //add
        if(delegate.admobModuleFlag){

        int division = 1 ;
        if((filterArray.count)>0) {
            division = 8;
        }
        else {
            division = 8;
        }
        if(homePageArray.count>7){
            int noOfSection = (int)[homePageArray count]/division;
            int modVal = (int)[homePageArray count] % division;
            int totalSection = 0;
            if(modVal==0){
                totalSection =  noOfSection+1;
            }else{
                totalSection = noOfSection+1;
            }
            
                if(totalSection-1 == section){ // last section
                    if(modVal==0){
                        return 0;
                    }
                    return modVal;
                }else{
                    return division;
                }
        }
        }
    
        else{
            return [homePageArray count];
        }
}
    
    return [homePageArray count];
}


- (NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView {
    
    //Add
    {
        if(homePageArray.count>0){
            //add
            if(delegate.admobModuleFlag){

            int division = 1;
            if(filterArray.count>0) {
                division = 8;
            
            }
            else {
                division = 8;
            }
            if(homePageArray.count>7){
                int noOfSection = (int)[homePageArray count]/division;
                int modVal = (int)[homePageArray count] % division;
                    if(modVal==0){
                        return noOfSection+1;//adding +1
                    }else{
                        return noOfSection+1;
                    }
            }else{
                return 1;
            }
            }
        
        
        return 1;
        }
    }
    return 1;
}

-(NSInteger)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout columnCountForSection:(NSInteger)section
{
//    if (section==1)
//    {
//        return 1;
//
//    }
//    else
//    {
        return 2;
   // }
}
- (UICollectionViewCell *)collectionView1:(UICollectionView *)loccollectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    CHTCollectionViewWaterfallCell *cell = (CHTCollectionViewWaterfallCell *)[loccollectionView dequeueReusableCellWithReuseIdentifier:CELL_IDENTIFIER forIndexPath:indexPath];
    
    @try {
        int indexpathrow = (int)indexPath.row;
        
        if (delegate.admobModuleFlag) {
            int division = (filterArray.count > 0) ? 8 : 8;
            int noOfSection = (int)[homePageArray count] / division;
            int modVal = (int)[homePageArray count] % division;
            int totalSection = (modVal == 0) ? noOfSection + 1 : noOfSection + 1;
            
            if (homePageArray.count > 7) {
                if (totalSection - 1 == indexPath.section) {
                    indexpathrow = (int)indexPath.section * division + (int)indexPath.row;
                } else {
                    indexpathrow = (int)indexPath.section * division + (int)indexPath.row;
                }
            } else {
                indexpathrow = (int)indexPath.row;
            }
        }
        
        [cell.bannerView setHidden:YES];
        UITapGestureRecognizer *singleTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(itemgestureAction:)];
        [cell addGestureRecognizer:singleTap];
        cell.tag = indexpathrow + 10000;
        if ([[[homePageArray objectAtIndex:indexpathrow] objectForKey:@"photos"] count] != 0) {
            NSString *imageURL = [[[[homePageArray objectAtIndex:indexpathrow] objectForKey:@"photos"] objectAtIndex:0] objectForKey:@"item_url_main_350"];
            [cell.ItemImage sd_setImageWithURL:[NSURL URLWithString:imageURL]];
        } else {
            [cell.ItemImage setImage:[UIImage imageNamed:@"applogo.png"]];
        }
        NSString *postedTime = [[homePageArray objectAtIndex:indexPath.row] objectForKey:@"hide_date"];
        cell.PostedTime.hidden = [postedTime isEqualToString:@"true"];
        
        if (delegate.posted_time_enable) {
            [cell.PostedTime setText:[[homePageArray objectAtIndex:indexpathrow] objectForKey:@"posted_time"]];
        } else {
            [cell.PostedTime setText:@""];
        }
//        
        NSString *itemStatus = [[homePageArray objectAtIndex:indexpathrow] objectForKey:@"item_status"];
        NSString *promotionType = [[homePageArray objectAtIndex:indexpathrow] objectForKey:@"promotion_type"];
        
        if ([itemStatus isEqualToString:@"onsale"]) {
            if (![promotionType isEqualToString:@"Normal"] && delegate.promotionModuleFlag) {
                [cell.productType setText:[delegate.languageDict objectForKey:promotionType]];
                [cell.productType setBackgroundColor:[promotionType isEqualToString:@"Urgent"] ? redcolor : ([promotionType isEqualToString:@"Ad"] ? NameColor : graycolor)];
            } else {
                [cell.productType setText:@""];
                [cell.productType setBackgroundColor:clearcolor];
            }
        } else if ([itemStatus isEqualToString:@"sold"]) {
            [cell.productType setText:[delegate.languageDict objectForKey:@"sold"]];
            [cell.productType setBackgroundColor:soldOutColor];
        } else if ([itemStatus isEqualToString:@"Expired"]) {
            [cell.productType setText:[delegate.languageDict objectForKey:@"expired"]];
            [cell.productType setBackgroundColor:[UIColor blackColor]];
        }
//        
        NSString *currencyFormat = [NSString stringWithFormat:@"%@ ", [[[homePageArray objectAtIndex:indexpathrow] objectForKey:@"currency_code"] componentsSeparatedByString:@"-"][0]];
        float priceValue = [[[homePageArray objectAtIndex:indexpathrow] objectForKey:@"price"] floatValue];
        
        if (priceValue != 0) {
            [cell.priceLbl setText:[NSString stringWithFormat:@"%@%@", currencyFormat, [delegate currency_separation:[[homePageArray objectAtIndex:indexpathrow] objectForKey:@"price"] :@"editing"]]];
            [cell.priceLbl setTextColor:headercolor];
        } else {
            [cell.priceLbl setText:[delegate.languageDict objectForKey:@"giving_away"]];
            [cell.priceLbl setTextColor:JoysaleColor];
        }
//        
//        NSString *itemTitle = [[homePageArray objectAtIndex:indexpathrow] objectForKey:@"item_title"];
//        NSMutableAttributedString *titleAttributedString = [[NSMutableAttributedString alloc] initWithData:[itemTitle dataUsingEncoding:NSUnicodeStringEncoding] options:@{NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType} documentAttributes:nil error:nil];
//        NSMutableParagraphStyle *style = [[NSMutableParagraphStyle alloc] init];
//        [style setLineSpacing:1];
//        [titleAttributedString addAttributes:@{NSFontAttributeName: [UIFont fontWithName:appFontRegular size:12], NSParagraphStyleAttributeName: style} range:NSMakeRange(0, titleAttributedString.string.length)];
//        
        [cell.productTitleLbl setNumberOfLines:2];
        [cell.productTitleLbl setLineBreakMode:NSLineBreakByWordWrapping];
//        [cell.productTitleLbl setAttributedText:titleAttributedString];
        
        NSString *userID = [[NSUserDefaults standardUserDefaults] objectForKey:@"USERID"];
        NSString *sellerID = [[homePageArray objectAtIndex:indexpathrow] objectForKey:@"seller_id"];
        
        if (![userID isEqualToString:sellerID]) {
            [cell.likeButton setHidden:NO];
            [cell.likeButton setImage:[UIImage imageNamed:@"unlike.png"] forState:UIControlStateNormal];
        } else {
            [cell.likeButton setHidden:YES];
        }
        
        NSString *likedStatus = [[homePageArray objectAtIndex:indexpathrow] objectForKey:@"liked"];
        [cell.likeButton setImage:[UIImage imageNamed:[likedStatus isEqualToString:@"yes"] ? @"like.png" : @"unlike.png"] forState:UIControlStateNormal];
        [cell.likeButton.imageView setContentMode:UIViewContentModeScaleAspectFit];
        [cell.likeButton setTag:indexpathrow];
        [cell.likeButton addTarget:self action:@selector(likeButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
        
        [cell.bannerView setFrame:CGRectMake(0, 0, cell.frame.size.width, cell.frame.size.height)];
        [cell.bannerView setBackgroundColor:whitecolor];
        [[cell.bannerView subviews] makeObjectsPerformSelector:@selector(removeFromSuperview)];
        [_bannerViewcell setFrame:CGRectMake(0, 0, cell.frame.size.width, cell.frame.size.height)];
        [cell.bannerView addSubview:_bannerViewcell];
        
        return cell;
    }
    @catch (NSException *exception) {}
    @finally {}
    
    return cell;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)loccollectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    
    CHTCollectionViewWaterfallCell *cell =
    (CHTCollectionViewWaterfallCell *)[loccollectionView dequeueReusableCellWithReuseIdentifier:CELL_IDENTIFIER                                                                                   forIndexPath:indexPath];
    
    
    
    @try {
        // if (indexPath.section==0||indexPath.section==2){
        
        
        // if([homePageArray count]!=0  ){
        
        
        //            int indexpathrow = 0;
        
        int indexpathrow = (int)indexPath.row;
        //
        //
        //            else
        //            {
        //                indexpathrow = (int)indexPath.row+4;
        //
        //            }
        //Add
        if(delegate.admobModuleFlag){
            
            int division = 1;
            if(filterArray.count>0) {
                division = 8;
                
            }
            else {
                division = 8;
            }
            
            int noOfSection = (int)[homePageArray count]/division;
            int modVal = (int)[homePageArray count] % division;
            int totalSection = 0;
            if(modVal==0){
                totalSection =  noOfSection+1;
            }else{
                totalSection = noOfSection+1;
            }
            if(homePageArray.count >7){
                if(totalSection-1 == indexPath.section){ // last section
                    if(modVal==0){
                        
                    }
                    indexpathrow = (int)indexPath.section * division + (int) indexPath.row;
                    
                    //                return modVal;
                }else{
                    //                return 8;
                    indexpathrow = (int)indexPath.section * division + (int)indexPath.row;
                }
            }
            else{
                indexpathrow= (int)indexPath.row;
            }
        }
        
        
        [cell.bannerView setHidden:YES];
        UITapGestureRecognizer *singleTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(itemgestureAction:)];
        [cell addGestureRecognizer:singleTap];
        
        
        cell.tag=indexpathrow+10000;
        
        
        if ([[[homePageArray objectAtIndex:indexpathrow]objectForKey:@"photos"]count]!=0)
        {
            [cell.ItemImage sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[[[homePageArray objectAtIndex:indexpathrow]objectForKey:@"photos"]objectAtIndex:0] objectForKey:@"item_url_main_350"]]]];
        }else{
            [cell.ItemImage setImage:[UIImage imageNamed:@"applogo.png"]];
            
        }
//        double unixTimeStamp =[[[homePageArray objectAtIndex:indexpathrow]objectForKey:@"posted_time"] doubleValue];
//        NSTimeInterval timeInterval=unixTimeStamp;
//        NSDate *date = [NSDate dateWithTimeIntervalSince1970:timeInterval];
//        NSString *dateString=[dateFormatter stringFromDate:date];
//        [cell.PostedTime setText:[NSDate dateDiff:dateString]];
        NSString *postedTime = [[homePageArray objectAtIndex:indexPath.row] objectForKey:@"hide_date"];
        NSLog(@"hide_date1 value: %@", postedTime);
        if ([postedTime isEqualToString:@"true"]) {
            NSLog(@"hide_date is true");
            cell.PostedTime.hidden = YES;
        }else{
            cell.PostedTime.hidden = NO;
        }
        if (delegate.posted_time_enable){
            [cell.PostedTime setText:[NSString stringWithFormat:@"%@", [[homePageArray objectAtIndex:indexpathrow]objectForKey:@"posted_time"]]];
        }else{
            [cell.PostedTime setText:@""];
        }

        
        // [cell.PostedTime setText:[NSString stringWithFormat:@"%@",[[[homePageArray objectAtIndex:indexpathrow]objectForKey:@"posted_time"] uppercaseString]]];
        if([[NSString stringWithFormat:@"%@",[[homePageArray objectAtIndex:indexpathrow]objectForKey:@"item_status"]] isEqualToString:@"onsale"])
        {
            
            if(![[NSString stringWithFormat:@"%@",[[homePageArray objectAtIndex:indexpathrow]objectForKey:@"promotion_type"]] isEqualToString:@"Normal"]&&delegate.promotionModuleFlag)
            {
                
                [cell.productType setText:[NSString stringWithFormat:@"%@",[[homePageArray objectAtIndex:indexpathrow]objectForKey:@"promotion_type"]]];
                
                if([[NSString stringWithFormat:@"\n%@",[[homePageArray objectAtIndex:indexpathrow]objectForKey:@"promotion_type"]] isEqualToString:@"\nUrgent"])
                {
                    [cell.productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"urgent"]]];
                    
                    [cell.productType setBackgroundColor:redcolor];
                }
                else if([[NSString stringWithFormat:@"\n%@",[[homePageArray objectAtIndex:indexpathrow]objectForKey:@"promotion_type"]] isEqualToString:@"\nAd"]){
                    
                    [cell.productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"ad"]]];
                    
                    [cell.productType setBackgroundColor:NameColor];
                }
                //expired display
                else if([[NSString stringWithFormat:@"\n%@",[[homePageArray objectAtIndex:indexpathrow]objectForKey:@"item_status"]] isEqualToString:@"\nonsale"]){
                    
                    [cell.productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"onsale"]]];
                    
                    [cell.productType setBackgroundColor:graycolor];
                    
                }
            }else{
                [cell.productType setText:@""];
                [cell.productType setBackgroundColor:clearcolor];
            }
            
        }
        
        else if([[NSString stringWithFormat:@"%@",[[homePageArray objectAtIndex:indexpathrow]objectForKey:@"item_status"]] isEqualToString:@"sold"])
        {
            [cell.productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"sold"]]];
            [cell.productType setBackgroundColor:soldOutColor];
        }
        
        else if([[NSString stringWithFormat:@"%@",[[homePageArray objectAtIndex:indexpathrow]objectForKey:@"item_status"]] isEqualToString:@"Expired"])
        {
            [cell.productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"expired"]]];
            [cell.productType setBackgroundColor:[UIColor blackColor]];
        }
        
        
        NSArray * currency =[[[homePageArray objectAtIndex:indexpathrow]objectForKey:@"currency_code"] componentsSeparatedByString:@"-"];
        NSString * currencyformat = [NSString stringWithFormat:@"%@ ",[currency objectAtIndex:0]];
        
        if([[[homePageArray objectAtIndex:indexpathrow]objectForKey:@"price"]floatValue]!=0)
        {
            BOOL formatFlag;
            formatFlag = false;
            NSString *price = [NSString stringWithFormat:@"%@",[[homePageArray objectAtIndex:indexpathrow]objectForKey:@"price"]];
            NSUInteger characterCount = [price length];
            NSNumberFormatter *formatter = [[NSNumberFormatter new] autorelease];
            [formatter setNumberStyle:NSNumberFormatterDecimalStyle];
            // this line is important!
            
            [cell.priceLbl setText:[NSString stringWithFormat:@"%@%@",currencyformat,[[homePageArray objectAtIndex:indexpathrow]objectForKey:@"price"]]];
            
            
            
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
                    //NSLog(@"4 digit = %@",formatted);
                }else if (characterCount ==5){
                    [formatted insertString:@"," atIndex:2];
                    //NSLog(@"5 digit = %@",formatted);
                }else if (characterCount ==6){
                    [formatted insertString:@"," atIndex:1];
                    [formatted insertString:@"," atIndex:4];
                    //NSLog(@"6 digit = %@",formatted);
                }else if (characterCount ==7){
                    [formatted insertString:@"," atIndex:2];
                    [formatted insertString:@"," atIndex:5];
                    //NSLog(@"7 digit = %@",formatted);
                    
                }else if (characterCount ==8){
                    [formatted insertString:@"," atIndex:1];
                    [formatted insertString:@"," atIndex:4];
                    [formatted insertString:@"," atIndex:7];
                    //NSLog(@"8 digit = %@",formatted);
                    
                }else if (characterCount ==9){
                    [formatted insertString:@"," atIndex:2];
                    [formatted insertString:@"," atIndex:5];
                    [formatted insertString:@"," atIndex:8];
                    //NSLog(@"9 digit = %@",formatted);
                    
                }else if (characterCount ==10){
                    [formatted insertString:@"," atIndex:3];
                    [formatted insertString:@"," atIndex:6];
                    [formatted insertString:@"," atIndex:9];
                    //NSLog(@"10 digit = %@",formatted);
                    
                }else if (characterCount ==11){
                    [formatted insertString:@"," atIndex:4];
                    [formatted insertString:@"," atIndex:7];
                    [formatted insertString:@"," atIndex:10];
                    //NSLog(@"11 digit = %@",formatted);
                    
                }else if (characterCount ==12){
                    [formatted insertString:@"," atIndex:5];
                    [formatted insertString:@"," atIndex:8];
                    [formatted insertString:@"," atIndex:11];
                    //NSLog(@"12 digit = %@",formatted);
                    
                }
            }
            if(formatFlag){
                //    [cell.priceLbl setText:[NSString stringWithFormat:@"%@%@",currencyformat,formatted]];
                
                [cell.priceLbl setText:[NSString stringWithFormat:@"%@%@",currencyformat,[delegate currency_separation:[[homePageArray objectAtIndex:indexpathrow]objectForKey:@"price"] :@"editing"]]];
                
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
        
//                NSString * itemtitle = [[homePageArray objectAtIndex:indexpathrow]objectForKey:@"item_title"];
////                NSString * itemtitle = @"skdjflak dfksdhfjkshdf jkhskdjf skdjf ajksdhfasjkd";
//
//        NSMutableAttributedString *tittleattributedString = [[NSMutableAttributedString alloc]
//                                                      initWithData: [itemtitle dataUsingEncoding:NSUnicodeStringEncoding]
//                                                      options: @{ NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType }
//                                                      documentAttributes: nil
//                                                      error: nil
//                                                      ];
//        NSMutableParagraphStyle *style = [[NSMutableParagraphStyle alloc] init];
//        [style setLineSpacing:1];
//        [tittleattributedString addAttribute:NSFontAttributeName value:[UIFont fontWithName:appFontRegular size:12] range:NSMakeRange(0, tittleattributedString.string.length)];
//
//        [tittleattributedString addAttribute:NSParagraphStyleAttributeName
//            value:style
//            range:NSMakeRange(0, tittleattributedString.string.length)];
//
////        return tittleattributedString.string;
//        
////        [cell.productTitleLbl setText:[delegate attributestringtostring:[[homePageArray objectAtIndex:indexpathrow]objectForKey:@"item_title"]]];
//        [cell.productTitleLbl setNumberOfLines:2];
//        [cell.productTitleLbl setLineBreakMode:NSLineBreakByWordWrapping];
//        [cell.productTitleLbl setAttributedText:tittleattributedString];
        NSString * itemtitle = [[homePageArray objectAtIndex:indexpathrow]objectForKey:@"item_title"];

        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
            NSData *data = [itemtitle dataUsingEncoding:NSUTF8StringEncoding];
            
            NSAttributedString *parsedString = [[NSAttributedString alloc]
                initWithData:data
                options:@{NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType}
                documentAttributes:nil
                error:nil];

            dispatch_async(dispatch_get_main_queue(), ^{
                [cell.productTitleLbl setAttributedText:parsedString];
            });
        });


        //custom
        
        if (![[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]isEqualToString:[[homePageArray objectAtIndex:indexpathrow]objectForKey:@"seller_id"]]) {
            [cell.likeButton setHidden:NO];
            [cell.likeButton setImage:[UIImage imageNamed:@"unlike.png"] forState:UIControlStateNormal];
        }else{
            [cell.likeButton setHidden:YES];

        }
        
        if([[[homePageArray objectAtIndex:indexpathrow] objectForKey:@"liked"] isEqualToString:@"yes"]){
            [cell.likeButton setImage:[UIImage imageNamed:@"like.png"] forState:UIControlStateNormal];
        }
        else{
            [cell.likeButton setImage:[UIImage imageNamed:@"unlike.png"] forState:UIControlStateNormal];
        }
        [cell.likeButton.imageView setContentMode:UIViewContentModeScaleAspectFit];

        [cell.likeButton setTag:indexpathrow];
        [cell.likeButton addTarget:self action:@selector(likeButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
        
        
        
        
        
        
        
        if([[[homePageArray objectAtIndex:indexpathrow]objectForKey:@"show_location"] isEqualToString:@""]){
            [cell.productLocation setText:[[homePageArray objectAtIndex:indexpathrow]objectForKey:@"location"]];
        }else{
            NSString *show_location = [[homePageArray objectAtIndex:indexpathrow]objectForKey:@"show_location"];
            /*  // Sathish - Currently the value of show location is equal to location
            NSString *show_location = [[homePageArray objectAtIndex:indexpathrow]objectForKey:@"location"];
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
                        show_location = [[homePageArray objectAtIndex:indexpathrow]objectForKey:@"show_location"];
                    }
                }
            }
             */
            [cell.productLocation setText:show_location];
        }
        CGSize nicknameLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:cell.productTitleLbl.text font:[UIFont fontWithName:appFontRegular size:12] lableWidth:cell.frame.size.width-5 lableHeight:FLT_MAX];
        int labelheight = 25;
        if(nicknameLblSuggestedSize.height>20){
            labelheight=40;
        }
        
        //NSLog(@"description height :%f",nicknameLblSuggestedSize.height);
        [cell.ItemImage setFrame:CGRectMake(0, 0, cell.frame.size.width, cell.frame.size.height-78-10)];
        [cell.PlaceholderImage setFrame:CGRectMake(0, cell.frame.size.height-128-10, cell.frame.size.width,50 )];
        [cell.PostedTime setFrame:CGRectMake(0, cell.frame.size.height-113-10,  cell.frame.size.width-5,30)];
        [cell.priceLbl setFrame:CGRectMake(10, cell.frame.size.height-78-10, cell.frame.size.width-15, 30)];
        [cell.productTitleLbl setFrame:CGRectMake(10, cell.frame.size.height-55-10, cell.frame.size.width-15,labelheight )];//60 - 55
     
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
        //        }
        
        // }
        // }
        ////        else
        ////        {
        //            [cell.bannerView setHidden:NO];
        [cell.bannerView setFrame:CGRectMake(0,0,cell.frame.size.width, cell.frame.size.height)];
        [cell.bannerView setBackgroundColor:whitecolor];
        //
        [[cell.bannerView subviews] makeObjectsPerformSelector:@selector(removeFromSuperview)];
        
        //           UIView * cellView = [[[UIView alloc] init] autorelease];
        
        CGFloat width = cell.frame.size.width;
        [_bannerViewcell setFrame:CGRectMake(0, 0, width, cell.frame.size.height)];
        [cell.bannerView addSubview:_bannerViewcell];
        //
        //       // }
        return cell;
        
    } @catch (NSException *exception) {
        //NSLog(@"exception %@",exception);
    } @finally {
        
    }
    
    return cell;
    
}
//custom

#pragma mark views and likes in short code

-(NSString *)abbreviateNumber:(int)num withDecimal:(int)dec {
    
    NSString *abbrevNum = [NSString stringWithFormat:@"%d",num];
    float number = (float)num;
    
    NSArray *abbrev = @[@"K", @"M", @"B"];
    
    for (int i = (unsigned)[abbrev count]-1; i >= 0; i--) {
        
        // Convert array index to "1000", "1000000", etc
        int size = pow(10,(i+1)*3);
        
        if(size <= number) {
            // Here, we multiply by decPlaces, round, and then divide by decPlaces.
            // This gives us nice rounding to a particular decimal place.
            number = round(number*dec/size)/dec;
            
            NSString *numberString = [self floatToString:number];
            
            // Add the letter for the abbreviation
            abbrevNum = [NSString stringWithFormat:@"%@%@", numberString, [abbrev objectAtIndex:i]];
        }
    }
    return abbrevNum;
}
- (NSString *) floatToString:(float) val {
    
    NSString *ret = [NSString stringWithFormat:@"%.1f", val];
    unichar c = [ret characterAtIndex:[ret length] - 1];
    
    while (c == 48 || c == 46) { // 0 or .
        ret = [ret substringToIndex:[ret length] - 1];
        c = [ret characterAtIndex:[ret length] - 1];
    }
    return ret;
}


-(void) likeButtonTapped:(id)sender
{
    int index=(int)[sender tag];
    NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
    
    if ([defaultuser objectForKey:@"USERID"]!=NULL)
    {
        int likecount = [[[homePageArray objectAtIndex:index] objectForKey:@"likes_count"] intValue];
            if([[[homePageArray objectAtIndex:index] objectForKey:@"liked"] isEqualToString:@"yes"]){
                [[homePageArray objectAtIndex:index] setObject:@"no" forKey:@"liked"];
                likecount = likecount -1;
                [likeButton setImage:[UIImage imageNamed:@"unlike.png"] forState:UIControlStateNormal];
                likeButton.alpha = 1.0f;
            }
            else
            {
                likecount = likecount +1;

                [[homePageArray objectAtIndex:index] setObject:@"yes" forKey:@"liked"];
                [likeButton setImage:[UIImage imageNamed:@"like.png"] forState:UIControlStateNormal];
                likeButton.alpha = 1.0f;
            }
        [[homePageArray objectAtIndex:index] setObject:[NSString stringWithFormat:@"%d",likecount] forKey:@"likes_count"];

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

-(void) LikeItemAPI
{

    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@Itemlike",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&item_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[homePageArray objectAtIndex:likeindex]objectForKey:@"id"]];
    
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
            int likecount=[[[homePageArray objectAtIndex:0] objectForKey:@"likes_count"] intValue];
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
//                if([[responseDictionary objectForKey:@"result"]isEqualToString:@"Item Liked Successfully"])
//                {
//                    likecount=likecount+1;
//                    dispatch_async(dispatch_get_main_queue(), ^{
//
//                        [[homePageArray objectAtIndex:0]setObject:@"yes" forKey:@"liked"];
//                        [[homePageArray objectAtIndex:0]setObject:[NSString stringWithFormat:@"%d",likecount] forKey:@"likes_count"];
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
//                        [[homePageArray objectAtIndex:0]setObject:@"no" forKey:@"liked"];
//                        [[homePageArray objectAtIndex:0]setObject:[NSString stringWithFormat:@"%d",likecount] forKey:@"likes_count"];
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

#pragma mark  animate like btn

-(void) startFlashingbutton
{
    if (buttonFlashing) return;
    buttonFlashing = YES;
    likeButton.alpha = 1.0f;
}

-(void) stopFlashingbutton
{
    if (!buttonFlashing) return;
    buttonFlashing = NO;
}


-(void) showPendingapprovalAlert
{
//        UIAlertController *controller = [UIAlertController alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
//                                                                            message:[delegate.languageDict objectForKey:@"Product is waiting for admin Approval"]preferredStyle: UIAlertControllerStyleAlert];
//        UIAlertAction *alertAction = [UIAlertAction actionWithTitle: [delegate.languageDict objectForKey:@"ok"]
//                                                              style: UIAlertActionStyleDestructive
//                                                            handler: ^(UIAlertAction *action) {
//                                                                [self.navigationController popToRootViewControllerAnimated:YES];
//                                                            }];
//        [controller addAction: alertAction];
//        [self presentViewController: controller animated: YES completion: nil];
    
}

-(void) bannerForCollectionView
{
//     _bannerViewcell = [[GADBannerView alloc]initWithFrame:CGRectMake(0, 0,delegate.windowWidth,100)];
//    //NSString *admob = [[NSUserDefaults standardUserDefaults] objectForKey:@"admob_banner_id"];
//    NSString *admob = delegate.mobileAdID;
//    //NSLog(@"valuesssadmob:%@",admob);
//    _bannerViewcell.adUnitID = admob;//adsenseKey;
//    _bannerViewcell.rootViewController = self;
//    _bannerViewcell.delegate = self;
//    [_bannerViewcell loadRequest:[GADRequest request]];

}

-(CGFloat)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout heightForHeaderInSection:(NSInteger)section
{
    if (section==0)
    {
        if(delegate.bannerEnable)
        {
           layout.headerHeight = 345;//280
            return 345;//280

           // [self layoutHeaderHeight];
        }else if(!delegate.bannerEnable && delegate.admobModuleFlag){
            layout.headerHeight = 345;//250
            return 345;//250
        }
        else
        {
            layout.headerHeight = 85;//250//285+50
            return 85;//250

           // [self layoutHeaderHeight];
        }
    }
    else
    {
        if(delegate.admobModuleFlag){
        return 250;
        }else{
            return 0;
        }
    }
}

- (UICollectionReusableView *)collectionView:(UICollectionView *)loccollectionView
            viewForSupplementaryElementOfKind:(NSString *)kind
                                  atIndexPath:(NSIndexPath *)indexPath {
        
        // Dequeue reusable view (Only once)
        UICollectionReusableView *reusableView = [loccollectionView dequeueReusableSupplementaryViewOfKind:kind
                                                                                       withReuseIdentifier:HEADER_IDENTIFIER
                                                                                              forIndexPath:indexPath];
        reusableView.backgroundColor = [UIColor clearColor];
        
        // Clear existing subviews to prevent duplication
        [reusableView.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];
        
        if ([kind isEqualToString:CHTCollectionElementKindSectionHeader]) {
            if (indexPath.section == 0) {
                [self configureSection0Header:reusableView];
            } else {
                [self configureOtherSectionHeader:reusableView];
            }
        }
        
        // Return the configured view
        return reusableView;
}

// Helper Method for Section 0 Header
- (void)configureSection0Header:(UICollectionReusableView *)headerView {
    if ([delegate.bannerDetailsArray count] != 0 && delegate.bannerEnable) {
        layout.headerHeight = 345;
        [homeTableview setFrame:CGRectMake(0, 0, delegate.windowWidth, 345)];
    } else if (!delegate.bannerEnable && delegate.admobModuleFlag) {
        layout.headerHeight = 345;
        [homeTableview setFrame:CGRectMake(0, 0, delegate.windowWidth, 345)];
    } else {
        layout.headerHeight = 85;
        [homeTableview setFrame:CGRectMake(0, 0, delegate.windowWidth, 85)];
    }

    [headerView addSubview:homeTableview];
}

// Helper Method for Other Sections
- (void)configureOtherSectionHeader:(UICollectionReusableView *)headerView {
    if (delegate.admobModuleFlag) {
        UIView *bannerView = [[UIView alloc] initWithFrame:CGRectMake(15, 2, delegate.windowWidth - 30, 248)];
        bannerView.backgroundColor = [UIColor whiteColor];
        bannerView.layer.cornerRadius = 5;
        bannerView.layer.masksToBounds = YES;

        [self.nativeAdView removeFromSuperview];
        GADVideoOptions *videoOptions = [[GADVideoOptions alloc] init];
        self.adLoader = [[GADAdLoader alloc] initWithAdUnitID:delegate.adminDict[@"admob_native_id_android"]
                                           rootViewController:self
                                                      adTypes:@[ GADAdLoaderAdTypeNative ]
                                                      options:@[ videoOptions ]];
        self.adLoader.delegate = self;
        [self.adLoader loadRequest:[GADRequest request]];

        [bannerView addSubview:self.nativeAdView];
        [headerView addSubview:bannerView];
    }
}


- (UICollectionReusableView *)collectionView:(UICollectionView *)loccollectionView viewForSupplementaryElementOfKind1:(NSString *)kind atIndexPath:(NSIndexPath *)indexPath {
    
    UICollectionReusableView *reusableView = nil;
    
    reusableView.backgroundColor = [UIColor blackColor];
    reusableView = [loccollectionView dequeueReusableSupplementaryViewOfKind:kind
                                                         withReuseIdentifier:HEADER_IDENTIFIER
                                                                forIndexPath:indexPath];

    if(indexPath.section==0){
        if([delegate.bannerDetailsArray count]!=0 && delegate.bannerEnable){
            layout.headerHeight = 345;//285
            [homeTableview setFrame:CGRectMake(0,0,delegate.windowWidth,285+60)];//285
            
        }else if(!delegate.bannerEnable && delegate.admobModuleFlag){
            layout.headerHeight = 345;//85//285
            [homeTableview setFrame:CGRectMake(0,0,delegate.windowWidth,285+60)];//85//285
        }
        else{
            layout.headerHeight = 85;//85//285
            [homeTableview setFrame:CGRectMake(0,0,delegate.windowWidth,85)];//85//285
        }
       
        if ([kind isEqualToString:CHTCollectionElementKindSectionHeader]) {
            reusableView = [loccollectionView dequeueReusableSupplementaryViewOfKind:kind
                                                                 withReuseIdentifier:HEADER_IDENTIFIER
                                                                        forIndexPath:indexPath];
            [reusableView addSubview:homeTableview];
            //        [reusableView addSubview:categoryScrollView];
            [reusableView setBackgroundColor:clearcolor];
            
        }
        return reusableView;
        
    }else{
        

        if ([kind isEqualToString:CHTCollectionElementKindSectionHeader]) {
            reusableView = [loccollectionView dequeueReusableSupplementaryViewOfKind:kind
                                                                 withReuseIdentifier:HEADER_IDENTIFIER
                                                                        forIndexPath:indexPath];

            if(delegate.admobModuleFlag){
            UIView * bannerView = [[UIView alloc] init];

            [bannerView setBackgroundColor:[UIColor whiteColor]];
            [bannerView setFrame:CGRectMake(15, 2, delegate.windowWidth-30, 248)];
            [bannerView.layer setCornerRadius:5];
            [bannerView.layer setMasksToBounds:YES];



           [self.nativeAdView removeFromSuperview];
            GADVideoOptions *videoOptions = [[GADVideoOptions alloc] init];
            self.adLoader = [[GADAdLoader alloc] initWithAdUnitID:[delegate.adminDict objectForKey:@"admob_native_id_android"]
                                               rootViewController:self
                                                          adTypes:@[ GADAdLoaderAdTypeNative ]
                                                          options:@[ videoOptions ]];
            self.adLoader.delegate = self;
            [self.adLoader loadRequest:[GADRequest request]];

            [bannerView addSubview:self.nativeAdView];




            [reusableView addSubview:bannerView];
            }
            //        [reusableView addSubview:categoryScrollView];
            [reusableView setBackgroundColor:clearcolor];
            
        //add
        
        return reusableView;
        }
        
    }
    //    else if ([kind isEqualToString:CHTCollectionElementKindSectionFooter]) {
    //        reusableView = [loccollectionView dequeueReusableSupplementaryViewOfKind:kind
    //                                                             withReuseIdentifier:FOOTER_IDENTIFIER
    //                                                                    forIndexPath:indexPath];
    //    }
    //
    
    return reusableView;
}

//Ads

#pragma mark GADAdLoaderDelegate implementation

- (void)adLoader:(GADAdLoader *)adLoader didFailToReceiveAdWithError:(NSError *)error {
    
  //NSLog(@"%@ failed with error: %@", adLoader, error);
}

#pragma mark GADNativeAdLoaderDelegate implementation

- (void)adLoader:(GADAdLoader *)adLoader didReceiveNativeAd:(GADNativeAd *)nativeAd {

  GADNativeAdView *nativeAdView = self.nativeAdView;
    if([adLoader.adUnitID isEqualToString:[delegate.adminDict objectForKey:@"admob_native_id_android"]]){
        nativeAdView = self.nativeAdView;

    }else{
        nativeAdView = self.nativeAdView1;
    }
  // Deactivate the height constraint that was set when the previous video ad loaded.

  // Set ourselves as the ad delegate to be notified of native ad events.
  nativeAd.delegate = self;

    
  // Populate the native ad view with the native ad assets.
  // The headline and mediaContent are guaranteed to be present in every native ad.
  ((UILabel *)nativeAdView.headlineView).text = nativeAd.headline;
    

    ((UILabel *)nativeAdView.headlineView).lineBreakMode = NSLineBreakByWordWrapping;
    ((UILabel *)nativeAdView.headlineView).numberOfLines = 0;

   // nativeAdView.headlineView.numberOfLines = 2
    



  nativeAdView.mediaView.mediaContent = nativeAd.mediaContent;

  // This app uses a fixed width for the GADMediaView and changes its height
  // to match the aspect ratio of the media content it displays.
  if (nativeAd.mediaContent.aspectRatio > 0) {
  }

  if (nativeAd.mediaContent.hasVideoContent) {
    // By acting as the delegate to the GADVideoController, this ViewController
    // receives messages about events in the video lifecycle.
    nativeAd.mediaContent.videoController.delegate = self;

  } else {
  }

  // These assets are not guaranteed to be present. Check that they are before
  // showing or hiding them.
  ((UILabel *)nativeAdView.bodyView).text = nativeAd.body;
  nativeAdView.bodyView.hidden = nativeAd.body ? NO : YES;

  [((UIButton *)nativeAdView.callToActionView) setTitle:nativeAd.callToAction
                                               forState:UIControlStateNormal];
  nativeAdView.callToActionView.hidden = nativeAd.callToAction ? NO : YES;
    [((UIButton *)nativeAdView.callToActionView) setContentHorizontalAlignment:UIControlContentHorizontalAlignmentRight];

    
  ((UIImageView *)nativeAdView.iconView).image = nativeAd.icon.image;
   nativeAdView.iconView.hidden = nativeAd.icon ? NO : YES;
    nativeAdView.iconView.layer.cornerRadius = 5;
    nativeAdView.iconView.layer.masksToBounds = YES;


  nativeAdView.starRatingView.hidden = nativeAd.starRating ? NO : YES;

  ((UILabel *)nativeAdView.storeView).text = nativeAd.store;
  nativeAdView.storeView.hidden = nativeAd.store ? NO : YES;

  ((UILabel *)nativeAdView.priceView).text = nativeAd.price;
  nativeAdView.priceView.hidden = nativeAd.price ? NO : YES;

  ((UILabel *)nativeAdView.advertiserView).text = nativeAd.advertiser;
  nativeAdView.advertiserView.hidden = nativeAd.advertiser ? NO : YES;

  // In order for the SDK to process touch events properly, user interaction
  // should be disabled.
  nativeAdView.callToActionView.userInteractionEnabled = NO;

  // Associate the native ad view with the native ad object. This is
  // required to make the ad clickable.
  // Note: this should always be done after populating the ad views.
  nativeAdView.nativeAd = nativeAd;
}



#pragma mark  CHTCollectionViewDelegateWaterfallLayout
- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath

    
    {
        
        if([homePageArray count]!=0)
        {
            if(([homePageArray count]-1)<indexPath.item){
                           return CGSizeMake(0, 0);
                       }else{
                       return [self.cellSizes[indexPath.item] CGSizeValue];
                       }
        }
        else
        {
            return CGSizeMake(0, 0);
    }
    }
//#pragma mark  GestureAction

//- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldReceiveTouch:(UITouch *)touch
//{

//    if ([touch.view isKindOfClass:[UITableView class]]) {
//        return NO;
//    }
//    return YES;
//}

-(void)itemgestureAction:(UITapGestureRecognizer *) sender
{
    
    if (!_multiColorLoader.isAnimating) {
        
    delegate.favHomeFlag = YES;
    int tag =(int)(UIGestureRecognizer*)[sender.view tag]-10000;
    int viewCount =[[[homePageArray objectAtIndex:tag]objectForKey:@"views_count"]intValue];
    viewCount = viewCount+1;
        
//    if ([NSString stringWithFormat:@"%d",viewCount] != [NSNull null])
//    {
        
    if(viewCount!=0)
    {
       
        [[homePageArray objectAtIndex:tag]setObject:[NSString stringWithFormat:@"%d",viewCount] forKey:@"views_count"];
    }
        
    if (taptouch) {
//        taptouch = NO;
        
        ItemDetailPage * itemDetailPageObj = [[ItemDetailPage alloc]initWithNibName:@"ItemDetailPage" bundle:nil];
        [itemDetailPageObj detailPageArray:homePageArray selectedIndex:tag];
        itemDetailPageObj.view_from = @"search_home";
        [self.navigationController pushViewController:itemDetailPageObj animated:YES];
        [itemDetailPageObj release];
    }
    }

}

#pragma  mark - scrollviewdelegatemethod

//- (void)scrollViewDidScroll:(UIScrollView *)scrollView {
//    [headerview1 setHidden:true];
//    if (scrollView.tag == 2000) {
//        [pageIndicator setProgressWithContentOffsetX:scrollView.contentOffset.x pageWidth:scrollView.bounds.size.width];
//    }else{
//        if (scrollView.contentOffset.y>200) {
//            if ([homePageArray count]>4) {
//                [homePageHeaderTable setAlpha:1.0];
//                [self showLocationTip:true];
//            }
//        }
//    }
//}

- (void)scrollViewDidScroll:(UIScrollView *)scrollView {
    dispatch_async(dispatch_get_main_queue(), ^{
//        [headerview1 setHidden:true];
        
        if (scrollView.tag == 2000) {
            [pageIndicator setProgressWithContentOffsetX:scrollView.contentOffset.x pageWidth:scrollView.bounds.size.width];
        } else {
            if (scrollView.contentOffset.y > 200) {
                if ([homePageArray count] > 4) {
                    [homePageHeaderTable setAlpha:1.0];
                    [self showLocationTip:true];
                }
            }
        }
    });
}


- (void)scrollViewDidEndDecelerating:(UIScrollView *)scrollView{
    if (headerview1 != nil){
        [headerview1 setHidden:false];
    }
    if (scrollView.contentOffset.y<200) {
        [self showLocationTip:false];
    }
}

#pragma  mark - Dealloc and memory Warning
- (void)didReceiveMemoryWarning{
    
    [super didReceiveMemoryWarning];
}

- (void)dealloc
{
    
    [[NSNotificationCenter defaultCenter] removeObserver:self name:kReachabilityChangedNotification object:nil];
    collectionView.delegate = nil;
    collectionView.dataSource = nil;
    [super dealloc];
}

-(void)advanceSlide
{
    
    if(bannerScrollView.contentOffset.x+bannerScrollView.frame.size.width == bannerScrollView.contentSize.width)
    {
        [UIView animateWithDuration:0.5 animations:^{
            [bannerScrollView setContentOffset:CGPointMake(0, 0)];
//            [homeTableview reloadData]; //Sathish it restrict the category scrollview unwanted refresh
            
        }];
        
    }
    else{
        [UIView animateWithDuration:0.5 animations:^{
            [bannerScrollView setContentOffset:CGPointMake(bannerScrollView.contentOffset.x + bannerScrollView.frame.size.width, 0)];
        }];
    }
}
-(void)arrangeFilterArray:(NSArray *)filters{
    NSMutableArray * newArray = [[NSMutableArray alloc] init];
    for (NSDictionary * dict in filters) {
        NSMutableDictionary * newDict = [[NSMutableDictionary alloc] init];
        NSString * filter_type = [dict valueForKey:@"type"];
        [newDict setObject:[dict valueForKey:@"label"] forKey:@"parent_label"];
        [newDict setObject:[dict valueForKey:@"id"] forKey:@"parent_id"];
        [newDict setObject:filter_type forKey:@"type"];
        
        if([filter_type isEqualToString:@"range"]){
            [newDict setObject:@"" forKey:@"value"];
            [newDict setObject:[dict valueForKey:@"max_value"] forKey:@"max_value"];
            [newDict setObject:[dict valueForKey:@"min_value"] forKey:@"min_value"];
            [newDict setObject:[dict valueForKey:@"max_value"] forKey:@"sel_max_value"];
            [newDict setObject:[dict valueForKey:@"min_value"] forKey:@"sel_min_value"];
        }else if ([filter_type isEqualToString:@"dropdown"]){
            [newDict setObject:@"" forKey:@"child_label"];
            [newDict setObject:@"" forKey:@"child_id"];
        }else if ([filter_type isEqualToString:@"multilevel"]){
            [newDict setObject:@"" forKey:@"child_label"];
            [newDict setObject:@"" forKey:@"child_id"];
            [newDict setObject:@"" forKey:@"subparent_label"];
            [newDict setObject:@"" forKey:@"subparent_id"];
        }
        [newArray addObject:newDict];
    }
    
    [delegate.HomeSearchArray replaceObjectAtIndex:10 withObject:newArray];
    [delegate.HomeSearchArray replaceObjectAtIndex:11 withObject:filters];
    [self filterscroll];
    [self searchDatasparsing];
}

@end

