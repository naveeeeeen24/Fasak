//
//  AppDelegate.h
//  HSJoysale
//
//  Created by Hitasoft on 04/12/15.
//  Copyright © 2015 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <GoogleSignIn/GoogleSignIn.h>
#import <SystemConfiguration/SCNetworkReachability.h>
#import <CoreLocation/CoreLocation.h>
#import <netinet/in.h>

#import "DefensiveClass.h"
#import "BLMultiColorLoader.h"
#import "TabViewController.h"

#import <UserNotifications/UserNotifications.h>
#import "AHKNavigationController/AHKNavigationController.h"
#import <Firebase/Firebase.h>
#import <FirebaseAuthUI/FirebaseAuthUI.h>

//#import <FirebaseUI/FirebasePhoneAuthUI.h>
#import <WebKit/WebKit.h>
#import <GoogleMobileAds/GoogleMobileAds.h>
#import <GoogleMobileAds/GADInterstitialAd.h>
#import <GoogleMobileAds/GADBannerView.h>
#import <GoogleMobileAds/GADInterstitialAd.h>
#import "KOPopupView/KOPopupView.h"
#import <WebKit/WebKit.h>

@class welcomeScreen;
@class HomePage;
@class MessagePage;
@class ProfilePage;
@class CategoryTab;
@class JsonParsing;



@interface AppDelegate : UIResponder <UIApplicationDelegate,CLLocationManagerDelegate,UNUserNotificationCenterDelegate,FIRMessagingDelegate,GADBannerViewDelegate,GADFullScreenContentDelegate,UIAlertViewDelegate>
{
    //Class Object Declaration
    welcomeScreen * welcomeScreenObj;
    DefensiveClass * defensiveClassObj;
    
    //Html view for App Install Agreement
    UIView * htmlview;
    WKWebView * TOSwebview;
    NSTimer *timer;
    NSString *viewtypess;
    int currMinute;
    int currSeconds;
    int receiver_id;
    UIView *bannerMainView;
    UIView *PopupView;
    WKWebView *webView;

    //For access Loction
    CLLocationManager * locationManager;
    CLGeocoder * geocoder;
    BOOL categoryAdded;
    BOOL backact;
    BOOL callTag;
    BOOL numbetTag;
    
    // delete account
    BOOL deleted_user;

    //For convent UnixtimeStamp to Date
    NSDateFormatter *dateformatter;
    
}

#pragma mark - Network

// Check Network Available
- (BOOL) connectedToNetwork;
//If no network it show alert
-(void) networkError;
-(void) adminchecking;
-(void) loadprivacydetails;
-(void) configureBannerView;
//Data to Date Convertor
-(NSString *)dateDiff:(NSString *)origDate;
@property (nonatomic,retain) NSMutableArray * mapLocationArray;
@property (nonatomic,retain) NSMutableArray * savedArray;

#pragma mark - Device Window Height and width ,font

@property (strong, nonatomic) UIWindow *window;
@property (nonatomic) float windowWidth,windowHeight;
@property (nonatomic) float bigFont,titleSize,headingSize,normalText,smallText;
@property (nonatomic, strong) KOPopupView *popup;

#pragma mark - class Declaration

//For TabbarPage
@property (nonatomic,retain) TabViewController * tabViewControllerObj;
//For Home page
@property (nonatomic,retain) HomePage * homePageObj;
//For Category page
@property (nonatomic,retain) CategoryTab * CategoryTabObj;
//For Chat page
@property (nonatomic,retain) MessagePage * messagePageObj;
//For Profile page
//@property (nonatomic,retain) NewProfilePage * profilePageObj;
//For Defensive JSON formatting
@property (nonatomic,retain) DefensiveClass * defensiveClassObj;
//For Parsing JSON
@property (nonatomic,retain) JsonParsing * jsonParsingObj;

//For Label CGSuggestionsize
@property (nonatomic,retain) CGSuggestionSizeMake * sizeMakeClass;
@property (nonatomic,retain) NSMutableArray *searchHistoryArray;
@property (nonatomic,retain) NSMutableArray *chat_template;
@property (nonatomic,retain) NSMutableArray *chat_security;
@property (nonatomic,retain) NSMutableArray *tempSecurityKey;
@property (nonatomic,retain) NSMutableArray *tempSecurityValue;

@property (strong, nonatomic) IBOutlet GADBannerView *bannerView1;

#pragma mark - NavigationController

//This Main navigation Store tabbar windows
@property (nonatomic,retain) AHKNavigationController * navi;

#pragma mark - App Agreement

-(void) addingWebSubView;
// Load agreement Conten
@property (retain, nonatomic) BLMultiColorLoader *multiColorLoader;
@property (nonatomic) BOOL buynowModuleFlag;
@property (nonatomic) BOOL nearbyHomePage;
@property (nonatomic) BOOL distance_slider_enable;
@property (nonatomic) BOOL sortbyFlag;
@property (nonatomic) BOOL payuTestFlag;
@property (nonatomic) BOOL sendAboutMessage;
@property (nonatomic) BOOL hideBarFromDetailpage;
@property (nonatomic) BOOL exchangeModuleFlag;
@property (nonatomic) BOOL promotionModuleFlag;
@property (nonatomic) BOOL addbannerModuleFlag;
@property (nonatomic) BOOL siteMaintenanceModuleFlag;
@property (nonatomic) BOOL googlemapFlag;
@property (nonatomic) BOOL adsenseFlag;
@property (nonatomic) BOOL imageFlag;
@property (nonatomic) BOOL camFlag;
@property (nonatomic) BOOL notifiFlag;
@property (nonatomic) BOOL admobModuleFlag;
@property (nonatomic) BOOL interstitialAdFlag;
@property (nonatomic) BOOL sliderChange;



#pragma mark - Location Access

-(void) requestWhenInUseAuthorization;
-(void) getLocationnonvoid;
//Store current location when app launch
@property (nonatomic) double currentlongitude,currentlatitude;
@property (nonatomic) double defaultlongitude,defaultlatitude;
@property (nonatomic) double home_lat, home_lng;
@property (nonatomic,strong) NSString * home_address;
@property (nonatomic,strong) NSString * admin_filterdistance;
@property (nonatomic,strong) NSString * currentPlacemark;
@property (nonatomic,strong) NSString * bannerShortAddress;

//Store Location latitude, logitute and placemark
@property (nonatomic,retain) NSMutableArray * selectedLocationArray;

@property (nonatomic) double location_lat,location_lng,search_lat,search_lng;
@property (nonatomic,strong) NSString * search_address;
@property (nonatomic,strong) NSString * location_address;
@property (nonatomic,strong) NSString * currentaddress;
@property (nonatomic,strong) NSString * currentSubAddress;
@property (nonatomic,strong) NSString * kClientID;

@property (nonatomic,strong) NSString * searchShowString;


#pragma mark - Tabbar

//It store selected tabbar Id
@property (nonatomic) int tabID;
-(void) tabbarFrameHide;


#pragma mark - Profile page

#pragma mark myorder
@property (nonatomic,retain) NSMutableArray * myorderParticularArray;
@property (nonatomic,retain) NSString * myorderIndexpath;

#pragma mark mysale
@property (nonatomic,retain) NSMutableArray * mysaleParticularArray;
@property (nonatomic,retain) NSString * mysaleIndexpath;

@property (nonatomic)  BOOL backact ;
@property (nonatomic)  BOOL callTag ;
@property (nonatomic)  BOOL numberTag ;
@property (nonatomic)  BOOL filter_distance_change ;
@property (nonatomic)  BOOL numTap ;
@property (nonatomic) BOOL gstTag;
@property (nonatomic) BOOL dismissTag;
@property (nonatomic) BOOL dismissTagProd;
@property (nonatomic) BOOL dismissAdsense;

// Get Profile Information
-(void) getProfileInfo;


#pragma mark - loginPage

//For Login With facebook or Google
@property (nonatomic) BOOL facebookflag;
//Store Device id and submit to proxy for receive notification
@property (nonatomic,retain) NSMutableArray * devicetokenArray;
// Mail Validation for sign in and signup page
-(BOOL) validateEmail: (NSString *) email;
-(NSString*)gettingLanguageCode;

#pragma mark - Addproductpage

//For AddProduct Capture Image
/* imageCapturedArray Used to store capture image by snap or pick image from gallery,when enter PKImagePickerViewController class it remove all objects and add datas from user, when user select pictures those image are store to another selected array by using this imageCapturedArray.
 */
@property (nonatomic,retain) NSMutableArray * imageCapturedArray;
@property (nonatomic,retain) NSMutableArray * selectedImageArray;
@property (nonatomic,retain) NSString *mapImageURL;
@property (nonatomic,retain) NSString *adsenseURL;
@property (nonatomic,retain) NSString *redirectURL;
@property (nonatomic,retain) NSString *payment_type;
@property (nonatomic,retain) NSString *payment_key;
@property (nonatomic,retain) NSString *googlelogin;
@property (nonatomic,retain) NSString *facebooklogin;
/* addProductPhotos copy array from edit product photos or selected image by user. This array only show image in image scroll in addProduct page.
 */
@property (nonatomic,retain) NSMutableArray * addProductPhotos;

/* when edit product, remove image are send to proxy so we store removed image in this array and concat all image
 */
@property (nonatomic,retain) NSMutableArray * removedItemArray;
@property (nonatomic,retain) NSMutableArray * removedBucketArray;   //MARK: SBK

@property (nonatomic,retain) NSMutableDictionary * adminDict;
@property (nonatomic,retain) NSMutableDictionary * notifiDict;
@property (nonatomic,retain) NSString * cityDistance;
@property (nonatomic,retain) NSString * stateDistance;
@property (nonatomic,retain) NSString * countryDistance;


/* addcategoryFilterDict store country information,Currency code with symbol and Category Information used for product Before add we need to load it.
 */
@property (nonatomic,retain) NSMutableDictionary * addcategoryFilterDict;

// After select Parent Category it store subcategory
@property (nonatomic,retain) NSMutableDictionary * filterSubcategoryDic;

// When newly added product set edit flag NO otherwise YES for navigation control
@property (nonatomic) BOOL editFlag;

// When add more image from add product or edit product set editImageFlag YES Otherwise NO
@property (nonatomic) BOOL editImageFlag;
@property (nonatomic) BOOL editImageFlagone;
// Store new or edit product detail to submit data
@property (nonatomic,retain) NSMutableArray * postProductArray;

/* after edit product data it show itemdetail page when click back it go root view otherwise it redirect to particular page.
 */
@property (nonatomic,retain) NSString *Homepageyes;
@property (nonatomic,retain) NSString *fromAddproduct;
@property (nonatomic,retain) NSString *frompromotion;
@property (nonatomic,retain) NSString *tabPostFrom;
@property (nonatomic,retain) NSString *superstr;
@property (nonatomic,retain) NSString *filterchk;
@property (nonatomic,retain) NSString *searchpageyes;
#pragma mark - Product Customize

/* For Customize own product If user delete or promoter his own product means, it will set to Yes and refresh ongoing page.
 */
@property (nonatomic,retain) NSString * deleteProduct;
@property (nonatomic,retain) NSString * promoteProduct;
@property (nonatomic,retain) NSString * delegate_profile_billing_address;
@property (nonatomic,retain) NSString * payU_billing_address;
@property (nonatomic,retain) NSString * default_state;
@property (nonatomic) int adsencesflagforitemdetails;

@property (nonatomic,retain) NSString * userMobileNumber;
@property (nonatomic,retain) NSString * default_phonenumber;
@property (nonatomic,retain) NSString * filterPrice;
@property (nonatomic)  BOOL redirectViewListing ;
@property (nonatomic)  BOOL postFlag;
#pragma mark - ItemDetailPage
@property (nonatomic)  BOOL cancelAction;

//For ItemDetailPage
/* detailPageArray used to store all array values from another array(eg.Homepagearray) and display particular index data(selected index store in this int detailArraySelectedIndex). what ever user changes in that page(like,comment count...) it will replace on this array and original data(eg.homePageArray) when out from this class.
 */
@property (nonatomic,retain) NSMutableArray * detailPageArray;
@property (nonatomic,retain) NSMutableArray * tempItemsArray;
@property (nonatomic) int detailArraySelectedIndex;
@property (nonatomic,retain) NSMutableArray * buynowArray;
@property (nonatomic,retain) NSMutableArray * termsAndPrivacyArray;

#pragma mark - Comment page

//For comment Page
/*If user comment in particular product means, comment count will change, it will change in detailpageArray when user post comment
 */
@property (nonatomic)int commentCount;

#pragma mark - ExchangeDetailPage

@property (nonatomic,retain) NSMutableArray * exchangeDetaiArray;
/*For back button show root page or exchange page.Because when user create exchange it show directly exchange detail.Otherwise it show exchange page
 */
@property (nonatomic) int exchangeTypeIndex;

#pragma mark - Filter page

//For Advance searchPAge
//For Filter button tapped
@property (nonatomic) BOOL advancesearchFlag;
@property (nonatomic) BOOL searchtap;
@property (nonatomic) BOOL backtap; //Used to restrict the array replacing by moving forward & backward from chat to itemdetailpage to chat
/*Filter arrays for category and subcategory it show parent category in subcategory Page
 */
@property (nonatomic,retain) NSMutableArray * filterCategoryArray;

//From home or category for replace temp values
@property (nonatomic,retain) NSString * FilterFromFlag;

#pragma mark - profile page

//For Profile page
// Store other user / own user information
@property (nonatomic,retain) NSMutableArray *userDetailTempArray;

@property (nonatomic,retain) NSMutableArray * userIDArray;
@property (nonatomic,retain) NSMutableArray * UserDetailArray;
@property (nonatomic,retain) NSMutableDictionary * socialloginDict;
@property (nonatomic,retain) NSMutableDictionary * socialloginFBDict;
@property (nonatomic,retain) NSMutableDictionary * TruecallerDict;
//It store follower ID Array
@property (nonatomic,retain) NSMutableArray * followerIdArray;

#pragma mark Edit ProfileImage Page
@property (nonatomic,retain) NSMutableArray * addProfilePhoto;
@property (nonatomic,retain) NSMutableArray * editProfileArray;

#pragma mark Language Page
@property (nonatomic,retain) NSString *languageSelected;
//Store data depend on selected language
@property(nonatomic,retain) NSMutableDictionary * languageDict;

#pragma mark - Show mobile number in sidebar page ----->

@property (nonatomic,retain) NSMutableArray * SideMobileArray;
@property (nonatomic,retain) NSSet * CountryList;



#pragma mark - Home page

//For Home Page
//Replace homepageArray values using this flag checking
@property (nonatomic) BOOL favHomeFlag;
// Load data based on those array values
@property (nonatomic,retain) NSMutableArray * HomeSearchArray;
@property (nonatomic,retain) NSMutableDictionary * HomeDictForCatID;
// For apply filter store temp values once save it replace homesearchArray value
@property (nonatomic,retain) NSMutableArray * HomeSearchtempArray;
@property (nonatomic,retain) NSMutableDictionary * HomeDictForCatIDtemp;

#pragma mark - Category page

//For Category Tab
//To store category Information
@property (nonatomic,retain) NSMutableDictionary * getcategoryDict;
@property (nonatomic,retain) NSMutableDictionary * getcategoryDictII;
// Load data based on those array values
@property (nonatomic,retain) NSMutableArray * advanceCategorySearchArray;
@property (nonatomic,retain) NSMutableDictionary * CategoryDictForCatID;
// For apply filter store temp values once save it replace advanceCategorySearchArray value
@property (nonatomic,retain) NSMutableArray * advanceCategorySearchtempArray;
@property (nonatomic,retain) NSMutableDictionary * CategoryDictForCatIDtemp;
// When click category tab it check to show Main category or category result
@property (nonatomic,retain) NSString * CategoryTabbed;
// For category filter
@property (nonatomic) BOOL filterBtnTapped;
@property (nonatomic) BOOL offerPayment;
@property (nonatomic) BOOL isCalledFlag;
@property (nonatomic,retain) NSString *offer_price;
@property (nonatomic,retain) NSString *offer_id;
//For addproduct InterstitialAd Details
@property (nonatomic) BOOL showedit_product_interstitial_adsFlag;
@property (nonatomic,retain) NSString * edit_product_interstitial_ads_key;
@property (nonatomic) BOOL showadd_product_interstitial_adsFlag;
@property (nonatomic,retain) NSString * add_product_interstitial_ads_key;

#pragma mark - Chat Detail page

//For Chat Detail Page
@property (nonatomic,retain) NSMutableArray * receiverdataArray;

@property (nonatomic) BOOL notificationredirectionFlag;
@property (nonatomic) BOOL showNotificationFlag;
@property (nonatomic,retain) NSString *currentChater;

@property (nonatomic,retain) NSMutableArray *bannerDetailsArray;
@property (nonatomic) BOOL bannerEnable;
@property (nonatomic) BOOL addSenseFlag;
@property (nonatomic) BOOL PromotionSuccessFlag;
@property (nonatomic) BOOL langchangeFlag;
@property (nonatomic) BOOL posted_time_enable;
@property (nonatomic,retain) NSString *distancestring;
@property (nonatomic,retain) NSString *free_post_limit;
@property (nonatomic,retain) NSString *paid_post_limit;
@property (nonatomic,retain) NSString *posted_type;
@property (nonatomic) BOOL signupEnable;


#pragma mark - Text Popupview New ---------------------->

@property (nonatomic,retain) NSMutableDictionary *privacyDetailsDict;



#pragma mark - Textfield Validation
@property (nonatomic,retain) NSString *chatfilter;
@property (nonatomic,retain) NSString *Passwordfilter;
@property (nonatomic,retain) NSString *Emailfilter;
@property (nonatomic,retain) NSString *fullnamefilter;
@property (nonatomic,retain) NSString *usernamefilter;
@property (nonatomic,retain) NSString *ChatImgURL;
@property (nonatomic,retain) NSString *mobileAdID;

#pragma mark - Unwanted
-(BOOL)isNumeric:(NSString*)inputString;
-(BOOL)isAlphaNumeric:(NSString*)inputString;
-(BOOL)isAlpha:(NSString*)inputString;
@property (nonatomic,retain)UIView * addproductView;
@property (nonatomic,retain)NSMutableArray *chatImgarray;
@property (nonatomic, retain)NSMutableArray *Sharelocationarray;
@property (nonatomic) BOOL latlongFlag;
@property (nonatomic,retain) NSString *versionhigher;
@property (nonatomic) BOOL loginFlag;

#pragma mark CountDetails
@property (nonatomic,retain) NSMutableDictionary *countDetailDict;
-(NSString*)attributestringtostring:(NSString*) attributeString;
-(NSString*)currency_separation:(NSString *)unformattedStr :(NSString *)from;
-(NSString*)notificationRedirectionPages:(NSDictionary *)parameter :(NSString *)type;
-(NSString*)currency_WithoutCommas:(NSString *)unformattedStr :(NSString *)from;
-(NSString*)notificationRedirectionPagesNotifi:(NSDictionary *)parameter :(NSString *)type;

-(void)goToHomePage;

@property (nonatomic,strong) UIAlertController *alertController;

@end


