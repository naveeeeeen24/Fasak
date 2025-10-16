//
//  AppDelegate.m
//  HSJoysale
// Srart
//  Created by Hitasoft on 04/12/15.
//  Copyright © 2015 Hitasoft.f All rights reserved.
//

#import "AppDelegate.h"
#import <FBSDKCoreKit/FBSDKCoreKit.h>
#import <FBSDKLoginKit/FBSDKLoginKit.h>
#import <FBSDKShareKit/FBSDKShareKit.h>
#import "HomePage.h"
#import "ItemDetailPage.h"
#import "MessagePage.h"
#import "welcomeScreen.h"
#import "CategoryTab.h"
//#import "Braintree/BraintreeCore.h"
//#import "Braintree/BTAppSwitch.h"
#import "LanchPage.h"
#import "ViewController.h"
#import "ISMessages.h"
#import "NotificationPage.h"
#import "MessageDetailPage.h"
#import "AHKNavigationController/AHKNavigationController.h"
#import <Social/Social.h>
#import <FirebaseMessaging/FirebaseMessaging.h>
#import <IQKeyboardManager/IQKeyboardManager.h>
#import "SiteMaintenancePage.h"
#import <FirebasePhoneAuthUI/FirebasePhoneAuthUI.h>
#import <PayUCheckoutProKit/PayUCheckoutProKit.h>
#import <PayUCheckoutProBaseKit/PayUCheckoutProBaseKit.h>
#import <PayUParamsKit/PayUParamsKit.h>
#import "Utils.h"
#import <MapKit/MapKit.h>
#import <TrueSDK/TrueSDK.h>
#import "ExchangePage.h"
#import "ProfileDetailPage.h"
#import <objc/runtime.h>
#import "ConnectionManager.h"

NSString *BraintreeDemoAppDelegatePaymentsURLScheme = @"fasak.com.payments";


#define SYSTEM_VERSION_GREATER_THAN_OR_EQUAL_TO(v)  ([[[UIDevice currentDevice] systemVersion] compare:v options:NSNumericSearch] != NSOrderedAscending)
#define SYSTEM_VERSION_LESS_THAN(v)                 ([[[UIDevice currentDevice] systemVersion] compare:v options:NSNumericSearch] == NSOrderedAscending)
@implementation AppDelegate
@synthesize backact;
@synthesize callTag;
@synthesize numberTag;
@synthesize numTap;
@synthesize navi;
@synthesize sendAboutMessage;
@synthesize hideBarFromDetailpage;
@synthesize homePageObj,messagePageObj,CategoryTabObj;
@synthesize defensiveClassObj,buynowModuleFlag,exchangeModuleFlag,promotionModuleFlag,addbannerModuleFlag,siteMaintenanceModuleFlag,payuTestFlag,googlemapFlag,adsenseFlag,imageFlag,dismissTag,dismissTagProd,dismissAdsense,camFlag,interstitialAdFlag,sortbyFlag,searchShowString;
;
@synthesize tabViewControllerObj,tabID,admobModuleFlag;
@synthesize HomeSearchtempArray,HomeSearchArray,HomeDictForCatID,HomeDictForCatIDtemp;
@synthesize searchHistoryArray;
@synthesize advanceCategorySearchArray,advanceCategorySearchtempArray,advancesearchFlag,filterCategoryArray,CategoryDictForCatID,CategoryDictForCatIDtemp,addcategoryFilterDict,getcategoryDict,filterSubcategoryDic, getcategoryDictII;
@synthesize exchangeDetaiArray,exchangeTypeIndex,default_state;

@synthesize currentlatitude,currentlongitude,currentaddress,currentPlacemark,selectedLocationArray,defaultlatitude,defaultlongitude;
@synthesize FilterFromFlag,favHomeFlag,CategoryTabbed,fromAddproduct,facebookflag,deleteProduct,promoteProduct;
@synthesize userDetailTempArray,UserDetailArray,editProfileArray,addProfilePhoto,userIDArray,languageSelected,followerIdArray,languageDict,socialloginDict,socialloginFBDict,TruecallerDict;
@synthesize receiverdataArray,currentChater,distancestring;
@synthesize imageCapturedArray,selectedImageArray,addProductPhotos,editFlag,editImageFlag,removedItemArray,postProductArray,adsenseURL,mapImageURL;
@synthesize detailPageArray,detailArraySelectedIndex,tempItemsArray,commentCount,buynowArray;
@synthesize windowWidth,windowHeight;
@synthesize sizeMakeClass,devicetokenArray;
@synthesize multiColorLoader;
@synthesize addproductView;
@synthesize chatfilter,Passwordfilter,Emailfilter,fullnamefilter,usernamefilter,ChatImgURL;
@synthesize bigFont,titleSize,headingSize,normalText,smallText;
@synthesize notificationredirectionFlag,showNotificationFlag;
@synthesize myorderParticularArray,mysaleParticularArray,myorderIndexpath,mysaleIndexpath;
@synthesize mapLocationArray,chatImgarray,Sharelocationarray;
@synthesize bannerDetailsArray,bannerEnable,addSenseFlag,countDetailDict,PromotionSuccessFlag,langchangeFlag,posted_time_enable,latlongFlag,signupEnable,notifiDict;
@synthesize isCalledFlag, filter_distance_change;
@synthesize chat_template,chat_security,tempSecurityKey,tempSecurityValue;
@synthesize offerPayment,offer_price,offer_id,tabPostFrom;
@synthesize location_lat,location_lng,location_address,search_lat,search_lng,search_address, adminDict,kClientID,stateDistance,countryDistance,cityDistance;
@synthesize home_lat,home_lng,home_address,admin_filterdistance;
@synthesize privacyDetailsDict;

@synthesize SideMobileArray;
@synthesize termsAndPrivacyArray,savedArray;
@synthesize bannerView1,versionhigher;

@synthesize payU_billing_address,postFlag,bannerShortAddress,cancelAction;

//static NSString * const kClientID =
//@"175672440036-6aia4eakn8330gocgc47dfulbli0jkj5.apps.googleusercontent.com";

//@"208289128788-qk1ssaao2ehc7fpk09i0ci1o0sa155he.apps.googleusercontent.com";


- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions
{
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    //[self performSelectorOnMainThread:@selector(adminchecking) withObject:nil waitUntilDone:YES];
    
    [self adminchecking];
    
    // Clear all memory cache at launch
        [[SDImageCache sharedImageCache] clearMemory];
        
        // Clear all disk cache at launch
        [[SDImageCache sharedImageCache] clearDiskOnCompletion:^{
            NSLog(@"Disk cache cleared at launch.");
        }];

    
    if ([[TCTrueSDK sharedManager] isSupported]) {
        [[TCTrueSDK sharedManager] setupWithAppKey:@"td47Wf6d8d27b05064cbb83774a1ece272a48" appLink:@"https://sib3dd15aacbdc4834accc4cb36510fdf4.truecallerdevs.com"];
    }

    
    //For showing Splash Screen
    //Admin Data calling
//    [[UINavigationBar appearance]setBarTintColor:[UIColor whiteColor]];
//    [[UIBarButtonItem appearance] setTintColor:[UIColor whiteColor]];
    [[UIApplication sharedApplication] setStatusBarStyle: UIStatusBarStyleDarkContent];
    
    [GMSServices provideAPIKey:GOOGLE_API_KEY];
    [GMSPlacesClient provideAPIKey:GOOGLE_API_KEY];
//    dispatch_async(dispatch_get_main_queue(), ^{
//        //[PayUCheckoutPro start];
//    });
    //[PayUCheckoutPro start];
    if (@available(iOS 15.0, *))
    {
        UITableView.appearance.sectionHeaderTopPadding = 0;
    }
    
//solaigit
    FilterFromFlag = @"";
    categoryAdded = NO;
    buynowModuleFlag = NO;
    exchangeModuleFlag = YES;
    admobModuleFlag = NO;
    PromotionSuccessFlag = NO;
    googlemapFlag = NO;
    langchangeFlag = NO;
    latlongFlag=NO;
    isCalledFlag = NO;
    filter_distance_change = NO;
    sendAboutMessage = NO;
    backact = YES;
    tabPostFrom = @"custom";
    offer_id = @"";
    signupEnable = NO;
    interstitialAdFlag = NO;
    default_state = @"";
    payU_billing_address = @"";
    cityDistance = @"50";
    stateDistance = @"500";
    countryDistance = @"3000";
    cancelAction = NO;
    home_lng = 0;
    home_lat = 0;
    home_address = @"WorldWide";
    admin_filterdistance = @"";
    
    self.alertController = [UIAlertController alertControllerWithTitle:@"No Internet Connection" message:@"Please check your internet connection." preferredStyle:UIAlertControllerStyleAlert];
    bannerShortAddress = @"";
    
    if ([[NSUserDefaults standardUserDefaults] valueForKey:@"home_address"] != NULL) {
        home_address = [[NSUserDefaults standardUserDefaults] valueForKey:@"home_address"];
        home_lat = [[[NSUserDefaults standardUserDefaults] valueForKey:@"home_lat"]floatValue];
        home_lng = [[[NSUserDefaults standardUserDefaults] valueForKey:@"home_lng"]floatValue];
    }else{
        home_address = @"WorldWide";
        home_lat = 0;
        home_lng = 0;
    }
    
    if ([[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_address"] != NULL) {
        search_address = [[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_address"];
        search_lat = [[[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_lat"]floatValue];
        search_lng = [[[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_lng"]floatValue];
    }else{
        search_address = @"WorldWide";
        search_lat = 0;
        search_lng = 0;
    }
//    kClientID = @"175672440036-v0qnqk7s4q8dnh0kpg69spkjp69c8ufq.apps.googleusercontent.com";
    kClientID = @"175672440036-6aia4eakn8330gocgc47dfulbli0jkj5.apps.googleusercontent.com";
    
    //NSLog(@"search lati==%@",  search_address );
    //NSLog(@"search longi==%f",  search_lat );
    //NSLog(@"search Address==%f",  search_lng );
    
    //NSLog(@"currtlati==%@",  [[NSUserDefaults standardUserDefaults] objectForKey:@"current_latitude"] );
    //NSLog(@"currtlongi==%@",  [[NSUserDefaults standardUserDefaults] objectForKey:@"current_longitude"] );
    //NSLog(@"currtAddress==%@",  [[NSUserDefaults standardUserDefaults] objectForKey:@"current_address"] );
    currentlatitude = [[[NSUserDefaults standardUserDefaults] objectForKey:@"current_latitude"]floatValue];
    currentlongitude = [[[NSUserDefaults standardUserDefaults] objectForKey:@"current_longitude"]floatValue];
    currentaddress = [[NSUserDefaults standardUserDefaults] objectForKey:@"current_address"];
    
    [[IQKeyboardManager sharedManager] setEnable:true];
//    [[IQKeyboardManager sharedManager].toolbarTintColor :whitecolor];
//    IQKeyboardManager.sharedManager().toolbarTintColor = UIColor.red

//    if ([self connectedToNetwork] == NO)
//    {
//        [self networkError];
//    }else{
    [self performSelectorOnMainThread:@selector(configureBannerView) withObject:nil waitUntilDone:YES];
    [self performSelectorOnMainThread:@selector(loadprivacydetails) withObject:nil waitUntilDone:YES];
//    }
    //sleep(5.0);
    [[NSUserDefaults standardUserDefaults] setValue:@(NO) forKey:@"_UIConstraintBasedLayoutLogUnsatisfiable"];
    
    //Get current location
//    if ([self connectedToNetwork] == NO)
//    {
//        [self networkError];
//    }else{
 //   [self performSelectorOnMainThread:@selector(getLocationnonvoid) withObject:nil waitUntilDone:YES];
//    }
    self.window = [[UIWindow alloc] initWithFrame:[[UIScreen mainScreen] bounds]];
    
    
    //Framework Access
  //  [PayPal initializeWithAppID:@"APP-80W284485P519543T" forEnvironment:ENV_NONE];
//    [[FBSDKApplicationDelegate sharedInstance] application:application
//                             didFinishLaunchingWithOptions:launchOptions];
    GIDConfiguration* signInConfig = [[GIDConfiguration alloc] initWithClientID:kClientID];

//    [GIDSignIn sharedInstance].clientID = kClientID;
//    [BTAppSwitch setReturnURLScheme:BraintreeDemoAppDelegatePaymentsURLScheme];

    chatImgarray = [[NSMutableArray alloc]initWithCapacity:0];
    [chatImgarray addObject:@""]; //Chat page img array
    
    // sahre lat and long value
    chat_template = [[NSMutableArray alloc]init];
    chat_security = [[NSMutableArray alloc]init];
    tempSecurityKey = [[NSMutableArray alloc]init];
    tempSecurityValue = [[NSMutableArray alloc]init];
    Sharelocationarray = [[NSMutableArray alloc]initWithCapacity:0];
    [Sharelocationarray addObject:@""]; //lat
    [Sharelocationarray addObject:@""]; //long

    savedArray = [[NSMutableArray alloc]initWithCapacity:0];
    
    if([[NSUserDefaults standardUserDefaults]objectForKey:@"savedLocation"]==NULL || ![[[NSUserDefaults standardUserDefaults]objectForKey:@"savedLocation"] isKindOfClass:[NSArray class]]){
        [[NSUserDefaults standardUserDefaults] setObject:@"" forKey:@"savedLocation"];
    }else{
        [savedArray addObjectsFromArray:[[NSUserDefaults standardUserDefaults] objectForKey:@"savedLocation"]];
    }
    
    
    //TODO:Initialization
    tabViewControllerObj = [[TabViewController alloc]initWithNibName:@"TabViewController" bundle:nil];
    navi = [[AHKNavigationController alloc]initWithRootViewController:tabViewControllerObj];
    homePageObj = [[HomePage alloc]init];
    welcomeScreenObj = [[welcomeScreen alloc]initWithNibName:@"welcomeScreen" bundle:nil];
    messagePageObj = [[MessagePage alloc]initWithNibName:@"MessagePage" bundle:nil];
    CategoryTabObj=[[CategoryTab alloc]initWithNibName:@"CategoryTab" bundle:nil];
//    profilePageObj =[[NewProfilePage alloc]init];
    defensiveClassObj = [[DefensiveClass alloc]init];
    sizeMakeClass = [[CGSuggestionSizeMake alloc]init];
    
    promotionModuleFlag = NO;
    addbannerModuleFlag = NO;
    siteMaintenanceModuleFlag = NO;

    searchHistoryArray = [[NSMutableArray alloc]init];
    offerPayment = NO;


    hideBarFromDetailpage  = NO;
    //Array Initialization
    
    socialloginDict = [[NSMutableDictionary alloc]initWithCapacity:0];
    socialloginFBDict = [[NSMutableDictionary alloc]initWithCapacity:0];
    countDetailDict = [[NSMutableDictionary alloc]initWithCapacity:0];
    selectedLocationArray = [[NSMutableArray alloc]initWithCapacity:0];
    imageCapturedArray = [[NSMutableArray alloc]initWithCapacity:0];
    selectedImageArray = [[NSMutableArray alloc]initWithCapacity:0];
    detailPageArray = [[NSMutableArray alloc]initWithCapacity:0];
    exchangeDetaiArray = [[NSMutableArray alloc]initWithCapacity:0];
    removedItemArray = [[NSMutableArray alloc]initWithCapacity:0];
    addProductPhotos = [[NSMutableArray alloc]initWithCapacity:0];
    advanceCategorySearchArray = [[NSMutableArray alloc]initWithCapacity:0];
    advanceCategorySearchtempArray = [[NSMutableArray alloc]initWithCapacity:0];
    HomeSearchArray = [[NSMutableArray alloc]initWithCapacity:0];
    HomeSearchtempArray = [[NSMutableArray alloc]initWithCapacity:0];
    UserDetailArray = [[NSMutableArray alloc]initWithCapacity:0];
    filterCategoryArray = [[NSMutableArray alloc]initWithCapacity:0];
    receiverdataArray = [[NSMutableArray alloc]initWithCapacity:0];
    postProductArray = [[NSMutableArray alloc]initWithCapacity:0];
    editProfileArray = [[NSMutableArray alloc]initWithCapacity:0];
    followerIdArray = [[NSMutableArray alloc]initWithCapacity:0];
    userIDArray = [[NSMutableArray alloc]initWithCapacity:0];
    addProfilePhoto= [[NSMutableArray alloc]initWithCapacity:0];
    devicetokenArray = [[NSMutableArray alloc]initWithCapacity:0];
    userDetailTempArray = [[NSMutableArray alloc]initWithCapacity:0];
    myorderParticularArray = [[NSMutableArray alloc]initWithCapacity:0];
    mysaleParticularArray = [[NSMutableArray alloc]initWithCapacity:0];
    buynowArray = [[NSMutableArray alloc]initWithCapacity:0];
    mapLocationArray = [[NSMutableArray alloc]initWithCapacity:0];
    bannerDetailsArray = [[NSMutableArray alloc]initWithCapacity:0];
    termsAndPrivacyArray = [[NSMutableArray alloc]initWithCapacity:0];
    privacyDetailsDict = [[NSMutableDictionary alloc]initWithCapacity:0];
    //Dictionary intialization
    addcategoryFilterDict = [[NSMutableDictionary alloc]initWithCapacity:0];
    getcategoryDict = [[NSMutableDictionary alloc]initWithCapacity:0];
    getcategoryDictII = [[NSMutableDictionary alloc]initWithCapacity:0];
    filterSubcategoryDic = [[NSMutableDictionary alloc]initWithCapacity:0];
    CategoryDictForCatID = [[NSMutableDictionary alloc]initWithCapacity:0];
    CategoryDictForCatIDtemp = [[NSMutableDictionary alloc]initWithCapacity:0];
    HomeDictForCatID = [[NSMutableDictionary alloc]initWithCapacity:0];
    HomeDictForCatIDtemp = [[NSMutableDictionary alloc]initWithCapacity:0];
    languageDict = [[NSMutableDictionary alloc]initWithCapacity:0];
    
    adminDict =[[NSMutableDictionary alloc]initWithCapacity:0];
    
    
    // Show mobile number in Sidebar Page ----->
    
    SideMobileArray = [[NSMutableArray alloc]initWithCapacity:0];


    
    
    [[UINavigationBar appearance] setTranslucent:FALSE];
    [[UINavigationBar appearance] setShadowImage:[[UIImage alloc] init]];
    [[UINavigationBar appearance] setBackgroundImage:[[UIImage alloc] init] forBarMetrics:UIBarMetricsDefault];
    
    dateformatter=[[NSDateFormatter alloc]init];
    
    //TODO:Functionality
    
    windowWidth = self.window.frame.size.width;
    windowHeight = self.window.frame.size.height;
    
    [dateformatter setLocale:[NSLocale currentLocale]];
    [dateformatter setDateFormat:@"MMM dd, yyyy HH:mm"];
    
    [selectedLocationArray addObject:@"0.0"]; //0.latitude
    [selectedLocationArray addObject:@"0.0"]; //1.longitude
    [selectedLocationArray addObject:@"WorldWide"]; //2.placemark
    
    [HomeSearchArray addObject:@""];//0.latitude
    [HomeSearchArray addObject:@""];//1.longitude
    [HomeSearchArray addObject:@"WorldWide"];//2.Current Placemark
    [HomeSearchArray addObject:@""];//3.distance
    [HomeSearchArray addObject:@""];//4.PostWithin
    [HomeSearchArray addObject:@""];//5.sortBy
    [HomeSearchArray addObject:@""];//6.Category
    [HomeSearchArray addObject:@""];//7.SubCategory
    [HomeSearchArray addObject:@""];//8.search
    [HomeSearchArray addObject:@""];//9.price
    NSArray * emptyArray = [[NSArray alloc] init];
    [HomeSearchArray addObject:emptyArray];//10.filterparams
    [HomeSearchArray addObject:@""];//11.filterarray
    [HomeSearchArray addObject:@""];//12.filterparams ids
    [HomeSearchArray addObject:@""];//13.category name
    [HomeSearchArray addObject:@""];//14.subcategory name
    [HomeSearchArray addObject:@""];//15.product condition enable
    [HomeSearchArray addObject:@""];//16.product condition name
    [HomeSearchArray addObject:@""];//17.filter scroll array home
    [HomeSearchArray addObject:@""];//18.filter_min_value
    [HomeSearchArray addObject:@""];//19.filter_max_value
    [HomeSearchArray addObject:@""];//20.filter_min_value_placeholder
    [HomeSearchArray addObject:@""];//21.filter_max_value_placeholder
    [HomeSearchArray addObject:@""];//22.edit_min_value_placeholder
    [HomeSearchArray addObject:@""];//23.edit_max_value_placeholder
    [HomeSearchArray addObject:@""];//24.child category
    [HomeSearchArray addObject:@""];//25.child name

    

    [HomeSearchtempArray addObject:@""];//0.latitude
    [HomeSearchtempArray addObject:@""];//1.longitude
    [HomeSearchtempArray addObject:@""];//2.Current Placemark
    [HomeSearchtempArray addObject:@""];//3.distance
    [HomeSearchtempArray addObject:@""];//4.PostWithin
    [HomeSearchtempArray addObject:@""];//5.shortBy
    [HomeSearchtempArray addObject:@""];//6.price
    [HomeSearchtempArray addObject:@""];//7.category id
    [HomeSearchtempArray addObject:@""];//8.category name
    [HomeSearchtempArray addObject:@""];//9.subcategory id
    [HomeSearchtempArray addObject:@""];//10.subcategory name
    [HomeSearchtempArray addObject:@""];//11.child id
    [HomeSearchtempArray addObject:@""];//12.child name
    NSArray * empty_Array = [[NSArray alloc] init];
    [HomeSearchtempArray addObject:empty_Array];//13.filterparams
    [HomeSearchtempArray addObject:@""];//14.filterarray
    [HomeSearchtempArray addObject:@""];//15.filterparams ids
    [HomeSearchtempArray addObject:@""];//16.product condition enable
    [HomeSearchtempArray addObject:@""];//17.product condition name
    [HomeSearchtempArray addObject:@""];//18.filter scroll array home
    [HomeSearchtempArray addObject:@""];//19.filter_min_value
    [HomeSearchtempArray addObject:@""];//20.filter_max_value
    [HomeSearchtempArray addObject:@""];//21.filter_min_value_placeholder
    [HomeSearchtempArray addObject:@""];//22.filter_max_value_placeholder
    [HomeSearchtempArray addObject:@""];//23.edit_min_value_placeholder
    [HomeSearchtempArray addObject:@""];//24.edit_max_value_placeholder
    
    
    
    
    [advanceCategorySearchArray addObject:@""];//0.latitude
    [advanceCategorySearchArray addObject:@""];//1.longitude
    [advanceCategorySearchArray addObject:@"WorldWide"];//2.Current Placemark
    [advanceCategorySearchArray addObject:@""];//3.distance
    [advanceCategorySearchArray addObject:@""];//4.PostWithin
    [advanceCategorySearchArray addObject:@""];//5.sortBy
    [advanceCategorySearchArray addObject:@""];//6.Category
    [advanceCategorySearchArray addObject:@""];//7.SubCategory
    [advanceCategorySearchArray addObject:@""];//8.price
    [advanceCategorySearchArray addObject:@""];//9.price

    [advanceCategorySearchtempArray addObject:@""];//0.latitude
    [advanceCategorySearchtempArray addObject:@""];//1.longitude
    [advanceCategorySearchtempArray addObject:@""];//2.Current Placemark
    [advanceCategorySearchtempArray addObject:@""];//3.distance
    [advanceCategorySearchtempArray addObject:@""];//4.PostWithin
    [advanceCategorySearchtempArray addObject:@""];//5.shortBy
    [advanceCategorySearchtempArray addObject:@""];//6.price
    
    [filterCategoryArray addObject:@""];//0.categoryID
    [filterCategoryArray addObject:@""];//1.categoryName
    [filterCategoryArray addObject:@""];//2.SubcategoryID
    [filterCategoryArray addObject:@""];//3.SubcategoryName
    [filterCategoryArray addObject:@""];//4.Child ID
    [filterCategoryArray addObject:@""];//5.Child name

    [receiverdataArray addObject:@""];//0.UserID
    [receiverdataArray addObject:@""];//1.UserName
    [receiverdataArray addObject:@""];//2.Userimage
    [receiverdataArray addObject:@""];//3.call From (@"item",@"message")
    [receiverdataArray addObject:@""];//4.itemid
    [receiverdataArray addObject:@""];//5.itemimage
    [receiverdataArray addObject:@""];//6.item title
    [receiverdataArray addObject:@""];//7.fullname for show navigationbar name
    [receiverdataArray addObject:@""];//8.chatidval
    [receiverdataArray addObject:@""];//9.Product blocked
    
    [postProductArray addObject:@""];//0.categoryID
    [postProductArray addObject:@""];//1.subcategoryID
    [postProductArray addObject:@""];//2.Title
    [postProductArray addObject:@""];//3.Description
    [postProductArray addObject:@""];//4.Price
    [postProductArray addObject:@"USD"];//5.CurrencyCode
    [postProductArray addObject:@""];//6.ProductCondition
    [postProductArray addObject:@""];//7.Location
    [postProductArray addObject:@""];//8.Exchange to Buy
    [postProductArray addObject:@""];//9.Fixeggd Price
    [postProductArray addObject:@""];//10.Latitude
    [postProductArray addObject:@""];//11.longitude
    [postProductArray addObject:@""];//12.Instant_buy
    [postProductArray addObject:@""];//13.paypalID
    [postProductArray addObject:@""];//14.shippingCost
    [postProductArray addObject:@""];//15.countryID
    [postProductArray addObject:@""];//16.filterparams
    [postProductArray addObject:@""];//17.filter
    [postProductArray addObject:@""];//18.youtube link
    [postProductArray addObject:@""];//19.sub category name 
    [postProductArray addObject:@""];//20.showLocation
    [postProductArray addObject:@""];//21.childCategory ID
    [postProductArray addObject:@""];//22.childCategory name
    [postProductArray addObject:@""];//23.posted type

    [editProfileArray addObject:@""];//0.UserID
    [editProfileArray addObject:@""];//1.Fullname
    [editProfileArray addObject:@""];//2.UserImg
    [editProfileArray addObject:@""];//3.Facebook
    [editProfileArray addObject:@""];//4.Mobilenumber
    [editProfileArray addObject:@""];//5.Show mobilenumber
    
    [addProfilePhoto addObject:@""]; //for profile Photo
    
    [myorderParticularArray addObject:@""]; //for replace myorder datas
    [mysaleParticularArray addObject:@""]; //for replace mysale datas
    myorderIndexpath = @"";
    mysaleIndexpath = @"";

    deleteProduct = @"";
    promoteProduct=@"";
    languageSelected=@"English"; //Default Language
    fromAddproduct=@"NO";
    chatfilter=@"abcdefghijklmnopqrstuvwxyz1234567890ABCDEFGHIJKLMNOPQRSTUVWXYZ ()*-+=.,@&amp;?#!$%:_&lt;&gt;&quot;^ ";
    Passwordfilter=@"abcdefghijklmnopqrstuvwxyz1234567890ABCDEFGHIJKLMNOPQRSTUVWXYZ.$@#%-*:?!_,&amp;";
    Emailfilter=@"abcdefghijklmnopqrstuvwxyz1234567890ABCDEFGHIJKLMNOPQRSTUVWXYZ.@-_";
    fullnamefilter=@"abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ ";
    usernamefilter=@"abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ";
    CategoryTabbed=@"Category";
    detailArraySelectedIndex = 0;
    ChatImgURL=@"";
    mapImageURL=@"";
    
    
    //Allow notification
    showNotificationFlag = YES;
    currentChater = @"";
    distancestring = @"";
    //Font Customize size
    if (isAboveiOSVersion7) {
        bigFont=28;
        titleSize=20;
        headingSize=18;
        normalText=16;
        smallText=14;
    }
    else
    {
        bigFont=26;
        titleSize=18;
        headingSize=16;
        normalText=14;
        smallText=12;
    }
    
  
    if (![defaults objectForKey:@"appfirsttime"]){
        [UIApplication sharedApplication].statusBarHidden = YES;

    }else{
        self.distancestring = @"km";
        [UIApplication sharedApplication].statusBarHidden = NO;

    }
    
    if ([[NSUserDefaults standardUserDefaults]objectForKey:@"location"]!=NULL)
    {
        [mapLocationArray addObject:[[[NSUserDefaults standardUserDefaults]objectForKey:@"location"]objectAtIndex:0]];//set lat
        [mapLocationArray addObject:[[[NSUserDefaults standardUserDefaults]objectForKey:@"location"]objectAtIndex:1]];//set lon
        [mapLocationArray addObject:[[[NSUserDefaults standardUserDefaults]objectForKey:@"location"]objectAtIndex:2]];//set placemark
        [mapLocationArray addObject:[[[NSUserDefaults standardUserDefaults]objectForKey:@"location"]objectAtIndex:3]];//current lat
        [mapLocationArray addObject:[[[NSUserDefaults standardUserDefaults]objectForKey:@"location"]objectAtIndex:4]];//current lon
        [mapLocationArray addObject:[[[NSUserDefaults standardUserDefaults]objectForKey:@"location"]objectAtIndex:5]];//current placemark
        [mapLocationArray addObject:[[[NSUserDefaults standardUserDefaults]objectForKey:@"location"]objectAtIndex:6]];//current Mode
        
        //Homepage
        
       
        
    }else{
        [mapLocationArray addObject:@""];//set lat
        [mapLocationArray addObject:@""];//set lon
        [mapLocationArray addObject:@""];//set placemark
        [mapLocationArray addObject:@""];//current lat
        [mapLocationArray addObject:@""];//current lon
        [mapLocationArray addObject:@""];//current placemark
        [mapLocationArray addObject:@"WorldWide"];//current Mode
        [[NSUserDefaults standardUserDefaults]  setValue:mapLocationArray forKey:@"location"];
        [[NSUserDefaults standardUserDefaults] synchronize];
    }
    
    if ([[NSUserDefaults standardUserDefaults]objectForKey:@"choosedDataArray"]!=NULL)
    {
    [HomeSearchArray replaceObjectAtIndex:0 withObject:[[[NSUserDefaults standardUserDefaults]objectForKey:@"location"]objectAtIndex:0]];//latitude 0
    [HomeSearchArray replaceObjectAtIndex:1 withObject:[[[NSUserDefaults standardUserDefaults]objectForKey:@"location"]objectAtIndex:1]];//longitude 1
    [HomeSearchArray replaceObjectAtIndex:2 withObject:[[[NSUserDefaults standardUserDefaults]objectForKey:@"location"]objectAtIndex:2]];//Current Placemark 2
    }
    if ([[NSUserDefaults standardUserDefaults]objectForKey:@"addchoosedDataArray"]!=NULL)
    {
        [postProductArray replaceObjectAtIndex:10 withObject:[[[NSUserDefaults standardUserDefaults]objectForKey:@"addchoosedDataArray"]objectAtIndex:0]];//latitude 0
        [postProductArray replaceObjectAtIndex:11 withObject:[[[NSUserDefaults standardUserDefaults]objectForKey:@"addchoosedDataArray"]objectAtIndex:1]];//longitude 1
        [postProductArray replaceObjectAtIndex:7 withObject:[[[NSUserDefaults standardUserDefaults]objectForKey:@"addchoosedDataArray"]objectAtIndex:2]];//Current Placemark 2
    }
    else{

        [postProductArray replaceObjectAtIndex:7 withObject:@""];

    }
    
    
    //Language Parsing
    //Check for first time set language english
    if ([[NSUserDefaults standardUserDefaults]objectForKey:@"language"]==NULL)
    {
        [[NSUserDefaults standardUserDefaults]  setValue:@"English" forKey:@"language"];
        [[NSUserDefaults standardUserDefaults] synchronize];
    }else{
        languageSelected = [[NSUserDefaults standardUserDefaults] objectForKey:@"language"];
    }
    //NSLog(@"languageSelected:%@",languageSelected);
    
    //TODO:fuctionCall
    [self performSelectorOnMainThread:@selector(changingLanguage) withObject:nil waitUntilDone:YES];
    if ([self connectedToNetwork] == NO)
    {
        [self networkError];
    }else{
        [self performSelectorOnMainThread:@selector(getProfileInfo) withObject:nil waitUntilDone:YES];
        [self performSelectorOnMainThread:@selector(defaultDataParsing) withObject:nil waitUntilDone:YES];
    }
//    [self adminchecking];
    

    
    //TODO:appearance
    
    [navi setNavigationBarHidden:YES];
    self.window.rootViewController = navi;
    
    
    if(_notifiFlag)
    {
        _notifiFlag = NO;
        [self notificationRedirectionPages:notifiDict tyoe:@""];
    }
    
    self.window.backgroundColor = [UIColor whiteColor];
    
    //TODO:add Product
    
    addproductView = [[UIView alloc]init];
    [addproductView setFrame:CGRectMake(0-200,windowHeight-120,200, 50)];
    [addproductView setBackgroundColor:[UIColor clearColor]];
    [navi.view addSubview:addproductView];
    
    UIButton * takePhotoBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    UIButton * fromGalleryBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    
    [takePhotoBtn setFrame:CGRectMake(10,5,40,40)];
    [fromGalleryBtn setFrame:CGRectMake(150,5,40,40)];
    
    [takePhotoBtn setBackgroundColor:AppThemeColor];
    [fromGalleryBtn setBackgroundColor:AppThemeColor];
    
    [addproductView addSubview:takePhotoBtn];
    [addproductView addSubview:fromGalleryBtn];
    [self prefersStatusBarHidden];
    [UIApplication sharedApplication].statusBarHidden = NO;
    
//    NSString *ver = [[UIDevice currentDevice] systemVersion];
//    int ver_int = [ver intValue];
//
//    if (ver_int == 12){
//        versionhigher = @"ios_12";
//        LanchPage * myvc = [[LanchPage alloc]initWithNibName:@"LanchPage" bundle:nil];
//        self.window.rootViewController = myvc;
//        [self.window makeKeyAndVisible];
//    }else{
//        versionhigher = @"other_version";
//        LanchPage * myvc = [[LanchPage alloc]initWithNibName:@"LanchPage" bundle:nil];
//        self.window.rootViewController = myvc;
//        [self.window makeKeyAndVisible];
//    }

    [[ConnectionManager sharedManager] startMonitoring];


   
    [FIRApp configure];
    //[self registerForRemoteNotifications];
    
    [[NSNotificationCenter defaultCenter]addObserver:self selector:@selector(tokenRefreshNotification:) name:FIRMessagingRegistrationTokenRefreshedNotification object:nil];
    [FIRMessaging messaging].delegate = self;
  
    [UNUserNotificationCenter currentNotificationCenter].delegate = self;
    UNAuthorizationOptions authOptions =
    UNAuthorizationOptionAlert
    | UNAuthorizationOptionSound
    | UNAuthorizationOptionBadge;
    [[UNUserNotificationCenter currentNotificationCenter] requestAuthorizationWithOptions:authOptions completionHandler:^(BOOL granted, NSError * _Nullable error) {
    }];
    
    // For iOS 10 data message (sent via FCM)
    [[UIApplication sharedApplication] registerForRemoteNotifications];
    return YES;
}




- (void)tokenRefreshNotification:(NSNotification *)notification
{
    NSString *refreshedToken = [[FIRMessaging messaging] FCMToken];
    NSLog(@"fir token is %@",refreshedToken);
    
    if (refreshedToken!=nil)
    {
        
        [[NSUserDefaults standardUserDefaults]setObject:refreshedToken forKey:@"DToken"];
        [[NSUserDefaults standardUserDefaults] synchronize];
        if ([[NSUserDefaults standardUserDefaults]objectForKey:@"user_id"]!=NULL)
        {
            //[self registerDeviceTokenToServer];
        }
    }
    //[self connectToFcm];
}

- (void)connectToFcm
{
    if (![[FIRMessaging messaging] FCMToken]) {
        return;
    }
    [[FIRMessaging messaging] disconnect];
    [[FIRMessaging messaging] connectWithCompletion:^(NSError * _Nullable error) {
        if (error != nil) {
            //NSLog(@"Unable to connect to FCM. %@", error);
        } else {
            //NSLog(@"Connected to FCM.");
            //test
        }
    }];
}
- (BOOL)prefersStatusBarHidden
{
    return NO;
}

-(void) configureBannerView{
    //Banner view
//    [bannerMainView setHidden:NO];
   
    //NSString *admob = [[NSUserDefaults standardUserDefaults] objectForKey:@"admob_banner_id"];
    NSString *admob = [[adminDict objectForKey:@"result"] objectForKey:@"admob_banner_id"];
    //NSLog(@"valuesssadmob:%@",admob);
    //    //NSLog(@"valueAdd:%@",[[NSUserDefaults standardUserDefaults]objectForKey:@"admob_Banner_id"]);
    self.bannerView1.adUnitID = admob;//adsenseKey;
    bannerView1.rootViewController = self;
    self.bannerView1.delegate = self;
    [bannerMainView addSubview:bannerView1];
    [bannerView1 loadRequest:[GADRequest request]];
}

#pragma mark - App Agreement

-(void) addingWebSubView
{
    NSUserDefaults * defaults = [NSUserDefaults standardUserDefaults];
    if (![defaults objectForKey:@"appfirsttime"])
    {
        {

            
            htmlview = [[UIView alloc]init];
            [htmlview setBackgroundColor:BackGroundColor];
            [htmlview setFrame:CGRectMake(0, 0,windowWidth,windowHeight)];
            [self.window addSubview:htmlview];
            [self.window bringSubviewToFront:htmlview];
            
            UIImageView * appBarImage = [[UIImageView alloc]init];
            [appBarImage setImage:[UIImage imageNamed:@"applicatiobbarlogo.png"]];
            if (is_iPhoneX) {
                [appBarImage setFrame:CGRectMake(0,30,windowWidth,44)];
            }else{
                [appBarImage setFrame:CGRectMake(0,20,windowWidth,44)];
            }
            [htmlview addSubview:appBarImage];
            
            UIImageView * bgImgView = [[UIImageView alloc]init];
            [bgImgView setImage:[UIImage imageNamed:@"bg.png"]];
            [bgImgView setFrame:CGRectMake(0,20,windowWidth,windowHeight-20)];
            [htmlview addSubview:bgImgView];
            
            UILabel * headerLabel = [[[UILabel alloc]init]autorelease];
            [headerLabel setText:AppName];
            [headerLabel setFont:[UIFont fontWithName:appFontBold size:20]];
            [headerLabel setTextColor:AppTextColor];
            [headerLabel setBackgroundColor:[UIColor clearColor]];
            [headerLabel setTextAlignment:NSTextAlignmentCenter];
            if (is_iPhoneX) {
                [headerLabel setFrame:CGRectMake(0,30,windowWidth,44)];
            }else{
                [headerLabel setFrame:CGRectMake(0,20,windowWidth,44)];
            }
            [htmlview addSubview:headerLabel];
            
            UIView * tosBGView = [[UIView alloc] init];
                        [tosBGView setBackgroundColor:whitecolor];
                        [tosBGView setFrame:CGRectMake(10, 74, windowWidth-20, windowHeight-150)];
                        [htmlview addSubview:tosBGView];
                        

            
            TOSwebview = [[WKWebView alloc]init];
            TOSwebview.navigationDelegate = self;
            if (is_iPhoneX) {
                [TOSwebview setFrame:CGRectMake(20,84,windowWidth-40,windowHeight-150)];
;
            }else{
                [TOSwebview setFrame:CGRectMake(20,84,windowWidth-40,windowHeight-140)];            }
            [htmlview addSubview:TOSwebview];
            
            multiColorLoader=[[BLMultiColorLoader alloc]init];
            multiColorLoader.lineWidth = 2.0;
            multiColorLoader.colorArray = [NSArray arrayWithObjects:[UIColor redColor],
                                           [UIColor purpleColor],
                                           [UIColor greenColor],
                                           [UIColor blueColor], nil];
            [multiColorLoader setFrame:CGRectMake((windowWidth-30)/2, (windowHeight-30)/2, 30, 30)];
            [multiColorLoader startAnimation];
            [multiColorLoader stopAnimation];
            [TOSwebview addSubview:multiColorLoader];
            
            UIView * bgview = [UIView new];
            [bgview setBackgroundColor:[UIColor whiteColor]];
            [htmlview addSubview:bgview];
            
            
            UIButton * acceptBtn = [UIButton buttonWithType:UIButtonTypeCustom];
            [acceptBtn addTarget:self action:@selector(goToHomePage) forControlEvents:UIControlEventTouchUpInside];
            [acceptBtn setBackgroundColor:AppThemeColor];
            [acceptBtn setTitle:[self.languageDict objectForKey:@"accept"] forState:UIControlStateNormal];
            [acceptBtn setTitleColor:whitecolor forState:UIControlStateNormal];
            [acceptBtn setTitleColor:whitecolor forState:UIControlStateSelected];
            [acceptBtn.titleLabel setFont:[UIFont fontWithName:appFontBold size:15]];
            [acceptBtn.layer setBorderWidth:1];
            [acceptBtn.layer setBorderColor:AppThemeColor.CGColor];
            [acceptBtn setTintColor:whitecolor];
            [acceptBtn.layer setCornerRadius:3];
            [acceptBtn.layer setMasksToBounds:YES];
            [htmlview addSubview:acceptBtn];
            
            UIButton * denyBtn = [UIButton buttonWithType:UIButtonTypeCustom];
            [denyBtn setFrame:CGRectMake((windowWidth/2)+((windowWidth/2)-144)/2,windowHeight-50, 144, 42)];
            [denyBtn setBackgroundColor:whitecolor];
            [denyBtn.layer setBorderWidth:1];
            [denyBtn.layer setBorderColor:AppThemeColor.CGColor];
            [denyBtn setTitle:[languageDict objectForKey:@"deny"] forState:UIControlStateNormal];
            [denyBtn setTitleColor:AppThemeColor forState:UIControlStateNormal];
            [denyBtn setTitleColor:AppThemeColor forState:UIControlStateSelected];
            
            [denyBtn.titleLabel setFont:[UIFont fontWithName:appFontBold size:15]];
            [denyBtn.layer setCornerRadius:3];
            [denyBtn.layer setMasksToBounds:YES];
            
            if (is_iPhoneX) {
                [denyBtn setFrame:CGRectMake(7.5,windowHeight-65,(windowWidth/2)-10,45)];
                [acceptBtn setFrame:CGRectMake((windowWidth/2)+2.5, windowHeight-65, (windowWidth/2)-10,45)];
            }else{
                [denyBtn setFrame:CGRectMake(5,windowHeight-45,(windowWidth/2)-10,35)];
                [acceptBtn setFrame:CGRectMake((windowWidth/2)+5, windowHeight-45, (windowWidth/2)-10,35)];
            }
            [denyBtn addTarget:self action:@selector(denyBtnTapped) forControlEvents:UIControlEventTouchUpInside];
            [htmlview addSubview:denyBtn];
            if (is_iPhoneX) {
                [bgview setFrame:CGRectMake(0, windowHeight-70,windowWidth,55)];
            }else{
                [bgview setFrame:CGRectMake(0, windowHeight-55,windowWidth,55)];
            }
            [bgview setBackgroundColor:[UIColor whiteColor]];
            
            
            [bgImgView release];
            [appBarImage release];
            
            NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
            NSString *urlString = [NSString stringWithFormat:@"%@tos",restSiteURL];
            NSURL *url = [NSURL URLWithString:urlString];
            NSString *userUpdate =[NSString stringWithFormat:@"%@",restAuth];
            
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
                
                if(data!=nil){
                    
                NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                {
                    dispatch_async(dispatch_get_main_queue(), ^{
                        NSString * htmlStr = [NSString stringWithFormat:@"<div style=\"font-family: %@;text-align:justify;width:%f;word-wrap:break-word; font-size: %i\">%@</div>",
                                              appFontRegular,self.windowWidth-30,
                                              40,
                                              [responseDictionary objectForKey:@"message"]];
                        
                        [TOSwebview loadHTMLString:htmlStr baseURL:nil];
                        [TOSwebview.scrollView setBounces:NO];
                        [TOSwebview.scrollView setBouncesZoom:NO];
                    });
                    
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                }
                }
            }];
            [dataTask resume];
        }
    }
}

#pragma mark  FirstTime Load for webview

-(void)webViewDidFinishLoad:(WKWebView *)webView
{
    [multiColorLoader stopAnimation];
    [multiColorLoader setHidden:YES];
    
}

-(void) goToHomePage
{


    [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleLightContent;
    tabViewControllerObj = [[TabViewController alloc]initWithNibName:@"TabViewController" bundle:nil];
    navi = [[AHKNavigationController alloc]initWithRootViewController:tabViewControllerObj];
    [navi setNavigationBarHidden:YES];
    dispatch_async(dispatch_get_main_queue(), ^{
        self.window.rootViewController = navi;
    NSUserDefaults * defaults = [NSUserDefaults standardUserDefaults];
    [defaults setBool:YES forKey:@"appfirsttime"];

    [htmlview removeFromSuperview];
    });
}

-(void) denyBtnTapped
{
    exit(0);
}

#pragma mark - tabbar
-(void) tabbarFrameHide{
    [tabViewControllerObj.tabBarController hideNewTabBar];
    [tabViewControllerObj.tabBarController.view setFrame:CGRectMake(0,0, windowWidth, windowHeight+50)];
}


#pragma mark - LocationManager
-(void) getLocationnonvoid
{
    //Check location Service Enabled
    if ([CLLocationManager locationServicesEnabled])
    {
        locationManager=[[CLLocationManager alloc] init];
        CLAuthorizationStatus status = [CLLocationManager authorizationStatus];
        if(status!=2){
//            [locationManager setDelegate:self];
            locationManager.distanceFilter = 100.0; //whenever we move
            locationManager.desiredAccuracy = kCLLocationAccuracyBest;
            [locationManager startUpdatingLocation];
            [locationManager startUpdatingHeading];
            
            geocoder = [[CLGeocoder alloc] init];
            CLLocation *location = [locationManager location];
            CLLocationCoordinate2D coordinate = [location coordinate];
            currentlongitude=coordinate.longitude;
            currentlatitude=coordinate.latitude;
            defaultlongitude=coordinate.longitude;
            defaultlatitude=coordinate.latitude;

            [self getPlacemark];//get current location
        }else{
            currentlongitude=0;
            currentlatitude=0;
            defaultlongitude=0;
            defaultlatitude=0;
            currentPlacemark=@"WorldWide";
        }
    }else{
        currentlongitude=0;
        currentlatitude=0;
        currentPlacemark=@"WorldWide";
        defaultlongitude=0;
        defaultlatitude=0;
    }
    if ([[NSUserDefaults standardUserDefaults]objectForKey:@"choosedDataArray"]!=NULL)
    {
        //Location already set
    }
    else
    {
        NSMutableArray * chooseArray = [[NSMutableArray alloc]init];
        [chooseArray addObject:@""];//latitude
        [chooseArray addObject:@""];//longitude
        [chooseArray addObject:@"WorldWide"];//Current Placemark
        [[NSUserDefaults standardUserDefaults]setObject:chooseArray forKey:@"choosedDataArray"];
    }
}

-(void) getPlacemark
{
    CLGeocoder *ceo = [[CLGeocoder alloc]init];
    CLLocation *loc = [[CLLocation alloc]initWithLatitude:currentlatitude longitude:currentlongitude];
    currentPlacemark=@"WorldWide";
    [ceo reverseGeocodeLocation:loc
              completionHandler:^(NSArray *placemarks, NSError *error) {
                  CLPlacemark *placemark = [placemarks objectAtIndex:0];
                  //String to hold address
                  NSString *locatedAt = [[placemark.addressDictionary valueForKey:@"FormattedAddressLines"] componentsJoinedByString:@","];
                  //NSLog(@"I am currently at %@",locatedAt);
                  currentPlacemark=[NSString stringWithFormat:@"%@",locatedAt];

                  [mapLocationArray replaceObjectAtIndex:3 withObject:[NSString stringWithFormat:@"%f",currentlatitude]];
                  [mapLocationArray replaceObjectAtIndex:4 withObject:[NSString stringWithFormat:@"%f",currentlongitude]];
                  [mapLocationArray replaceObjectAtIndex:5 withObject:[NSString stringWithFormat:@"%@",currentPlacemark]];
                  NSUserDefaults * defaults = [NSUserDefaults standardUserDefaults];
                  if ([currentPlacemark isEqualToString:@"North Atlantic Ocean"]) {
                      [defaults setObject:@"WorldWide" forKey:@"initial_address"];
                      [defaults setObject:@"0" forKey:@"initial_lat"];
                      [defaults setObject:@"0" forKey:@"initial_lng"];
                  }else{
                      [defaults setObject:[NSString stringWithFormat:@"%@",currentPlacemark] forKey:@"initial_address"];
                      [defaults setObject:[NSString stringWithFormat:@"%f",currentlatitude] forKey:@"initial_lat"];
                      [defaults setObject:[NSString stringWithFormat:@"%f",currentlongitude] forKey:@"initial_lng"];
                  }
             

                  [[NSUserDefaults standardUserDefaults]setObject:@"true" forKey:@"profile_updated"];
                  [[NSUserDefaults standardUserDefaults]setObject:placemark.locality forKey:@"profile_city"];
                  [[NSUserDefaults standardUserDefaults]setObject:placemark.administrativeArea forKey:@"profile_state"];
                  [[NSUserDefaults standardUserDefaults]setObject:placemark.country forKey:@"profile_country"];
                  [[NSUserDefaults standardUserDefaults]setObject:[NSString stringWithFormat:@"%@,%@,%@",placemark.locality,placemark.administrativeArea,placemark.country] forKey:@"profile_location"];
                  [[NSUserDefaults standardUserDefaults] synchronize];
                  
                  
              }
     ];
}

- (void)requestWhenInUseAuthorization
{
    CLAuthorizationStatus status = [CLLocationManager authorizationStatus];
    // If the status is denied or only granted for when in use, display an alert
    if (status == kCLAuthorizationStatusAuthorizedWhenInUse || status == kCLAuthorizationStatusDenied) {
        NSString *title;
        title = [self.languageDict valueForKey:@"alert"];
        NSString *message = [self.languageDict valueForKey:@"location_permission"];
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
                                   actionWithTitle:[self.languageDict objectForKey:@"cancel"]
                                   style:UIAlertActionStyleDefault
                                   handler:^(UIAlertAction * action) {
                                       //Handle no, thanks button
                                   }];
        [alert addAction:noButton];

        [self.window.rootViewController presentViewController:alert animated:true completion:nil];

        
    }
    // The user has not enabled any location services. Request background authorization.
    else if (status == kCLAuthorizationStatusNotDetermined) {
        [locationManager requestWhenInUseAuthorization];
    }
}


- (void)locationManager:(CLLocationManager *)manager didUpdateLocations:(NSArray *)locations
{
    if (locations == nil)
        return;
    CLLocation *location = [manager location];
    CLLocationCoordinate2D coordinate = [location coordinate];
    currentlongitude=coordinate.longitude;
    currentlatitude=coordinate.latitude;
  
    
    [self getPlacemark];
    [[NSUserDefaults standardUserDefaults]  setValue:mapLocationArray forKey:@"location"];
}

-(void)locationManager:(CLLocationManager *)manager didChangeAuthorizationStatus:(CLAuthorizationStatus)status{
    switch (status) {
        case kCLAuthorizationStatusNotDetermined:
        case kCLAuthorizationStatusRestricted:
        case kCLAuthorizationStatusDenied:
        {
        }
            break;
        default:{
        }
            break;
    }
}

- (void)locationManager:(CLLocationManager *)manager didFailWithError:(NSError *)error
{
    
    
}

#pragma mark - network connection
/**
 To check the network connection in the app
 */

- (BOOL) connectedToNetwork
{
    // Create zero addy
    struct sockaddr_in zeroAddress;
    bzero(&zeroAddress, sizeof(zeroAddress));
    zeroAddress.sin_len = sizeof(zeroAddress);
    zeroAddress.sin_family = AF_INET;
    
    // Recover reachability flags
    SCNetworkReachabilityRef defaultRouteReachability = SCNetworkReachabilityCreateWithAddress(NULL, (struct sockaddr *)&zeroAddress);
    SCNetworkReachabilityFlags flags;
    
    BOOL didRetrieveFlags = SCNetworkReachabilityGetFlags(defaultRouteReachability, &flags);
    CFRelease(defaultRouteReachability);
    
    if (!didRetrieveFlags)
    {
        printf("Error. Could not recover network reachability flags\n");
        return 0;
    }
    BOOL isReachable = flags & kSCNetworkFlagsReachable;
    BOOL needsConnection = flags & kSCNetworkFlagsConnectionRequired;
    
    BOOL isConnected = isReachable && !needsConnection;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        if (isConnected && self.alertController.presentingViewController){
            [self networkError];
        }
    });
    return isConnected;

    /*return (isReachable && !needsConnection) ? YES : NO;*/
}

-(void) networkError{
    
    /*UIAlertController * alert = [UIAlertController
                                 alertControllerWithTitle:[languageDict objectForKey:@"alert"]
                                 message:@"Fasak app with no network.Kindly connect with network."
                                 preferredStyle:UIAlertControllerStyleAlert];
    
    UIAlertAction* yesButton = [UIAlertAction
                                actionWithTitle:@"ok"
                                style:UIAlertActionStyleDefault
                                handler:^(UIAlertAction * action) {
                                    exit(0);
                                }];

    [alert addAction:yesButton];
    [self.window.rootViewController presentViewController:alert animated:true completion:nil];*/
    /*if (!self.alertController.presentingViewController) {
        [self.window.rootViewController presentViewController:self.alertController animated:true completion:nil];
    }else{
        if (self.connectedToNetwork){
            [self.alertController dismissViewControllerAnimated:YES completion:nil];
        }
    }*/
}
-(void) adminchecking
{
        
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@admindatas",restSiteURL];
    
   
        NSURL *url = [NSURL URLWithString:urlString];
//        NSString *userUpdate =[NSString stringWithFormat:@"%@&lang_type=%@",restAuth,[self gettingLanguageCode]];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&lang_type=%@&user_id=%@",restAuth,[self gettingLanguageCode],[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]];
    NSLog(@"adminDict123:%@",url);
    NSLog(@"adminDictparams:%@",userUpdate);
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
            if (data!=nil)
            {
                NSLog(@"adminDictrsp:%@",response);
            NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                //NSLog(@"responseDictionaryk:%@",responseDictionary);
                dispatch_async(dispatch_get_main_queue(), ^{
                    adminDict = [[responseDictionary objectForKey:@"result"] mutableCopy];
                    
                        [navi setNavigationBarHidden:YES];
                        self.window.rootViewController = navi;
                        self.window.backgroundColor = [UIColor whiteColor];
                        [self.window makeKeyAndVisible];
                    
                    default_state = [[responseDictionary objectForKey:@"result"] objectForKey:@"default_State"];
                    NSLog(@"adminDict123:%@",adminDict); 
                    cityDistance = @"50";
                    stateDistance = @"500";
                    countryDistance = @"3000";
                    
                    if([[[responseDictionary objectForKey:@"result"] objectForKey:@"industrial_ads_enabled"] isEqualToString:@"true"]){
                        interstitialAdFlag = YES;
                        }else{
                            interstitialAdFlag = NO;
                    }
                    if([[[responseDictionary objectForKey:@"result"] objectForKey:@"payu_mode"] isEqualToString:@"Test"]){
                                payuTestFlag = YES;
                        }else{
                            payuTestFlag = NO;
                    }
                    [chat_template removeAllObjects];
                    [chat_template addObjectsFromArray:[[responseDictionary objectForKey:@"result"]objectForKey:@"chat_template"]];
                    [chat_security removeAllObjects];
                    [tempSecurityKey removeAllObjects];
                    [tempSecurityValue removeAllObjects];
                    for(int i=0;i<[[[responseDictionary objectForKey:@"result"]objectForKey:@"chat_security"] count];i++){
                        [chat_security addObject:[[[[responseDictionary objectForKey:@"result"]objectForKey:@"chat_security"] objectAtIndex:i] lowercaseString]];
                    }
                    for(NSArray *tempArray in chat_security){
                        NSArray *value = [[[NSString stringWithFormat:@"%@",tempArray] lowercaseString] componentsSeparatedByString:@"__"];
                        [tempSecurityKey addObject:[value objectAtIndex:0]];
                        [tempSecurityValue addObject:[value objectAtIndex:1]];
                            
                    }
//                    [chat_security addObjectsFromArray:[[responseDictionary objectForKey:@"result"]objectForKey:@"chat_security"]];
//                        //NSLog(@"result:%@",[defaultDict objectForKey:@"result"]);
                        if([[[responseDictionary objectForKey:@"result"] objectForKey:@"buynow"] isEqualToString:@"disable"]){
                            buynowModuleFlag = NO;
                        }else{
                            buynowModuleFlag = NO;
                        }
                    
                    //adding
                    
                    if([[NSString stringWithFormat:@"%@",[[responseDictionary objectForKey:@"result"] objectForKey:@"admob_native_status"]] isEqualToString:@"0"]){
                    
                        admobModuleFlag = NO;
                    }else{
                        admobModuleFlag = YES;
                    }
                    //sat add
//                    if([[NSString stringWithFormat:@"%@",[[responseDictionary objectForKey:@"result"] objectForKey:@"banner"]] isEqualToString:@"enable"]){
//                    
//                        bannerEnable = YES;
//                    }else{
//                        bannerEnable = NO;
//                    }
                    

                        if([[[responseDictionary objectForKey:@"result"] objectForKey:@"exchange"] isEqualToString:@"disable"]){
                            exchangeModuleFlag = NO;
                        }else{
                            exchangeModuleFlag = YES;
                        }
                    
                        if([[[responseDictionary objectForKey:@"result"] objectForKey:@"banner"] isEqualToString:@"disable"]){
                            bannerEnable = NO;
                        }else{
                            bannerEnable = YES;
                            @try {
                                [bannerDetailsArray removeAllObjects];
                                [bannerDetailsArray addObjectsFromArray:[[responseDictionary objectForKey:@"result"] objectForKey:@"bannerData"]];
                            } @catch (NSException *exception) {

                            } @finally {

                            }

                        }
//                    [ myNumber isEqualToNumber:[NSNumber numberWithInt:5]];

                    if([[[responseDictionary objectForKey:@"result"] objectForKey:@"adsenseEnable"] isEqualToNumber:[NSNumber numberWithInt:0]]){
                                               addSenseFlag = NO;
                                           }else{
                                               addSenseFlag = YES;
                                               
                                              // mobileAdID = [NSString stringWithFormat:@"%@", [[responseDictionary objectForKey:@"result"]  objectForKey:@"admob_banner_id"]];
                                               
                                            //   //NSLog(@"mobileAd==>%@", mobileAdID);
                                               
                                             [self configureBannerView];

                                           }
//
                    
                        if([[[responseDictionary objectForKey:@"result"] objectForKey:@"paid_banner"] isEqualToString:@"disable"]){
                            addbannerModuleFlag = NO;
                        }else{
                            addbannerModuleFlag = YES;
                        }
                    
                    if([[[responseDictionary objectForKey:@"result"] objectForKey:@"site_maintenance"] isEqualToString:@"disable"]){
                        siteMaintenanceModuleFlag = NO;
                    }else{
                        siteMaintenanceModuleFlag = YES;
                        
                        SiteMaintenancePage* firstpageObj=[[SiteMaintenancePage alloc]initWithNibName:@"SiteMaintenancePage" bundle:nil];
                        [firstpageObj setModalPresentationStyle:UIModalPresentationFullScreen];
                        [_window.rootViewController presentViewController:firstpageObj animated:YES completion:nil];
                    }
                    
                    if([[[responseDictionary objectForKey:@"result"] objectForKey:@"promotion"] isEqualToString:@"disable"]){
                        promotionModuleFlag = NO;
                    }else{
                        promotionModuleFlag = YES;
                    }
                    
                    if([[[responseDictionary objectForKey:@"result"] objectForKey:@"googlemap"] isEqualToString:@"image"])
                    {
                        imageFlag = YES;
                        googlemapFlag = NO;
                        adsenseFlag = NO;
                        mapImageURL = [[responseDictionary objectForKey:@"result"] objectForKey:@"googlemap_key"];
                    }
                    else if([[[responseDictionary objectForKey:@"result"] objectForKey:@"googlemap"] isEqualToString:@"adsense"])
                    {
                        adsenseFlag = YES;
                        imageFlag = NO;
                        googlemapFlag = NO;
                        adsenseURL = [NSString stringWithFormat:@"%@",[[responseDictionary objectForKey:@"result"] objectForKey:@"googlemap_key"]];
                    }
                    else{
                        adsenseFlag = NO;
                        imageFlag = NO;
                        googlemapFlag = YES;
                        
                    }
                    
//                    if([[[responseDictionary objectForKey:@"result"] objectForKey:@"googlemap"] isEqualToString:@"enable"]){
//                        googlemapFlag = YES;
//                        mapImageURL = [[responseDictionary objectForKey:@"result"] objectForKey:@"googlemap_img"];
//
//
//                    }else{
//                        googlemapFlag = NO;
//                    }
                
                });
                
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                categoryAdded = YES;
                [HSUtility adminDisable];
            }
            }
            else
            {
                [self adminchecking];
            }
        }];
        [dataTask resume];
}
-(void)loadprivacydetails {
    if ([self connectedToNetwork] == NO)
    {
        [self networkError];
    }else{
        
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@admindatas",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate =[NSString stringWithFormat:@"%@&lang_type=%@",restAuth,[self gettingLanguageCode]];
        
        //NSLog(@"%@",url);
        //NSLog(@"%@",userUpdate);
        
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
                //NSLog(@"%@",urlRequest);
                //NSLog(@"%@",responseDictionary);
                
                if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                {
                    NSMutableDictionary *temp = [[NSMutableDictionary alloc]init];
                    [temp addEntriesFromDictionary:responseDictionary];
                    NSMutableDictionary * defaultDict = [[NSMutableDictionary alloc]init];
                    [defaultDict addEntriesFromDictionary:temp];
                    //NSLog(@"ADMIN DATAS : %@",defaultDict);
                    [privacyDetailsDict removeAllObjects];
                    [privacyDetailsDict addEntriesFromDictionary:[defaultDict objectForKey:@"result"]];
                    
                }
            else{
                [self loadprivacydetails];
            }
        }
        }];
        [dataTask resume];
    }
}









#pragma mark - Notification
-(void) addMessageFromRemoteNotification:(NSDictionary*)userInfo
{
    NSString * alretStr = [NSString stringWithFormat:@"%@",[[userInfo objectForKey:@"aps"] objectForKey:@"alert"]];
    NSRange r;
    while ((r = [alretStr rangeOfString:@"<[^>]+>" options:NSRegularExpressionSearch]).location != NSNotFound)
        alretStr = [alretStr stringByReplacingCharactersInRange:r withString:@""];
    
    NSAttributedString *tittleattributedString = [[NSAttributedString alloc]
                                                  initWithData: [alretStr dataUsingEncoding:NSUnicodeStringEncoding]
                                                  options: @{ NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType }
                                                  documentAttributes: nil
                                                  error: nil
                                                  ];
    
    
    NSString * alertStr = tittleattributedString.string;
    ISMessages* alert = [ISMessages cardAlertWithTitle:@"Fasak Support"
                                               message:alertStr
                                             iconImage:[UIImage imageNamed:@"applogo.png"]
                                              duration:3.f
                                           hideOnSwipe:YES
                                             hideOnTap:YES
                                             alertType:ISAlertTypeCustom
                                         alertPosition:0];
    
    alert.titleLabelFont = SmallButtonFont;
    alert.titleLabelTextColor = whitecolor;
    
    alert.messageLabelFont = SmallButtonFont;
    alert.messageLabelTextColor = whitecolor;
    
    alert.alertViewBackgroundColor =LightBlackBGcolor;
    
    [alert show:^{
//        if([[[userInfo objectForKey:@"aps"] objectForKey:@"type"]isEqualToString:@"notification"])
//        {
//            UINavigationController * vc = [tabViewControllerObj.tabBarController.viewControllers objectAtIndex:tabID];
//            NotificationPage * NotificationPageObj = [[NotificationPage alloc]initWithNibName:@"NotificationPage" bundle:nil];
//            [vc pushViewController:NotificationPageObj animated:YES];
//            [NotificationPageObj release];
//        }
//        else
//        {
//
//        }
    } didHide:nil];
    
    
    
    
    

}
#pragma mark - Data Parsing
-(void) defaultDataParsing
{
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@productbeforeadd",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate =[NSString stringWithFormat:@"%@&lang_type=%@",restAuth,[self gettingLanguageCode]];
    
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
            if(data!=nil){
            NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                dispatch_async(dispatch_get_main_queue(), ^{
                    [addcategoryFilterDict addEntriesFromDictionary:[responseDictionary objectForKey:@"result"]];
                    NSMutableArray * countryListArray = [[NSMutableArray alloc]initWithCapacity:0];
                    [countryListArray addObjectsFromArray:[addcategoryFilterDict objectForKey:@"country"]];
                    for (int i=0;i<[[addcategoryFilterDict objectForKey:@"country"]count]; i++)
                    {
                        if ([[[[countryListArray objectAtIndex:i]objectForKey:@"country_name"]uppercaseString]isEqualToString:@"OTHERS"])
                        {
                            [countryListArray removeObjectAtIndex:i];
                            [addcategoryFilterDict setObject:countryListArray forKey:@"country"];
                            break;
                        }
                    }
                });
                
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                [HSUtility adminDisable];
            }
            }
        }];
        [dataTask resume];
    
    [self performSelectorOnMainThread:@selector(defaultCategoryParsing) withObject:nil waitUntilDone:YES];
}
-(void) defaultCategoryParsing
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
                [getcategoryDict removeAllObjects];
                [getcategoryDict addEntriesFromDictionary:[responseDictionary objectForKey:@"result"]];
                categoryAdded = YES;
            });
        }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
            [HSUtility adminDisable];
            categoryAdded = YES;
        }
        
        if (!categoryAdded) {
            [self performSelectorOnMainThread:@selector(defaultCategoryParsing) withObject:nil waitUntilDone:YES];
        }
        }
    }];
    [dataTask resume];
}

-(void) resetBadgeId
{
    
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@resetbadge",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate;
        if ([devicetokenArray count]!=0)
        {
            userUpdate =[NSString stringWithFormat:@"%@&deviceToken=%@",restAuth,[devicetokenArray objectAtIndex:0]];
        }else
        {
            userUpdate =[NSString stringWithFormat:@"%@&deviceToken=aaa",restAuth];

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
            NSError *parseError = nil;
            if (data != nil) {
                NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                {
                    dispatch_async(dispatch_get_main_queue(), ^{
                    });
                    
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                }
            }
        }];
        [dataTask resume];
    
}


-(void) getProfileInfo
{
    if ([[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]!=NULL)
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
                NSError *parseError = nil;
                
                if(data!=nil){
                    
                NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                    NSLog(@"responseDictionary:%@",responseDictionary);
                if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                {
                    dispatch_async(dispatch_get_main_queue(), ^{
                        [UserDetailArray removeAllObjects];
                        [UserDetailArray addObjectsFromArray:[defensiveClassObj profileParsing:[responseDictionary objectForKey:@"result"]]];
                        
                        [[NSUserDefaults standardUserDefaults]setObject:[[UserDetailArray objectAtIndex:0]objectForKey:@"full_name"] forKey:@"full_name"];
                        [[NSUserDefaults standardUserDefaults]setObject:[[UserDetailArray objectAtIndex:0]objectForKey:@"user_img"] forKey:@"photo"];
                    });
                    
                }
                }
            }];
            [dataTask resume];
        }
}


#pragma mark - Upgrade Language

-(void) changingLanguage
{
    NSString * languageStr = @"language";
    if ([[[NSUserDefaults standardUserDefaults] objectForKey:@"language"]isEqualToString:@"English"])
    {
        languageStr = @"English";
    }
    else
    {
        languageStr = [[NSUserDefaults standardUserDefaults] objectForKey:@"language"];
    }
    languageSelected=[[NSUserDefaults standardUserDefaults] objectForKey:@"language"];
    [languageDict removeAllObjects];
    NSError *error;
    NSData *languagedata=[NSData dataWithContentsOfFile:[[NSBundle mainBundle]pathForResource:languageStr ofType:@"json"]];
    [languageDict addEntriesFromDictionary:[NSJSONSerialization JSONObjectWithData:languagedata options:kNilOptions error:&error]];
}

#pragma mark - Validation
/**
 It is used to validate Numeric String
 */
-(BOOL)isNumeric:(NSString*)inputString
{
    NSCharacterSet *charcter =[[NSCharacterSet characterSetWithCharactersInString:@"0123456789"] invertedSet];
    NSString *filtered;
    filtered = [[inputString componentsSeparatedByCharactersInSet:charcter] componentsJoinedByString:@""];
    return [inputString isEqualToString:filtered];
}

/**
 It is used to validate AlphaNumeric String
 */

-(BOOL)isAlphaNumeric:(NSString*)inputString
{
    NSCharacterSet *charcter =[[NSCharacterSet characterSetWithCharactersInString:@"abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"] invertedSet];
    NSString *filtered;
    filtered = [[inputString componentsSeparatedByCharactersInSet:charcter] componentsJoinedByString:@""];
    return [inputString isEqualToString:filtered];
}
/**
 It is used to validate Alphabet String
 */

-(BOOL)isAlpha:(NSString*)inputString
{
    NSCharacterSet *charcter =[[NSCharacterSet characterSetWithCharactersInString:@"abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ "] invertedSet];
    NSString *filtered;
    filtered = [[inputString componentsSeparatedByCharactersInSet:charcter] componentsJoinedByString:@""];
    return [inputString isEqualToString:filtered];
}

/**
 This function is used to get Date from the unix time stamp
 */

-(NSString *)dateDiff:(NSString *)origDate {
    NSDateFormatter *df = [[NSDateFormatter alloc] init];
    [df setFormatterBehavior:NSDateFormatterBehavior10_4];
    [df setDateFormat:@"EEE, dd MMM yy HH:mm:ss VVVV"];
    NSDate *convertedDate = [df dateFromString:origDate];
    [df release];
    NSDate *todayDate = [NSDate date];
    double ti = [convertedDate timeIntervalSinceDate:todayDate];
    ti = ti * -1;
    if(ti < 1) {
        return @"Just now";
    } else     if (ti < 60) {
        return @"Just now";
    } else if (ti < 3600) {
        int diff = round(ti / 60);
        return [NSString stringWithFormat:@"%d minutes ago", diff];
    } else if (ti < 86400) {
        int diff = round(ti / 60 / 60);
        return[NSString stringWithFormat:@"%d hours ago", diff];
    } else if (ti < 604800) {
        int diff = round(ti / 60 / 60 / 24);
        return[NSString stringWithFormat:@"%d days ago", diff];
    }
    else if (ti < 2629743)
    {
        int diff = round(ti / 60 / 60 / 24);
        return[NSString stringWithFormat:@"%d days ago", diff];
    }
    else if (ti < 31556916) {
        int diff = round(ti / 30 / 60 / 60 / 24);
        return[NSString stringWithFormat:@"%d month ago", diff];
    }
    else
    {
        int diff = round(ti / 12 / 30 / 60 / 60 / 24);
        return[NSString stringWithFormat:@"%d Year ago", diff];
    }
}

/**
 Its used to validate email address
 */
-(BOOL) validateEmail: (NSString *) email
{
    NSString *emailRegex = @"[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,4}";
    NSPredicate *emailTest = [NSPredicate predicateWithFormat:@"SELF MATCHES %@", emailRegex];
    BOOL isValid = [emailTest evaluateWithObject:email];
    return isValid;
}
-(NSString*)gettingLanguageCode
{
    NSString * languageCode = @"en";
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

-(void)productDetailPagenotifyNavigation:(NSString*)itemID
{
    
    if ([self connectedToNetwork] == NO)
    {
        [self networkError];
    }else
    {
        NSMutableArray * itemDetailArray = [NSMutableArray new];
            NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
            NSString *urlString = [NSString stringWithFormat:@"%@searchbyitem",restSiteURL];
            NSURL *url = [NSURL URLWithString:urlString];
            NSString *userUpdate =[NSString stringWithFormat:@"%@&item_id=%@&user_id=%@&lang_type=%@",restAuth,itemID,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[self gettingLanguageCode]];
            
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
                            NSMutableDictionary *defaultDict = [[NSMutableDictionary alloc]init];
                            NSMutableDictionary *temp = [[NSMutableDictionary alloc]init];
                            [temp addEntriesFromDictionary:responseDictionary];
                            [defaultDict addEntriesFromDictionary:[self.defensiveClassObj testingHomePageData:temp type:@""]];
                            [itemDetailArray removeAllObjects];
                            [itemDetailArray addObjectsFromArray:[[defaultDict objectForKey:@"result"]objectForKey:@"items"]];
                            [self performSelectorOnMainThread:@selector(pageRedirection:) withObject:itemDetailArray waitUntilDone:YES];
                        });
                        
                    }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
//                        [HSUtility adminDisable];
                        if ([responseDictionary objectForKey:@"deleted_user"] != nil) {
                                           deleted_user = [responseDictionary objectForKey:@"deleted_user"];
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
}

-(void)productDetaiPageNavigation:(NSString*)url item_id:(NSString*)item_id
{
    
    
    NSMutableArray * idArray = [NSMutableArray new];
    [idArray addObjectsFromArray:[url componentsSeparatedByString:@"?item_id="]];
    
//    if ([idArray count]==2)
//    {
    NSString * ID;
    
    if ([item_id isEqualToString:@""]){
        ID = [idArray objectAtIndex:1];
    }else{
        ID = item_id;
    }
        
        if ([self connectedToNetwork] == NO)
        {
            [self networkError];
        }else
        {
            NSMutableArray * itemDetailArray = [NSMutableArray new];
                NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
                NSString *urlString = [NSString stringWithFormat:@"%@searchbyitem",restSiteURL];
                NSURL *url = [NSURL URLWithString:urlString];
                NSString *userUpdate =[NSString stringWithFormat:@"%@&item_id=%@&user_id=%@&lang_type=%@",restAuth,ID,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[self gettingLanguageCode]];
                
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
                                NSMutableDictionary *defaultDict = [[NSMutableDictionary alloc]init];
                                NSMutableDictionary *temp = [[NSMutableDictionary alloc]init];
                                [temp addEntriesFromDictionary:responseDictionary];
                                [defaultDict addEntriesFromDictionary:[self.defensiveClassObj testingHomePageData:temp type:@""]];
                                [itemDetailArray removeAllObjects];
                                [itemDetailArray addObjectsFromArray:[[defaultDict objectForKey:@"result"]objectForKey:@"items"]];
                                [self performSelectorOnMainThread:@selector(pageRedirection:) withObject:itemDetailArray waitUntilDone:YES];
                            });
                            
                        }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
//                            [HSUtility adminDisable];
                            if ([responseDictionary objectForKey:@"deleted_user"] != nil) {
                              deleted_user = [responseDictionary objectForKey:@"deleted_user"];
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
//    }
    
}

-(void) pageRedirection:(NSMutableArray*)itemDetailArray
{
    int tag =0;
    int viewCount =[[[itemDetailArray objectAtIndex:tag]objectForKey:@"views_count"]intValue];
    viewCount = viewCount+1;
    
    if ([NSString stringWithFormat:@"%d",viewCount] != (NSString*)[NSNull null])
    {
        if ([[itemDetailArray objectAtIndex:tag]isKindOfClass:[NSDictionary class]])
        {
            NSMutableDictionary * dict = [[NSMutableDictionary alloc]init];
            [dict addEntriesFromDictionary:[itemDetailArray objectAtIndex:tag]];
            [dict setObject:[NSString stringWithFormat:@"%d",viewCount] forKey:@"views_count"];
            [itemDetailArray replaceObjectAtIndex:tag withObject:dict];
            [dict release];

        }
    }
    [multiColorLoader stopAnimation];
    AHKNavigationController * vc = [tabViewControllerObj.tabBarController.viewControllers objectAtIndex:tabID];

    ItemDetailPage * itemDetailPageObj = [[ItemDetailPage alloc]initWithNibName:@"ItemDetailPage" bundle:nil];
    [itemDetailPageObj detailPageArray:itemDetailArray selectedIndex:tag];
    [vc pushViewController:itemDetailPageObj animated:YES];
    [itemDetailPageObj release];
}



/**
 Its used to encode and decode the string
 */

-(NSString*) decodeString:(NSString*) encodedStr
{
    return encodedStr;
}

-(NSString*)attributestringtostring:(NSString*) attributeString
{
    NSAttributedString *tittleattributedString = [[NSAttributedString alloc]
                                                  initWithData: [attributeString dataUsingEncoding:NSUnicodeStringEncoding]
                                                  options: @{ NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType }
                                                  documentAttributes: nil
                                                  error: nil
                                                  ];
    
    return tittleattributedString.string;
    
}



#pragma mark - FB and Google login

/**
 Its is used for facebook and google plus login
 */




- (BOOL)application:(UIApplication *)application continueUserActivity:(nonnull NSUserActivity *)userActivity restorationHandler:
#if defined(__IPHONE_12_0) && (__IPHONE_OS_VERSION_MAX_ALLOWED >= __IPHONE_12_0)
(nonnull void (^)(NSArray<id<UIUserActivityRestoring>> *_Nullable))restorationHandler {
#else
    (nonnull void (^)(NSArray *_Nullable))restorationHandler {
#endif  // __IPHONE_12_0
  BOOL handled = [[FIRDynamicLinks dynamicLinks] handleUniversalLink:userActivity.webpageURL
                                                          completion:^(FIRDynamicLink * _Nullable dynamicLink,
                                                                       NSError * _Nullable error) {
      
      if(dynamicLink){
          
          
//          UIImageView *windowImg = [[UIImageView alloc]init];
//          windowImg.frame = CGRectMake(0, 0, windowWidth, windowHeight);
//          [windowImg setBackgroundColor:[UIColor clearColor]];
//          [windowImg setContentMode:UIViewContentModeScaleAspectFit];
//          [windowImg setImage:[UIImage imageNamed:@"noItemImg.png"]];
//          [self.window addSubview:windowImg];
          
          //NSLog(@"errordynamicLink.....%@",dynamicLink.url.path);
          //NSLog(@"errordynamicLinkURL.....%@",dynamicLink.url);
          
//          [self productDetaiPageNavigation: dynamicLink.url.absoluteString];
          NSMutableArray * idArray = [NSMutableArray new];
          [idArray addObjectsFromArray:[dynamicLink.url.absoluteString componentsSeparatedByString:@"?item_id="]];
          [self productDetailPagenotifyNavigation:[idArray objectAtIndex:1]];
      
//          NSURLComponents *urlComponents = [NSURLComponents componentsWithURL:dynamicLink.url resolvingAgainstBaseURL:NO];
          //NSLog(@"urlcomponentsnew....%@",urlComponents);
          
      }
    }];
   return [[TCTrueSDK sharedManager] application:application continueUserActivity:userActivity restorationHandler:restorationHandler];

  return handled;
}

#if __IPHONE_OS_VERSION_MAX_ALLOWED >= 90000
- (BOOL)application:(__unused UIApplication *)app openURL:(NSURL *)url options:(NSDictionary<NSString *,id> *)options {
    
    //NSLog(@"URL=> %@",url);
    
    
    
    if ([[FIRAuth auth] canHandleURL:url]||[[url.scheme lowercaseString] isEqualToString:bundleid]) {
           
           FIRDynamicLink *dynamicLink = [[FIRDynamicLinks dynamicLinks] dynamicLinkFromCustomSchemeURL:url];
           if(dynamicLink)
           {
               //NSLog(@"%@",dynamicLink.url.path);

           }
           
           return YES;
       }
    
  //  //NSLog(@"Options=> %@",options);
//    FIRDynamicLink *dynamicLink = [[FIRDynamicLinks dynamicLinks] dynamicLinkFromCustomSchemeURL:url];
//    //NSLog(@"%@",dynamicLink.url.path);

   // //NSLog(@"DynamicLink=> %@", dynamicLink);
    
    if ([[FIRAuth auth] canHandleURL:url]) {
        return YES;
    }
    
//    if ([[url.scheme lowercaseString] isEqualToString:[BraintreeDemoAppDelegatePaymentsURLScheme lowercaseString]]) {
//        return [BTAppSwitch handleOpenURL:url options:options];
//    }
  
//    else
        if (!facebookflag) {
        return [[GIDSignIn sharedInstance] handleURL:url];
//        return [[GIDSignIn sharedInstance] handleURL:@""
//                                sourceApplication:options[UIApplicationOpenURLOptionsSourceApplicationKey]
//                                          annotation:options[UIApplicationOpenURLOptionsAnnotationKey]];
        
    }
    else
    {
        BOOL handled = [[FBSDKApplicationDelegate sharedInstance] application:app
                                                                      openURL:url
                                                            sourceApplication:options[UIApplicationOpenURLOptionsSourceApplicationKey]
                                                                   annotation:options[UIApplicationOpenURLOptionsAnnotationKey]];
        return handled;
    }

    return YES;
}
#endif


/*
- (BOOL)application:(UIApplication *)application
            openURL:(NSURL *)url
  sourceApplication:(NSString *)sourceApplication
         annotation:(id)annotation
{
    if ([[url.scheme lowercaseString] isEqualToString:[BraintreeDemoAppDelegatePaymentsURLScheme lowercaseString]]) {
        return [BTAppSwitch handleOpenURL:url sourceApplication:sourceApplication];
    }
    else if (!facebookflag) {
        return [[GIDSignIn sharedInstance] handleURL:url
                                   sourceApplication:sourceApplication
                                          annotation:annotation];
    }
    else
    {
        BOOL handled = [[FBSDKApplicationDelegate sharedInstance] application:application
                                                                      openURL:url
                                                            sourceApplication:sourceApplication
                                                                   annotation:annotation];
        return handled;
    }
}
*/
/*
#ifdef __IPHONE_8_0
- (void)application:(UIApplication *)application   didRegisterUserNotificationSettings:   (UIUserNotificationSettings *)notificationSettings
{
    //register to receive notifications
    [application registerForRemoteNotifications];
}

- (void)application:(UIApplication *)application handleActionWithIdentifier:(NSString   *)identifier forRemoteNotification:(NSDictionary *)userInfo completionHandler:(void(^)())completionHandler
{
    //handle the actions
    if ([identifier isEqualToString:@"declineAction"]){
        //NSLog(@"Decline");
    }
    else if ([identifier isEqualToString:@"answerAction"]){
        //NSLog(@"answerAction");
    }
}
#endif
 */

- (void)application:(UIApplication *)application didFailToRegisterForRemoteNotificationsWithError:(NSError *)error
{
    //NSLog(@"register failed %@", [error localizedDescription]);
}

- (void)application:(UIApplication *)application didRegisterForRemoteNotificationsWithDeviceToken:(NSData *)deviceToken
{
    
#if DEBUG
    [[FIRAuth auth] setAPNSToken:deviceToken type:FIRAuthAPNSTokenTypeUnknown];
#else
    [[FIRAuth auth] setAPNSToken:deviceToken type:FIRAuthAPNSTokenTypeProd];
#endif
    const unsigned* tokenBytes = [deviceToken bytes];
    NSString* deviceTokenString = [NSString stringWithFormat:@"%08x%08x%08x%08x%08x%08x%08x%08x",
                                   ntohl(tokenBytes[0]), ntohl(tokenBytes[1]), ntohl(tokenBytes[2]),
                                   ntohl(tokenBytes[3]), ntohl(tokenBytes[4]), ntohl(tokenBytes[5]),
                                   ntohl(tokenBytes[6]), ntohl(tokenBytes[7])];
    //NSLog(@"deviceTokenString%@", deviceTokenString);
    [devicetokenArray removeAllObjects];
    [devicetokenArray addObject:deviceTokenString];
    [[NSUserDefaults standardUserDefaults]setObject:deviceTokenString forKey:@"DToken"];
    [[NSUserDefaults standardUserDefaults] synchronize];
    
}
-(void)userNotificationCenter:(UNUserNotificationCenter *)center willPresentNotification:(UNNotification *)notification withCompletionHandler:(void (^)(UNNotificationPresentationOptions options))completionHandler{
    NSLog(@"Userinfo1234 %@",notification.request.content.userInfo);
    NSLog(@"scope134 %@",[[notification.request.content.userInfo objectForKey:@"aps"] objectForKey:@"gcm.notification.notification_type"]);
    /*
    UIApplication *application = [UIApplication sharedApplication];

    if (application.applicationState==UIApplicationStateActive)
    {
        NSArray* foo = [[[notification.request.content.userInfo objectForKey:@"aps"] objectForKey:@"alert"] componentsSeparatedByString: @" : "];
        NSString* firstBit = [foo objectAtIndex: 0];
        //NSLog(@"firstBit:%@",firstBit);
        if(![currentChater isEqualToString:firstBit]){
            [self addMessageFromRemoteNotification:notification.request.content.userInfo];
        }else{
            showNotificationFlag=NO;
        }
        
    }
    else
    {
        
        if([[[notification.request.content.userInfo objectForKey:@"aps"] objectForKey:@"type"]isEqualToString:@"notification"] || [[[notification.request.content.userInfo objectForKey:@"aps"] objectForKey:@"type"]isEqualToString:@"admin"])
        {
            UINavigationController * vc = [tabViewControllerObj.tabBarController.viewControllers objectAtIndex:tabID];
            NotificationPage * NotificationPageObj = [[NotificationPage alloc]initWithNibName:@"NotificationPage" bundle:nil];
            [vc pushViewController:NotificationPageObj animated:YES];
            [NotificationPageObj release];
        }
        
        else if([[notification.request.content.userInfo objectForKey:@"gcm.notification.notification_type"]isEqualToString:@"offerchat"])
        {
            
               if ([receiverdataArray count]!=0)
               {
                   [self notificationRedirectionPages:notification.request.content.userInfo tyoe:@""];

               }
        }
        else if([[notification.request.content.userInfo objectForKey:@"gcm.notification.notification_type"]isEqualToString:@"chat"])
        {
            
               if ([notification.request.content.userInfo count]!=0)
               {
                   [self notificationRedirectionPages:notification.request.content.userInfo tyoe:@""];

               }
        }
      
        else
        {
            
           
            NSUserDefaults * defaults = [NSUserDefaults standardUserDefaults];
            [defaults setObject:@"message" forKey:@"page_redirection"];
            [defaults synchronize];
            [tabViewControllerObj.tabBarController selectTab:3];
            
         
          
        }
       
        
        
    }
    */
    completionHandler(UNNotificationPresentationOptionAlert);
}



-(void) notificationRedirectionPages:(NSDictionary*)parameter tyoe:(NSString*)type
{


    if(navi==nil)
    {
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:@"navi"
                                     message:@"nil"
                                     preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:@"Settings"
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
                                        

                                    }];
        [alert addAction:yesButton];
        
 
        [self.window.rootViewController presentViewController:alert animated:true completion:nil];
        
    _notifiFlag = YES;
    
    notifiDict = [[NSMutableDictionary alloc]init];
        
        
    [notifiDict addEntriesFromDictionary:parameter];
    
    //NSLog(@"Notification Dict==> %@",notifiDict);
    }
    else
    {
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:@"navi"
                                     message:@"not nil"
                                     preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:@"Settings"
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
                                        

                                    }];
        [alert addAction:yesButton];

    NSMutableArray * messagePageArray = [NSMutableArray new];
    
    NSMutableDictionary * temp = [NSMutableDictionary new];
    
    [temp setObject:[parameter objectForKey:@"gcm.notification.full_name"] forKey:@"full_name"];
    [temp setObject:@"normal" forKey:@"type"];
    [temp setObject:[parameter objectForKey:@"gcm.notification.user_id"] forKey:@"user_id"];
    [temp setObject:[parameter objectForKey:@"gcm.notification.user_image"] forKey:@"user_image"];
    [temp setObject:[parameter objectForKey:@"gcm.notification.user_name"] forKey:@"user_name"];
    [temp setObject:[parameter objectForKey:@"gcm.message_id"] forKey:@"message_id"];
    [temp setObject:[parameter objectForKey:@"gcm.notification.item_image"] forKey:@"item_image"];
    [temp setObject:[parameter objectForKey:@"gcm.notification.item_name"] forKey:@"item_name"];
    [temp setObject:[parameter objectForKey:@"gcm.notification.item_id"] forKey:@"item_id"];
    [messagePageArray addObject:temp];

/* //Old one
    [self.receiverdataArray replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%@", messagePageArray[0][@"user_id"]]];
    [self.receiverdataArray replaceObjectAtIndex:1 withObject:[NSString stringWithFormat:@"%@",[[messagePageArray objectAtIndex:0]objectForKey:@"user_name"]]];
    [self.receiverdataArray replaceObjectAtIndex:2 withObject:[NSString stringWithFormat:@"%@",[[messagePageArray objectAtIndex:0]objectForKey:@"user_image"]]];
    [self.receiverdataArray replaceObjectAtIndex:3 withObject:[NSString stringWithFormat:@"message"]];
    [self.receiverdataArray replaceObjectAtIndex:7 withObject:[NSString stringWithFormat:@"%@",[[messagePageArray objectAtIndex:0]objectForKey:@"full_name"]]];
    [self.receiverdataArray replaceObjectAtIndex:8 withObject:[NSString stringWithFormat:@"%@",[[messagePageArray objectAtIndex:0]objectForKey:@"message_id"]]];
        */
        //New one
        [self.receiverdataArray replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%@", messagePageArray[0][@"user_id"]]];
        [self.receiverdataArray replaceObjectAtIndex:1 withObject:[NSString stringWithFormat:@"%@", messagePageArray[0][@"user_name"]]];
        [self.receiverdataArray replaceObjectAtIndex:2 withObject:[NSString stringWithFormat:@"%@", messagePageArray[0][@"item_image"]]];
        [self.receiverdataArray replaceObjectAtIndex:6 withObject:[NSString stringWithFormat:@"%@", messagePageArray[0][@"item_name"]]];
        [self.receiverdataArray replaceObjectAtIndex:4 withObject:[NSString stringWithFormat:@"%@", messagePageArray[0][@"item_id"]]];
        [self.receiverdataArray replaceObjectAtIndex:3 withObject:[NSString stringWithFormat:@"message"]];
        [self.receiverdataArray replaceObjectAtIndex:7 withObject:[NSString stringWithFormat:@"%@", messagePageArray[0][@"full_name"]]];
        [self.receiverdataArray replaceObjectAtIndex:8 withObject:[NSString stringWithFormat:@"%@", messagePageArray[0][@"message_id"]]];
        
    //NSLog(@"MessagePageArray==> %@",messagePageArray);
        

        dispatch_async(dispatch_get_main_queue(), ^{
            /*
            AHKNavigationController * vc = [tabViewControllerObj.tabBarController.viewControllers objectAtIndex:3];
            MessageDetailPage * NotificationPageObj = [[MessageDetailPage alloc]initWithNibName:@"MessageDetailPage" bundle:nil];
            [NotificationPageObj getChatId:messagePageArray index:0 pageFrom:@"message"];
            [vc pushViewController:NotificationPageObj animated:YES];
            [NotificationPageObj release];
            */
            PopupView = [[[UIView alloc] init] autorelease];
            [PopupView setFrame:CGRectMake(0, 0, self.windowWidth, self.windowHeight)];
            [PopupView setBackgroundColor:[UIColor colorWithRed:0/255.0f green:0/255.0f blue:0/255.0f alpha:0.7f]];
            //         [self.navigationController setNavigationBarHidden:YES];
            //         [self.tabBarController.tabBar setHidden:YES];
            //         [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
            //         [self.view addSubview:PopupView];
            
            self.popup = [KOPopupView popupView];
            [self.popup hideAnimated:YES];
            [self.popup.handleView addSubview:PopupView];
            PopupView.center = CGPointMake(self.popup.handleView.frame.size.width/2.0,
                                           self.popup.handleView.frame.size.height/2.0);
            
            [self.popup show];
            
            UIView *callView = [[UIView alloc]init];
            [callView setBackgroundColor:[UIColor whiteColor]];
            [callView setFrame:CGRectMake(10, (self.windowHeight/2)-240, self.windowWidth-20, 480)];
            callView.layer.cornerRadius = 5.0;
            callView.clipsToBounds = YES;
            [PopupView addSubview:callView];
            
            UIImageView *alertImg = [[UIImageView alloc] initWithFrame:CGRectMake(15, 15, 25, 25)];
            alertImg.image = [UIImage imageNamed:@"security_alert.png"];
            [callView addSubview:alertImg];
            
            UILabel * headerLbl = [[[UILabel alloc]init]autorelease];
            [headerLbl setText:@"Safety Tips & by clicking ok you accept Terms and Condition"];
            [headerLbl setTextColor: JoysaleColor];
            headerLbl.numberOfLines = 0;
            [headerLbl setFont:[UIFont fontWithName:appFontRegular size:16]];
            [headerLbl setFrame:CGRectMake(55 ,0, callView.frame.size.width-65, 55)];
            [callView addSubview:headerLbl];
            
            UILabel * lineLbl = [[[UILabel alloc]init]autorelease];
            [lineLbl setBackgroundColor:graycolor];
            [lineLbl setFrame:CGRectMake(15 ,55, callView.frame.size.width-30, 1)];
            [callView addSubview:lineLbl];
            
            webView = [[[WKWebView alloc] init] autorelease];
            webView.navigationDelegate = self;
            [webView setFrame:CGRectMake(15, 60, callView.frame.size.width-30 , 370)];
            [webView.scrollView setBounces:NO];
            [webView.scrollView setBouncesZoom:NO];
            NSDictionary *privacyContent = [[NSUserDefaults standardUserDefaults] objectForKey:@"privacy_content"];
            NSString *privacy = [privacyContent objectForKey:@"content"];
            NSString * htmlStr = [NSString stringWithFormat:@"<div style=\"font-family: %@;text-align:justify;width:%f;word-wrap:break-word; font-size: %i\">%@</div>",
                                   appFontRegular,self.windowWidth-30,
                                   19,
                                   privacy];
            
            NSString *size = @"<header><meta name='viewport' content='width=device-width, initial-scale=1.0, maximum-scale=0.87, minimum-scale=0.87, user-scalable=no'></header>";
            NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
            paragraphStyle.lineSpacing = 10;
            [webView loadHTMLString:[size stringByAppendingString:htmlStr] baseURL:nil];
            [callView addSubview:webView];
            
            UIButton *close_Btn = [[UIButton alloc]init];
            [close_Btn setFrame:CGRectMake(0, 440, callView.frame.size.width, 40)];
            [close_Btn setBackgroundColor:JoysaleColor];
        //    close_Btn.layer.cornerRadius = 3.0f;
            close_Btn.clipsToBounds = true;
            [close_Btn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:16]];
            [close_Btn setTitleColor:whitecolor forState:UIControlStateNormal];
            [close_Btn setTitle:@"Ok continue to chat or call" forState:UIControlStateNormal];
            //    [close_Btn setImage:[UIImage imageNamed:@"close-gray.png"] forState:UIControlStateNormal];
            [close_Btn addTarget:self action:@selector(closechatPopup:) forControlEvents:UIControlEventTouchUpInside];
            objc_setAssociatedObject(close_Btn, @selector(closechatPopup:), messagePageArray, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            [callView addSubview:close_Btn];
            [self.window addSubview: self.popup];
        });
    
    }

}
    
    -(void)closechatPopup:(UIButton *)sender{
        [self.popup hideAnimated:YES];
        NSMutableArray *array = objc_getAssociatedObject(sender, @selector(closechatPopup:));
        MessageDetailPage *messageVC = [[MessageDetailPage alloc] init];
        [messageVC getChatId1:array index:0 pageFrom:@"appdelegate"];
        [self navigateToVC:messageVC];
    }
    
    - (void)navigateToVC:(UIViewController *)vc {
        UIViewController *rootViewController = [UIApplication sharedApplication].keyWindow.rootViewController;

        if ([rootViewController isKindOfClass:[UINavigationController class]]) {
//            UINavigationController *navController = (UINavigationController *)rootViewController;
//            [[navController navigationBar] setHidden:YES];
//            [navController pushViewController:vc animated:YES];
            
            /*tabID = 4;
            tabViewControllerObj = [[TabViewController alloc]initWithNibName:@"TabViewController" bundle:nil];
            navi = [[AHKNavigationController alloc]initWithRootViewController:vc];
            [navi setNavigationBarHidden:YES];
            _window.rootViewController = navi;*/
            
            AHKNavigationController * tabcontroller = [tabViewControllerObj.tabBarController.viewControllers objectAtIndex:tabID];

            [tabcontroller pushViewController:vc animated:YES];
            [vc release];
        } else {
            UINavigationController *navController = [[UINavigationController alloc] initWithRootViewController:vc];
            [[navController navigationBar] setHidden:YES];
            [rootViewController presentViewController:navController animated:YES completion:nil];
        }
    }
    
    
    - (void)navigateToMessageViewControllerWithMessageID:(NSMutableArray *)messagePageArray {
        UIViewController *rootViewController = [UIApplication sharedApplication].keyWindow.rootViewController;
        MessageDetailPage *messageVC = [[MessageDetailPage alloc] init];
        [messageVC getChatId:messagePageArray index:0 pageFrom:@"message"];
        if ([rootViewController isKindOfClass:[UINavigationController class]]) {
            UINavigationController *navController = (UINavigationController *)rootViewController;
            [[navController navigationBar] setHidden:YES];
            [navController pushViewController:messageVC animated:YES];
        } else {
            UINavigationController *navController = [[UINavigationController alloc] initWithRootViewController:messageVC];
            [[navController navigationBar] setHidden:YES];
            [rootViewController presentViewController:navController animated:YES completion:nil];
        }
    }

    
-(void)userNotificationCenter:(UNUserNotificationCenter *)center didReceiveNotificationResponse:(UNNotificationResponse *)response withCompletionHandler:(void (^)(void))completionHandler{
    
    NSLog(@"Userinfo:==> %@",response);
    NSLog(@"UserinfoDidreceive123==> %@",response.notification.request.content.userInfo);
  
  NSLog(@"notificationtype12345=>%@", [response.notification.request.content.userInfo objectForKey:@"gcm.notification.notification_type"]);
    /*
    if ([UIApplication sharedApplication].applicationState==UIApplicationStateActive)
    {
        NSArray* foo = [[[response.notification.request.content.userInfo objectForKey:@"aps"] objectForKey:@"alert"] componentsSeparatedByString: @" : "];
        NSString* firstBit = [foo objectAtIndex: 0];
        //NSLog(@"firstBit:%@",firstBit);

        if(![currentChater isEqualToString:firstBit]){
            [self addMessageFromRemoteNotification:response.notification.request.content.userInfo];
        }else{
            showNotificationFlag=NO;
        }
    }
    else
    {
        */
        if([[response.notification.request.content.userInfo objectForKey:@"gcm.notification.type"]isEqualToString:@"notification"] || [[response.notification.request.content.userInfo objectForKey:@"gcm.notification.type"]isEqualToString:@"admin"] || [[response.notification.request.content.userInfo objectForKey:@"gcm.notification.notification_type"]isEqualToString:@"notification"] || [[response.notification.request.content.userInfo objectForKey:@"gcm.notification.notification_type"]isEqualToString:@"admin"])
        {
            
            NSString* message = [[response.notification.request.content.userInfo objectForKey:@"aps"] objectForKey:@"alert"];

            if([message containsString:@"Product is expired"]){
                
                
                [self productDetailPagenotifyNavigation:[NSString stringWithFormat:@"%@",[[response.notification.request.content.userInfo objectForKey:@"aps"] objectForKey:@"item_id"]]];
            }else{
            NSUserDefaults * defaults = [NSUserDefaults standardUserDefaults];
            [defaults setObject:@"notification" forKey:@"page_redirection"];
            [defaults synchronize];

            AHKNavigationController * vc = [tabViewControllerObj.tabBarController.viewControllers objectAtIndex:tabID];
            NotificationPage * NotificationPageObj = [[NotificationPage alloc]initWithNibName:@"NotificationPage" bundle:nil];
            [vc pushViewController:NotificationPageObj animated:YES];
            [NotificationPageObj release];
            }
        }
        else if([[response.notification.request.content.userInfo objectForKey:@"gcm.notification.notification_type"]isEqualToString:@"offerchat"])
        {
            NSLog(@"%@receiverdataArray123", receiverdataArray);
               if ([receiverdataArray count]!=0)
               {
                   [self notificationRedirectionPages:response.notification.request.content.userInfo tyoe:@""];
               }
        }else if([[response.notification.request.content.userInfo objectForKey:@"gcm.notification.notification_type"]isEqualToString:@"chat"] || [[response.notification.request.content.userInfo objectForKey:@"gcm.notification.notification_type"]isEqualToString:@"like"])
        {
            /*
            dispatch_async(dispatch_get_main_queue(), ^{
                NSUserDefaults * defaults = [NSUserDefaults standardUserDefaults];
                [defaults setObject:@"message" forKey:@"page_redirection"];
                [defaults synchronize];
                [tabViewControllerObj.tabBarController selectTab:3];
                
            });
            */
            [self notificationRedirectionPages:response.notification.request.content.userInfo tyoe:@""];
        }
        else if([[response.notification.request.content.userInfo objectForKey:@"gcm.notification.notification_type"]isEqualToString:@"exchange"])
        {
            if([[response.notification.request.content.userInfo objectForKey:@"gcm.notification.redirect_key"] isEqualToString:@"request"]){
                [self exchangePageRedirection:0];
            }
            else if([[response.notification.request.content.userInfo objectForKey:@"gcm.notification.redirect_key"] isEqualToString:@"accept"]){
                [self exchangePageRedirection:1];
            }
            else if([[response.notification.request.content.userInfo objectForKey:@"gcm.notification.redirect_key"] isEqualToString:@"cancel"] || [[response.notification.request.content.userInfo objectForKey:@"gcm.notification.redirect_key"] isEqualToString:@"decline"]){
                [self exchangePageRedirection:3];
            }
            else{
                [self exchangePageRedirection:0];
            }
        }
        else if([[response.notification.request.content.userInfo objectForKey:@"gcm.notification.notification_type"]isEqualToString:@"approve"] || [[response.notification.request.content.userInfo objectForKey:@"gcm.notification.notification_type"]isEqualToString:@"block"] || [[response.notification.request.content.userInfo objectForKey:@"gcm.notification.notification_type"]isEqualToString:@"expire"] || [[response.notification.request.content.userInfo objectForKey:@"gcm.notification.notification_type"]isEqualToString:@"promotion"] || [[response.notification.request.content.userInfo objectForKey:@"gcm.notification.notification_type"]isEqualToString:@"comment"])
        {
            [self productDetaiPageNavigation:@"" item_id:[response.notification.request.content.userInfo objectForKey:@"gcm.notification.item_id"]];
        }
        else if([[response.notification.request.content.userInfo objectForKey:@"gcm.notification.notification_type"]isEqualToString:@"follow"]){
            [self userDetailPageNavigation:[NSString stringWithFormat:@"%@",[response.notification.request.content.userInfo objectForKey:@"gcm.notification.user_id"]]];
        }
        else
        {
            dispatch_async(dispatch_get_main_queue(), ^{
            NSUserDefaults * defaults = [NSUserDefaults standardUserDefaults];
            [defaults setObject:@"message" forKey:@"page_redirection"];
            [defaults synchronize];
            [tabViewControllerObj.tabBarController selectTab:3];
            });
        }
        
        
//    }

    
}
    
#pragma mark  Redirect to Exchange
-(void)exchangePageRedirection:(int)idx
{
    ExchangePage * exchangePageObj = [[ExchangePage alloc]initWithNibName:@"ExchangePage" bundle:nil];
    exchangePageObj.view_from = @"appdelegate";
    self.exchangeTypeIndex = idx;
//    [self navigateToVC:exchangePageObj];
    
    dispatch_async(dispatch_get_main_queue(), ^{
        [self performSelectorOnMainThread:@selector(navigateToVC:) withObject:exchangePageObj waitUntilDone:YES];
    });
}
    
#pragma mark  Redirect to Profile
-(void)userDetailPageNavigation:(NSString*)itemId
{
        ProfileDetailPage * newprofilePageObj = [[ProfileDetailPage alloc]init];
        [newprofilePageObj loadingUserDetails:itemId];
//        [self navigateToVC:newprofilePageObj];
    
        dispatch_async(dispatch_get_main_queue(), ^{
            [self performSelectorOnMainThread:@selector(navigateToVC:) withObject:newprofilePageObj waitUntilDone:YES];
        });
}
/*
- (void)application:(UIApplication*)application didReceiveRemoteNotification:(NSDictionary*)userInfo
{
    
    //NSLog(@"Received notification: %@", userInfo);
    //NSLog(@"Received notification: %@", [userInfo objectForKey:@"aps"]);
    //NSLog(@"Received notification: %@", [[userInfo objectForKey:@"aps"] objectForKey:@"alert"]);
    //NSLog(@"currentChater:%@",currentChater);
//    [UIApplication sharedApplication].applicationIconBadgeNumber = 0;
    
    //notificationredirectionFlag
    
    if (application.applicationState==UIApplicationStateActive)
    {
        
        
        NSArray* foo = [[[userInfo objectForKey:@"aps"] objectForKey:@"alert"] componentsSeparatedByString: @" : "];
        NSString* firstBit = [foo objectAtIndex: 0];
        //NSLog(@"firstBit:%@",firstBit);
        //showNotificationFlag = Yess; //Call Function
        //else showNotificationFlag = Yes
//        if(showNotificationFlag){
        if(![currentChater isEqualToString:firstBit]){
        [self addMessageFromRemoteNotification:userInfo];
        }else{
            showNotificationFlag=NO;
        }
//        [self addMessageFromRemoteNotification:userInfo];

    }
    else
    {
        
        
        if([[[userInfo objectForKey:@"aps"] objectForKey:@"type"]isEqualToString:@"notification"] || [[[userInfo objectForKey:@"aps"] objectForKey:@"type"]isEqualToString:@"admin"])
        {
        AHKNavigationController * vc = [tabViewControllerObj.tabBarController.viewControllers objectAtIndex:tabID];
        NotificationPage * NotificationPageObj = [[NotificationPage alloc]initWithNibName:@"NotificationPage" bundle:nil];
        [vc pushViewController:NotificationPageObj animated:YES];
        [NotificationPageObj release];
        }else if([[userInfo objectForKey:@"gcm.notification.notification_type"]isEqualToString:@"offerchat"]){
                   if ([receiverdataArray count]!=0)
                   {
                       [self notificationRedirectionPages:userInfo tyoe:@""];
                   }
            }else if([[userInfo objectForKey:@"gcm.notification.notification_type"]isEqualToString:@"chat"])
            {
                
                
                   if ([userInfo count]!=0)
                   {
                       [self notificationRedirectionPages:userInfo tyoe:@""];

                   }
            }
          
            else
            {
               
                NSUserDefaults * defaults = [NSUserDefaults standardUserDefaults];
                [defaults setObject:@"message" forKey:@"page_redirection"];
                [defaults synchronize];
                [tabViewControllerObj.tabBarController selectTab:3];
                         }
        }
    
   
}
    */
- (void)applicationWillResignActive:(UIApplication *)application
{
   
}

- (void)applicationDidEnterBackground:(UIApplication *)application
{
    // Use this method to release shared resources, save user data, invalidate timers, and store enough application state information to restore your application to its current state in case it is terminated later.
    // If your application supports background execution, this method is called instead of applicationWillTerminate: when the user quits.
}

- (void)applicationWillEnterForeground:(UIApplication *)application
{
//    [UIApplication sharedApplication].applicationIconBadgeNumber=0;

    // Called as part of the transition from the background to the inactive state; here you can undo many of the changes made on entering the background.
}

- (void)applicationDidBecomeActive:(UIApplication *)application
{
//    [UIApplication sharedApplication].applicationIconBadgeNumber=0;
    if ([self connectedToNetwork] == NO)
    {
        [self networkError];
    }else{
    [self performSelectorOnMainThread:@selector(resetBadgeId) withObject:nil waitUntilDone:YES];
    }
//    [FBSDKAppEvents activateApp];

    // Restart any tasks that were paused (or not yet started) while the application was inactive. If the application was previously in the background, optionally refresh the user interface.
}

- (void)applicationWillTerminate:(UIApplication *)application
{
    
    [[ConnectionManager sharedManager] stopMonitoring];
    // Called when the application is about to terminate. Save data if appropriate. See also applicationDidEnterBackground:.
}

-(NSString *)currency_separation:(NSString *)unformattedStr :(NSString *)from{
//    //NSLog(@"unformattedStr:%@",unformattedStr);
//    NSMutableArray * tempArray = [[NSMutableArray alloc] init];
//    NSArray * separateArray = [unformattedStr componentsSeparatedByString:@"."];
//    NSString *numberWithoutCommas = [separateArray[0] stringByReplacingOccurrencesOfString:@"," withString:@""];
//    //NSLog(@"numberWithoutCommas:%@",numberWithoutCommas);
    
//    //NSLog(@"unformattedStr:%@",unformattedStr);
      NSMutableArray * tempArray = [[NSMutableArray alloc] init];
      NSArray * separateArray = [[NSString stringWithFormat:@"%@",unformattedStr] componentsSeparatedByString:@"."];
      NSString *numberWithoutCommas = [[NSString stringWithFormat:@"%@",separateArray[0]] stringByReplacingOccurrencesOfString:@"," withString:@""];
    
    if(numberWithoutCommas.length<=3){
        [tempArray addObject:numberWithoutCommas];
    }else if(numberWithoutCommas.length==4){
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringToIndex:1]]];
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringFromIndex:1]]];
        //NSLog(@"tempArray:%@",tempArray);
    }else if(numberWithoutCommas.length==5){
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringToIndex:2]]];
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringFromIndex:2]]];
        //NSLog(@"tempArray:%@",tempArray);
    }else if(numberWithoutCommas.length==6){
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringToIndex:1]]];
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringWithRange:NSMakeRange(1, 2)]]];
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringWithRange:NSMakeRange(3, 3)]]];
        //NSLog(@"tempArray:%@",tempArray);
    }else if(numberWithoutCommas.length==7){
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringWithRange:NSMakeRange(0, 2)]]];
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringWithRange:NSMakeRange(2, 2)]]];
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringWithRange:NSMakeRange(4, 3)]]];
        //NSLog(@"tempArray:%@",tempArray);
    }else if(numberWithoutCommas.length==8){//9,99,99,999
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringWithRange:NSMakeRange(0, 1)]]];
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringWithRange:NSMakeRange(1, 2)]]];
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringWithRange:NSMakeRange(3, 2)]]];
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringWithRange:NSMakeRange(5, 3)]]];
        //NSLog(@"tempArray:%@",tempArray);
    }else if(numberWithoutCommas.length==9){//99,99,99,999
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringWithRange:NSMakeRange(0, 2)]]];
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringWithRange:NSMakeRange(2, 2)]]];
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringWithRange:NSMakeRange(4, 2)]]];
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringWithRange:NSMakeRange(6, 3)]]];
        //NSLog(@"tempArray:%@",tempArray);
    }else if(numberWithoutCommas.length==10){//999,99,99,999
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringWithRange:NSMakeRange(0, 3)]]];
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringWithRange:NSMakeRange(3, 2)]]];
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringWithRange:NSMakeRange(5, 2)]]];
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringWithRange:NSMakeRange(7, 3)]]];
        //NSLog(@"tempArray:%@",tempArray);
    }else if(numberWithoutCommas.length==11){//9999,99,99,999
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringWithRange:NSMakeRange(0, 4)]]];
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringWithRange:NSMakeRange(4, 2)]]];
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringWithRange:NSMakeRange(6, 2)]]];
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringWithRange:NSMakeRange(8, 3)]]];
        //NSLog(@"tempArray:%@",tempArray);
    }

    else if(numberWithoutCommas.length==12){//99999,99,99,999
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringWithRange:NSMakeRange(0, 5)]]];
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringWithRange:NSMakeRange(5, 2)]]];
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringWithRange:NSMakeRange(7, 2)]]];
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringWithRange:NSMakeRange(9, 3)]]];
        //NSLog(@"tempArray:%@",tempArray);
    }

    NSString * CurrencyStr = @"";
    if([separateArray count]>1){
        CurrencyStr = [NSString stringWithFormat:@"%@.%@",[tempArray componentsJoinedByString:@","],separateArray[1]];
        //NSLog(@"Price:%@",CurrencyStr);
    }else{
        if([from isEqual:@"editing"]){
            CurrencyStr = [NSString stringWithFormat:@"%@",[tempArray componentsJoinedByString:@","]];
        }else{
          //  CurrencyStr = [NSString stringWithFormat:@"%@.00",[tempArray componentsJoinedByString:@","]];
        }
        //NSLog(@"Price:%@",CurrencyStr);
    }
    
    
    return CurrencyStr;   //This is comma seperation with decimal
   
}

-(NSString *)currency_WithoutCommas:(NSString *)unformattedStr :(NSString *)from
{
//    //NSLog(@"unformattedStr:%@",unformattedStr);
//    NSMutableArray * tempArray = [[NSMutableArray alloc] init];
//    NSArray * separateArray = [unformattedStr componentsSeparatedByString:@"."];
//    NSString *numberWithoutCommas = [separateArray[0] stringByReplacingOccurrencesOfString:@"," withString:@""];
//    //NSLog(@"numberWithoutCommas:%@",numberWithoutCommas);
    
//    //NSLog(@"unformattedStr:%@",unformattedStr);
      NSMutableArray * tempArray = [[NSMutableArray alloc] init];
      NSArray * separateArray = [[NSString stringWithFormat:@"%@",unformattedStr] componentsSeparatedByString:@"."];
      NSString *numberWithoutCommas = [[NSString stringWithFormat:@"%@",separateArray[0]] stringByReplacingOccurrencesOfString:@"," withString:@""];
    
    if(numberWithoutCommas.length<=3){
        [tempArray addObject:numberWithoutCommas];
    }else if(numberWithoutCommas.length==4){
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringToIndex:1]]];
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringFromIndex:1]]];
        //NSLog(@"tempArray:%@",tempArray);
    }else if(numberWithoutCommas.length==5){
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringToIndex:2]]];
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringFromIndex:2]]];
        //NSLog(@"tempArray:%@",tempArray);
    }else if(numberWithoutCommas.length==6){
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringToIndex:1]]];
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringWithRange:NSMakeRange(1, 2)]]];
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringWithRange:NSMakeRange(3, 3)]]];
        //NSLog(@"tempArray:%@",tempArray);
    }else if(numberWithoutCommas.length==7){
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringWithRange:NSMakeRange(0, 2)]]];
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringWithRange:NSMakeRange(2, 2)]]];
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringWithRange:NSMakeRange(4, 3)]]];
        //NSLog(@"tempArray:%@",tempArray);
    }else if(numberWithoutCommas.length==8){//9,99,99,999
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringWithRange:NSMakeRange(0, 1)]]];
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringWithRange:NSMakeRange(1, 2)]]];
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringWithRange:NSMakeRange(3, 2)]]];
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringWithRange:NSMakeRange(5, 3)]]];
        //NSLog(@"tempArray:%@",tempArray);
    }else if(numberWithoutCommas.length==9){//99,99,99,999
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringWithRange:NSMakeRange(0, 2)]]];
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringWithRange:NSMakeRange(2, 2)]]];
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringWithRange:NSMakeRange(4, 2)]]];
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringWithRange:NSMakeRange(6, 3)]]];
        //NSLog(@"tempArray:%@",tempArray);
    }else if(numberWithoutCommas.length==10){//999,99,99,999
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringWithRange:NSMakeRange(0, 3)]]];
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringWithRange:NSMakeRange(3, 2)]]];
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringWithRange:NSMakeRange(5, 2)]]];
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringWithRange:NSMakeRange(7, 3)]]];
        //NSLog(@"tempArray:%@",tempArray);
    }else if(numberWithoutCommas.length==11){//9999,99,99,999
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringWithRange:NSMakeRange(0, 4)]]];
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringWithRange:NSMakeRange(4, 2)]]];
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringWithRange:NSMakeRange(6, 2)]]];
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringWithRange:NSMakeRange(8, 3)]]];
        //NSLog(@"tempArray:%@",tempArray);
    }

    else if(numberWithoutCommas.length==12){//99999,99,99,999
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringWithRange:NSMakeRange(0, 5)]]];
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringWithRange:NSMakeRange(5, 2)]]];
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringWithRange:NSMakeRange(7, 2)]]];
        [tempArray addObject:[NSString stringWithFormat:@"%@", [numberWithoutCommas substringWithRange:NSMakeRange(9, 3)]]];
        //NSLog(@"tempArray:%@",tempArray);
    }

    NSString * CurrencyStr = @"";
    if([separateArray count]>1){
        CurrencyStr = [NSString stringWithFormat:@"%@.%@",[tempArray componentsJoinedByString:@","],separateArray[1]];
        //NSLog(@"Price:%@",CurrencyStr);
    }else{
        if([from isEqual:@"editing"]){
            CurrencyStr = [NSString stringWithFormat:@"%@",[tempArray componentsJoinedByString:@","]];
        }else{
          //  CurrencyStr = [NSString stringWithFormat:@"%@.00",[tempArray componentsJoinedByString:@","]];
        }
        //NSLog(@"Price:%@",CurrencyStr);
    
    }
  //  return CurrencyStr;   //This is comma seperation with decimal
    
    return unformattedStr;
    //git
}
@end



