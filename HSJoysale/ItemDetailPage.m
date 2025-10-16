//
//  ItemDetailPage.m
//  HSJoysale
//
//  Created by BTMANI on 02/09/14.
//  Copyright (c) 2014 BTMANI. All rights reserved.
//


#import "ItemDetailPage.h"
#import <CoreLocation/CoreLocation.h>
#import "OmniGrid.h"
#import "NSString+FontAwesome.h"
#import "welcomeScreen.h"
#import "Addproductpromo.h"
#import "CommentPage.h"
#import "AddProductDetails.h"
#import "MessageDetailPage.h"
#import "createPromotion.h"
#import "PromotionDetail.h"
#import "TabViewController.h"
#import "selectShipping.h"
#import "AddEditAddress.h"
#import "NSDate+DateMath.h"
#import "TPFloatRatingView.h"
#import "NSString+HTML.h"
#import "NSString_stripHtml.h"
#import "InsightsPage.h"
#import "YoutubePlayPage.h"
#import <FBSDKShareKit/FBSDKShareKit.h>
#import <Social/Social.h>
#import "ProfileDetailPage.h"
#import "ReportPage.h"



@interface ItemDetailPage ()<itemBackDelegate>
{
    UIToolbar *numberToolbar;
    UIButton * makeOfferBtn;
}
#define opwhitecolor [UIColor colorWithRed:255.0/255.0 green:255.0/255.0 blue:255.0/255.0 alpha:0.9]
@end

@implementation ItemDetailPage
@synthesize bannerView1,bannerView2,makeanofferView;

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
    }
    return self;
}

//- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
//{
//    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
//    if (self) {
//        // Custom initialization
//    }
//    return self;
//}
-(NSString *)getAddressFromLatLon:(double)pdblLatitude withLongitude:(double)pdblLongitude
{
    return 0;
}

#pragma mark - View did Load

- (void)viewDidLoad
{
    //    [self loadAdMobIntersBanner];
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    NSLog(@"Sathish");
    //    [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
    
    [self checkitemstatusapi];
    //    [self performSelectorInBackground:@selector(adsBannerView) withObject:nil];
    
    //NSLog(@"viewDidLoad detail");
    [UIMenuController sharedMenuController].menuVisible = NO;  //do not display the menu
    [UIApplication sharedApplication].statusBarHidden = NO;
    [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex] objectForKey:@"id"];
    
    NSLog(@"ravi :%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex] objectForKey:@"id"]);
    if ([[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"item_approve"]intValue]==1) {
        itemEnableFlag = YES;
        itemEnable = YES;
    }
    //    itemEnableFlag = YES;
    
    _playerView.hidden = true;
    
    
    productBlocked = NO;
    //Appearance
    if (isAboveiOSVersion7)
    {
        self.edgesForExtendedLayout = UIRectEdgeNone;
    }
    [self.navigationController setNavigationBarHidden:NO];
    //    self.navigationController.interactivePopGestureRecognizer.delegate = self;
    
    //Initialization
    moreItemsArray = [[NSMutableArray alloc]initWithCapacity:0];
    relatedItemsArray = [[NSMutableArray alloc]initWithCapacity:0];
    
    locationnameArray = [[NSMutableArray alloc]init];
    dateFormatter=[[NSDateFormatter alloc]init];
    // makeAnOfferTxtView = [[UITextView alloc] init];
    dateFormatter1=[[NSDateFormatter alloc]init];
    [dateFormatter1 setLocale:[NSLocale currentLocale]];
    [dateFormatter1 setDateFormat:@"EEE, dd MMM yy HH:mm:ss VVVV"];
    
    if([[NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"item_status"]] isEqualToString:@"Expired"] || [[NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"item_status"]] isEqualToString:@"sold"] || !(itemEnable)){
        [mainPageScrollView setFrame:CGRectMake(0,0,delegate.windowWidth,delegate.windowHeight+85)];//50
    }else{
        [mainPageScrollView setFrame:CGRectMake(0,0,delegate.windowWidth,delegate.windowHeight+35)];//50
    }
    [mainPageScrollView setDelegate:self];
    [mainPageScrollView setBackgroundColor:BackGroundColor];
    
    //    [mainPageScrollView setUserInteractionEnabled:NO];
    [self performSelectorOnMainThread:@selector(adsBannerView) withObject:nil waitUntilDone:YES];
    
    
    makeAnOfferBG.hidden = YES;
    //  [_offerCustomView setFrame:CGRectMake(0,445 ,delegate.windowWidth,200)];
    typeYourOfferTxtView.delegate = self;
    //    makeAnOfferTxtView.delegate = self;
    
    //Makeoffer price button
    numberToolbar = [[UIToolbar alloc]initWithFrame:CGRectMake(0, 0, 320, 50)];
    numberToolbar.barStyle = UIBarStyleBlackTranslucent;
    numberToolbar.barTintColor=AppThemeColor;
    [numberToolbar sizeToFit];
    UIBarButtonItem *rightButton = [[UIBarButtonItem alloc]initWithTitle:[delegate.languageDict objectForKey:@"Done"] style:UIBarButtonItemStylePlain target:self action:@selector(doneWithNumberPad)];
    UIBarButtonItem *flex = [[[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFlexibleSpace target:self action:nil] autorelease];
    
    [rightButton setTitleTextAttributes:[NSDictionary dictionaryWithObjectsAndKeys:
                                         [UIFont fontWithName:appFontBold size:15.0], NSFontAttributeName,
                                         AppTextColor, NSForegroundColorAttributeName,
                                         nil] forState:UIControlStateNormal];
    numberToolbar.items = [NSArray arrayWithObjects:flex, rightButton, nil];
    typeYourOfferTxtView.tag = 10;
    typeYourOfferTxtView.inputAccessoryView = numberToolbar;
    numberToolbar.hidden = YES;
    //    [makeoffersendBtn setTitleColor:AppThemeColor forState:UIControlStateNormal];
    [makeoffersendBtn setBackgroundColor:msgsendbtnColor];
    [makeoffersendBtn setImage:[UIImage imageNamed:@"send_icon_24.png"] forState:UIControlStateNormal];
    [makeoffersendBtn setImageEdgeInsets:UIEdgeInsetsMake(10, 10, 10, 10)];
    [makeanOfferBorderView setFrame:CGRectMake(0, 0, delegate.windowWidth, 40)];
    [makeanOfferBorderView.layer setBorderColor:redcolor.CGColor];
    [makeanOfferBorderView.layer setBorderWidth:2];
    
    
    //    if (is_iPhone5)
    //    {
    //        [makeoffersendBtn setFrame:CGRectMake(delegate.windowWidth-10, makeoffersendBtn.frame.origin.y, _offerCustomView.frame.size.height-130, 35)];
    //    }else if (is_iPhone6P){
    //        [makeoffersendBtn setFrame:CGRectMake(delegate.windowWidth-80, _offerCustomView.frame.size.height-125, 35, 35)];
    //    }else if(is_iPhoneX){
    //        [makeoffersendBtn setFrame:CGRectMake(delegate.windowWidth-45, _offerCustomView.frame.size.height-200, 35, 35)];
    //    }else if (is_iPhone6){
    //        [makeoffersendBtn setFrame:CGRectMake(delegate.windowWidth-45, _offerCustomView.frame.size.height-165, 35, 35)];
    //    }
    //    else{
    //        [makeoffersendBtn setFrame:CGRectMake(delegate.windowWidth-45, _offerCustomView.frame.size.height-160, 35, 35)];
    //    }
    
    [makeoffersendBtn setFrame:CGRectMake(delegate.windowWidth-50, 2.5, 45, 45)];
    [makeanOfferBorderView setFrame:CGRectMake(0, 0, delegate.windowWidth-2, 50)];
    [makeAnOfferTxtView setFrame:CGRectMake(10, 10, delegate.windowWidth-65, 30)];
    
    [_offerCustomView addSubview:makeoffersendBtn];
    
    //pricebanner
    bannerMainView = [[[UIView alloc] init] autorelease];
    [bannerMainView setBackgroundColor:[UIColor whiteColor]];
    [bannerMainView setHidden:NO];
    
    if (is_iPhoneX){
        [bannerMainView setFrame:CGRectMake(0,makeoffersendBtn.frame.size.height+makeoffersendBtn.frame.origin.y+40,delegate.windowWidth,0)];
        
    }else{
        [bannerMainView setFrame:CGRectMake(0,makeoffersendBtn.frame.size.height+makeoffersendBtn.frame.origin.y+5,delegate.windowWidth,0)];
        
    }
    [bannerMainView setFrame:CGRectMake(0,makeanOfferBorderView.frame.size.height+makeoffersendBtn.frame.origin.y+2,delegate.windowWidth,bannerMainView.frame.size.height)];
    
//    [_offerCustomView addSubview:bannerMainView];
    
    CGFloat width = delegate.windowWidth;
    
    if (is_iPhoneX){
        makeanofferView = [[GADBannerView alloc]initWithFrame:CGRectMake(0, 0, width, 280)];
        
    }else{
        makeanofferView = [[GADBannerView alloc]initWithFrame:CGRectMake(0, 0, width, 310)];
    }
    
    //   bannerView1 = [[GADBannerView alloc]initWithFrame:CGRectMake(0, 0, width, 240)];
    NSString *admob = delegate.mobileAdID;
    //NSLog(@"valuesssadmob:%@",admob);
    self.makeanofferView.adUnitID = admob;//adsenseKey;
    makeanofferView.rootViewController = self;
    self.makeanofferView.delegate = self;
//    [bannerMainView addSubview:makeanofferView];
    [makeanofferView loadRequest:[GADRequest request]];
    
    
    
    //    [makeoffersendBtn.layer setCornerRadius:5];
    [makeoffersendBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    
    [makeoffersendBtn.layer setMasksToBounds:YES];
    //Functionalities
    
    itemimageHeight = (delegate.windowHeight)/2.5;
    [dateFormatter setLocale:[NSLocale currentLocale]];
    [dateFormatter setDateFormat:@"MMM dd, YYYY"];
    
    //Here we are creating the chat for this app
    //socketIO = [[SocketIO alloc] initWithDelegate:self];
    //    NSDictionary *properties = [NSDictionary dictionaryWithObjectsAndKeys:
    //                                chatURL, NSHTTPCookieDomain,
    //                                @"/", NSHTTPCookiePath,
    //                                @"auth", NSHTTPCookieName,
    //                                @"56cdea636acdf132", NSHTTPCookieValue,
    //                                nil];
    //    NSHTTPCookie *cookie = [NSHTTPCookie cookieWithProperties:properties];
    //    NSArray *cookies = [NSArray arrayWithObjects:cookie, nil];
    NSMutableDictionary *dict = [NSMutableDictionary dictionary];
    [dict setObject:@"demo" forKey:@"joinid"];
    
    _moreItemLoader=[[BLMultiColorLoader alloc]init];
    [_moreItemLoader  startAnimation];
    _relatedItemLoader =[[BLMultiColorLoader alloc]init];
    [_relatedItemLoader  startAnimation];
    
    //Function Call
    [self getProfileInfo];
    [self settingSubViewsToMainView];
    [self barFunction];
    [self loadingIndicator];
    [self loadingbuynowIndicator];
    [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
    
    
    if (![[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]isEqualToString:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"seller_id"]]&&[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"item_approve"]intValue]==0)
    {
        [self performSelectorOnMainThread:@selector(increaseViewCount) withObject:nil waitUntilDone:YES];
        
        //        [self performSelectorOnMainThread:@selector(showPendingapprovalAlert) withObject:nil waitUntilDone:YES];
    }
    else
    {
        
        [self performSelectorOnMainThread:@selector(checkitemstatusapi) withObject:nil waitUntilDone:YES];
        
        
    }
    
    
    
    [makeANOfferUserNameLabel setFont:[UIFont fontWithName:appFontRegular size:16]];
    [lblPlaceholder setFont:[UIFont fontWithName:appFontRegular size:16]];
    [typeYourOfferTxtView setFont:[UIFont fontWithName:appFontRegular size:16]];
    
    [super viewDidLoad];
    [makeAnOfferTxtView setHidden:YES];
    
}

-(void) adsBannerView
{
    bannerView1 = [[GADBannerView alloc]initWithFrame:CGRectMake(10, 0, 0, 280)];
    NSString *admob = delegate.mobileAdID;
    //NSLog(@"valuesssadmob:%@",admob);
    self.bannerView1.adUnitID = admob;//adsenseKey;
    bannerView1.rootViewController = self;
    self.bannerView1.delegate = self;
    [bannerView1 loadRequest:[GADRequest request]];
    
    bannerView2 = [[GADBannerView alloc]initWithFrame:CGRectMake(10, 0, 0, 280)];
    //NSLog(@"valuesssadmob:%@",admob);
    self.bannerView2.adUnitID = admob;//adsenseKey;
    bannerView2.rootViewController = self;
    self.bannerView2.delegate = self;
    [bannerView2 loadRequest:[GADRequest request]];
    
    
}
-(void)adViewDidReceiveAd:(GADBannerView *)bannerView
{
    [mainPageScrollView setUserInteractionEnabled:YES];
    
}



//-(void)configureBannerView{

//    //Banner view
//    [bannerMainView setHidden:NO];
//    bannerMainView = [[[UIView alloc] init] autorelease];
//    if (is_iPhoneX){
//        [bannerMainView setFrame:CGRectMake(0, delegate.windowHeight - 225, delegate.windowWidth, 50)];
//    }else{
//        [bannerMainView setFrame:CGRectMake(0, delegate.windowHeight - 170, delegate.windowWidth, 50)];
//    }
//    [bannerMainView setBackgroundColor:whitecolor];
//    [self.view addSubview:bannerMainView];
//    CGFloat width = delegate.windowWidth;
//    bannerView1 = [[GADBannerView alloc]initWithFrame:CGRectMake(0, 0, width, 50)];
//    //NSString *admob = [[NSUserDefaults standardUserDefaults] objectForKey:@"admob_banner_id"];
//    NSString *admob = @"ca-app-pub-3940256099942544/6300978111";
//    //NSLog(@"valuesssadmob:%@",admob);
//    //    //NSLog(@"valueAdd:%@",[[NSUserDefaults standardUserDefaults]objectForKey:@"admob_Banner_id"]);
//    self.bannerView1.adUnitID = admob;//adsenseKey;
//    bannerView1.rootViewController = self;
//    self.bannerView1.delegate = self;
//    [bannerMainView addSubview:bannerView1];
//    [bannerView1 loadRequest:[GADRequest request]];
//}


- (void)textViewDidChangeSelection:(UITextView *)textView
{
    
    //[textView setSelectedRange:NSMakeRange(NSNotFound, 0)];
}
- (BOOL)canPerformAction:(SEL)action withSender:(id)sender
{
    [UIMenuController sharedMenuController].menuVisible = NO;  //do not display the menu
    [self resignFirstResponder];                      //do not allow the user to selected anything
    return NO;
    
}
- (BOOL)canBecomeFirstResponder {
    return NO;
}
-(void) showPendingapprovalAlert
{
    
    alertPopupView=[[[UIView alloc]init]autorelease];
    [alertPopupView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight)];
    [alertPopupView setBackgroundColor:[UIColor colorWithRed:0/255.0f green:0/255.0f blue:0/255.0f alpha:0.7f]];
    
    self.popup = [KOPopupView popupView];
    [self.popup hideAnimated:YES];
    [self.popup.handleView addSubview:alertPopupView];
    alertPopupView.center = CGPointMake(self.popup.handleView.frame.size.width/2.0,
                                        self.popup.handleView.frame.size.height/2.0);
    [self.popup show];
    
    UIView *alertview = [[UIView alloc]init];
    [alertview setBackgroundColor:whitecolor];
    [alertview setFrame:CGRectMake(20,(delegate.windowWidth)/2-100,delegate.windowWidth-40,delegate.windowHeight)];
    alertview.layer.cornerRadius = 5.0;
    alertview.clipsToBounds = YES;
    [alertPopupView addSubview:alertview];
    
    UILabel *headerLbl = [[[UILabel alloc]init]autorelease];
    [headerLbl setText:@"Listing Posted. Waiting for Approval."];
    [headerLbl setNumberOfLines:0];
    [headerLbl setFont:[UIFont fontWithName:appFontBold size:15]];
    [headerLbl setTextColor:BlackTextColor];
    [headerLbl setTextAlignment:NSTextAlignmentCenter];
    [headerLbl setFrame:CGRectMake(30,15,alertview.frame.size.width-60,25)];
    [alertview addSubview:headerLbl];
    UILabel *ORLbl = [[[UILabel alloc]init]autorelease];
    [ORLbl setText:@"OR"];
    [ORLbl setFrame:CGRectMake(30,headerLbl.frame.origin.y+headerLbl.frame.size.height,alertview.frame.size.width-60,30)];
    [ORLbl setTextAlignment:NSTextAlignmentCenter];
    [ORLbl setTextColor:JoysaleColor];
    [ORLbl setFont:[UIFont fontWithName:appFontBold size:12]];
    [alertview addSubview:ORLbl];
    //    UIView *hidechatView = [[UIView alloc] initWithFrame:CGRectMake(30,ORLbl.frame.origin.y+ORLbl.frame.size.height+10,delegate.windowWidth-100,180)];
    
    hidechatView = [[UIView alloc] initWithFrame:CGRectMake(30,ORLbl.frame.origin.y+ORLbl.frame.size.height,alertview.frame.size.width-60,170)];
    hidechatView.backgroundColor = whitecolor;
    hidechatView.clipsToBounds = true;
    hidechatView.layer.borderWidth = 1.0f;
    hidechatView.layer.borderColor = JoysaleColor.CGColor;
    [alertview addSubview:hidechatView];
    
    UIImageView *alertImg = [[UIImageView alloc] initWithFrame:CGRectMake(45,25,20,20)];
    alertImg.image = [UIImage imageNamed:@"security_alert.png"];
    [hidechatView addSubview:alertImg];
    
    
    headerLbl = [[[UILabel alloc]init]autorelease];
    [headerLbl setText:@"Alert User might be suspicious"];
    [headerLbl setTextColor:JoysaleColor];
    headerLbl.numberOfLines = 0;
    [headerLbl setFont:[UIFont fontWithName:appFontBold size:14]];
    [headerLbl setFrame:CGRectMake(120,20,190, 30)];
    [hidechatView addSubview:headerLbl];
    if(is_iPhoneX)
    {
        headerLbl.frame = CGRectMake(((hidechatView.frame.size.width/2)-(headerLbl.intrinsicContentSize.width+10)/2)+22,5,(headerLbl.intrinsicContentSize.width+20),30);
    }
    else
    {
        headerLbl.frame = CGRectMake(((hidechatView.frame.size.width/2)-(headerLbl.intrinsicContentSize.width+10)/2)+14,5,(headerLbl.intrinsicContentSize.width+10),30);
    }
    
    //    headerLbl.frame = CGRectMake(((
    //    hidechatView.frame.size.width/2)-(headerLbl.intrinsicContentSize.width+10)/2)+14,20,(headerLbl.intrinsicContentSize.width+10), 30);
    alertImg.frame = CGRectMake(headerLbl.frame.origin.x-32,headerLbl.frame.origin.y+2.5, 25, 25);
    UILabel *msgLbl = [[[UILabel alloc]init]autorelease];
    [msgLbl setText:@"Alert Fasak support has disabled the user & advertisement products of this user."];
    [msgLbl setTextColor: headercolor];
    [msgLbl setNumberOfLines:2];
    [msgLbl setLineBreakMode:NSLineBreakByWordWrapping];
    [msgLbl setFont:[UIFont fontWithName:appFontBold size:13]];
    [msgLbl setFrame:CGRectMake(20,40,hidechatView.frame.size.width-40,40)];
    [msgLbl setTextAlignment:NSTextAlignmentLeft];
    [hidechatView addSubview:msgLbl];
    UILabel *alertLbl = [[[UILabel alloc]init]autorelease];
    [alertLbl setText:@"Do not communicate with the user\nDo not exchange product\nDo not meet\nDo not pay"];
    [alertLbl setTextColor: headercolor];
    [alertLbl setLineBreakMode:NSLineBreakByWordWrapping];
    [alertLbl setFont:[UIFont fontWithName:appFontRegular size:12]];
    [alertLbl setFrame:CGRectMake(20,70,hidechatView.frame.size.width-40,90)];
    [alertLbl setTextAlignment:NSTextAlignmentLeft];
    [alertLbl setNumberOfLines:4];
    [hidechatView addSubview:alertLbl];
    UILabel *safetyLbl = [[[UILabel alloc]init]autorelease];
    [safetyLbl setText:@"Contact us or read Safety Tips"];
    [safetyLbl setTextColor: headercolor];
    [safetyLbl setLineBreakMode:NSLineBreakByWordWrapping];
    [safetyLbl setFont:[UIFont fontWithName:appFontRegular size:10]];
    [safetyLbl setFrame:CGRectMake(20,140,hidechatView.frame.size.width-40,30)];
    [safetyLbl setTextAlignment:NSTextAlignmentLeft];
    [hidechatView addSubview:safetyLbl];
    
    UIButton *ok = [[[UIButton alloc]init]autorelease];
    [ok addTarget:self action:@selector(okBtnTapped) forControlEvents:UIControlEventTouchUpInside];
    [ok setFrame:CGRectMake(0,hidechatView.frame.origin.y+ hidechatView.frame.size.height+10,alertview.frame.size.width,40)];
    [ok setBackgroundColor:redcolor];
    [ok setTitle:[delegate.languageDict objectForKey:@"ok"] forState:UIControlStateNormal];
    [ok.titleLabel setFont:[UIFont fontWithName:appFontRegular size:14]];
    [ok setTitleColor:whitecolor forState:UIControlStateNormal];
    [alertview addSubview:ok];
    
    [alertview setFrame:CGRectMake(20,(delegate.windowHeight/2)-((ok.frame.origin.y+ok.frame.size.height)/2),delegate.windowWidth-40,ok.frame.origin.y+ok.frame.size.height)];
    
}

-(void)okBtnTapped
{
    [self.popup hideAnimated:TRUE];
    [self.navigationController popToRootViewControllerAnimated:YES];
}
-(void)okBtnTapped1
{
    makeAnOfferBG.hidden = YES;
    MoreViewPopup.hidden = YES;
    [buttonsView setHidden:NO];
    [lblPlaceholder setHidden:NO];
    typeYourOfferTxtView.text = @"";
    makeAnOfferTxtView.text = @"";
    [self.popup hideAnimated:TRUE];
    
    [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
    [makeoffersendBtn setEnabled:true];
    
    
    
}
-(void)checkitemstatusapi
{
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@checkItemstatus",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&item_id=%@",restAuth,[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex] objectForKey:@"id"]];
    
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
            NSLog(@"responseDictionary, checkitemstatus :%@",responseDictionary);
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                dispatch_async(dispatch_get_main_queue(), ^{
                    if (![[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]isEqualToString:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"seller_id"]])
                    {
                        
                        if ([[responseDictionary objectForKey:@"item_approve"]intValue]==0)
                        {
                            itemEnableFlag = NO;
                            itemEnable = NO;
                            [self settingSubViewsToMainView];
                            //                            [self performSelectorOnMainThread:@selector(showPendingapprovalAlert) withObject:nil waitUntilDone:YES];
                            
                        }
                        else
                        {
                            itemEnableFlag = YES;
                            
                        }
                        
                    }
                    else
                    {
                        itemEnableFlag = YES;
                        
                    }
                });
                
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                //                [HSUtility adminDisable];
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
    [self performSelectorOnMainThread:@selector(increaseViewCount) withObject:nil waitUntilDone:YES];
    if (!callSimilarDataFunction) {
        [self performSelectorOnMainThread:@selector(loadingsimalarPageData) withObject:nil waitUntilDone:YES];
        
    }else{
        [_moreItemLoader stopAnimation];
        [_relatedItemLoader stopAnimation];
        
    }
}
#pragma mark - for backNavigation
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldBeRequiredToFailByGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer
{
    return YES;
}
#pragma mark View will appear

- (UIStatusBarStyle)preferredStatusBarStyle
{
    return UIStatusBarStyleLightContent;
}

-(void)viewWillAppear:(BOOL)animated{
    //modified-AR
    [super viewWillAppear:animated];
    self.navigationController.view.backgroundColor = AppThemeColor;
    if (@available(iOS 13.0, *)) {
        self.navigationController.navigationBar.standardAppearance.backgroundColor = AppThemeColor;
    } else {
        // Fallback on earlier versions
    }
    [self.navigationController.navigationBar setBarTintColor:AppThemeColor];
    [self.navigationController.navigationBar setTranslucent:NO];
    [[NSNotificationCenter defaultCenter]
     postNotificationName:@"change_tab_value"
     object:self];
    // [self configureBannerView];
    if ([[NSUserDefaults standardUserDefaults] objectForKey:@"USERID"]!=NULL){
        [self loadUserProfile];
    }
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }else{
        
        chatIDValue = @"";
        
        
        morePopUpEnable = false;
        moreItemDetailEnable = false;
        
        
        [self.tabBarController.tabBar setHidden:YES];
        [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
        [self setNeedsStatusBarAppearanceUpdate];
        [self.navigationController setNavigationBarHidden:NO];
        [self.view setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight)];
        self.edgesForExtendedLayout = UIRectEdgeBottom;
        
        if ([self.navigationController respondsToSelector:@selector(interactivePopGestureRecognizer)]) {
            self.navigationController.interactivePopGestureRecognizer.enabled = NO;
        }
        
        //Functionality
        buyNowFlag=YES; //enable action
        
        //If changes happen in other class it will replace array
        if (reloadFlag)
        {
            reloadFlag = NO;
            [detailItemsArray removeAllObjects];
            [detailItemsArray addObjectsFromArray:delegate.detailPageArray];
        }
        
        delegate.detailArraySelectedIndex = detailSelectedIndex;
        [delegate.detailPageArray removeAllObjects];
        if(delegate.backtap){
            [delegate.detailPageArray addObjectsFromArray:delegate.tempItemsArray];
        }else{
            [delegate.detailPageArray addObjectsFromArray:detailItemsArray];
        }
        UILabel *cmtLbl = (UILabel *)[itemDescribtionView viewWithTag:1024];
        cmtLbl.text = [NSString stringWithFormat:@"%@ %@",[self abbreviateNumber:[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"comments_count"]intValue] withDecimal:2],[delegate.languageDict objectForKey:@"comments"]];
        
        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [makeAnOfferTxtView setTextAlignment:NSTextAlignmentRight];
            [lblPlaceholder setTextAlignment:NSTextAlignmentRight];
            [typeYourOfferTxtView setTextAlignment:NSTextAlignmentRight];
            
        }
        [typeYourOfferTxtView setFrame:CGRectMake(10, 0, delegate.windowWidth-20, 50)];
        //    [makeAnOfferTxtView setFrame:CGRectMake(5, makeAnOfferTxtView.frame.origin.y, delegate.windowWidth-20, makeAnOfferTxtView.frame.size.height)];
        [lblPlaceholder setFrame:CGRectMake(10, makeAnOfferTxtView.frame.origin.y, delegate.windowWidth-20,50)];
        
        //[lblPlaceholder setText:[delegate.languageDict objectForKey:@"type_your_message"]];
        [typeYourOfferTxtView setPlaceholder:[delegate.languageDict objectForKey:@"type_your_offer"]];
        
        //Function call
        [self settingSubViewsToMainView];
        [self performSelectorOnMainThread:@selector(loadingsimalarPageData) withObject:nil waitUntilDone:YES];
        [self performSelectorOnMainThread:@selector(stopBuynowLoading) withObject:nil waitUntilDone:YES];
    }
}


#pragma mark appearance

- (void) viewAppearance
{
    [self.tabBarController.tabBar setHidden:YES];
    [self.navigationController setNavigationBarHidden:NO];
}

#pragma mark - NavigationView

-(void) barFunction{
    
    
    itemDetailsView = [[UIView alloc]init];
    [itemDetailsView setFrame:CGRectMake(0,0,delegate.windowWidth,44)];
    
    
    
    
    UIBarButtonItem * negativeSpacer = [[[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFixedSpace target:nil action:nil]autorelease];
    
    self.navigationController.view.backgroundColor = AppThemeColor;
    if (@available(iOS 13.0, *)) {
        self.navigationController.navigationBar.standardAppearance.backgroundColor = AppThemeColor;
    } else {
        // Fallback on earlier versions
    }
    [self.navigationController.navigationBar setBarTintColor:AppThemeColor];
    [self.navigationController.navigationBar setTranslucent:NO];
    
    backBtn = [[UIButton buttonWithType:UIButtonTypeCustom]autorelease];
    [backBtn setBackgroundColor:AppThemeColor];
    [backBtn setTag:1000];
    [backBtn setFrame:CGRectMake(0+[HSUtility adjustablePadding],2,55,40)];
    backBtn.imageEdgeInsets = UIEdgeInsetsMake(8, 0, 8, 0);
    [backBtn setImage:[UIImage imageNamed:@"back_btnitem.png"] forState:UIControlStateNormal];
    [backBtn setImage:[UIImage imageNamed:@"back_btnitem.png"] forState:UIControlStateHighlighted];
    [backBtn addTarget:self action:@selector(backBtnTapped) forControlEvents:UIControlEventTouchUpInside];
    [backBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [itemDetailsView addSubview:backBtn];
    
    itemNameLabel = [[[UILabel alloc]init]autorelease];
    [itemNameLabel setNumberOfLines:1];
    [itemNameLabel setBackgroundColor:[UIColor clearColor]];
    [itemNameLabel setTextColor:[UIColor whiteColor]];
    [itemNameLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
    [itemNameLabel setText:[delegate attributestringtostring:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"item_title"]]];
    [itemNameLabel setFrame:CGRectMake(45,0,delegate.windowWidth-195,44)];
    [itemNameLabel setBackgroundColor:[UIColor clearColor]];
    [itemDetailsView addSubview:itemNameLabel];
    itemNameLabel.hidden = true;
    
    if ([[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]isEqualToString:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"seller_id"]])
    {
        UIButton * editBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        // [editBtn setFrame:CGRectMake(delegate.windowWidth-135,5,40,34)];
        
        [editBtn setFrame:CGRectMake(delegate.windowWidth-105,5,40,34)];
        [editBtn setImage:[UIImage imageNamed:@"editBtn.png"] forState:UIControlStateNormal];
        [editBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
        [editBtn addTarget:self action:@selector(editButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
        [itemDetailsView addSubview:editBtn];
        
        NSString *itemStatus = [NSString stringWithFormat:@"%@", [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex] objectForKey: @"item_status"]];
        
        NSString *productHideEnable = [NSString stringWithFormat:@"%@",[delegate.adminDict objectForKey: @"expired_sold_option"]];
        
        BOOL shouldHideEditButton = ([itemStatus isEqualToString:@"Expired"] || [itemStatus isEqualToString:@"sold"]) && ![productHideEnable isEqualToString:@"enable"];
        [editBtn setHidden:shouldHideEditButton];
    }
    else
    {
        likeButton = [UIButton buttonWithType:UIButtonTypeCustom];
        [likeButton setFrame:CGRectMake(delegate.windowWidth-135,5,40,34)];
        if([[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex] objectForKey:@"liked"] isEqualToString:@"yes"]){
            Likeflag = YES;
            [likeButton setImage:[UIImage imageNamed:@"likeitem.png"] forState:UIControlStateNormal];
        }else{
            Likeflag = NO;
            [likeButton setImage:[UIImage imageNamed:@"unlikeitem.png"] forState:UIControlStateNormal];
            
        }        [likeButton setImage:[UIImage imageNamed:@"likeitem.png"] forState:UIControlStateHighlighted];
        [likeButton.imageView setContentMode:UIViewContentModeScaleAspectFit];
        [likeButton addTarget:self action:@selector(likeButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
        [itemDetailsView addSubview:likeButton];
    }
    
    UIButton * shareButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [shareButton setFrame:CGRectMake(delegate.windowWidth-60,5,40,34)];
    [shareButton addTarget:self action:@selector(shareBtnTapped) forControlEvents:UIControlEventTouchUpInside];
    [shareButton setImage:[UIImage imageNamed:@"share.png"] forState:UIControlStateNormal];
    [shareButton.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [itemDetailsView addSubview:shareButton];
    
    //    UIButton * moreBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    //    [moreBtn addTarget:self action:@selector(morePopUpNew) forControlEvents:UIControlEventTouchUpInside];
    //    [moreBtn setImage:[UIImage imageNamed:@"option.png"] forState:UIControlStateNormal];
    //    [moreBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    //    [moreBtn setFrame:CGRectMake(delegate.windowWidth-45,5,40,34)];
    
    if (![[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]isEqualToString:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"seller_id"]])
    {
        [shareButton setFrame:CGRectMake(delegate.windowWidth-55,5,40,34)];
        [likeButton setFrame:CGRectMake(delegate.windowWidth-100,5,40,34)];
    }else{
        // [itemDetailsView addSubview:moreBtn];
        
    }
    if([[NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"item_status"]] isEqualToString:@"Expired"] || [[NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"item_status"]] isEqualToString:@"sold"] || !(itemEnable)){
        if (![[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]isEqualToString:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"seller_id"]])
        {
            [likeButton setHidden:true];
            [shareButton setHidden:true];
        }else{
            [shareButton setHidden:false];
        }
    }
    [itemDetailsView setBackgroundColor:AppThemeColor];
    [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:itemDetailsView]autorelease], nil]];
}
#pragma mark  Navigation view ButtonAction
-(void) backBtnTapped
{
    [NSObject cancelPreviousPerformRequestsWithTarget:self];
    [self.tabBarController.tabBar setHidden:NO];
    [delegate.tabViewControllerObj.tabBarController showNewTabBar];
    delegate.backact = NO;
    delegate.searchtap = YES;
    if ([self->delegate respondsToSelector:@selector(dismisspage)]) {
    }
    
    
    if([delegate.fromAddproduct isEqualToString:@"YES"]){
        delegate.fromAddproduct = @"NO";
        [self.navigationController popToRootViewControllerAnimated:YES];
    }else{
        delegate.Homepageyes = @"Yes";
        [self.navigationController popViewControllerAnimated:YES];
    }
    [self.itemdelegate dismisspage];
}


-(void)shareBtnTapped
{
    NSString * productURLString = [NSString stringWithFormat:@"%@?item_id=%@",[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"product_url"] stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]],[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"id"]];
    //NSLog(@"Product URL=> %@",productURLString);
    [self dynamicLinkForShare:productURLString shareFor:@"general"];
    
    
}


-(void) dynamicLinkForShare:(NSString*)shareURL shareFor:(NSString *)shareFor
{
    NSURL *link = [[NSURL alloc] initWithString:shareURL];
    NSString *dynamicLinksDomainURIPrefix = @"https://fasak.page.link";
    FIRDynamicLinkComponents *linkBuilder = [[FIRDynamicLinkComponents alloc]
                                             initWithLink:link
                                             domainURIPrefix:dynamicLinksDomainURIPrefix];
    linkBuilder.iOSParameters = [[FIRDynamicLinkIOSParameters alloc]
                                 initWithBundleID:@"fasak.com"];
    linkBuilder.androidParameters = [[FIRDynamicLinkAndroidParameters alloc]
                                     initWithPackageName:@"fasak.com"];
    linkBuilder.iOSParameters.customScheme = @"fasak.com";
    linkBuilder.iOSParameters.appStoreID = @"6477285473";
    //  linkBuilder.iOSParameters.fallbackURL = link;
    //NSLog(@"The long URL is: %@", linkBuilder.url);
    linkBuilder.socialMetaTagParameters = [[FIRDynamicLinkSocialMetaTagParameters alloc] init];
    linkBuilder.socialMetaTagParameters.title = [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"item_title"];
    //modified-AR
    //    linkBuilder.socialMetaTagParameters.descriptionText = [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"item_description"];
    NSString * itemDescribtionStr =  [NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"item_description"]];
    if ([itemDescribtionStr containsString:@"</p>"]) {
        NSMutableAttributedString *attributedString = [[NSMutableAttributedString alloc]
                                                       initWithData: [itemDescribtionStr dataUsingEncoding:NSUnicodeStringEncoding]
                                                       options: @{ NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType }
                                                       documentAttributes: nil
                                                       error: nil
        ];
        //NSLog(@"item des %@ and attr %@",itemDescribtionStr,attributedString);
        linkBuilder.socialMetaTagParameters.descriptionText = attributedString.string;
    }
    else{
        linkBuilder.socialMetaTagParameters.descriptionText = itemDescribtionStr;
    }
    
    
    //modified-AR
    //    linkBuilder.socialMetaTagParameters.imageURL = link;
    NSURL *img_url = [[NSURL alloc] initWithString:[[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"photos"]objectAtIndex:0]objectForKey:@"item_url_main_350"]];
    linkBuilder.socialMetaTagParameters.imageURL = img_url;
    
    //    linkBuilder.dynamicLinkComponentsOptions = [[FIRDynamicLinkComponentsOptions alloc] init];
    //    linkBuilder.dynamicLinkComponentsOptions.pathLength = FIRShortDynamicLinkPathLengthShort;
    
    [linkBuilder shortenWithCompletion:^(NSURL * _Nullable shortURL,
                                         NSArray<NSString * >*  _Nullable warnings,
                                         NSError * _Nullable error) {
        if (error || shortURL == nil) { return; }
        //NSLog(@"The short URL is: %@", shortURL);
        
        if([shareFor isEqualToString:@"general"])
        {
            NSArray * activityItems = @[[NSString stringWithFormat:@"%@",[delegate attributestringtostring:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"item_title"]]],shortURL];
            
            NSArray * applicationActivities = nil;
            NSArray * excludeActivities = @[UIActivityTypeAssignToContact, UIActivityTypeCopyToPasteboard, UIActivityTypePostToWeibo, UIActivityTypePrint, UIActivityTypeMessage];
            
            UIActivityViewController * activityController = [[[UIActivityViewController alloc] initWithActivityItems:activityItems applicationActivities:applicationActivities] autorelease];
            activityController.excludedActivityTypes = excludeActivities;
            [self.view.window.rootViewController presentViewController:activityController animated:YES completion:nil];
            
        }
        else if([shareFor isEqualToString:@"whatsapp"])
        {
            NSString * msg = [NSString stringWithFormat:@"%@ \n %@",[NSString stringWithFormat:@"%@",[delegate attributestringtostring:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"item_title"]]],shortURL];
            NSString * urlWhats = [NSString stringWithFormat:@"whatsapp://send?text=%@",msg];
            NSURL * whatsappURL = [NSURL URLWithString:[urlWhats stringByAddingPercentEscapesUsingEncoding:NSUTF8StringEncoding]];
            
            if ([[UIApplication sharedApplication] canOpenURL: whatsappURL]) {
                //[delegate dynamicLinkForShare:productURLString]
                //    [[UIApplication sharedApplication] openURL:whatsappURL options:@{} completionHandler:nil];
                [[UIApplication sharedApplication] openURL:whatsappURL options:@{} completionHandler:nil];
            } else {
                
                UIAlertController * alert = [UIAlertController
                                             alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                             message:[delegate.languageDict objectForKey:@"whatsapp_installed"]
                                             preferredStyle:UIAlertControllerStyleAlert];
                UIAlertAction* yesButton = [UIAlertAction
                                            actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                            style:UIAlertActionStyleDefault
                                            handler:^(UIAlertAction * action) {
                }];
                [alert addAction:yesButton];
                [self presentViewController:alert animated:YES completion:nil];
                
            }
            
            
        }
        
        else if([shareFor isEqualToString:@"facebook" ])
        {
            
            FBSDKShareLinkContent *content = [[FBSDKShareLinkContent alloc] init];
            content.contentURL = shortURL;
            content.quote = [NSString stringWithFormat:@"%@",[delegate attributestringtostring:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"item_title"]]] ;
            //            FBSDKShareDialog *dialog = [[FIRMessaging messaging] FCMToken];
            FBSDKShareDialog *dialog = [FBSDKShareDialog dialogWithViewController:self withContent:content delegate:nil];
            //            dialog.fromViewController = self;
            //            dialog.shareContent = content;
            dialog.mode = FBSDKShareDialogModeShareSheet;
            [dialog show];
            NSString * urlWhats = [NSString stringWithFormat:@"fbapi:/"];
            NSURL * twitterURL = [NSURL URLWithString:[urlWhats stringByAddingPercentEscapesUsingEncoding:NSUTF8StringEncoding]];
            if ([[UIApplication sharedApplication] canOpenURL: twitterURL]) {
                //                [[UIApplication sharedApplication] openURL:twitterURL options:@{} completionHandler:nil];
            } else {
                
                UIAlertController * alert = [UIAlertController
                                             alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                             message:[delegate.languageDict objectForKey:@"fb_installed"]
                                             preferredStyle:UIAlertControllerStyleAlert];
                UIAlertAction* yesButton = [UIAlertAction
                                            actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                            style:UIAlertActionStyleDefault
                                            handler:^(UIAlertAction * action) {
                }];
                [alert addAction:yesButton];
                [self presentViewController:alert animated:YES completion:nil];
                
            }
        }
        else if([shareFor isEqualToString:@"twitter"])
        {
            NSString * msg = [NSString stringWithFormat:@"%@ \n %@",[NSString stringWithFormat:@"%@",[delegate attributestringtostring:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"item_title"]]],shortURL];
            NSString * urlWhats = [NSString stringWithFormat:@"twitter://post?message=%@",msg];
            NSURL * twitterURL = [NSURL URLWithString:[urlWhats stringByAddingPercentEscapesUsingEncoding:NSUTF8StringEncoding]];
            if ([[UIApplication sharedApplication] canOpenURL: twitterURL]) {
                [[UIApplication sharedApplication] openURL:twitterURL options:@{} completionHandler:nil];
            } else {
                
                UIAlertController * alert = [UIAlertController
                                             alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                             message:[delegate.languageDict objectForKey:@"twitter_installed"]
                                             preferredStyle:UIAlertControllerStyleAlert];
                UIAlertAction* yesButton = [UIAlertAction
                                            actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                            style:UIAlertActionStyleDefault
                                            handler:^(UIAlertAction * action) {
                }];
                [alert addAction:yesButton];
                [self presentViewController:alert animated:YES completion:nil];
                
            }
        }
    }];
    
}



-(void)facebookShare{
    
    NSString * productURLString = [NSString stringWithFormat:@"%@?item_id=%@",[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"product_url"] stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]],[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"id"]];
    
    [self dynamicLinkForShare:productURLString shareFor:@"facebook"];
    
}

-(void)whatsappShare{
    
    NSString * productURLString = [NSString stringWithFormat:@"%@?item_id=%@",[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"product_url"] stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]],[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"id"]];
    
    [self dynamicLinkForShare:productURLString shareFor:@"whatsapp"];
}

-(void)twitterShare{
    
    NSString * productURLString = [NSString stringWithFormat:@"%@?item_id=%@",[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"product_url"] stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]],[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"id"]];
    
    [self dynamicLinkForShare:productURLString shareFor:@"twitter"];
}

#pragma mark  More button actions

-(void) MoreBtnPopup
{
    if (!morePopUpEnable){
        morePopUpEnable = true;
        MoreViewPopup = [[[UIView alloc] init] autorelease];
        [MoreViewPopup setFrame:CGRectMake(0, -20, delegate.windowWidth, delegate.windowHeight+20)];
        [MoreViewPopup setBackgroundColor:[UIColor colorWithRed:0/255.0f green:0/255.0f blue:0/255.0f alpha:0.7f]];
        //    [UIColor colorWithRed:0/255.0f green:0/255.0f blue:0/255.0f alpha:0.2f]
        
        self.popup = [KOPopupView popupView];
        [self.popup hideAnimated:YES];
        [self.popup.handleView addSubview:MoreViewPopup];
        MoreViewPopup.center = CGPointMake(self.popup.handleView.frame.size.width/2.0,
                                           self.popup.handleView.frame.size.height/2.0);
        
        UIButton * closepopupBtn = [[[UIButton alloc] init] autorelease];
        [closepopupBtn setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight)];
        [closepopupBtn addTarget:self action:@selector(closePopup) forControlEvents:UIControlEventTouchUpInside];
        [MoreViewPopup addSubview:closepopupBtn];
        
        if ([[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]isEqualToString:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"seller_id"]])
        {
            UIButton * soldBtn = [[[UIButton alloc] init] autorelease];
            [soldBtn setFrame:CGRectMake(10, delegate.windowHeight-215, delegate.windowWidth-20, 60)];
            [soldBtn setTitleColor:AppThemeColor forState:UIControlStateNormal];
            [soldBtn setBackgroundColor:chattextcolor];
            if([[NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"item_status"]] isEqualToString:@"onsale"]){
                [soldBtn setTitle:[delegate.languageDict objectForKey:@"mark_as_sold"] forState:UIControlStateNormal];
                [soldBtn addTarget:self action:@selector(markAsSold) forControlEvents:UIControlEventTouchUpInside];
            }else{
                [soldBtn setTitle:[delegate.languageDict objectForKey:@"back_to_sale"] forState:UIControlStateNormal];
                [soldBtn addTarget:self action:@selector(backToSale) forControlEvents:UIControlEventTouchUpInside];
            }
            [soldBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
            [soldBtn.layer setCornerRadius:2];
            [soldBtn.layer setMasksToBounds:YES];
            [MoreViewPopup addSubview:soldBtn];
            
            UIButton * DeleteBtn = [[[UIButton alloc] init] autorelease];
            [DeleteBtn setFrame:CGRectMake(10, delegate.windowHeight-150, delegate.windowWidth-20, 60)];
            [DeleteBtn addTarget:self action:@selector(deleteProduct) forControlEvents:UIControlEventTouchUpInside];
            [DeleteBtn setTitleColor:headercolor forState:UIControlStateNormal];
            [DeleteBtn setBackgroundColor:opwhitecolor];
            [DeleteBtn setTitle:[delegate.languageDict objectForKey:@"delete_product"] forState:UIControlStateNormal];
            [DeleteBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
            [DeleteBtn.layer setCornerRadius:2];
            [DeleteBtn.layer setMasksToBounds:YES];
            [MoreViewPopup addSubview:DeleteBtn];
        }
        else{
            
            UIButton * makeOfferBtn = [UIButton buttonWithType:UIButtonTypeCustom];
            [makeOfferBtn setBackgroundColor:declineColor];
            [makeOfferBtn.layer setBorderColor:AppThemeColor.CGColor];
            [makeOfferBtn setTitle:[delegate.languageDict objectForKey:@"make_an_offer"] forState:UIControlStateNormal];
            makeOfferBtn .titleLabel.lineBreakMode = NSLineBreakByWordWrapping;
            //            makeOfferBtn.titleLabel.textAlignment = UITextAlignmentCenter;
            //            makeOfferBtn.titleLabel.numberOfLines = 2;
            [makeOfferBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
            //            [makeOfferBtn.layer setCornerRadius:2];
            [makeOfferBtn.layer setMasksToBounds:YES];
            //        if (is_iPhoneX) {
            //            [makeOfferBtn setFrame:CGRectMake(10, delegate.windowHeight-270, delegate.windowWidth-20, 60)];
            //        }else{
            [makeOfferBtn setFrame:CGRectMake(10, delegate.windowHeight-280, delegate.windowWidth-20, 60)];
            // }
            [makeOfferBtn addTarget:self action:@selector(makeAnOfferPopup) forControlEvents:UIControlEventTouchUpInside];
            [makeOfferBtn setTitleColor:AppThemeColor forState:UIControlStateNormal];
            //NSLog(@"[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]:%@",[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]);
            [self.popup show];
            if ([[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"make_offer"]uppercaseString]isEqualToString:@"0"] && delegate.buynowModuleFlag)
            {
                [MoreViewPopup addSubview:makeOfferBtn];
            }
            else
            {
            }
            
            UIButton * createExchangeBtn = [[[UIButton alloc] init] autorelease];
            [createExchangeBtn setFrame:CGRectMake(10, delegate.windowHeight-215, delegate.windowWidth-20, 60)];
            [createExchangeBtn setTitleColor:headercolor forState:UIControlStateNormal];
            [createExchangeBtn addTarget:self action:@selector(swapButtonTapped) forControlEvents:UIControlEventTouchUpInside];
            [createExchangeBtn setBackgroundColor:opwhitecolor];
            [createExchangeBtn setTitle:[delegate.languageDict objectForKey:@"create_exchange"] forState:UIControlStateNormal];
            [createExchangeBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
            [createExchangeBtn.layer setCornerRadius:2];
            [createExchangeBtn.layer setMasksToBounds:YES];
            
            if ([[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"exchange_buy"]uppercaseString]isEqualToString:@"1"] && delegate.exchangeModuleFlag)
            {
                [MoreViewPopup addSubview:createExchangeBtn];
            }else{
                if ([[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"make_offer"]uppercaseString]isEqualToString:@"0"] && delegate.buynowModuleFlag)
                {
                    [makeOfferBtn setFrame:CGRectMake(10, delegate.windowHeight-215, delegate.windowWidth-20, 60)];
                }
                
            }
            
            reportBtn = [[[UIButton alloc] init] autorelease];
            [reportBtn setFrame:CGRectMake(10, delegate.windowHeight-150, delegate.windowWidth-20, 40)];
            [reportBtn addTarget:self action:@selector(reportThisItem) forControlEvents:UIControlEventTouchUpInside];
            [reportBtn setTitleColor:headercolor forState:UIControlStateNormal];
            [reportBtn setBackgroundColor:opwhitecolor];
            //            [reportBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
            [reportBtn.titleLabel setFont:SmallButtonFont];
            [reportBtn.layer setCornerRadius:2];
            [reportBtn.layer setMasksToBounds:YES];
            
            if ([[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"report"]uppercaseString]isEqualToString:@"YES"])
            {
                [reportBtn setTitle:[delegate.languageDict objectForKey:@"undo_report"] forState:UIControlStateNormal];
            }
            else
            {
                [reportBtn setTitle:[delegate.languageDict objectForKey:@"report_product"] forState:UIControlStateNormal];
            }
            [MoreViewPopup addSubview:reportBtn];
        }
        UIButton * cancelBtn = [[[UIButton alloc] init] autorelease];
        [cancelBtn setFrame:CGRectMake(10, delegate.windowHeight-80, delegate.windowWidth-20, 60)];
        [cancelBtn addTarget:self action:@selector(closePopup) forControlEvents:UIControlEventTouchUpInside];
        [cancelBtn setBackgroundColor:AppThemeColor];
        [cancelBtn setTitle:[delegate.languageDict objectForKey:@"cancel"] forState:UIControlStateNormal];
        [cancelBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
        [cancelBtn.layer setCornerRadius:2];
        [cancelBtn.layer setMasksToBounds:YES];
        [MoreViewPopup addSubview:cancelBtn];
        [self.popup show];
    }
}


-(void)morePopUpNew{
    
    
    
    if (!morePopUpEnable){
        morePopUpEnable = true;
        if ([[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]isEqualToString:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"seller_id"]])
        {
            UIAlertController *actionSheet = [UIAlertController alertControllerWithTitle:nil message:nil preferredStyle:UIAlertControllerStyleActionSheet];
            
            [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"cancel"] style:UIAlertActionStyleCancel handler:^(UIAlertAction *action) {
                morePopUpEnable = false;
                [self dismissViewControllerAnimated:YES completion:^{
                }];
            }]];
            
            if ([[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]isEqualToString:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"seller_id"]])
            {
                //            if([[NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"item_status"]] isEqualToString:@"onsale"]){
                //                [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"mark_as_sold"] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
                //                    [self.view endEditing:YES];
                //                    [self markAsSold];
                //                    morePopUpEnable = false;
                //
                //                }]];
                //
                //            }else{
                //                [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"back_to_sale"] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
                //                    morePopUpEnable = false;
                //                    [self.view endEditing:YES];
                //                    [self backToSale];
                //                }]];
                //            }
                
                [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"delete_product"] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
                    morePopUpEnable = false;
                    [self.view endEditing:YES];
                    [self deleteProduct];
                }]];
            }else{
                if ([[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"make_offer"]uppercaseString]isEqualToString:@"0"] && delegate.buynowModuleFlag)
                {
                    [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"make_an_offer"] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
                        morePopUpEnable = false;
                        [self.view endEditing:YES];
                        [self makeAnOfferPopup];
                    }]];
                }
                
                if ([[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"exchange_buy"]uppercaseString]isEqualToString:@"1"] && delegate.exchangeModuleFlag)
                {
                    
                    [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"create_exchange"] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
                        morePopUpEnable = false;
                        [self.view endEditing:YES];
                        [self swapButtonTapped];
                    }]];
                }
                
                //            if ([[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"report"]uppercaseString]isEqualToString:@"YES"])
                //            {
                //                [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"undo_report"] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
                //                    morePopUpEnable = false;
                //                    [self.view endEditing:YES];
                //                    [self reportThisItem];
                //                }]];
                //
                //            }
                //            else{
                //                [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"report_product"] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
                //                    morePopUpEnable = false;
                //                    [self.view endEditing:YES];
                //                    [self reportThisItem];
                //                }]];
                //            }
                
            }
            
            // Present action sheet.
            [self presentViewController:actionSheet animated:YES completion:nil];
        }
    }
}
- (void)Mapbuttontapped:(UIButton *)sender {
    //mark123
    if([admin_interstial isEqual:@"enable"]){
        Interestialad = YES;
        [self loadAdMobIntersBannerAd];
    }else{
        Interestialad = NO;
        [self.popup setHidden:YES];
            double latitude = self.latitude;  // Change to your desired latitude
            double longitude = self.longitude;  // Change to your desired longitude
            NSLog(@"ExtractedLatitude: %f", self.latitude);
            NSLog(@"Extractedlongitude: %f", self.longitude);
        
            // Google Maps URL scheme
            NSString *googleMapsUrlString = [NSString stringWithFormat:@"comgooglemaps://?q=%f,%f", latitude, longitude];
            NSURL *googleMapsUrl = [NSURL URLWithString:googleMapsUrlString];
        
            if ([[UIApplication sharedApplication] canOpenURL:googleMapsUrl]) {
                // Google Maps is installed
                [[UIApplication sharedApplication] openURL:googleMapsUrl options:@{} completionHandler:nil];
            } else {
                // If Google Maps isn't installed, open in Safari
                NSString *safariUrlString = [NSString stringWithFormat:@"https://maps.google.com/?q=%f,%f", latitude, longitude];
                NSURL *safariUrl = [NSURL URLWithString:safariUrlString];
        
                [[UIApplication sharedApplication] openURL:safariUrl options:@{} completionHandler:nil];
            }
    }
   
    
   
}
-(void)closePopup{
    morePopUpEnable = false;
    [self.popup hideAnimated:TRUE];
}

-(void) ShowMorePopup{
    [self.popup show];
}
#pragma mark Attribute string size calculation

- (CGFloat)heightForAttributedString:(NSAttributedString *)text maxWidth:(CGFloat)maxWidth {
    if ([text isKindOfClass:[NSString class]] && !text.length) {
        // no text means no height
        return 0;
    }
    NSStringDrawingOptions options = NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading;
    CGSize size = [text boundingRectWithSize:CGSizeMake(maxWidth, 10000) options:options context:nil].size;
    
    CGFloat height = size.height + 1; // add 1 point as padding
    
    //NSLog(@"%f",height);
    if(height<30)
    {
        height = 30;
    }else{
        height += 30;
    }
    return height;
}

#pragma mark - Item Detail Page Design

-(void) settingSubViewsToMainView
{
    
    [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
    [mainPageScrollView.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];
    
    //Image Displaying Part
    {
        itemImageScrollView = [[UIScrollView alloc]init];
        [itemImageScrollView setBackgroundColor:[UIColor clearColor]];
        [itemImageScrollView setPagingEnabled:YES];
        [itemImageScrollView setDelegate:self];
        [itemImageScrollView setTag:1212];
        [mainPageScrollView addSubview:itemImageScrollView];
        
        float maxHeight = 0;
        for (int i=0; i<[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"photos"]count];i++)
        {
            UIImageView * itemImageView = [[[UIImageView alloc]init]autorelease];
            [itemImageView setBackgroundColor:whitecolor];
            [itemImageView setContentMode:UIViewContentModeScaleAspectFill];
            itemImageView.layer.masksToBounds=YES;
            [itemImageView setFrame:CGRectMake((i*delegate.windowWidth),0,delegate.windowWidth,itemimageHeight)];
            [itemImageView setBackgroundColor:whitecolor];
            [itemImageView setTag:1000+i];
            [itemImageView setUserInteractionEnabled:YES];
            UITapGestureRecognizer *imagegesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(imagegesterAction:)];
            [itemImageView addGestureRecognizer:imagegesture];
            
            if (i==0)
            {
                [itemImageView sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"photos"]objectAtIndex:i] objectForKey:@"item_url_main_350"]]]completed:^(UIImage *image, NSError *error, SDImageCacheType cacheType, NSURL *imageURL)
                 {
                    pagenumber = i;
                }];
            }
            else
            {
                [itemImageView sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"photos"]objectAtIndex:i] objectForKey:@"item_url_main_350"]]]];
            }
            itemImageView.frame = CGRectMake(delegate.windowWidth*i,0,delegate.windowWidth,itemimageHeight);
            maxHeight = itemimageHeight;
            [itemImageScrollView addSubview:itemImageView];
        }
        [itemImageScrollView setFrame:CGRectMake(0,0,delegate.windowWidth,itemimageHeight)];
        [itemImageScrollView setContentSize:CGSizeMake([[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"photos"]count]*delegate.windowWidth,0)];
        
        UIImageView * transparent_img = [[[UIImageView alloc] init] autorelease];
        [transparent_img setImage:[UIImage imageNamed:@"transbg.png"]];
        [transparent_img setFrame:CGRectMake(0,maxHeight-60,delegate.windowWidth,60)];
        [mainPageScrollView addSubview:transparent_img];
        
        UIView * countView = [[UIView alloc] init];
        countView.frame = CGRectMake(12, itemimageHeight-70, 70, 30);
        countView.backgroundColor = LightBlackBGcolor;
        countView.layer.cornerRadius = 15.0f;
        countView.clipsToBounds = true;
        
        UIImageView * countIcon = [[UIImageView alloc] initWithFrame:CGRectMake(10, 7.5, 15, 15)];
        countIcon.image = [UIImage imageNamed:@"photo_count.png"];
        countIcon.contentMode = UIViewContentModeScaleAspectFit;
        [countView addSubview:countIcon];
        
        galleryCountLbl = [[UILabel alloc] initWithFrame:CGRectMake(35, 0, 40, 30)];
        galleryCountLbl.text = [NSString stringWithFormat:@"1/%lu",[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"photos"]count]];
        [galleryCountLbl setTextColor:[UIColor whiteColor]];
        [galleryCountLbl setTextAlignment:NSTextAlignmentLeft];
        [galleryCountLbl setFont:[UIFont fontWithName:appFontRegular size:18]];
        [countView addSubview:galleryCountLbl];
        if ([[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"photos"]count]!=1){
            [mainPageScrollView addSubview:countView];
        }
        
        
        UIView * youtubeView = [[UIView alloc]init];
        
        [youtubeView setFrame:CGRectMake(delegate.windowWidth-150,10,150,60)];
        
        youtubeView.backgroundColor = clearcolor;
        
        UIImageView * videoIcon = [[[UIImageView alloc] init] autorelease];
        [videoIcon setImage:[UIImage imageNamed:@"youtube_play1.png"]];
        [videoIcon setFrame:CGRectMake(10,15,30,30)];
        [youtubeView addSubview:videoIcon];
        
        UILabel * playVideoLbl = [[[UILabel alloc]init]autorelease];
        [playVideoLbl setText:[delegate.languageDict valueForKey:@"play_video"]];
        [playVideoLbl setTextColor:[UIColor whiteColor]];
        [playVideoLbl setTextAlignment:NSTextAlignmentLeft];
        [playVideoLbl setFont:[UIFont fontWithName:appFontRegular size:18]];
        [playVideoLbl setFrame:CGRectMake(50,10,150,40)];
        [youtubeView addSubview:playVideoLbl];
        
        UIButton * youtubeBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        [youtubeBtn setBackgroundColor:clearcolor];
        
        [youtubeBtn setFrame:CGRectMake(delegate.windowWidth-150,10,150,60)];
        [youtubeBtn addTarget:self action:@selector(playYoutubeVideo) forControlEvents:UIControlEventTouchUpInside];
        NSString * youtube_link = [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"youtube_link"];
        
        if (![youtube_link isEqualToString:@""] && ![youtube_link isEqualToString:@"Json Error"]) {
            [mainPageScrollView addSubview:youtubeView];
            //            [youtubeView setBackgroundColor:whitecolor];
            [mainPageScrollView addSubview:youtubeBtn];
        }
    }
    //Item name and Price Displaying View
    {
        //newadd
        
        ItemTitleView = [[[UIView alloc]init]autorelease];
        [ItemTitleView setBackgroundColor:[UIColor whiteColor]];
        ItemTitleView.layer.masksToBounds=YES;
        [mainPageScrollView addSubview:ItemTitleView];
        
        
        NSArray * currency =[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"currency_code"] componentsSeparatedByString:@"-"];
        NSString * currencyformat = [NSString stringWithFormat:@"%@ ",[currency objectAtIndex:0]];
        
        UILabel * itemPriceLabel = [[[UILabel alloc]init]autorelease];
        [itemPriceLabel setFont:[UIFont fontWithName:appFontBold size:20]];
        [itemPriceLabel setTextColor:headercolor];
        
        if ([[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"price"]floatValue]!=0)
        {
            [itemPriceLabel setText:[NSString stringWithFormat:@"%@%@",currencyformat,[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"price"]]];
            
            BOOL formatFlag;
            formatFlag = false;
            NSString *price = [NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"price"]];
            NSUInteger characterCount = [price length];
            NSNumberFormatter *formatter = [[NSNumberFormatter new] autorelease];
            [formatter setNumberStyle:NSNumberFormatterDecimalStyle];
            // this line is important!
            
            //   [itemPriceLabel setText:[NSString stringWithFormat:@"%@%@",currencyformat,[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"price"]]];
            
            
            NSMutableString *formatted = [NSMutableString stringWithString:price];;
            if(characterCount>3){
                formatFlag = true;
                //                              formatted = [formatter stringFromNumber:[NSNumber numberWithInteger:[price doubleValue]]];
                //                              if(characterCount==10){
                //                                  formatted = [formatted stringByReplacingCharactersInRange:NSMakeRange(1,1) withString:@""];
                //                              }
                //                              if(characterCount==11){
                //                                  formatted = [formatted stringByReplacingCharactersInRange:NSMakeRange(2,1) withString:@""];
                //                              }
                //                              if(characterCount==12){
                //                                  formatted = [formatted stringByReplacingCharactersInRange:NSMakeRange(1,1) withString:@""];
                //                                  formatted = [formatted stringByReplacingCharactersInRange:NSMakeRange(3,1) withString:@""];
                //
                //                              }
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
                
                
                [itemPriceLabel setText:[NSString stringWithFormat:@"%@%@",currencyformat,[delegate currency_separation:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"price"] :@"editing"]]];
                
                //    [itemPriceLabel setText:[NSString stringWithFormat:@"%@%@",currencyformat,formatted]];
                
            }
        }
        else
        {
            [itemPriceLabel setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"giving_away"]]];
            [itemPriceLabel setTextColor:JoysaleColor];
            
        }
        [itemPriceLabel setBackgroundColor:[UIColor clearColor]];
        [itemPriceLabel setFrame:CGRectMake(10,10,delegate.windowWidth-20,25)];
        [ItemTitleView addSubview:itemPriceLabel];
        
        //        ItemTitleView = [[[UIView alloc]init]autorelease];
        //        [ItemTitleView setBackgroundColor:[UIColor whiteColor]];
        //        ItemTitleView.layer.masksToBounds=YES;
        //        [mainPageScrollView addSubview:ItemTitleView];
        
        NSString * ItemTitleStr = [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"item_title"];
        
        
        NSAttributedString *tittleattributedString = [[NSAttributedString alloc]
                                                      initWithData: [ItemTitleStr dataUsingEncoding:NSUnicodeStringEncoding]
                                                      options: @{ NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType }
                                                      documentAttributes: nil
                                                      error: nil
        ];
        
        
        UILabel * ItemTitleLabel = [[[UILabel alloc]init]autorelease];
        [ItemTitleLabel setNumberOfLines:0];
        [ItemTitleLabel setBackgroundColor:clearcolor];
        [ItemTitleLabel setAttributedText:tittleattributedString];
        [ItemTitleLabel setTextColor:headercolor];
        //        [ItemTitleLabel setFont:[UIFont fontWithName:appFontRegular size:23]];
        [ItemTitleLabel setBackgroundColor:[UIColor clearColor]];
        [ItemTitleLabel setFont:[UIFont fontWithName:appFontBold size:20]];
        
        CGSize itemnameSuggestionSize = [delegate.sizeMakeClass lableSuggetionSize:ItemTitleStr font:[UIFont fontWithName:appFontRegular size:23] lableWidth:delegate.windowWidth-80 lableHeight:FLT_MAX];
        //        [ItemTitleLabel setFrame:CGRectMake(10,itemPriceLabel.frame.size.height+itemPriceLabel.frame.origin.y+10,delegate.windowWidth-80,itemnameSuggestionSize.height)];
        [ItemTitleView addSubview:ItemTitleLabel];
        
        [ItemTitleLabel setFrame:CGRectMake(10,10,delegate.windowWidth-120,itemnameSuggestionSize.height)];
        
        [itemPriceLabel setFrame:CGRectMake(10,ItemTitleLabel.frame.size.height+ItemTitleLabel.frame.origin.y,delegate.windowWidth-20,25)];
        
        
        UILabel * productType = [[[UILabel alloc] init] autorelease];
        [productType setFont:[UIFont fontWithName:appFontRegular size:14]];
        [productType setTextColor:whitecolor];
        [productType setTextAlignment:NSTextAlignmentCenter];
        productType.layer.cornerRadius=2;
        productType.layer.masksToBounds=YES;
        productType.numberOfLines=2;
        
        if([[NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"item_status"]] isEqualToString:@"onsale"]){
            if(![[NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex] objectForKey:@"promotion_type"]] isEqualToString:@"Normal"]&&delegate.promotionModuleFlag){
                insightPromotion = TRUE;
                [productType setText:[NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"promotion_type"]]];
                if([[NSString stringWithFormat:@"\n%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"promotion_type"]] isEqualToString:@"\nUrgent"]){
                    [productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"urgent"]]];
                    [productType setBackgroundColor:redcolor];
                }else if([[NSString stringWithFormat:@"\n%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"promotion_type"]] isEqualToString:@"\nAd"]){
                    
                    [productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"ad"]]];
                    [productType setBackgroundColor:NameColor];
                }
            }else{
                insightPromotion = FALSE;
                
                [productType setText:@""];
                [productType setBackgroundColor:clearcolor];
            }
        }
        else if([[NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"item_status"]] isEqualToString:@"Expired"]){
            insightPromotion = TRUE;
            [productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"expired"]]];
            
            [productType setBackgroundColor:[UIColor blackColor]];
            
        }
        
        else if([[NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"item_status"]] isEqualToString:@"sold"]){
            insightPromotion = TRUE;
            [productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"sold"]]];
            [productType setBackgroundColor:soldOutColor];
        }
        
        
        [productType setFrame:CGRectMake(delegate.windowWidth-(productType.intrinsicContentSize.width+20), -2, productType.intrinsicContentSize.width+20, 22)];
        //        [ItemTitleLabel setFrame:CGRectMake(10,itemPriceLabel.frame.size.height+itemPriceLabel.frame.origin.y+10,delegate.windowWidth-productType.intrinsicContentSize.width-30,itemnameSuggestionSize.height)];
        
        [ItemTitleView addSubview:productType];
        
        
        //posted time label
        //        double unixTimeStamp =[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"posted_time"] doubleValue];
        //        NSTimeInterval timeInterval=unixTimeStamp;
        //        NSDate *date = [NSDate dateWithTimeIntervalSince1970:timeInterval];
        //        NSString *dateString=[dateFormatter1 stringFromDate:date];
        
        itemTimeDetailsLabel = [[[UILabel alloc]init]autorelease];
        //        [itemTimeDetailsLabel setText:[NSDate dateDiff:dateString]];
        [itemTimeDetailsLabel setText:[NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"posted_time"]]];
        [itemTimeDetailsLabel setTextColor:headercolor];
        [itemTimeDetailsLabel setTextAlignment:NSTextAlignmentLeft];
        [itemTimeDetailsLabel setFont:[UIFont fontWithName:appFontRegular size:15]];
        
        
        if([[NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex] objectForKey:@"promotion_type"]] isEqualToString:@"Normal"]){
            if([[NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"item_status"]] isEqualToString:@"Expired"] || [[NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"item_status"]] isEqualToString:@"sold"] || !(itemEnable)){
                
                [productType setFrame:CGRectMake(delegate.windowWidth-(productType.intrinsicContentSize.width+50), -2, productType.intrinsicContentSize.width+50, 30)];
                [itemTimeDetailsLabel setFrame:CGRectMake(productType.frame.origin.x,productType.frame.size.height+productType.frame.origin.y+5,190,25)];
                
                if(([[NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"item_status"]] isEqualToString:@"sold"]) || !(itemEnable)){
                    [itemTimeDetailsLabel setFrame:CGRectMake(delegate.windowWidth-90,productType.frame.size.height+productType.frame.origin.y+5,190,25)];
                    
                    [productType setFrame:CGRectMake(itemTimeDetailsLabel.frame.origin.x, -2, productType.intrinsicContentSize.width+20, 30)];
                }
            }
            else {
                
                [itemTimeDetailsLabel setFrame:CGRectMake(delegate.windowWidth-110,productType.frame.size.height+productType.frame.origin.y+5,190,25)];
            }
        }
        else {
            [itemTimeDetailsLabel setFrame:CGRectMake(productType.frame.origin.x,productType.frame.size.height+productType.frame.origin.y+5,190,25)];
        }
        
        
        
        
        [ItemTitleView addSubview:itemTimeDetailsLabel];
        
        UILabel * productconditionlbl = [[[UILabel alloc] init] autorelease];
        [productconditionlbl setFont:[UIFont fontWithName:appFontRegular size:17]];
        [productconditionlbl setTextColor:whitecolor];
        [productconditionlbl setBackgroundColor:[UIColor colorWithRed:69.0/255.0 green:78.0/255.0 blue:85.0/255.0 alpha:1.0]];
        [productconditionlbl setTextAlignment:NSTextAlignmentCenter];
        productconditionlbl.layer.cornerRadius=3;
        productconditionlbl.layer.masksToBounds=YES;
        productconditionlbl.numberOfLines=2;
        [productconditionlbl setText:[NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"item_condition"]]];
        
        if ([[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"item_condition"]length]!=0 && ![[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"item_condition"] isEqualToString:@"0"])
        {
            [productconditionlbl setFrame:CGRectMake(10, itemPriceLabel.frame.size.height+itemPriceLabel.frame.origin.y+10, productconditionlbl.intrinsicContentSize.width+25, 30)];
        }
        else
        {
            [productconditionlbl setFrame:CGRectMake(10, itemPriceLabel.frame.size.height+itemPriceLabel.frame.origin.y,0,0)];
        }
        [ItemTitleView addSubview:productconditionlbl];
        
        
        UIView * socialView = [[UIView alloc] initWithFrame:CGRectMake(0, productconditionlbl.frame.size.height+productconditionlbl.frame.origin.y+5, delegate.windowWidth, 50)];
        [socialView setBackgroundColor:whitecolor];
        
        UIButton * facebookBtn = [[[UIButton alloc] init] autorelease];
        [facebookBtn setFrame:CGRectMake(10, 3, 44, 44)];
        [facebookBtn setContentEdgeInsets:UIEdgeInsetsMake(2, 2, 2, 2)];
        [facebookBtn setImage:[UIImage imageNamed:@"social_facebook.png"] forState:UIControlStateNormal];
        [facebookBtn addTarget:self action:@selector(facebookShare) forControlEvents:UIControlEventTouchUpInside];
        [socialView addSubview:facebookBtn];
        
        UIButton * twitterBtn = [[[UIButton alloc] init] autorelease];
        [twitterBtn setFrame:CGRectMake(facebookBtn.frame.origin.x+55, 3, 44, 44)];
        [twitterBtn setContentEdgeInsets:UIEdgeInsetsMake(2, 2, 2, 2)];
        [twitterBtn setImage:[UIImage imageNamed:@"social_twitter.png"] forState:UIControlStateNormal];
        [twitterBtn addTarget:self action:@selector(twitterShare) forControlEvents:UIControlEventTouchUpInside];
        [socialView addSubview:twitterBtn];
        
        UIButton * whatsappBtn = [[[UIButton alloc] init] autorelease];
        [whatsappBtn setFrame:CGRectMake(twitterBtn.frame.origin.x+55, 3, 44, 44)];
        [whatsappBtn setContentEdgeInsets:UIEdgeInsetsMake(2, 2, 2, 2)];
        [whatsappBtn setImage:[UIImage imageNamed:@"social_whatsapp.png"] forState:UIControlStateNormal];
        [whatsappBtn addTarget:self action:@selector(whatsappShare) forControlEvents:UIControlEventTouchUpInside];
        [socialView addSubview:whatsappBtn];
        
        UIButton * moreBtn = [[[UIButton alloc] init] autorelease];
        [moreBtn setFrame:CGRectMake(whatsappBtn.frame.origin.x+55, 3, 44, 44)];
        [moreBtn setContentEdgeInsets:UIEdgeInsetsMake(2, 2, 2, 2)];
        [moreBtn setImage:[UIImage imageNamed:@"social_more.png"] forState:UIControlStateNormal];
        [moreBtn addTarget:self action:@selector(shareBtnTapped) forControlEvents:UIControlEventTouchUpInside];
        [socialView addSubview:moreBtn];
        
        [ItemTitleView addSubview:socialView];
        
        UIView * socialViewSeparator = [[[UIView alloc]init]autorelease];
        [socialViewSeparator setFrame:CGRectMake(0,socialView.frame.size.height+socialView.frame.origin.y+10,delegate.windowWidth,5)];
        [socialViewSeparator setBackgroundColor:lineviewColor];
        [ItemTitleView addSubview:socialViewSeparator];
        
        if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
            [itemTimeDetailsLabel setFrame:CGRectMake(10,ItemTitleLabel.frame.size.height+ItemTitleLabel.frame.origin.y+5,190,25)];
            [itemTimeDetailsLabel setTextAlignment:NSTextAlignmentLeft];
            CGFloat socialViewWidth = moreBtn.frame.origin.x+55;
            [socialView setFrame:CGRectMake(delegate.windowWidth-socialViewWidth, productconditionlbl.frame.size.height+productconditionlbl.frame.origin.y+5, socialViewWidth, 50)];
        }
        
        if (delegate.adsencesflagforitemdetails == 1) {
            bannerMainView = [[[UIView alloc] init] autorelease];
            [bannerMainView setBackgroundColor:[UIColor whiteColor]];
//            [mainPageScrollView addSubview:bannerMainView];
            [bannerMainView setHidden:NO];
            [bannerMainView setFrame:CGRectMake(0,socialViewSeparator.frame.size.height+socialViewSeparator.frame.origin.y,delegate.windowWidth,0)];
            CGFloat width = delegate.windowWidth-20;
            
            [bannerView2 setFrame:CGRectMake(10, 0, width, 280)];
//            [bannerMainView addSubview:bannerView2];
        }else{
            [bannerMainView setFrame:CGRectMake(0,socialViewSeparator.frame.size.height+socialViewSeparator.frame.origin.y,delegate.windowWidth,0)];
            CGFloat width = delegate.windowWidth-20;
            
            
            [bannerView2 setFrame:CGRectMake(10, 0, width, 0)];
//            [bannerMainView addSubview:bannerView2];
        }

        
        
        
        /*
        if(delegate.addSenseFlag){
            //Banner view
            
            bannerMainView = [[[UIView alloc] init] autorelease];
            [bannerMainView setBackgroundColor:[UIColor whiteColor]];
            [mainPageScrollView addSubview:bannerMainView];
            [bannerMainView setHidden:NO];
            
         
            if([admin_interstial isEqual:@"enable"]){
                [bannerMainView setFrame:CGRectMake(0,socialViewSeparator.frame.size.height+socialViewSeparator.frame.origin.y,delegate.windowWidth,280)];
                CGFloat width = delegate.windowWidth-20;
                
                
                [bannerView2 setFrame:CGRectMake(10, 0, width, 280)];
                [bannerMainView addSubview:bannerView2];
            }else{
                [bannerMainView setFrame:CGRectMake(0,socialViewSeparator.frame.size.height+socialViewSeparator.frame.origin.y,delegate.windowWidth,0)];
                CGFloat width = delegate.windowWidth-20;
                
                
                [bannerView2 setFrame:CGRectMake(10, 0, width, 0)];
                [bannerMainView addSubview:bannerView2];
                
            }
        }
        else{
            [bannerMainView setFrame:CGRectMake(0,socialViewSeparator.frame.size.height+socialViewSeparator.frame.origin.y+5,delegate.windowWidth,0)];
        }
        */
        
//        [ItemTitleView addSubview:bannerMainView];
        
       
        
        
        //location view
        
        locationView = [[[UIView alloc]init] autorelease];
        [locationView setBackgroundColor:[UIColor clearColor]];
        
        
        
        UILabel * headerLbl = [[[UILabel alloc]init]autorelease];
        [headerLbl setText:@"Location"];
        [headerLbl setTextColor: headercolor];
        headerLbl.numberOfLines = 0;
        [headerLbl setFont:[UIFont fontWithName:appFontBold size:18]];
        [headerLbl setFrame:CGRectMake(10 ,0, 100, 30)];
        [locationView addSubview:headerLbl];
        
        
        
        // Create the UIButton instance
        UIButton *actionButton = [[[UIButton alloc] init] autorelease];
        
        // Set the button's title
        [actionButton setTitle:@"View on Map" forState:UIControlStateNormal];
        
        // Set the title color for the normal state
        [actionButton setTitleColor:mapcolor forState:UIControlStateNormal];
        
        // Set the button's font and size
        [actionButton.titleLabel setFont:[UIFont fontWithName:appFontBold size:13]];
        
        // Set the button's frame (x, y, width, height)
        [actionButton setFrame:CGRectMake(90, 5, 100, 20)]; // Example frame below the label
        
        actionButton.layer.cornerRadius = 5; // Set corner radius to 10
        
        // To ensure that the button clips to its rounded corners
        actionButton.layer.masksToBounds = YES;
        // Set a background color (optional)
        [actionButton setBackgroundColor:declineColor];
        
        // Add an action for the "touch up inside" event (when the user taps the button)
        [actionButton addTarget:self action:@selector(Mapbuttontapped:) forControlEvents:UIControlEventTouchUpInside];
        
        
        
        
        // Add the button to the parent view (locationView in this case)
        [locationView addSubview:actionButton];
        
        if([admin_viewmap isEqual:@"enable"]){
            
            actionButton.hidden  = NO;
            
        }else{
            actionButton.hidden  = YES;
        }
        
        //        NSLog(@"admin_viewmap123:%@",admin_viewmap);
        //        NSLog(@"admin_viewmap123:%@",admin_interstial);
        self.latitude = [[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex] objectForKey:@"latitude"] doubleValue];
        self.longitude = [[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex] objectForKey:@"longitude"] doubleValue];
        
        CLGeocoder *ceo = [[[CLGeocoder alloc]init] autorelease];
        CLLocation *loc = [[CLLocation alloc]initWithLatitude:[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"latitude"]doubleValue] longitude:[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"longitude"]doubleValue]];
        [ceo reverseGeocodeLocation: loc completionHandler:
         ^(NSArray *placemarks, NSError *error) {
            CLPlacemark *placemark = [placemarks objectAtIndex:0];
            //String to hold address
            //NSString *locatedAt = [[placemark.addressDictionary valueForKey:@"FormattedAddressLines"] componentsJoinedByString:@", "];
            NSString *locatedAt = [[placemark.addressDictionary valueForKey:@"FormattedAddressLines"] componentsJoinedByString:@","];
            [locationnameArray removeAllObjects];
            [locationnameArray addObject:[NSString stringWithFormat:@"%@",locatedAt]];
        }];
        
        
        UIImageView * locIconImageView = [[[UIImageView alloc]init] autorelease];
        [locIconImageView setImage:[UIImage imageNamed:@"location1.png"]];
        [locIconImageView setContentMode:UIViewContentModeScaleAspectFill];
        [locIconImageView setFrame:CGRectMake(10,headerLbl.frame.size.height+headerLbl.frame.origin.y+10,20,20)];
        [locationView addSubview:locIconImageView];
        
        UILabel * itemLocationLabel = [[[UILabel alloc]init]autorelease];
        [itemLocationLabel setBackgroundColor:[UIColor whiteColor]];
        [itemLocationLabel setTextColor:headercolor];
        //        itemLocationLabel.editable = NO;
        //        itemLocationLabel.scrollEnabled = NO;
        [itemLocationLabel setNumberOfLines:0];
        [itemLocationLabel setLineBreakMode:NSLineBreakByWordWrapping];
        [itemLocationLabel setFont:[UIFont fontWithName:appFontRegular size:15]];
        NSString *show_location = [NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"show_location"]];
        //                [itemLocationLabel setText:[NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"show_location"]]]; //Sathish
        
        /* // Sathish The show_location is same as location keyword's value
         NSString *show_location = [NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"location"]];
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
         show_location = [NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"show_location"]];
         }
         }
         }
         */
        [itemLocationLabel setText:show_location];
        [itemLocationLabel setTextAlignment:NSTextAlignmentLeft];
        
        //        CGSize locationSuggestionSize = [delegate.sizeMakeClass lableSuggetionSize:[NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"show_location"]] font:[UIFont fontWithName:appFontRegular size:15] lableWidth:delegate.windowWidth-60 lableHeight:FLT_MAX]; //Sathish
        
        CGSize locationSuggestionSize = [delegate.sizeMakeClass lableSuggetionSize:[NSString stringWithFormat:@"%@",show_location] font:[UIFont fontWithName:appFontRegular size:15] lableWidth:delegate.windowWidth-60 lableHeight:FLT_MAX];
        
        [itemLocationLabel setFrame:CGRectMake(35,headerLbl.frame.size.height+headerLbl.frame.origin.y+10,delegate.windowWidth-60,locationSuggestionSize.height+5)];
        [itemLocationLabel setBackgroundColor:clearcolor];
        [locationView addSubview:itemLocationLabel];
        
        
        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [locIconImageView setFrame:CGRectMake(delegate.windowWidth-35,10,20,20)];
            [itemLocationLabel setTextAlignment:NSTextAlignmentRight];
            [itemLocationLabel setFrame:CGRectMake(10,5,delegate.windowWidth-50,35)];
            
        }
        
        //        float mapHeight = 150;
        //                UIImageView * locationImageView = [[[UIImageView alloc]init]autorelease];
        //                [locationImageView setFrame:CGRectMake(0,45,delegate.windowWidth,0)];
        //        [locationImageView setFrame:CGRectMake(0,45,delegate.windowWidth,mapHeight)];
        //        [locationandUserView addSubview:locationImageView];
        //        [locationImageView sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@%f,%f&zoom=15&size=%.0fx%.0f&key=%@&sensor=false.jpg",mapURL,[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"latitude"]doubleValue],[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"longitude"]doubleValue],delegate.windowWidth,mapHeight,GOOGLE_API_KEY]]];
        //                [locationImageView setContentMode:UIViewContentModeScaleAspectFill];
        //                locationImageView.layer.masksToBounds=YES;
        
        [locationView setFrame:CGRectMake(0, bannerMainView.frame.size.height+bannerMainView.frame.origin.y+10, delegate.windowWidth, itemLocationLabel.frame.size.height+itemLocationLabel.frame.origin.y+10)];
        [ItemTitleView addSubview:locationView];
        
        {
            if(delegate.addSenseFlag){
                //Banner view
                bannerMainView = [[[UIView alloc] init] autorelease];
                [bannerMainView setBackgroundColor:[UIColor whiteColor]];
//                [mainPageScrollView addSubview:bannerMainView];
                [bannerMainView setHidden:NO];
                
                //        if (is_iPhoneX){
                //            [bannerMainView setFrame:CGRectMake(0, delegate.windowHeight - 225, delegate.windowWidth, 50)];
                //        }else{
                //            [bannerMainView setFrame:CGRectMake(0,itemDescribtionView.frame.size.height+itemDescribtionView.frame.origin.y,delegate.windowWidth,50)];
                //        }
                //        [self.view addSubview:bannerMainView];
                [bannerMainView setFrame:CGRectMake(0,locationView.frame.size.height+locationView.frame.origin.y,delegate.windowWidth,0)];
                CGFloat width = delegate.windowWidth-20;
                //                        bannerView1 = [[GADBannerView alloc]initWithFrame:CGRectMake(10, 0, width, 50)];
                //                        NSString *admob = delegate.mobileAdID;
                //                        //NSLog(@"valuesssadmob:%@",admob);
                //                        self.bannerView1.adUnitID = admob;//adsenseKey;
                //                        bannerView1.rootViewController = self;
                //                        self.bannerView1.delegate = self;
                //                        [bannerMainView addSubview:bannerView1];
                //                        [bannerView1 loadRequest:[GADRequest request]];
                
                [bannerView1 setFrame:CGRectMake(10, 0, width, 50)];
//                [bannerMainView addSubview:bannerView1];
                
            }
            else{
                bannerMainView = [[[UIView alloc] init] autorelease];
                [bannerMainView setBackgroundColor:[UIColor whiteColor]];
//                [mainPageScrollView addSubview:bannerMainView];
                [bannerMainView setHidden:NO];
                
                [bannerMainView setFrame:CGRectMake(0,locationView.frame.size.height+locationView.frame.origin.y+5,delegate.windowWidth,0)];
                CGFloat width = delegate.windowWidth-20;
                //                        bannerView1 = [[GADBannerView alloc]initWithFrame:CGRectMake(10, 0, width, 0)];
                //                        NSString *admob = delegate.mobileAdID;
                //                        //NSLog(@"valuesssadmob:%@",admob);
                //                        self.bannerView1.adUnitID = admob;//adsenseKey;
                //                        bannerView1.rootViewController = self;
                //                        self.bannerView1.delegate = self;
                //                        [bannerMainView addSubview:bannerView1];
                //                        [bannerView1 loadRequest:[GADRequest request]];
                
                [bannerView1 setFrame:CGRectMake(10, 0, width, 0)];
//                [bannerMainView addSubview:bannerView1];
                
                
            }
//            [ItemTitleView addSubview:bannerMainView];
            [self stopLoading];
        }
        
        detailheaderView = [[[UIView alloc]init] autorelease];
        [detailheaderView setBackgroundColor:[UIColor whiteColor]];
        
        NSArray * filterArr = [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"filters"];
        
        if ([filterArr count] != 0) {
            detailheaderView.frame = CGRectMake(0, bannerMainView.frame.size.height+bannerMainView.frame.origin.y+10, delegate.windowWidth,50-30);
        }
        else{
            detailheaderView.frame = CGRectMake(0, bannerMainView.frame.size.height+bannerMainView.frame.origin.y, delegate.windowWidth,0);
        }
        
        
        
        detailLbl = [[[UILabel alloc]init]autorelease];
        [detailLbl setTextColor:headercolor];
        [detailLbl setFont:[UIFont fontWithName:appFontBold size:18]];
        [detailLbl setTextAlignment:NSTextAlignmentLeft];
        [detailLbl setText:[delegate.languageDict valueForKey:@"details"]];
        [detailLbl setFrame:CGRectMake(10, 0, 100, 35)];
        [detailheaderView addSubview:detailLbl];
        [ItemTitleView addSubview:detailheaderView];
        
        if (![[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]isEqualToString:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"seller_id"]])
        {
            reportButton = [[[UIButton alloc] init] autorelease];
            [reportButton setTitle:[delegate.languageDict objectForKey:@"insights"] forState:UIControlStateNormal];
            [reportButton setBackgroundColor:whitecolor];
            [reportButton setTitleColor:JoysaleColor forState:UIControlStateNormal];
            if ([[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"report"]uppercaseString]isEqualToString:@"YES"])
            {
                [reportButton setTitle:[delegate.languageDict objectForKey:@"undo_report"] forState:UIControlStateNormal];
            }
            else{
                [reportButton setTitle:[delegate.languageDict objectForKey:@"report_ad"] forState:UIControlStateNormal];
                
                
            }
            
            
            
            
            
            [reportButton addTarget:self action:@selector(reportThisItem) forControlEvents:UIControlEventTouchUpInside];
            [reportButton.titleLabel setFont:[UIFont fontWithName:appFontBold size:13]];
            [reportButton.layer setCornerRadius:3];
            [reportButton.layer setMasksToBounds:YES];
            
            [reportButton setFrame:CGRectMake(delegate.windowWidth-135,3,122,27)];
            //            [detailheaderView addSubview:reportButton];
        }
        
        UILabel * productIdLbl =[[[UILabel alloc]init]autorelease];
        [productIdLbl setTextColor:headercolor];
        [productIdLbl setFont:[UIFont fontWithName:appFontRegular size:15]];
        [productIdLbl setTextAlignment:NSTextAlignmentLeft];
        [productIdLbl setText:@"Advertisement ID"];
        [productIdLbl setFrame:CGRectMake(10, detailLbl.frame.size.height + detailLbl.frame.origin.y+5, (delegate.windowWidth/2)-20, 0)];
        [detailheaderView addSubview:productIdLbl];
        
        UILabel * productIdVal =[[[UILabel alloc]init]autorelease];
        [productIdVal setTextColor:itemgreencolor];
        [productIdVal setFont:[UIFont fontWithName:appFontRegular size:15]];
        [productIdVal setTextAlignment:NSTextAlignmentLeft];
        [productIdVal setText:[NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex] objectForKey:@"id"]]];
        [productIdVal setFrame:CGRectMake(183, detailLbl.frame.size.height + detailLbl.frame.origin.y+5, (delegate.windowWidth/2)-20, 0)];
        [detailheaderView addSubview:productIdVal];
        
        
        
        NSArray * filterArray = [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"filters"];
        UIView * filterView = [[UIView alloc] init] ;
        filterView.frame = CGRectMake(0, detailheaderView.frame.size.height+detailheaderView.frame.origin.y+10, delegate.windowWidth, ([filterArray count]*40)+45);
        
        if ([filterArray count] != 0) {
            filterView.backgroundColor = whitecolor;
            [ItemTitleView addSubview:filterView];
            int topPadding = 0;
            for (int i = 0; i < filterArray.count; i++) {
                NSDictionary *filterDict = [filterArray objectAtIndex:i];
                NSString *filterType = [filterDict valueForKey:@"type"];
                NSString *selectionType = [filterDict valueForKey:@"selection"];

                if (i == 0) {
                    topPadding = 11;
                }

                // Add ":" at the end of parent label
                NSString *parentLabelText = [NSString stringWithFormat:@"%@:", [filterDict valueForKey:@"parent_label"]];

                UILabel *filterTitleLbl = [[[UILabel alloc] init] autorelease];
                [filterTitleLbl setTextColor:filterHeadercolor];
                [filterTitleLbl setFont:[UIFont fontWithName:appFontBold size:15]];
                [filterTitleLbl setTextAlignment:NSTextAlignmentLeft];
                [filterTitleLbl setText:parentLabelText];

                // Calculate parent label size
                CGSize titleSize = [parentLabelText sizeWithAttributes:@{NSFontAttributeName: filterTitleLbl.font}];
                [filterTitleLbl setFrame:CGRectMake(10, topPadding, titleSize.width, 22)];
                [filterView addSubview:filterTitleLbl];

                NSArray *resultArray = [filterDict valueForKey:@"result"];
                NSString *childLabel = nil;

                if ([filterType isEqualToString:@"dropdown"] && [resultArray isKindOfClass:[NSArray class]] && resultArray.count > 0) {
                    if ([selectionType isEqualToString:@"single"]) {
                        // **SINGLE SELECTION: Take first child label from result**
                        NSDictionary *childDict = resultArray.firstObject;
                        childLabel = [childDict valueForKey:@"child_label"];
                    } else {
                        // **MULTIPLE SELECTION: Handle multiple child labels**
                        int columnCount = 2;
                        CGFloat labelWidth = (delegate.windowWidth / columnCount) - 20;
                        CGFloat labelHeight = 22;
                        CGFloat columnPadding = 10;
                        CGFloat rowSpacing = 5;

                        // Move to the next row (below parent label)
                        topPadding += 30;

                        int totalRows = ceil((float)resultArray.count / columnCount);

                        for (int j = 0; j < resultArray.count; j++) {
                            NSDictionary *childDict = resultArray[j];
                            NSString *multiChildLabel = [childDict valueForKey:@"child_label"];

                            if (multiChildLabel && ![multiChildLabel isKindOfClass:[NSNull class]]) {
                                UILabel *childLabelView = [[[UILabel alloc] init] autorelease];
                                [childLabelView setTextColor:headercolor];
                                [childLabelView setFont:[UIFont fontWithName:appFontRegular size:15]];
                                [childLabelView setTextAlignment:NSTextAlignmentLeft];
                                [childLabelView setText:multiChildLabel];

                                int columnIndex = j % columnCount; // Column (0 or 1)
                                int rowIndex = j / columnCount;    // Row number

                                CGFloat xPos = columnPadding + (columnIndex * (labelWidth + columnPadding));
                                CGFloat yPos = topPadding + (rowIndex * (labelHeight + rowSpacing));

                                [childLabelView setFrame:CGRectMake(xPos, yPos, labelWidth, labelHeight)];
                                [filterView addSubview:childLabelView];
                            }
                        }

                        // **Update topPadding to avoid overlapping**
                        topPadding += totalRows * (labelHeight + rowSpacing);
                    }
                } else {
                    // **IF NOT DROPDOWN, TAKE VALUE FROM "value" KEY**
                    childLabel = [filterDict valueForKey:@"value"];
                }

                if (childLabel && ![childLabel isKindOfClass:[NSNull class]]) {
                    UILabel *detailLbl = [[[UILabel alloc] init] autorelease];
                    [detailLbl setTextColor:headercolor];
                    [detailLbl setFont:[UIFont fontWithName:appFontRegular size:15]];
                    [detailLbl setTextAlignment:NSTextAlignmentLeft];
                    [detailLbl setText:childLabel];

                    // Dynamically calculate child label size
                    CGSize detailSize = [childLabel sizeWithAttributes:@{NSFontAttributeName: detailLbl.font}];

                    // Set frame next to the parent label with padding (5 points)
                    [detailLbl setFrame:CGRectMake(CGRectGetMaxX(filterTitleLbl.frame) + 5, topPadding, detailSize.width, 22)];
                    [filterView addSubview:detailLbl];
                }

                // Update topPadding for the next section
                topPadding += 30;
            }

            filterView.frame = CGRectMake(0, detailheaderView.frame.size.height + detailheaderView.frame.origin.y + 10, delegate.windowWidth, topPadding + 10);
        }
//        if ([filterArray count] != 0) {
//            filterView.backgroundColor = whitecolor;
//            [ItemTitleView addSubview:filterView];
//            int topPadding = 0;
//            for (int i=0; i<filterArray.count; i++)  {
//                NSDictionary * filterDict = [filterArray objectAtIndex:i];
//                NSString * filter_type = [filterDict valueForKey:@"type"];
//                if (i==0) {
//                    topPadding = 11;
//                }
//                UILabel * filterTitleLbl = [[[UILabel alloc]init]autorelease];
//                [filterTitleLbl setTextColor:filterHeadercolor];
//                [filterTitleLbl setFont:[UIFont fontWithName:appFontBold size:15]];
//                [filterTitleLbl setTextAlignment:NSTextAlignmentLeft];
//                [filterTitleLbl setText:[filterDict valueForKey:@"parent_label"]];
//                [filterTitleLbl setFrame:CGRectMake(10, topPadding, (delegate.windowWidth/2)-20, 22)];//30 - height
//                [filterView addSubview:filterTitleLbl];
//                
//                UILabel * detailLbl = [[[UILabel alloc]init]autorelease];
//                [detailLbl setTextColor:headercolor];
//                [detailLbl setFont:[UIFont fontWithName:appFontRegular size:15]];
//                [detailLbl setTextAlignment:NSTextAlignmentLeft];
//                [detailLbl setFrame:CGRectMake((delegate.windowWidth/2)-10, filterTitleLbl.frame.origin.y, delegate.windowWidth/2, 22)];//30 - height
//                
//                //                UILabel * childLbl = [[[UILabel alloc]init]autorelease];
//                //                [childLbl setTextColor:headercolor];
//                //                [childLbl setFont:[UIFont fontWithName:appFontRegular size:15]];
//                //                [childLbl setTextAlignment:NSTextAlignmentLeft];
//                
//                if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
//                    [filterTitleLbl setFrame:CGRectMake((delegate.windowWidth/2)-10, topPadding, delegate.windowWidth/2, 20)];
//                    [detailLbl setFrame:CGRectMake(10, filterTitleLbl.frame.origin.y,(delegate.windowWidth/2)-20, 20)];
//                    [detailLbl setTextAlignment:NSTextAlignmentRight];
//                    [filterTitleLbl setTextAlignment:NSTextAlignmentRight];
//                    //                    [detailHeadLbl setTextAlignment:NSTextAlignmentRight];
//                }
//                
//                topPadding = filterTitleLbl.frame.size.height + filterTitleLbl.frame.origin.y+5;
//                
////                if ([filter_type isEqualToString:@"range"]) {
////                    [detailLbl setText:[filterDict valueForKey:@"value"]];
////                }else if ([filter_type isEqualToString:@"dropdown"]){
////                    if ([filterDict valueForKey:@"child_label"] != [NSNull null]) {
////                        [detailLbl setText:[filterDict valueForKey:@"child_label"]];
////                    }
////                }else{
////                    [detailLbl setText:[NSString stringWithFormat:@"%@ • %@",[filterDict valueForKey:@"subparent_label"],[filterDict valueForKey:@"child_label"]]];
////                    
////                    /*  [childLbl setFrame:CGRectMake((delegate.windowWidth/2)-10, detailLbl.frame.origin.y+30, delegate.windowWidth/2, 30)];
////                     if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
////                     [childLbl setTextAlignment:NSTextAlignmentRight];
////                     [childLbl setFrame:CGRectMake(10, detailLbl.frame.origin.y+30,(delegate.windowWidth/2)-20, 30)];
////                     }
////                     [childLbl setText:[filterDict valueForKey:@"child_label"]];
////                     [filterView addSubview:childLbl];
////                     topPadding = childLbl.frame.size.height + childLbl.frame.origin.y+5; */
////                }
//                if ([filter_type isEqualToString:@"range"]) {
//                    [detailLbl setText:[filterDict valueForKey:@"value"]];
//                } else if ([filter_type isEqualToString:@"dropdown"]) {
//                    NSArray *resultArray = [filterDict valueForKey:@"result"];
//                    
//                    if ([resultArray isKindOfClass:[NSArray class]] && resultArray.count > 0) {
//                        int columnCount = 2;
//                        CGFloat labelWidth = (delegate.windowWidth / columnCount) - 20;
//                        CGFloat labelHeight = 22;
//                        CGFloat columnPadding = 10;
//                        CGFloat rowSpacing = 5;
//                        
//                        for (int j = 0; j < resultArray.count; j++) {
//                            NSDictionary *childDict = resultArray[j];
//                            NSString *childLabel = [childDict valueForKey:@"child_label"];
//                            
//                            if (childLabel && ![childLabel isKindOfClass:[NSNull class]]) {
//                                UILabel *childLabelView = [[[UILabel alloc] init] autorelease];
//                                [childLabelView setTextColor:headercolor];
//                                [childLabelView setFont:[UIFont fontWithName:appFontRegular size:15]];
//                                [childLabelView setTextAlignment:NSTextAlignmentLeft];
//                                [childLabelView setText:childLabel];
//                                
//                                int columnIndex = j % columnCount; // Determine column (0 or 1)
//                                int rowIndex = j / columnCount;    // Determine row
//                                
//                                CGFloat xPos = columnPadding + (columnIndex * (labelWidth + columnPadding));
//                                CGFloat yPos = topPadding + (rowIndex * (labelHeight + rowSpacing));
//                                
//                                [childLabelView setFrame:CGRectMake(xPos, yPos, labelWidth, labelHeight)];
//                                [filterView addSubview:childLabelView];
//                            }
//                        }
//                        
//                        // Update filterView height based on rows count
//                        int totalRows = ceil((float)resultArray.count / columnCount);
//                        topPadding += totalRows * (labelHeight + rowSpacing);
//                    }
//                } else {
//                    [detailLbl setText:[NSString stringWithFormat:@"%@ • %@", [filterDict valueForKey:@"subparent_label"], [filterDict valueForKey:@"child_label"]]];
//                }
//
//                [filterView addSubview:detailLbl];
//            }
//            filterView.frame = CGRectMake(0, detailheaderView.frame.size.height+detailheaderView.frame.origin.y+10, delegate.windowWidth, topPadding+10);
//        }
        if ([filterArray count] == 0) {
            filterView.frame = CGRectMake(0, detailheaderView.frame.size.height+detailheaderView.frame.origin.y, delegate.windowWidth, 0);
        }
        
        
        [ItemTitleView setBackgroundColor:whitecolor];
        if ([filterArray count] != 0) {
            
            [ItemTitleView setFrame:CGRectMake(0,itemImageScrollView.frame.size.height+itemImageScrollView.frame.origin.y,delegate.windowWidth,filterView.frame.size.height+filterView.frame.origin.y)];
        }else{
            [ItemTitleView setFrame:CGRectMake(0,itemImageScrollView.frame.size.height+itemImageScrollView.frame.origin.y,delegate.windowWidth,filterView.frame.size.height+filterView.frame.origin.y-5)];
        }
        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [ItemTitleLabel setFrame:CGRectMake(70,10,delegate.windowWidth-80,itemnameSuggestionSize.height)];
            [ItemTitleLabel setTextAlignment:NSTextAlignmentRight];
            [itemPriceLabel setTextAlignment:NSTextAlignmentRight];
            [productType setFrame:CGRectMake(5, -2, productType.intrinsicContentSize.width+10, 20)];
            if ([[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"item_condition"]length]!=0 && ![[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"item_condition"] isEqualToString:@"0"])
            {
                [productconditionlbl setFrame:CGRectMake(delegate.windowWidth-productconditionlbl.intrinsicContentSize.width-25, ItemTitleLabel.frame.size.height+ItemTitleLabel.frame.origin.y+10, productconditionlbl.intrinsicContentSize.width+15, 25)];
            }
        }
    }
    
    {
        //Item Description With Button Views
        
        itemDescribtionView = [[[UIView alloc]init] autorelease];
        [itemDescribtionView setBackgroundColor:[UIColor whiteColor]];
        [mainPageScrollView addSubview:itemDescribtionView];
        
        NSString * itemDescribtionStr =  [NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"item_description"]];
        if (![itemDescribtionStr containsString:@"</p>"]) {
            itemDescribtionStr = [NSString stringWithFormat:@"<p>%@</p>",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"item_description"]];
        }
        
        NSMutableAttributedString *attributedString = [[NSMutableAttributedString alloc]
                                                       initWithData: [itemDescribtionStr dataUsingEncoding:NSUnicodeStringEncoding]
                                                       options: @{ NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType }
                                                       documentAttributes: nil
                                                       error: nil
        ];
        //NSLog(@"item des %@ and attr %@",itemDescribtionStr,attributedString);
        
        UILabel * descriptionHeadLbl = [[[UILabel alloc]init]autorelease];
        [descriptionHeadLbl setTextColor:headercolor];
        [descriptionHeadLbl setFont:[UIFont fontWithName:appFontBold size:18]];
        [descriptionHeadLbl setTextAlignment:NSTextAlignmentLeft];
        [descriptionHeadLbl setText:[delegate.languageDict valueForKey:@"description"]];
        [descriptionHeadLbl setFrame:CGRectMake(10, 0, delegate.windowWidth-20, 40)];
        [itemDescribtionView addSubview:descriptionHeadLbl];
        
        UITextView * itemDescriptionTextView = [[[UITextView alloc]init]autorelease];
        [itemDescriptionTextView setDataDetectorTypes:UIDataDetectorTypeLink];
        [itemDescriptionTextView setDelegate:self];
        [itemDescriptionTextView setUserInteractionEnabled:YES];
        [itemDescriptionTextView setScrollEnabled:NO];
        [itemDescriptionTextView setEditable:NO];
        [itemDescriptionTextView setFrame:CGRectMake(5,30,delegate.windowWidth-10,10)];
        //        [itemDescriptionTextView setBackgroundColor:redcolor];
        [itemDescriptionTextView setAttributedText:attributedString];
        [itemDescriptionTextView setFrame:CGRectMake(5,30,delegate.windowWidth-10,itemDescriptionTextView.intrinsicContentSize.height)];
        
        [itemDescriptionTextView setFont:[UIFont fontWithName:appFontRegular size:17]];
        [itemDescriptionTextView setTextColor:filterHeadercolor];
        
        //        [itemDescriptionTextView sizeToFit];
        CGFloat fixedWidth = delegate.windowWidth-20;
        CGSize newSize = [itemDescriptionTextView sizeThatFits:CGSizeMake(fixedWidth, MAXFLOAT)];
        CGRect newFrame = itemDescriptionTextView.frame;
        newFrame.size = CGSizeMake(fminf(newSize.width, fixedWidth), newSize.height);
        itemDescriptionTextView.frame = newFrame;
        
        [itemDescribtionView addSubview:itemDescriptionTextView];
        
        
        
        if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
            [descriptionHeadLbl setTextAlignment:NSTextAlignmentRight];
            [itemDescriptionTextView setTextAlignment:NSTextAlignmentRight];
        }
        UIView * firstlineView = [[[UIView alloc]init]autorelease];
        CGFloat height = itemDescriptionTextView.frame.origin.y+itemDescriptionTextView.frame.size.height-30;
        
        
        if (height < 10){
            [firstlineView setFrame:CGRectMake(0,itemDescriptionTextView.frame.origin.y+itemDescriptionTextView.frame.size.height-30,delegate.windowWidth,5)];
        }else{
            NSArray * filterArray = [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"filters"];
            
            if ([filterArray count] == 0) {
                [firstlineView setFrame:CGRectMake(0,itemDescriptionTextView.frame.origin.y+itemDescriptionTextView.frame.size.height-30,delegate.windowWidth,5)];
            }else{
                [firstlineView setFrame:CGRectMake(0,itemDescriptionTextView.frame.origin.y+itemDescriptionTextView.frame.size.height-30,delegate.windowWidth,5)];
                
            }
        }
        [firstlineView setBackgroundColor:lineviewColor];
        [itemDescribtionView addSubview:firstlineView];
        
        CGFloat width = delegate.windowWidth/3;
        UIImageView * viewIconImageView = [[[UIImageView alloc]init] autorelease];
        [viewIconImageView setImage:[UIImage imageNamed:@"view.png"]];
        [viewIconImageView setContentMode:UIViewContentModeScaleAspectFit];
        [viewIconImageView setFrame:CGRectMake(10,firstlineView.frame.origin.y+firstlineView.frame.size.height+13,24,24)];
        [itemDescribtionView addSubview:viewIconImageView];
        
        UILabel * itemViewDetailsLabel = [[[UILabel alloc]init]autorelease];
        [itemViewDetailsLabel setTextColor:filterHeadercolor];
        [itemViewDetailsLabel setFont:[UIFont fontWithName:appFontRegular size:15]];
        [itemViewDetailsLabel setTextAlignment:NSTextAlignmentLeft];          [itemViewDetailsLabel setText:[NSString stringWithFormat:@"%@ %@",[self abbreviateNumber:[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"views_count"]intValue] withDecimal:2],[delegate.languageDict objectForKey:@"views"]]];
        [itemViewDetailsLabel setFrame:CGRectMake(viewIconImageView.frame.origin.x+viewIconImageView.frame.size.width+5,firstlineView.frame.origin.y+firstlineView.frame.size.height+10,width-35,30)];
        [itemDescribtionView addSubview:itemViewDetailsLabel];
        
        UIView *likelineview = [[[UIView alloc] init] autorelease];
        [likelineview setFrame:CGRectMake(width,firstlineView.frame.origin.y+firstlineView.frame.size.height+10,0.5,30)];
        [likelineview setBackgroundColor:lineviewColor];
        [itemDescribtionView addSubview:likelineview];
        
        UIImageView * favIconImageView = [[[UIImageView alloc]init] autorelease];
        [favIconImageView setImage:[UIImage imageNamed:@"like-count.png"]];
        [favIconImageView setContentMode:UIViewContentModeScaleAspectFit];
        [favIconImageView setFrame:CGRectMake(likelineview.frame.origin.x+likelineview.frame.size.width+10,firstlineView.frame.origin.y+firstlineView.frame.size.height+13,24,24)];
        [itemDescribtionView addSubview:favIconImageView];
        
        likeCountLbl = [[[UILabel alloc]init]autorelease];
        [likeCountLbl setTextColor:filterHeadercolor];
        [likeCountLbl setFont:[UIFont fontWithName:appFontRegular size:15]];
        [likeCountLbl setTextAlignment:NSTextAlignmentLeft];
        [itemDescribtionView addSubview:likeCountLbl];
        
        if([[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"likes_count"]intValue]==0){
            [likeCountLbl setText:[NSString stringWithFormat:@"%@ %@",[self abbreviateNumber:[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"likes_count"]intValue] withDecimal:2],[delegate.languageDict objectForKey:@"likes"]]];
        }else{
            [likeCountLbl setText:[NSString stringWithFormat:@"%@ %@",[self abbreviateNumber:[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"likes_count"]intValue] withDecimal:2],[delegate.languageDict objectForKey:@"likes"]]];
        }
        [likeCountLbl setFrame:CGRectMake(favIconImageView.frame.origin.x+favIconImageView.frame.size.width+5,firstlineView.frame.origin.y+firstlineView.frame.size.height+10,width-40,30)];
        
        UIView *commentlineview = [[[UIView alloc] init] autorelease];
        [commentlineview setFrame:CGRectMake((width*2)-10,firstlineView.frame.origin.y+firstlineView.frame.size.height+10,0.5,30)];
        [commentlineview setBackgroundColor:lineviewColor];
        [itemDescribtionView addSubview:commentlineview];
        
        
        UIImageView * commentIconImageView = [[[UIImageView alloc]init] autorelease];
        [commentIconImageView setImage:[UIImage imageNamed:@"comment.png"]];
        [commentIconImageView setContentMode:UIViewContentModeScaleAspectFit];
        [commentIconImageView setFrame:CGRectMake(commentlineview.frame.origin.x+commentlineview.frame.size.width+10,firstlineView.frame.origin.y+firstlineView.frame.size.height+10,34,34)];
        [itemDescribtionView addSubview:commentIconImageView];
        
        
        UILabel *  commentCountLbl= [[[UILabel alloc]init]autorelease];
        [commentCountLbl setTextColor:filterHeadercolor];
        delegate.commentCount =[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"comments_count"]intValue];
        [commentCountLbl setTag:1024];
        [commentCountLbl setFont:[UIFont fontWithName:appFontRegular size:15]];
        [commentCountLbl setTextAlignment:NSTextAlignmentLeft];
        if([[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"comments_count"] intValue]>1){
            [commentCountLbl setText:[NSString stringWithFormat:@"%@ %@",[self abbreviateNumber:[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"comments_count"]intValue] withDecimal:2],[delegate.languageDict objectForKey:@"comments"]]];
        }else{
            [commentCountLbl setText:[NSString stringWithFormat:@"%@ %@",[self abbreviateNumber:[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"comments_count"]intValue] withDecimal:2],[delegate.languageDict objectForKey:@"comments"]]];
        }
        [commentCountLbl setFrame:CGRectMake(commentIconImageView.frame.origin.x+commentIconImageView.frame.size.width,firstlineView.frame.origin.y+firstlineView.frame.size.height+10,width-30,30)];
        [itemDescribtionView addSubview:commentCountLbl];
        
        
        UIButton *commentButton = [[[UIButton alloc] init] autorelease];
        [commentButton addTarget:self action:@selector(commentButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
        [commentButton setFrame:CGRectMake(commentIconImageView.frame.origin.x+commentIconImageView.frame.size.width,firstlineView.frame.origin.y+firstlineView.frame.size.height+10,width-30,30)];
        [itemDescribtionView addSubview:commentButton];
        
        [itemDescribtionView setFrame:CGRectMake(0,ItemTitleView.frame.size.height+ItemTitleView.frame.origin.y+5,delegate.windowWidth,commentCountLbl.frame.origin.y+commentCountLbl.frame.size.height+10)];
        if([delegate.languageSelected isEqualToString:@"Arabic"])
        {
            [commentCountLbl setTextAlignment:NSTextAlignmentRight];
            [likeCountLbl setTextAlignment:NSTextAlignmentRight];
            [itemViewDetailsLabel setTextAlignment:NSTextAlignmentRight];
            [viewIconImageView setFrame:CGRectMake(delegate.windowWidth-40,firstlineView.frame.origin.y+firstlineView.frame.size.height+10,25,25)];
            [itemViewDetailsLabel setFrame:CGRectMake(viewIconImageView.frame.origin.x-5-itemViewDetailsLabel.intrinsicContentSize.width,firstlineView.frame.origin.y+firstlineView.frame.size.height+10,itemViewDetailsLabel.intrinsicContentSize.width,30)];
            [likelineview setFrame:CGRectMake(width*2-15,firstlineView.frame.origin.y+firstlineView.frame.size.height+10,0.5,30)];
            [favIconImageView setFrame:CGRectMake(likelineview.frame.origin.x+likelineview.frame.size.width-35,firstlineView.frame.origin.y+firstlineView.frame.size.height+13,20,20)];
            [likeCountLbl setFrame:CGRectMake(favIconImageView.frame.origin.x-45-favIconImageView.intrinsicContentSize.width,firstlineView.frame.origin.y+firstlineView.frame.size.height+10,likeCountLbl.intrinsicContentSize.width,25)];
            [commentlineview setFrame:CGRectMake(width-5,firstlineView.frame.origin.y+firstlineView.frame.size.height+10,0.5,30)];
            [commentIconImageView setFrame:CGRectMake(commentlineview.frame.origin.x+commentlineview.frame.size.width-40,firstlineView.frame.origin.y+firstlineView.frame.size.height+10,30,30)];
            [commentCountLbl setFrame:CGRectMake(commentIconImageView.frame.origin.x-commentIconImageView.intrinsicContentSize.width-20,firstlineView.frame.origin.y+firstlineView.frame.size.height+10,commentCountLbl.intrinsicContentSize.width,30)];
            [commentButton setFrame:CGRectMake(commentIconImageView.frame.origin.x-55,firstlineView.frame.origin.y+firstlineView.frame.size.height+10,width-30,30)];
        }
        
        
        UIView * reportlineview = [[[UIView alloc]init]autorelease];
        [reportlineview setFrame:CGRectMake(0, commentlineview.frame.origin.y+commentlineview.frame.size.height+5, delegate.windowWidth, 5)];
        [reportlineview setBackgroundColor:lineviewColor];
        [itemDescribtionView addSubview:reportlineview];
        
        //ADD
        UILabel * productIdLbl =[[[UILabel alloc]init]autorelease];
        [productIdLbl setTextColor:headercolor];
        [productIdLbl setFont:[UIFont fontWithName:appFontBold size:15]];
        [productIdLbl setTextAlignment:NSTextAlignmentLeft];
        [productIdLbl setText:@"ADVERTISEMENT ID"];
        [productIdLbl setFrame:CGRectMake(10, reportlineview.frame.size.height + reportlineview.frame.origin.y+5, (delegate.windowWidth/2)-20, 30)];
        [itemDescribtionView addSubview:productIdLbl];
        
        UILabel * productIdVal =[[[UILabel alloc]init]autorelease];
        [productIdVal setTextColor:itemredcolor];
        [productIdVal setFont:[UIFont fontWithName:appFontRegular size:15]];
        [productIdVal setTextAlignment:NSTextAlignmentLeft];
        [productIdVal setText:[NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex] objectForKey:@"id"]]];
        [productIdVal setFrame:CGRectMake(10, reportlineview.frame.size.height + reportlineview.frame.origin.y+30, (delegate.windowWidth/2)-20, 30)];
        [itemDescribtionView addSubview:productIdVal];
        
        
        if ([[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] != [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"seller_id"]){
            reportBtn = [[UIButton alloc] init];
            [reportBtn setBackgroundColor:whitecolor];
            //               [reportBtn setTitle:[delegate.languageDict objectForKey:@"report_ad"] forState:UIControlStateNormal];
            if ([[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"report"]uppercaseString]isEqualToString:@"YES"])
            {
                [reportBtn setTitle:[delegate.languageDict objectForKey:@"undo_report"] forState:UIControlStateNormal];
            }
            else
            {
                [reportBtn setTitle:[delegate.languageDict objectForKey:@"report_ad"] forState:UIControlStateNormal];
            }
            [reportBtn setTitleColor:JoysaleColor forState:UIControlStateNormal];
            //        [reportBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:13]];
            [reportBtn.layer setBorderWidth:1];
            [reportBtn.layer setBorderColor:itemredcolor.CGColor];
            
            [reportBtn.titleLabel setFont:SmallButtonFont];
            [reportBtn addTarget:self action:@selector(reportThisItem) forControlEvents:UIControlEventTouchUpInside];
            [reportBtn setFrame:CGRectMake(10, reportlineview.frame.origin.y+reportlineview.frame.size.height+60, (delegate.windowWidth/2)-15, 40)];
            [reportBtn.layer setCornerRadius:3];
            [reportBtn.layer setMasksToBounds:YES];
            [itemDescribtionView addSubview:reportBtn];
            
            UIButton * exchangeReqBtn = [[UIButton alloc] init];
            [exchangeReqBtn setBackgroundColor:whitecolor];
            [exchangeReqBtn setTitle:@"Request Exchange" forState:UIControlStateNormal];
            [exchangeReqBtn setTitleColor:green_color forState:UIControlStateNormal];
            [exchangeReqBtn.layer setBorderWidth:1];
            [exchangeReqBtn.layer setBorderColor:itemgreencolor.CGColor];
            
            //        [exchangeReqBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:13]];
            [exchangeReqBtn.titleLabel setFont:SmallButtonFont];
            [exchangeReqBtn setFrame:CGRectMake((delegate.windowWidth/2)+5, reportlineview.frame.origin.y+reportlineview.frame.size.height+60, (delegate.windowWidth/2)-15, 40)];
            [exchangeReqBtn.layer setCornerRadius:3];
            [exchangeReqBtn addTarget:self action:@selector(swapButtonTapped) forControlEvents:UIControlEventTouchUpInside];
            [exchangeReqBtn.layer setMasksToBounds:YES];
            if ([[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"exchange_buy"]uppercaseString]isEqualToString:@"1"] && delegate.exchangeModuleFlag)
            {
                [itemDescribtionView addSubview:exchangeReqBtn];
            }else{
                [reportBtn setFrame:CGRectMake(10, reportlineview.frame.origin.y+reportlineview.frame.size.height+60, (delegate.windowWidth)-20, 40)];
            }
            if([[NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"item_status"]] isEqualToString:@"Expired"] || [[NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"item_status"]] isEqualToString:@"sold"] || !(itemEnable)){
                [exchangeReqBtn setHidden:true];
                //                [reportBtn setHidden:true];
                [reportBtn setFrame:CGRectMake(10, reportlineview.frame.origin.y+reportlineview.frame.size.height+60, (delegate.windowWidth)-20, 40)];
                [commentButton setHidden:true];
                [commentCountLbl setHidden:true];
                //                [likeButton setHidden:true];
                //                [likeCountLbl setHidden:true];
                //                [viewIconImageView setHidden:true];
                [commentIconImageView setHidden:true];
                //                [favIconImageView setHidden:true];
                //                [itemViewDetailsLabel setHidden:true];
                //                [firstlineView setHidden:true];
                //                [reportlineview setHidden:true];
                //                [itemDescribtionView setFrame:CGRectMake(0,ItemTitleView.frame.size.height+ItemTitleView.frame.origin.y+5,delegate.windowWidth,productIdLbl.frame.size.height+productIdVal.frame.size.height+descriptionHeadLbl.frame.size.height+itemDescriptionTextView.frame.size.height+10)];
                [itemDescribtionView setFrame:CGRectMake(0,ItemTitleView.frame.size.height+ItemTitleView.frame.origin.y+5,delegate.windowWidth,productIdLbl.frame.size.height+productIdVal.frame.size.height+descriptionHeadLbl.frame.size.height+reportBtn.frame.size.height+(itemDescriptionTextView.frame.size.height)+20)];
            }
            else{
                [itemDescribtionView setFrame:CGRectMake(0,ItemTitleView.frame.size.height+ItemTitleView.frame.origin.y+5,delegate.windowWidth,reportBtn.frame.origin.y+reportBtn.frame.size.height+10)];
            }
        }else{
            [itemDescribtionView setFrame:CGRectMake(0,ItemTitleView.frame.size.height+ItemTitleView.frame.origin.y+5,delegate.windowWidth,productIdVal.frame.origin.y+productIdVal.frame.size.height+10)];
            
        }
    }
    
    
    
    //User View
    
    {
        
        UserView = [[[UIView alloc]init] autorelease];
        [UserView setBackgroundColor:[UIColor whiteColor]];
        [mainPageScrollView addSubview:UserView];
        
        
        
        UIImageView * sellerImageView = [[[UIImageView alloc]init]autorelease];
        [sellerImageView sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"seller_img"]]]placeholderImage:[UIImage imageNamed:@"profilelogo.png"]];
        
        //NSLog(@"seller mobile no=>%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"mobile_no"]);
        
        [sellerImageView setContentMode:UIViewContentModeScaleAspectFill];
        sellerImageView.layer.masksToBounds=YES;
        sellerImageView.backgroundColor=whitecolor;
        [sellerImageView setUserInteractionEnabled:YES];
        [sellerImageView setTag:[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"seller_id"]intValue]];
        //        [sellerImageView setFrame:CGRectMake((delegate.windowWidth/2)-35,160,70,70)];
        [sellerImageView setFrame:CGRectMake(10,10,70,70)];
        
        [sellerImageView.layer setCornerRadius:35];
        [sellerImageView.layer masksToBounds];
        [sellerImageView setBackgroundColor:[UIColor clearColor]];
        //[sellerImageView.layer setBorderWidth:1.5];
        //[sellerImageView.layer setBorderColor:AppThemeColor.CGColor];
        
        UITapGestureRecognizer *usergesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(usergesterAction:)];
        [sellerImageView addGestureRecognizer:usergesture];
        [UserView addSubview:sellerImageView];
        
        UIImageView * Verifiedsymbol = [[[UIImageView alloc]init]autorelease];
        //        [Verifiedsymbol setFrame:CGRectMake((delegate.windowWidth/2)+15,210,20,20)];
        [Verifiedsymbol setFrame:CGRectMake(65,40,15,15)];
        
        [Verifiedsymbol setBackgroundColor:[UIColor whiteColor]];
        [Verifiedsymbol.layer setBorderColor:[UIColor whiteColor].CGColor];
        [Verifiedsymbol setImage:[UIImage imageNamed:@"tick-red.png"]];
        
        [Verifiedsymbol.layer masksToBounds];
        [Verifiedsymbol.layer setCornerRadius:7];
        
        
        if([[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex] objectForKey:@"facebook_verification"] isEqualToString:@"true"] || [[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex] objectForKey:@"email_verification"] isEqualToString:@"true"] || [[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex] objectForKey:@"mobile_verification"] isEqualToString:@"true"]){
            // [locationandUserView addSubview:Verifiedsymbol];
        }
        
        UILabel * sellerNameLabel = [[[UILabel alloc]init]autorelease];
        [sellerNameLabel setText:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"seller_name"]];
        [sellerNameLabel setTextColor:AppTextColor];
        [sellerNameLabel setFont:[UIFont fontWithName:appFontRegular size:17]];
        [sellerNameLabel setTextAlignment:NSTextAlignmentLeft];
        [UserView addSubview:sellerNameLabel];
        
        UIImageView * mobileVerified = [[[UIImageView alloc]init]autorelease];
        if([[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex] objectForKey:@"mobile_verification"] isEqualToString:@"true"]){
            [mobileVerified setImage:[UIImage imageNamed:@"mob-veri.png"]];
        }else{
            [mobileVerified setImage:[UIImage imageNamed:@"mob-unveri.png"]];
        }
        [mobileVerified.layer setMasksToBounds:YES];
        [UserView addSubview:mobileVerified];
        
        UIImageView * faceBookVerified = [[[UIImageView alloc]init]autorelease];
        if([[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex] objectForKey:@"facebook_verification"] isEqualToString:@"true"]){
            [faceBookVerified setImage:[UIImage imageNamed:@"fac-veri.png"]];
        }else{
            [faceBookVerified setImage:[UIImage imageNamed:@"fac-unveri.png"]];
        }
        [faceBookVerified.layer setMasksToBounds:YES];
        [UserView addSubview:faceBookVerified];
        
        UIImageView * mailVerified = [[[UIImageView alloc]init]autorelease];
        if([[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex] objectForKey:@"email_verification"] isEqualToString:@"true"]){
            [mailVerified setImage:[UIImage imageNamed:@"mail-veri.png"]];
        }else{
            [mailVerified setImage:[UIImage imageNamed:@"mail-unveri.png"]];
        }
        [mailVerified.layer setMasksToBounds:YES];
        
        [sellerNameLabel setFrame:CGRectMake(100,20,delegate.windowWidth-100,25)];
        
        
        
        callButton = [UIButton buttonWithType:UIButtonTypeCustom];
        [callButton setBackgroundColor:whitecolor];
        [callButton setTitleColor:AppThemeColor forState:UIControlStateNormal];
        [callButton setTitle:[delegate.languageDict objectForKey:@"Call"] forState:UIControlStateNormal];
        [callButton setTitle:[delegate.languageDict objectForKey:@"Call"] forState:UIControlStateSelected];
        [callButton.titleLabel setFont:ButtonFont];
        // [callButton.titleLabel setFont:[UIFont fontWithName:appFontRegular size:17]];
        [callButton.layer setBorderWidth:2];
        [callButton.layer setBorderColor:AppThemeColor.CGColor];
        
        [callButton.layer setMasksToBounds:YES];
        [callButton addTarget:self action:@selector(callButtonTapped) forControlEvents:UIControlEventTouchUpInside];
        //        [callButton.layer setBorderColor:AppThemeColor.CGColor];
        
        
        if (([[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"show_seller_mobile"]uppercaseString]isEqualToString:@"TRUE"])){
            [callButton setHidden:NO];
        }
        else{
            [callButton setHidden:YES];
        }
        
        
        if (![[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]isEqualToString:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"seller_id"]])
        {
            if (([[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"show_seller_mobile"]uppercaseString]isEqualToString:@"TRUE"]))
            {
                
                //                [callButton setFrame:CGRectMake(delegate.windowWidth-80,222,70,30)];
                [UserView addSubview:callButton];
                delegate.numberTag = YES;
            }
            else{
                delegate.numberTag = NO;
            }
        }
        
        [UserView addSubview:mailVerified];
        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [mobileVerified setFrame:CGRectMake((delegate.windowWidth/2)+15,255-180,30,30)];
            [mailVerified setFrame:CGRectMake((delegate.windowWidth/2)-45,255-180,30,30)];
        }
        
        if(delegate.buynowModuleFlag)
        {
            TPFloatRatingView * ratingView = [[TPFloatRatingView alloc]init];
            ratingView.emptySelectedImage = [[UIImage imageNamed:@"StarEmpty"] ez_tintedImageWithColor:graycolor];
            ratingView.fullSelectedImage = [[UIImage imageNamed:@"StarFull"] ez_tintedImageWithColor:Starcolor];
            ratingView.contentMode = UIViewContentModeScaleAspectFill;
            ratingView.maxRating = 5;
            ratingView.minRating = 0;
            ratingView.rating = [[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"seller_rating"]floatValue];
            ratingView.editable = NO;
            ratingView.halfRatings = YES;
            ratingView.floatRatings = YES;
            [UserView addSubview:ratingView];
            
            
            UILabel * ratingCount = [[[UILabel alloc]init]autorelease];
            NSString * rating_user_count = [NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"rating_user_count"]];
            if ([rating_user_count isEqualToString:@"Json Error"]){
                [ratingCount setText:[NSString stringWithFormat:@"(0)"]];
            }else{
                [ratingCount setText:[NSString stringWithFormat:@"(%@)",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"rating_user_count"]]];
            }
            [ratingCount setFont:[UIFont fontWithName:appFontRegular size:15]];
            [ratingCount setTextAlignment:NSTextAlignmentLeft];
            [ratingCount setNumberOfLines:1];
            [ratingCount setTextColor:headercolor];
            [ratingCount setBackgroundColor:clearcolor];
            [UserView addSubview:ratingCount];
            
            [ratingView setFrame:CGRectMake(100,225-180,80,15)];
            [ratingCount setFrame:CGRectMake(185,225-180,35,15)];
            
            [mobileVerified setFrame:CGRectMake(95,245-180,30,30)];
            [faceBookVerified setFrame:CGRectMake(130,245-180,30,30)];
            [mailVerified setFrame:CGRectMake(165,245-180,30,30)];
            //            [callButton setFrame:CGRectMake(delegate.windowWidth-80,232,70,30)];
            
            [UserView setFrame:CGRectMake(0,bannerMainView.frame.size.height+bannerMainView.frame.origin.y+5,delegate.windowWidth,110)];
            
        }
        else
        {
            if (![[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]isEqualToString:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"seller_id"]])
            {
                if (([[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"show_seller_mobile"]uppercaseString]isEqualToString:@"TRUE"]))
                {
                    
                    //                    [callButton setFrame:CGRectMake(delegate.windowWidth-80,222,70,30)];
                    [UserView addSubview:callButton];
                    delegate.numberTag = YES;
                }
                else{
                    delegate.numberTag = NO;
                }
            }
            
            [mobileVerified setFrame:CGRectMake(95,225-180,30,30)];
            [faceBookVerified setFrame:CGRectMake(130,225-180,30,30)];
            [mailVerified setFrame:CGRectMake(165,225-180,30,30)];
            //            [callButton setFrame:CGRectMake(165,222,70,30)];
            
            [UserView setFrame:CGRectMake(0,itemDescribtionView.frame.size.height+itemDescribtionView.frame.origin.y+5,delegate.windowWidth,90)];
            
        }
        
        [mainPageScrollView setContentSize:CGSizeMake(0,UserView.frame.size.height+UserView.frame.origin.y+120)];
        
    }
    
    //More Products
    {
        
        moreItemsView = [[[UIView alloc]init] autorelease];
        [moreItemsView setBackgroundColor:clearcolor];
        [moreItemsView setFrame:CGRectMake(0,UserView.frame.size.height+UserView.frame.origin.y+5,delegate.windowWidth,290)];
        [mainPageScrollView addSubview:moreItemsView];
        
        UILabel * moreItemFromLabel = [[[UILabel alloc]init]autorelease];
        [moreItemFromLabel setTextColor:headercolor];
        [moreItemFromLabel setText:[NSString stringWithFormat:@"%@ %@",[delegate.languageDict objectForKey:@"more_items_from"],[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"seller_name"]]];
        [moreItemFromLabel setFont:[UIFont fontWithName:appFontRegular size:17]];
        [moreItemFromLabel setFrame:CGRectMake(10,5,delegate.windowWidth-20,25)];
        [moreItemsView addSubview:moreItemFromLabel];
        
        
        _moreItemLoader.lineWidth = 2.0;
        _moreItemLoader.colorArray = [NSArray arrayWithObjects:headercolor, nil];
        [_moreItemLoader setFrame:CGRectMake(delegate.windowWidth/2-12,160-12,24,24)];
        [moreItemsView addSubview:_moreItemLoader];
        
        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [moreItemFromLabel setTextAlignment:NSTextAlignmentRight];
        }
        _moreItemsgridView = [[OmniGridView alloc] init];
        _moreItemsgridView.gridDelegate = self;
        _moreItemsgridView.tag = 7000;
        [_moreItemsgridView setBackgroundColor:BackGroundColor];
        [_moreItemsgridView setFrame:CGRectMake(5,35,delegate.windowWidth-10,250)];
        [_moreItemsgridView setBackgroundColor:BackGroundColor];
        [moreItemsView addSubview:_moreItemsgridView];
        [moreItemsView bringSubviewToFront:_moreItemLoader];
        
        if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
            [_moreItemsgridView setTransform:CGAffineTransformMakeScale(-1, 1)];
        }
        
        
        [mainPageScrollView setContentSize:CGSizeMake(0,moreItemsView.frame.size.height+moreItemsView.frame.origin.y+20)];
    }
    //realted product
    {
        relatedItemsView = [[[UIView alloc]init] autorelease];
        [relatedItemsView setBackgroundColor:clearcolor];
        [relatedItemsView setFrame:CGRectMake(0,moreItemsView.frame.size.height+moreItemsView.frame.origin.y+5,delegate.windowWidth,290)];
        [mainPageScrollView addSubview:relatedItemsView];
        
        UILabel * relatedItemFromLabel = [[[UILabel alloc]init]autorelease];
        [relatedItemFromLabel setTextColor:headercolor];
        [relatedItemFromLabel setText:[delegate.languageDict objectForKey:@"related_products"]];
        [relatedItemFromLabel setFont:[UIFont fontWithName:appFontRegular size:17]];
        [relatedItemFromLabel setFrame:CGRectMake(10,5,delegate.windowWidth-20,25)];
        [relatedItemsView addSubview:relatedItemFromLabel];
        
        _relatedItemLoader.lineWidth = 2.0;
        _relatedItemLoader.colorArray = [NSArray arrayWithObjects:headercolor, nil];
        [_relatedItemLoader setFrame:CGRectMake(delegate.windowWidth/2-12,160-12,24,24)];
        [relatedItemsView addSubview:_relatedItemLoader];
        
        
        _relatedItemsgridView = [[OmniGridView alloc] init];
        _relatedItemsgridView.gridDelegate = self;
        _relatedItemsgridView.tag = 7001;
        [_relatedItemsgridView setBackgroundColor:BackGroundColor];
        [_relatedItemsgridView setFrame:CGRectMake(5,35,delegate.windowWidth-10,250)];
        [_relatedItemsgridView setBackgroundColor:BackGroundColor];
        [relatedItemsView addSubview:_relatedItemsgridView];
        [relatedItemsView bringSubviewToFront:_relatedItemLoader];
        
        if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
            [_relatedItemsgridView setTransform:CGAffineTransformMakeScale(-1, 1)];
            [relatedItemFromLabel setTextAlignment:NSTextAlignmentRight];
            
        }
        
        [mainPageScrollView setContentSize:CGSizeMake(0,relatedItemsView.frame.size.height+relatedItemsView.frame.origin.y+120)];//200
    }
    
    //Sticky Button View
    
    {
        if (is_iPhoneX) {
            buttonsView = [[[UIView alloc] initWithFrame:CGRectMake(0, delegate.windowHeight-155,delegate.windowWidth, 80)] autorelease];
        }else{
            buttonsView = [[[UIView alloc] initWithFrame:CGRectMake(0, delegate.windowHeight-120,delegate.windowWidth, 60)] autorelease];
        }
        UILabel *viewlabel = [[UILabel alloc] init];
        [viewlabel setFrame:CGRectMake(0, 0,delegate.windowWidth, 1)];
        if (delegate.promotionModuleFlag)
        {
            [buttonsView setBackgroundColor:whitecolor];
            [viewlabel setBackgroundColor:BackGroundColor];
            [buttonsView addSubview:viewlabel];
        }
        else
        {
            [buttonsView setBackgroundColor:[UIColor whiteColor]];
        }
        buttonsView.layer.masksToBounds = NO;
        [self.view addSubview:buttonsView];
        [self.view bringSubviewToFront:buttonsView];
        
        if ([[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]isEqualToString:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"seller_id"]])
        {
            UIButton * promotBtnTapped = [UIButton buttonWithType:UIButtonTypeCustom];
            [promotBtnTapped setTintColor:AppThemeColor];
            [promotBtnTapped setTitleColor:AppThemeColor forState:UIControlStateNormal];
            [promotBtnTapped setTitleColor:AppThemeColor forState:UIControlStateSelected];
            [promotBtnTapped.titleLabel setFont:ButtonFont];
            promotBtnTapped.titleLabel.numberOfLines = 2;
            promotBtnTapped.titleLabel.textAlignment = NSTextAlignmentCenter;
            promotBtnTapped.clipsToBounds = true;
            
            UIButton * insightBtnTapped = [UIButton buttonWithType:UIButtonTypeCustom];
            [insightBtnTapped setTintColor:[UIColor whiteColor]];
            [insightBtnTapped setTitleColor:whitecolor forState:UIControlStateNormal];
            [insightBtnTapped setTitleColor:whitecolor forState:UIControlStateSelected];
            [insightBtnTapped.titleLabel setFont:ButtonFont];
            [insightBtnTapped setBackgroundColor:AppThemeColor];
            insightBtnTapped.clipsToBounds = true;
            
            UIButton * soldBtnTapped = [UIButton buttonWithType:UIButtonTypeCustom];
            [soldBtnTapped setTintColor:[UIColor blackColor]];
            [soldBtnTapped setTitleColor:AppThemeColor forState:UIControlStateNormal];
            [soldBtnTapped setTitleColor:AppThemeColor forState:UIControlStateSelected];
            [soldBtnTapped.titleLabel setFont:ButtonFont];
            [soldBtnTapped setBackgroundColor:chattextcolor];
            soldBtnTapped.titleLabel.numberOfLines = 2;
            soldBtnTapped.titleLabel.textAlignment = NSTextAlignmentCenter;
            soldBtnTapped.clipsToBounds = true;
            
            
            if (delegate.promotionModuleFlag)
            {
                [buttonsView addSubview:promotBtnTapped];
                [buttonsView addSubview:insightBtnTapped];
                [buttonsView addSubview:soldBtnTapped];
                
                [mainPageScrollView setFrame:CGRectMake(0,0,delegate.windowWidth,delegate.windowHeight+20)];//35
                
                [insightBtnTapped setTitleColor:whitecolor forState:UIControlStateNormal];
                [insightBtnTapped setBackgroundColor:AppThemeColor];
                [promotBtnTapped setTitleColor:AppThemeColor forState:UIControlStateNormal];
                [promotBtnTapped setBackgroundColor:whitecolor];
                
                //for both promote and normal
                if([[NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"item_status"]] isEqualToString:@"onsale"])
                {
                    
                    if (is_iPhoneX) {
                        
                        //                        [insightBtnTapped setFrame:CGRectMake(5,10,(delegate.windowWidth/2)-7.5,40)];
                        //                        [soldBtnTapped setFrame:CGRectMake((delegate.windowWidth/2)+2.5,10,(delegate.windowWidth/2)-7.5,40)];
                        //                        [promotBtnTapped setFrame:CGRectMake(255,10,0,40)];
                        
                        
                        
                        [insightBtnTapped setFrame:CGRectMake(5,10,(delegate.windowWidth-270),40)];
                        [soldBtnTapped setFrame:CGRectMake(110,10,(delegate.windowWidth-240),40)];
                        [promotBtnTapped setFrame:CGRectMake(245,10,(delegate.windowWidth-250),40)];
                        
                        
                    }else{
                        CGFloat width = (delegate.windowWidth-10)/3;
                        //                        [insightBtnTapped setFrame:CGRectMake(5,10,(delegate.windowWidth/2)-7.5,40)];
                        //                        [soldBtnTapped setFrame:CGRectMake((delegate.windowWidth/2)+2.5,10,(delegate.windowWidth/2)-7.5,40)];
                        //                        [promotBtnTapped setFrame:CGRectMake(255,10,0,40)];
                        [insightBtnTapped setFrame:CGRectMake(7,10,width,40)];
                        [soldBtnTapped setFrame:CGRectMake(width,10,width,40)];
                        [promotBtnTapped setFrame:CGRectMake(width*2,10,width,40)];
                        /*
                         [promotBtnTapped setFrame:CGRectMake((delegate.windowWidth/2)+2.5, 10, (delegate.windowWidth/2)-7.5, 40)];
                         [insightBtnTapped setFrame:CGRectMake(5, 10, (delegate.windowWidth/2)-7.5, 40)];
                         */
                    }
                    
                    [soldBtnTapped setTitleColor:AppThemeColor forState:UIControlStateNormal];
                    [soldBtnTapped setBackgroundColor:chattextcolor];
                    
                    
                    
                    //                    if ([[delegate.languageDict objectForKey:@"mark_as_sold"]  isEqual: @"Mark as Sold"]) {
                    //                    [[delegate.languageDict objectForKey:@"mark_as_sold"] isEqual:@"Mark as Sold"]
                    if (([[delegate.languageDict objectForKey:@"mark_as_sold"] isEqual:@"Mark as Sold"]) && (delegate.windowWidth-240 == soldBtnTapped.frame.size.width)){
                        
                        [soldBtnTapped setTitle:@"Mark as\nSold" forState:UIControlStateNormal];
                    }
                    
                    else{
                        [soldBtnTapped setTitle:[delegate.languageDict objectForKey:@"mark_as_sold"] forState:UIControlStateNormal];
                        
                    }
                    
                    
                    NSMutableParagraphStyle *soldstyle = [[NSParagraphStyle defaultParagraphStyle] mutableCopy];
                    [soldstyle setAlignment:NSTextAlignmentCenter];
                    [soldstyle setLineBreakMode:NSLineBreakByWordWrapping];
                    //                                [style setLineSpacing:-50];
                    [soldstyle setLineHeightMultiple:.8];
                    UIFont *font1 = ButtonFont;
                    
                    NSDictionary *dict1 = @{NSFontAttributeName:font1,
                                            NSParagraphStyleAttributeName:soldstyle};
                    
                    NSMutableAttributedString *attString = [[NSMutableAttributedString alloc] init];
                    [attString appendAttributedString:[[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@"%@", soldBtnTapped.titleLabel.text] attributes:dict1]];
                    [soldBtnTapped setAttributedTitle:attString forState:UIControlStateNormal];
                    [[soldBtnTapped titleLabel] setNumberOfLines:0];
                    [soldBtnTapped setContentEdgeInsets:UIEdgeInsetsMake(4, 0, 0, 0)];
                    
                    [[soldBtnTapped titleLabel] setLineBreakMode:NSLineBreakByWordWrapping];
                    
                    
                    
                    //                    [soldBtnTapped setTitle:[delegate.languageDict objectForKey:@"mark_as_sold"] forState:UIControlStateNormal];
                    [insightBtnTapped setTitle:[delegate.languageDict objectForKey:@"insights"] forState:UIControlStateNormal];
                    [insightBtnTapped addTarget:self action:@selector(redirectToInsightsPage) forControlEvents:UIControlEventTouchUpInside];
                    [soldBtnTapped addTarget:self action:@selector(markAsSold) forControlEvents:UIControlEventTouchUpInside];
                    
                    
                    if(![[NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex] objectForKey:@"promotion_type"]] isEqualToString:@"Normal"]){
                        
                        [insightBtnTapped setFrame:CGRectMake(5,10,(delegate.windowWidth/2)-7.5,40)];
                        [soldBtnTapped setFrame:CGRectMake((delegate.windowWidth/2)+2.5,10,(delegate.windowWidth/2)-7.5,40)];
                        [soldBtnTapped setTitle:[delegate.languageDict objectForKey:@"mark_as_sold"] forState:UIControlStateNormal];
                        [promotBtnTapped setFrame:CGRectMake(245,10,(delegate.windowWidth-250),40)];//255
                        
                        [promotBtnTapped setTitle:[delegate.languageDict objectForKey:@"Promotion Details"] forState:UIControlStateNormal];
                        
                        [promotBtnTapped addTarget:self action:@selector(redirectToPromoDetailPage) forControlEvents:UIControlEventTouchUpInside];
                    }else{
                        
                        [promotBtnTapped.layer setBorderWidth:2];
                        [promotBtnTapped.layer setBorderColor:AppThemeColor.CGColor];
                        
                        NSMutableParagraphStyle *style = [[NSParagraphStyle defaultParagraphStyle] mutableCopy];
                        [style setAlignment:NSTextAlignmentCenter];
                        [style setLineBreakMode:NSLineBreakByWordWrapping];
                        //                                [style setLineSpacing:-50];
                        [style setLineHeightMultiple:.8];
                        UIFont *font1 = ButtonFont;
                        
                        NSDictionary *dict1 = @{NSFontAttributeName:font1,
                                                NSParagraphStyleAttributeName:style};
                        
                        NSMutableAttributedString *attString = [[NSMutableAttributedString alloc] init];
                        [attString appendAttributedString:[[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@"%@", [delegate.languageDict objectForKey:@"promote_your_product"]] attributes:dict1]];
                        [promotBtnTapped setAttributedTitle:attString forState:UIControlStateNormal];
                        [[promotBtnTapped titleLabel] setNumberOfLines:0];
                        [promotBtnTapped setContentEdgeInsets:UIEdgeInsetsMake(4, 0, 0, 0)];
                        
                        [[promotBtnTapped titleLabel] setLineBreakMode:NSLineBreakByWordWrapping];
                        
                        //                        [promotBtnTapped setTitle:[delegate.languageDict objectForKey:@"promote_your_product"] forState:UIControlStateNormal];
                        
                        [promotBtnTapped addTarget:self action:@selector(redirectToPromoPage) forControlEvents:UIControlEventTouchUpInside];
                    }
                    
                }
                else{
                    
                    if (is_iPhoneX) {
                        
                        [insightBtnTapped setFrame:CGRectMake(5, 10, (delegate.windowWidth/2)-7.5, 40)];
                        
                        [promotBtnTapped setFrame:CGRectMake((delegate.windowWidth/2)-0, 10, (delegate.windowWidth/2)-7.5, 40)];//+2.5 - 1
                        
                        
                        
                    }else{
                        //                        (delegate.windowWidth/2)+2.5
                        [promotBtnTapped setFrame:CGRectMake((delegate.windowWidth/2)-0, 10, (delegate.windowWidth/2)-7.5, 40)];
                        [insightBtnTapped setFrame:CGRectMake(5, 10, (delegate.windowWidth/2)-7.5, 40)];
                        
                    }
                    
                    [insightBtnTapped setTitle:[delegate.languageDict objectForKey:@"insights"] forState:UIControlStateNormal];
                    [insightBtnTapped addTarget:self action:@selector(redirectToInsightsPage) forControlEvents:UIControlEventTouchUpInside];
                    [promotBtnTapped setTitle:[delegate.languageDict objectForKey:@"back_to_sale"] forState:UIControlStateNormal];
                    [promotBtnTapped setBackgroundColor:chattextcolor];
                    [promotBtnTapped addTarget:self action:@selector(backToSale) forControlEvents:UIControlEventTouchUpInside];
                }
                
            }
            
            
        }
        else
        {
            callButton = [UIButton buttonWithType:UIButtonTypeCustom];
            [callButton setBackgroundColor:whitecolor];
            [callButton setTitleColor:AppThemeColor forState:UIControlStateNormal];
            [callButton setTitle:[delegate.languageDict objectForKey:@"Call"] forState:UIControlStateNormal];
            [callButton setTitle:[delegate.languageDict objectForKey:@"Call"] forState:UIControlStateSelected];
            [callButton.titleLabel setFont:ButtonFont];
            [callButton.layer setBorderWidth:2];
            [callButton.layer setBorderColor:AppThemeColor.CGColor];
            [callButton.layer setMasksToBounds:YES];
            [callButton addTarget:self action:@selector(callButtonTapped) forControlEvents:UIControlEventTouchUpInside];
            [buttonsView addSubview:callButton];
            
            ContactButton = [UIButton buttonWithType:UIButtonTypeCustom];
            [ContactButton setBackgroundColor:AppThemeColor];
            [ContactButton setTitle:[delegate.languageDict objectForKey:@"chat"] forState:UIControlStateNormal];
            [ContactButton.titleLabel setFont:ButtonFont];
            [ContactButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
            [ContactButton.layer setMasksToBounds:YES];
            
            if (delegate.callTag){
                //                [callButton setHidden:NO];
                //                [ContactButton setHidden:NO];
            }
            else{
                //                [callButton setHidden:YES];
                //                [ContactButton setHidden:YES];
            }
            
            if (is_iPhoneX) {
                //[ContactButton setFrame:CGRectMake(5, 10, (delegate.windowWidth-190), 40)];
                [callButton setFrame:CGRectMake(185,10,(delegate.windowWidth-190),40)];
                [ContactButton setFrame:CGRectMake(10,10,(delegate.windowWidth-20),40)];
            }else{
                //[ContactButton setFrame:CGRectMake(5, 10, (delegate.windowWidth-190), 40)];
                [callButton setFrame:CGRectMake(185,10,(delegate.windowWidth-190),40)];
                [ContactButton setFrame:CGRectMake(10,10,(delegate.windowWidth-20),25)];
            }
            [ContactButton addTarget:self action:@selector(contactSellerPopup) forControlEvents:UIControlEventTouchUpInside];
            [buttonsView addSubview:ContactButton];
            
            makeOfferBtn = [UIButton buttonWithType:UIButtonTypeCustom];
            [makeOfferBtn setBackgroundColor:declineColor];
            [makeOfferBtn setTitle:[delegate.languageDict objectForKey:@"make_an_offer"] forState:UIControlStateNormal];
            [makeOfferBtn.layer setBorderColor:AppThemeColor.CGColor];
            [makeOfferBtn.titleLabel setFont:ButtonFont];
            //  [makeOfferBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:17]];
            [makeOfferBtn setTitleColor:AppThemeColor forState:UIControlStateNormal];
            makeOfferBtn .titleLabel.lineBreakMode = NSLineBreakByWordWrapping;
            //                [makeOfferBtn.layer setCornerRadius:3];
            [makeOfferBtn.layer setMasksToBounds:YES];
            if([[NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"item_status"]] isEqualToString:@"Expired"] || [[NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"item_status"]] isEqualToString:@"sold"] || !(itemEnable)){
                [callButton setHidden:true];
                [ContactButton setHidden:true];
                [makeOfferBtn setHidden:true];
                [buttonsView setFrame:CGRectMake(0,0,delegate.windowWidth,0)];
            }
            if (is_iPhoneX) {
                [makeOfferBtn setFrame:CGRectMake((delegate.windowWidth/2)+2.5, 10, (delegate.windowWidth/2)-7.5, 40)];
            }else{
                [makeOfferBtn setFrame:CGRectMake((delegate.windowWidth/2)+2.5, 10, (delegate.windowWidth/2)-7.5, 40)];
            }
            if(!delegate.buynowModuleFlag){
                [makeOfferBtn setFrame:CGRectMake(190,10,(delegate.windowWidth-200),40)];
                [ContactButton setFrame:CGRectMake(10,10,(delegate.windowWidth-200),40)];
            }
            else{
                [ContactButton setFrame:CGRectMake(10,10,(delegate.windowWidth-20),40)];
            }
            [makeOfferBtn addTarget:self action:@selector(makeAnOfferPopup) forControlEvents:UIControlEventTouchUpInside];
            if ([[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"make_offer"]uppercaseString]isEqualToString:@"0"])
            {
                [ContactButton setTitleColor:whitecolor forState:UIControlStateNormal];
                [ContactButton setBackgroundColor:AppThemeColor];
                //                    [ContactButton.layer setBorderColor:bluecolor.CGColor];
                [buttonsView addSubview:makeOfferBtn];
            }
            else
            {
                if (is_iPhoneX) {
                    //                        [callButton setFrame:CGRectMake(185,10,(delegate.windowWidth-190),40)];
                    //                        [ContactButton setFrame:CGRectMake(10,10,(delegate.windowWidth-205),40)];
                    [ContactButton setFrame:CGRectMake(10,10,(delegate.windowWidth-20),40)];
                }else{
                    //                        [callButton setFrame:CGRectMake(185,10,(delegate.windowWidth-190),40)];
                    //                        [ContactButton setFrame:CGRectMake(10,10,(delegate.windowWidth-205),25)];
                    [ContactButton setFrame:CGRectMake(10,10,(delegate.windowWidth-20),40)];
                }
                
            }
            
            if (![[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]isEqualToString:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"seller_id"]])
            {
                //                if (delegate.callTag)
                //                {
                
                if ([[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"make_offer"]uppercaseString]isEqualToString:@"0"])
                {
                    if (([[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"show_seller_mobile"]uppercaseString]isEqualToString:@"TRUE"]))
                    {
                        if(is_iPhoneX) {
                            [ContactButton setFrame:CGRectMake(10,10,(delegate.windowWidth-270),40)];
                            [makeOfferBtn setFrame:CGRectMake(120,10,(delegate.windowWidth-240),40)];
                            [callButton setFrame:CGRectMake(260,10,(delegate.windowWidth-270),40)];
                            CGFloat width = (delegate.windowWidth-10)/3;
                            [ContactButton setFrame:CGRectMake(7,10,width-20,40)];
                            [makeOfferBtn setFrame:CGRectMake(width-20,10,width+40,40)];
                            [callButton setFrame:CGRectMake((width*2)+20,10,width-20,40)];
                        }
                        else {
                            
                            
                            
                            CGFloat width = (delegate.windowWidth-10)/3;
                            [ContactButton setFrame:CGRectMake(7,10,width-20,40)];
                            [makeOfferBtn setFrame:CGRectMake(width-20,10,width+40,40)];
                            [callButton setFrame:CGRectMake((width*2)+20,10,width-20,40)];
                            
                            
                            
                            [buttonsView addSubview:callButton];
                            [buttonsView addSubview:makeOfferBtn];
                            //                            [ContactButton setFrame:CGRectMake(10,10,(delegate.windowWidth-270),40)];
                            //                            [makeOfferBtn setFrame:CGRectMake(155,10,(delegate.windowWidth-280),40)];
                            //                            [callButton setFrame:CGRectMake(289,10,(delegate.windowWidth-300),40)];
                        }
                        
                        
                        
                        
                        
                        delegate.numberTag = YES;
                    }
                    else{
                        [callButton setHidden:YES];
                        [buttonsView addSubview:makeOfferBtn];
                        if(is_iPhoneX){
                            
                            [ContactButton setFrame:CGRectMake(10,10,(delegate.windowWidth-200),40)];
                            [makeOfferBtn setFrame:CGRectMake(190,10,(delegate.windowWidth-200),40)];
                            
                            
                            
                        }
                        else {
                            
                            [ContactButton setFrame:CGRectMake(10,10,(delegate.windowWidth-25)/2,40)];
                            [makeOfferBtn setFrame:CGRectMake(((delegate.windowWidth-25)/2)+15,10,(delegate.windowWidth-25)/2,40)];
                        }
                    }
                    //                        [buttonsView addSubview:callButton];
                    //                        [buttonsView addSubview:makeOfferBtn];
                    //                        [ContactButton setFrame:CGRectMake(10,10,(delegate.windowWidth-270),40)];
                    //                        [makeOfferBtn setFrame:CGRectMake(120,10,(delegate.windowWidth-240),40)];
                    //                       [callButton setFrame:CGRectMake(260,10,(delegate.windowWidth-270),40)];
                }
                else{
                    [buttonsView addSubview:callButton];
                    //                        [callButton setHidden:YES];
                    if(is_iPhoneX) {
                        
                        [callButton setFrame:CGRectMake(190,10,(delegate.windowWidth-200),40)];
                        [ContactButton setFrame:CGRectMake(10,10,(delegate.windowWidth-200),40)];
                        
                        
                    }
                    else {
                        [ContactButton setFrame:CGRectMake(10,10,(delegate.windowWidth-25)/2,40)];
                        [callButton setFrame:CGRectMake(((delegate.windowWidth-25)/2)+15,10,(delegate.windowWidth-25)/2,40)];
                        
                        //                    [callButton setFrame:CGRectMake(209,10,(delegate.windowWidth-220),40)];
                        //                    [ContactButton setFrame:CGRectMake(10,10,(delegate.windowWidth-220),40)];
                        //        [ContactButton setFrame:CGRectMake(10,10,(delegate.windowWidth-20),40)];
                    }
                }
                //                }
                //                else{
                ////                    [callButton setHidden:YES];
                //                    //[ContactButton setFrame:CGRectMake(10,10,(delegate.windowWidth-20),40)];
                //
                //                }
            }
        }
    }
    //Load Seller Products
    if (![[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]isEqualToString:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"seller_id"]]&&[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"item_approve"]intValue]==0)
    {
        if (!callSimilarDataFunction) {
            [self performSelectorOnMainThread:@selector(loadingsimalarPageData) withObject:nil waitUntilDone:YES];
            
        }else{
            [_moreItemLoader stopAnimation];
            [_relatedItemLoader stopAnimation];
        }
    }
    if ([moreItemsArray count] != 0) {
        [_moreItemLoader stopAnimation];
    }
    [self showOrHideMoreFunction];
    [self showOrHideRelatedItems];
    
    
}

-(void) reportBtnfunc{
    
}
#pragma mark - Convert HTML to string format

-(NSString *)convertHTML:(NSString *)html
{
    NSScanner *myScanner;
    NSString *text = nil;
    myScanner = [NSScanner scannerWithString:html];
    while ([myScanner isAtEnd] == NO) {
        [myScanner scanUpToString:@"<" intoString:NULL] ;
        [myScanner scanUpToString:@">" intoString:&text] ;
        html = [html stringByReplacingOccurrencesOfString:[NSString stringWithFormat:@"%@>", text] withString:@" "];
    }
    html = [html stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    //    NSString *decodedString = [html stringByDecodingHTMLEntities];
    return [self replaceHTMLEntitiesInString:html];
    
}
- (NSString *) replaceHTMLEntitiesInString:(NSString *) htmlString {
    htmlString = [htmlString stringByReplacingOccurrencesOfString:@"&nbsp;" withString:@"\n"];
    htmlString = [htmlString stringByReplacingOccurrencesOfString:@"&quot;" withString:@"\""];
    htmlString = [htmlString stringByReplacingOccurrencesOfString:@"&lt;" withString:@"<"];
    htmlString = [htmlString stringByReplacingOccurrencesOfString:@"&gt;" withString:@">"];
    
    NSString *decodedString = [htmlString stringByDecodingHTMLEntities];
    
    return decodedString;
}


#pragma mark - View Item image
-(void)imagegesterAction:(UITapGestureRecognizer *) sender
{
    //marksolai123
    NSMutableArray * array = [[NSMutableArray new] autorelease];
    [array addObject:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"photos"]];
    NSMutableArray *photosarray = [[NSMutableArray new] autorelease];
    [photosarray addObjectsFromArray:[IDMPhoto photosWithURLs:[[array objectAtIndex:0]valueForKey:@"item_url_main_original"]]];
    IDMPhotoBrowser *browser = [[[IDMPhotoBrowser alloc] initWithPhotos:photosarray] autorelease];
    browser.delegate = self;
    browser.displayCounterLabel = YES;
    browser.displayActionButton = NO;
    browser.displayDoneButton = YES;
    //    [browser.doneButton setTitle:[delegate.languageDict objectForKey:@"Done"] forState:UIControlStateNormal];
    //    [browser.doneButton setTitle:[delegate.languageDict objectForKey:@"Done"] forState:UIControlStateSelected];
    [self.view.window.rootViewController presentViewController:browser animated:YES completion:nil];
    
    
}

//-(void)imagegesterAction:(UITapGestureRecognizer *)sender {
//    NSMutableArray *array = [[NSMutableArray new] autorelease];
//
//    if (array != nil) {
//        @try {
//            id detail = [delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex];
//            if (detail && [detail isKindOfClass:[NSDictionary class]]) {
//                id photos = detail[@"photos"];
//                if (photos) {
//                    [array addObject:photos];
//                } else {
//                    NSLog(@"Error: 'photos' key is missing or nil");
//                    return;
//                }
//            } else {
//                NSLog(@"Error: Invalid detail object");
//                return;
//            }
//        } @catch (NSException *exception) {
//            NSLog(@"Exception occurred: %@", exception.reason);
//            return; // Safely exit in case of exception
//        }
//    } else {
//        NSLog(@"Error: Array is nil");
//        return; // Safely exit if array is invalid
//    }
//
//    NSLog(@"Array contents: %@", array);
//
//    NSMutableArray *photosArray = [[NSMutableArray new] autorelease];
//    id urls = [array.firstObject valueForKey:@"item_url_main_original"];
//
//    if ([urls isKindOfClass:[NSArray class]]) {
//        [photosArray addObjectsFromArray:[IDMPhoto photosWithURLs:urls]];
//    } else {
//        NSLog(@"Error: Invalid URLs array");
//        return;
//    }
//
//    IDMPhotoBrowser *browser = [[[IDMPhotoBrowser alloc] initWithPhotos:photosArray] autorelease];
//    browser.delegate = self;
//    browser.displayCounterLabel = YES;
//    browser.displayActionButton = NO;
//    browser.displayDoneButton = YES;
//
//    dispatch_async(dispatch_get_main_queue(), ^{
//        if (self.view.window && self.view.window.rootViewController) {
//            [self.view.window.rootViewController presentViewController:browser animated:YES completion:nil];
//        } else {
//            NSLog(@"Error: Cannot present view controller - root view controller is unavailable");
//        }
//    });
//}


#pragma mark  IDMPhotoBrowser Delegate

- (void)photoBrowser:(IDMPhotoBrowser *)photoBrowser didShowPhotoAtIndex:(NSUInteger)pageIndex
{
    id <IDMPhoto> photo = [photoBrowser photoAtIndex:pageIndex];
    //NSLog(@"Did didShowPhotoAtIndex photoBrowser with photo index: %zu, photo caption: %@", pageIndex, photo.caption);
}

- (void)photoBrowser:(IDMPhotoBrowser *)photoBrowser willDismissAtPageIndex:(NSUInteger)pageIndex
{
    id <IDMPhoto> photo = [photoBrowser photoAtIndex:pageIndex];
    //NSLog(@"Did willDismissAtPageIndex photoBrowser with photo index: %zu, photo caption: %@", pageIndex, photo.caption);
}

- (void)photoBrowser:(IDMPhotoBrowser *)photoBrowser didDismissAtPageIndex:(NSUInteger)pageIndex
{
    id <IDMPhoto> photo = [photoBrowser photoAtIndex:pageIndex];
    //NSLog(@"Did dismiss photoBrowser with photo index: %zu, photo caption: %@", pageIndex, photo.caption);
}

- (void)photoBrowser:(IDMPhotoBrowser *)photoBrowser didDismissActionSheetWithButtonIndex:(NSUInteger)buttonIndex photoIndex:(NSUInteger)photoIndex
{
    id <IDMPhoto> photo = [photoBrowser photoAtIndex:photoIndex];
    //NSLog(@"Did dismiss actionSheet with photo index: %zu, photo caption: %@", photoIndex, photo.caption);
    
    NSString *title = [NSString stringWithFormat:@"Option %zu", buttonIndex+1];
    
    UIAlertController * alert = [UIAlertController
                                 alertControllerWithTitle:title
                                 message:nil
                                 preferredStyle:UIAlertControllerStyleAlert];
    UIAlertAction* yesButton = [UIAlertAction
                                actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                style:UIAlertActionStyleDefault
                                handler:^(UIAlertAction * action) {
    }];
    [alert addAction:yesButton];
    [self presentViewController:alert animated:YES completion:nil];
    
    
}
-(void)playYoutubeVideo{
    [self performSelectorOnMainThread:@selector(centerLoadig) withObject:nil waitUntilDone:YES];
    
    NSString * youtube_link = [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"youtube_link"];
    _playerView.frame = CGRectMake(0, 0, delegate.windowWidth, itemimageHeight);
    //NSLog(@"Youtube link %@ \n vidoe id %@",youtube_link,[NSString stringWithFormat:@"%@",[self extractYoutubeIdFromLink:youtube_link]]);
    NSDictionary *playerVars = @{@"playsinline" : @1,@"origin" : @"https://youtu.be"};
    [_playerView loadWithVideoId:[NSString stringWithFormat:@"%@",[self extractYoutubeIdFromLink:youtube_link]] playerVars:playerVars];
    _playerView.delegate = self;
    [self.view addSubview:_playerView];
    
    
}
- (NSString *)extractYoutubeIdFromLink:(NSString *)link {
    NSString *regexString = @"((?<=(v|V)/)|(?<=be/)|(?<=(\\?|\\&)v=)|(?<=embed/))([\\w-]++)";
    NSRegularExpression *regExp = [NSRegularExpression regularExpressionWithPattern:regexString
                                                                            options:NSRegularExpressionCaseInsensitive
                                                                              error:nil];
    
    NSArray *array = [regExp matchesInString:link options:0 range:NSMakeRange(0,link.length)];
    if (array.count > 0) {
        NSTextCheckingResult *result = array.firstObject;
        return [link substringWithRange:result.range];
    }
    return nil;
}

#pragma youtube player delegate

- (void)playerViewDidBecomeReady:(WKYTPlayerView *)playerView{
    //NSLog(@"reay play video");
    [_playerView playVideo];
}
- (void)playerView:(WKYTPlayerView *)playerView receivedError:(WKYTPlayerError)error{
    [self stopLoading];
    UIAlertController * alert = [UIAlertController
                                 alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                 message:[delegate.languageDict objectForKey:@"somethingwrong"]
                                 preferredStyle:UIAlertControllerStyleAlert];
    UIAlertAction* yesButton = [UIAlertAction
                                actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                style:UIAlertActionStyleDefault
                                handler:^(UIAlertAction * action) {
    }];
    [alert addAction:yesButton];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)playerView:(WKYTPlayerView *)playerView didChangeToState:(WKYTPlayerState)state {
    //NSLog(@"state %ld",(long)state);
    switch (state) {
        case kWKYTPlayerStatePlaying:
            //NSLog(@"Started playback");
            [self stopLoading];
            _playerView.hidden = false;
            break;
        case kWKYTPlayerStatePaused:
            [self stopLoading];
            [UIApplication sharedApplication].statusBarHidden = NO;
            _playerView.hidden = true;
            break;
        default:
            break;
    }
}



-(void)callButtonTapped
{
    if(!ifcallButtonTapped){
        if ([[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]!=NULL)
        {
            ifcallButtonTapped = YES;
            NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
            NSString *urlString = [NSString stringWithFormat:@"%@pendingcount",restSiteURL];
            NSURL *url = [NSURL URLWithString:urlString];
            NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&seller_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"seller_id"]];
            NSLog(@"userUpdate1234:%@",userUpdate);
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
                NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                NSLog(@"responseDictionary, callbutton :%@",responseDictionary);
                if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                {
                    dispatch_async(dispatch_get_main_queue(), ^{
                        allow_user     =  [responseDictionary objectForKey:@"allow_user"];
                        NSLog(@"allow_user :%@",allow_user);
                        if ([[responseDictionary objectForKey:@"allow_user"]isEqualToString:@"true"]){
                            
                            [self showcallPopup:YES];
                            
                        }
                        else{
                            UIAlertController *controller = [UIAlertController alertControllerWithTitle:[delegate.languageDict objectForKey:@"alertss"]
                                                                                                message:@"You have Reached Maximum Communication Limit , Try tomorrow." preferredStyle: UIAlertControllerStyleAlert];
                            UIAlertAction *alertAction = [UIAlertAction actionWithTitle: [delegate.languageDict objectForKey:@"ok"]
                                                                                  style: UIAlertActionStyleDestructive
                                                                                handler: ^(UIAlertAction *action) {
                                ifcallButtonTapped = NO;
                                
                                
                            }];
                            [controller addAction: alertAction];
                            [self presentViewController: controller animated: YES completion: nil];
                        }
                        
                        
                        
                    });
                    
                }
            }];
            [dataTask resume];
        }
    }
    
}

-(void) showcallPopup:(BOOL) approveflag
{
    //    [_popupShow hideAnimated:YES];
    
    //  [delegate adminchecking];
    PopupView = [[[UIView alloc] init] autorelease];
    [PopupView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight)];
    [PopupView setBackgroundColor:[UIColor colorWithRed:0/255.0f green:0/255.0f blue:0/255.0f alpha:0.7f]];
    //    [self.navigationController setNavigationBarHidden:YES];
    //    [self.tabBarController.tabBar setHidden:YES];
    //    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    //    [self.view addSubview:PopupView];
    
    self.popupShow = [KOPopupView popupView];
    [self.popupShow hideAnimated:YES];
    [self.popupShow.handleView addSubview:PopupView];
    PopupView.center = CGPointMake(self.popupShow.handleView.frame.size.width/2.0,
                                   self.popupShow.handleView.frame.size.height/2.0);
    [_popupShow show];
    UIView *callView = [[UIView alloc]init];
    [callView setBackgroundColor:[UIColor whiteColor]];
    [callView setFrame:CGRectMake(10, (delegate.windowHeight/2)-240, delegate.windowWidth-20, 480)];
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
    
    NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
    paragraphStyle.lineSpacing = 50;
    NSString * htmlStr = [NSString stringWithFormat:@"<div style=\"font-family: %@;text-align:justify;width:%f;word-wrap:break-word; font-size: %i\">%@</div>",
                          appFontRegular,delegate.windowWidth-30,
                          19,
                          [[delegate.privacyDetailsDict objectForKey:@"privacy_content"]objectForKey:@"content"]];
    NSString *size = @"<header><meta name='viewport' content='width=device-width, initial-scale=1.0, maximum-scale=1.0, minimum-scale=1.0, user-scalable=no'></header>";
    NSString *htmlString = [[delegate.privacyDetailsDict objectForKey:@"privacy_content"]objectForKey:@"content"];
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
    [close_Btn addTarget:self action:@selector(closecallPopup) forControlEvents:UIControlEventTouchUpInside];
    [callView addSubview:close_Btn];
    
}

-(void)closealertpopup{
    PopupView = [[[UIView alloc] init] autorelease];
    [PopupView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight)];
    [PopupView setBackgroundColor:[UIColor colorWithRed:0/255.0f green:0/255.0f blue:0/255.0f alpha:0.7f]];
    //    [self.navigationController setNavigationBarHidden:YES];
    //    [self.tabBarController.tabBar setHidden:YES];
    //    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    //    [self.view addSubview:PopupView];
    
    self.popupShow = [KOPopupView popupView];
    [self.popupShow hideAnimated:YES];
    [self.popupShow.handleView addSubview:PopupView];
    PopupView.center = CGPointMake(self.popupShow.handleView.frame.size.width/2.0,
                                   self.popupShow.handleView.frame.size.height/2.0);
    [_popupShow show];
    UIView *callView = [[UIView alloc]init];
    [callView setBackgroundColor:[UIColor whiteColor]];
    [callView setFrame:CGRectMake(30, (delegate.windowHeight/2)-120, delegate.windowWidth-60, 250)];
    callView.layer.cornerRadius = 5.0;
    callView.clipsToBounds = YES;
    [PopupView addSubview:callView];
    
    UIImageView *alertImg = [[UIImageView alloc] initWithFrame:CGRectMake(100, 15, 25, 25)];
    alertImg.image = [UIImage imageNamed:@"security_alert.png"];
    [callView addSubview:alertImg];
    
    UILabel * headerLbl = [[[UILabel alloc]init]autorelease];
    [headerLbl setText:@"Alert Notice"];
    [headerLbl setTextColor: JoysaleColor];
    headerLbl.numberOfLines = 0;
    [headerLbl setFont:[UIFont fontWithName:appFontRegular size:16]];
   [headerLbl setFrame:CGRectMake(130 ,0, callView.frame.size.width-65, 55)];
    
    [callView addSubview:headerLbl];
    // Calculate the center position along the x-axis
  
    UILabel * lineLbl = [[[UILabel alloc]init]autorelease];
    [lineLbl setBackgroundColor:graycolor];
    [lineLbl setFrame:CGRectMake(15 ,55, callView.frame.size.width-30, 1)];
    [callView addSubview:lineLbl];
    
    UILabel * headerLbls = [[[UILabel alloc]init]autorelease];
    [headerLbls setText:@"You have Reached Maximum Communication Limit , Try tomorrow."];
    [headerLbls setTextColor: JoysaleColor];
    headerLbls.numberOfLines = 0;
    [headerLbls setFont:[UIFont fontWithName:appFontRegular size:16]];
    [headerLbls setFrame:CGRectMake(10 ,70, callView.frame.size.width-40, 55)];
    [callView addSubview:headerLbls];
    
    
    
    UIButton *close_Btn = [[UIButton alloc]init];
    [close_Btn setFrame:CGRectMake(0, 140, callView.frame.size.width, 40)];
    [close_Btn setBackgroundColor:JoysaleColor];
    //    close_Btn.layer.cornerRadius = 3.0f;
    close_Btn.clipsToBounds = true;
    [close_Btn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:16]];
    [close_Btn setTitleColor:whitecolor forState:UIControlStateNormal];
    [close_Btn setTitle:@"Ok" forState:UIControlStateNormal];
    //    [close_Btn setImage:[UIImage imageNamed:@"close-gray.png"] forState:UIControlStateNormal];
    [close_Btn addTarget:self action:@selector(closealertdismiss) forControlEvents:UIControlEventTouchUpInside];
    [callView addSubview:close_Btn];
}
-(void)closealertdismiss{

    ifchatButtonTapped = NO;

    [self.popupShow hideAnimated:YES];
    
}


-(void)closecallPopup{
    
    //    PopupView.hidden = YES;
    //    [self.navigationController setNavigationBarHidden:NO];
    [_popupShow hideAnimated:YES];
    if ([[NSUserDefaults standardUserDefaults] objectForKey:@"USERID"]!=NULL)
    {
        if ([[UIDevice currentDevice].model isEqualToString:@"iPhone"])
        {
            if (itemEnableFlag)
            {
                
                
                //NSLog(@"seller mobile no=>%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"mobile_no"]);
                [[NSUserDefaults standardUserDefaults] setValue:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"mobile_no"] forKey:@"mobile_no"] ;
                
                NSString *mobileNo = [NSString stringWithFormat:@"%@", [[[NSUserDefaults standardUserDefaults] objectForKey:@"mobile_no"] stringByReplacingOccurrencesOfString:@" " withString:@""]];
                //                   NSString *mobileNo = [NSString stringWithFormat:@"91", [[[NSUserDefaults standardUserDefaults] objectForKey:@"msg_call_no"] stringByReplacingOccurrencesOfString:@" " withString:@""]];
                NSString *phoneNumber;
                if ([mobileNo rangeOfString:@"+"].location == 0){
                    phoneNumber = [@"telprompt://" stringByAppendingString:mobileNo];
                }else{
                    phoneNumber = [@"telprompt://+" stringByAppendingString:mobileNo];
                }
                
                [[UIApplication sharedApplication] openURL:[NSURL URLWithString:phoneNumber] options:@{} completionHandler:nil];
                //                    myString = [NSString stringWithFormat:@"%@%@", one , two];
            }
            else
            {
                //                    [self performSelectorOnMainThread:@selector(showPendingapprovalAlert) withObject:nil waitUntilDone:YES];
            }
            
            
        }
        ifcallButtonTapped = NO;
    }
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

-(void) getProfileInfo
{
    if ([[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]!=NULL)
    {
        
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@profile",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&user_name=",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]];
        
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
            NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
            NSLog(@"responseDictionary, getprofile :%@",responseDictionary);
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                dispatch_async(dispatch_get_main_queue(), ^{
                    [delegate.UserDetailArray removeAllObjects];
                    [delegate.UserDetailArray addObjectsFromArray:[delegate.defensiveClassObj profileParsing:[responseDictionary objectForKey:@"result"]]];
                    
                    [[NSUserDefaults standardUserDefaults]setObject:[[delegate.UserDetailArray objectAtIndex:0]objectForKey:@"full_name"] forKey:@"full_name"];
                    [[NSUserDefaults standardUserDefaults]setObject:[[delegate.UserDetailArray objectAtIndex:0]objectForKey:@"user_img"] forKey:@"photo"];
                    [[NSUserDefaults standardUserDefaults]setObject:[[delegate.UserDetailArray objectAtIndex:0]objectForKey:@"mobile_no"] forKey:@"mobile_no"];
                    if([[[delegate.UserDetailArray objectAtIndex:0] objectForKey:@"show_mobile_no"]isEqualToString:@"true"]){
                        //     delegate.callTag = YES;
                        delegate.numberTag = YES;
                    }
                    else{
                        //    delegate.callTag = NO;
                        delegate.numberTag = NO;
                    }
                });
                
            }
        }];
        [dataTask resume];
    }
}



#pragma mark - Make offer popup

- (IBAction)closeMakeOffPopupButton:(id)sender {
    [self.view endEditing:YES];
    makeAnOfferBG.hidden = YES;
    MoreViewPopup.hidden = YES;
    [buttonsView setHidden:NO];
}

#pragma mark  Make offer Numberkeypad
-(void)doneWithNumberPad{
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector (keyboardWillHide:)
                                                 name: UIKeyboardWillHideNotification object:nil];
    
    [self.view endEditing:YES];
    
}

-(void)makeAnOfferPopup
{
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@checkItemstatus",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&item_id=%@",restAuth,[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex] objectForKey:@"id"]];
    [urlRequest setHTTPMethod:@"POST"];
    [urlRequest setURL:url];
    NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
    [urlRequest setHTTPBody:data1];
    NSURLSession *session = [NSURLSession sharedSession];
    NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        if(data!=nil){
            NSError *parseError = nil;
            NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
            NSLog(@"responseDictionary, makeoffer :%@",responseDictionary);
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                dispatch_async(dispatch_get_main_queue(), ^{
                    if (![[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]isEqualToString:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"seller_id"]])
                    {
                        if ([[responseDictionary objectForKey:@"item_approve"]intValue]==0)
                        {
                            UIAlertController *controller = [UIAlertController alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                                                                                message:@"Listing Posted. Waiting for Approval" preferredStyle: UIAlertControllerStyleAlert];
                            UIAlertAction *alertAction = [UIAlertAction actionWithTitle: [delegate.languageDict objectForKey:@"ok"]
                                                                                  style: UIAlertActionStyleDestructive
                                                                                handler: ^(UIAlertAction *action) {
                            }];
                            [controller addAction: alertAction];
                            [self presentViewController: controller animated: YES completion: nil];
                        }
                        else
                        {
                            [self makeanoffer];
                        }
                        
                    }
                    else
                    {
                        UIAlertController *controller = [UIAlertController alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                                                                           mmessage:@"Listing Posted. Waiting for Approval"preferredStyle: UIAlertControllerStyleAlert];
                        UIAlertAction *alertAction = [UIAlertAction actionWithTitle: [delegate.languageDict objectForKey:@"ok"]
                                                                              style: UIAlertActionStyleDestructive
                                                                            handler: ^(UIAlertAction *action) {
                        }];
                        [controller addAction: alertAction];
                        [self presentViewController: controller animated: YES completion: nil];
                    }
                });
                
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
//                [HSUtility adminDisable];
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
-(void)makeanoffer
{
    
    [self closePopup];
    
    NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
    if ([defaultuser objectForKey:@"USERID"]!=NULL)
    {
        if (itemEnableFlag)
        {
            [makeANOfferUserNameLabel setFont:[UIFont fontWithName:appFontBold size:16]];
            [MoreViewPopup setHidden:YES];
            [buttonsView setHidden:YES];
            [typeYourOfferTxtView setKeyboardType:UIKeyboardTypeNumberPad];
            //   [typeYourOfferTxtView setKeyboardType:UIKeyboardTypeDecimalPad];
            
            [makeAnOfferBG setBackgroundColor:[UIColor colorWithRed:0/255.0f green:0/255.0f blue:0/255.0f alpha:0.7f]];
            [makeAnOffUserImageView.layer setCornerRadius:35];
            [makeAnOfferBG setHidden:NO];
            if(is_iPhoneX)
            {
                makeAnOfferBG.frame = CGRectMake(0,-265, delegate.windowWidth, delegate.windowHeight);
            }
            else{
                makeAnOfferBG.frame = CGRectMake(0, -255, delegate.windowWidth, delegate.windowHeight);
            }
            //   makeAnOfferBG.frame = CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight);
            
            [self.view bringSubviewToFront:makeAnOfferBG];
            
            
            makeAnOffUserImageView.layer.borderWidth = 2;
            makeAnOffUserImageView.layer.borderColor = [UIColor whiteColor].CGColor;
            [makeAnOffUserImageView.layer setMasksToBounds:YES];
            [makeAnOffUserImageView sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"seller_img"]]]placeholderImage:[UIImage imageNamed:@"profilelogo.png"]];
            
            [makeANOfferUserNameLabel setTextColor:AppTextColor];
            [makeANOfferUserNameLabel setFont:[UIFont fontWithName:appFontRegular size:delegate.headingSize]];
            [makeANOfferUserNameLabel setTextAlignment:NSTextAlignmentCenter];
            [makeANOfferUserNameLabel setText:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"seller_name"]];
            [makeAnOfferTxtView setFont:[UIFont fontWithName:appFontRegular size:16]];
            
            [typeYourOfferTxtView setFont:[UIFont fontWithName:appFontRegular size:16]];
            
            [lblPlaceholder setFont:[UIFont fontWithName:appFontRegular size:16]];
            
        }
        else
        {
            //            [self performSelectorOnMainThread:@selector(showPendingapprovalAlert) withObject:nil waitUntilDone:YES];
        }
        
    }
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



- (IBAction)makeOfferSendButton:(id)sender
{
    [self.view endEditing:YES];
    
    NSString *offer_price =  [[NSString stringWithFormat:@"%@",typeYourOfferTxtView.text] stringByReplacingOccurrencesOfString:@"," withString:@""];
    
    NSString *trimmedString = [makeAnOfferTxtView.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    
    if ([typeYourOfferTxtView.text isEqualToString:@""]) {
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                     message:[delegate.languageDict objectForKey:@"Should not be Empty, Please Enter some text"]
                                     preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
        }];
        [alert addAction:yesButton];
        [self presentViewController:alert animated:YES completion:nil];
        
    }
    else if ([typeYourOfferTxtView.text isEqualToString:[delegate.languageDict objectForKey:@"type_your_offer"]] || [typeYourOfferTxtView.text  isEqualToString:@""]) {
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                     message:[delegate.languageDict objectForKey:@"Please fill all fields"]
                                     preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
        }];
        [alert addAction:yesButton];
        [self presentViewController:alert animated:YES completion:nil];
        
    }
    //    else if ([makeAnOfferTxtView.text isEqualToString:[delegate.languageDict objectForKey:@"type_your_message"]] || [trimmedString isEqualToString:@""]) {
    //        UIAlertController * alert = [UIAlertController
    //                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
    //                                     message:[delegate.languageDict objectForKey:@"Please fill all fields"]
    //                                     preferredStyle:UIAlertControllerStyleAlert];
    //        UIAlertAction* yesButton = [UIAlertAction
    //                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
    //                                    style:UIAlertActionStyleDefault
    //                                    handler:^(UIAlertAction * action) {
    //                                    }];
    //        [alert addAction:yesButton];
    //        [self presentViewController:alert animated:YES completion:nil];
    //
    //    }
    
    
    else if([offer_price compare:[NSString stringWithFormat:@"%@", [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"price"]] options:NSNumericSearch] == NSOrderedDescending)
    {
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                     message:[delegate.languageDict objectForKey:@"Offer price should less than product price"]
                                     preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
        }];
        [alert addAction:yesButton];
        [self presentViewController:alert animated:YES completion:nil];
        
        
    }
    else if([offer_price isEqualToString:[NSString stringWithFormat:@"%@", [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"price"]]])
    {
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                     message:[delegate.languageDict objectForKey:@"Offer price should less than product price"]
                                     preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
        }];
        [alert addAction:yesButton];
        [self presentViewController:alert animated:YES completion:nil];
        
        
    }
    //        else if([makeAnOfferTxtView.text length]>500){
    //        UIAlertController * alert = [UIAlertController
    //                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
    //                                     message:[delegate.languageDict objectForKey:@"Maximum 500 Character only allowed"]
    //                                     preferredStyle:UIAlertControllerStyleAlert];
    //        UIAlertAction* yesButton = [UIAlertAction
    //                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
    //                                    style:UIAlertActionStyleDefault
    //                                    handler:^(UIAlertAction * action) {
    //                                    }];
    //        [alert addAction:yesButton];
    //        [self presentViewController:alert animated:YES completion:nil];
    //
    //    }
    else if([typeYourOfferTxtView.text intValue]==0 && [typeYourOfferTxtView.text length]<=1)
    {
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                     message:[delegate.languageDict objectForKey:@"entervalidprice"]
                                     preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
        }];
        [alert addAction:yesButton];
        [self presentViewController:alert animated:YES completion:nil];
        
    }
    else
    {
        [makeoffersendBtn setEnabled:NO];
        [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
        [self getChatIdValue];
        //        if (trimmedString.length != 0)
        //        {
        //            [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
        //            [self getChatIdValue];
        //        }
    }
    [self.view endEditing:YES];
}

-(void) sendChatAfterId
{
    if(productBlocked){
        [self showPendingapprovalAlert];
    }
    else{
        //    UITextView * textView = (UITextView*)[self.view viewWithTag:999];
        NSMutableDictionary *dict = [NSMutableDictionary dictionary];
        NSMutableDictionary *messagedict = [NSMutableDictionary dictionary];
        NSDate * currentDate = [NSDate date];
        // [messagedict setObject:makeAnOfferTxtView.text forKey:@"message"];
        [messagedict setObject:[NSString stringWithFormat:@"%@/%@",userURL,[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"seller_img"]] forKey:@"userImage"];
        [messagedict setObject:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"seller_name"] forKey:@"userName"];
        
        [messagedict setObject:[dateFormatter stringFromDate:currentDate] forKey:@"chatTime"];
        //  [dict setObject:messagedict forKey:@"message"];
        [dict setObject:@"demo" forKey:@"receiverId"];
        [dict setObject:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"seller_name"] forKey:@"senderId"];
        //[socketIO sendEvent:@"message" withData:dict];
        
        NSString *offer_price = [[NSString stringWithFormat:@"%@",typeYourOfferTxtView.text] stringByReplacingOccurrencesOfString:@"," withString:@""];
        //NSLog(@"price withoutcommas ==> %@",offer_price);
        
        time_t unixTime = (time_t) [[NSDate date] timeIntervalSince1970];
        
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@Sendofferreq",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate =[NSString stringWithFormat:@"%@&sender_id=%@&source_id=%@&chat_id=%@&created_date=%@&offer_price=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"id"],chatIDValue,[NSString stringWithFormat:@"%ld",unixTime],offer_price];
        NSLog(@"offerpriceparam :%@",userUpdate);
        
        //create the Method "GET" or "POST"
        [urlRequest setHTTPMethod:@"POST"];
        [urlRequest setURL:url];
        //Convert the String to Data
        NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
        
        //loader
        [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
        
        //Apply the data to the body
        [urlRequest setHTTPBody:data1];
        
        NSURLSession *session = [NSURLSession sharedSession];
        NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
            [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
            if(data!=nil){
                NSError *parseError = nil;
                NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                NSLog(@"responseDictionary111 :%@",responseDictionary);
                if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                {
                    dispatch_async(dispatch_get_main_queue(), ^{
                        makeAnOfferBG.hidden = YES;
                        MoreViewPopup.hidden = YES;
                        [buttonsView setHidden:NO];
                        [lblPlaceholder setHidden:NO];
                        typeYourOfferTxtView.text = @"";
                        makeAnOfferTxtView.text = @"";
                        [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                        
                        UIAlertController * alert = [UIAlertController
                                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                                     message:[delegate.languageDict objectForKey:@"message_send_successfully"]
                                                     preferredStyle:UIAlertControllerStyleAlert];
                        UIAlertAction* yesButton = [UIAlertAction
                                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                    style:UIAlertActionStyleDefault
                                                    handler:^(UIAlertAction * action) {
                        }];
                        [alert addAction:yesButton];
                        [self presentViewController:alert animated:YES completion:nil];
                        
                        [makeoffersendBtn setEnabled:true];
                    });
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    
                    dispatch_async(dispatch_get_main_queue(), ^{
                        UIAlertController * alert = [UIAlertController
                                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                                     message:[delegate.languageDict objectForKey:@"somethingwrong"]
                                                     preferredStyle:UIAlertControllerStyleAlert];
                        UIAlertAction* yesButton = [UIAlertAction
                                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                    style:UIAlertActionStyleDefault
                                                    handler:^(UIAlertAction * action) {
                        }];
                        [alert addAction:yesButton];
                        [self presentViewController:alert animated:YES completion:nil];
                        
                        [makeoffersendBtn setEnabled:true];
                        typeYourOfferTxtView.text = @"";
                        makeAnOfferTxtView.text = @"";
                        [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                        
                    });
                    
                    
                    [HSUtility adminDisable];
                }
                //            else
                //            {
                //                dispatch_async(dispatch_get_main_queue(), ^{
                //                    UIAlertController * alert = [UIAlertController
                //                                                 alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                //                                                 message:[delegate.languageDict objectForKey:@"somethingwrong"]
                //                                                 preferredStyle:UIAlertControllerStyleAlert];
                //                    UIAlertAction* yesButton = [UIAlertAction
                //                                                actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                //                                                style:UIAlertActionStyleDefault
                //                                                handler:^(UIAlertAction * action) {
                //                    }];
                //                    [alert addAction:yesButton];
                //                    [self presentViewController:alert animated:YES completion:nil];
                //
                //                    [makeoffersendBtn setEnabled:true];
                //                    typeYourOfferTxtView.text = @"";
                //                    makeAnOfferTxtView.text = @"";
                //                    [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                //
                //                });
                //            }
            }
        }];
        [dataTask resume];
    }
}

#pragma mark - Loading Progresswheel Initialize (makeOffer send & Buynow)

-(void) loadingIndicator{
    _multiColorLoader=[[BLMultiColorLoader alloc]init];
    _multiColorLoader.lineWidth = 4.0;
    _multiColorLoader.colorArray = [NSArray arrayWithObjects:JoysaleColor, nil];
    [_multiColorLoader setFrame:CGRectMake((delegate.windowWidth/2)-15, (delegate.windowHeight-150)/2, 30, 30)];
    [_multiColorLoader startAnimation];
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
    [self.view addSubview:_multiColorLoader];
}
-(void) centerLoadig{
    _multiColorLoader.colorArray = [NSArray arrayWithObjects:AppThemeColor, nil];
    [_multiColorLoader setFrame:CGRectMake((delegate.windowWidth/2)-15, (delegate.windowHeight/2)-15, 30, 30)];
    [_multiColorLoader setHidden:NO];
    [_multiColorLoader startAnimation];
    [self.view setUserInteractionEnabled:NO];
    [makeOffbgBtn setEnabled:NO];
    [self.view addSubview:_multiColorLoader];
}
-(void) startLoadig
{
    //    [_multiColorLoader setFrame:CGRectMake(10, 10, 15, 15)];
    [_multiColorLoader setHidden:NO];
    [self.view bringSubviewToFront:_multiColorLoader];
    [_multiColorLoader startAnimation];
    [self.view setUserInteractionEnabled:NO];
    [makeOffbgBtn setEnabled:NO];
}
-(void) stopLoading
{
    dispatch_async(dispatch_get_main_queue(), ^{
        
        [_multiColorLoader setHidden:YES];
        [_multiColorLoader stopAnimation];
        [makeOffbgBtn setEnabled:YES];
        [self.view setUserInteractionEnabled:YES];
    });
    
}


-(void) loadingbuynowIndicator
{
    _buyNowmultiColorLoader=[[BLMultiColorLoader alloc]init];
    _buyNowmultiColorLoader.lineWidth = 4.0;
    _buyNowmultiColorLoader.colorArray = [NSArray arrayWithObjects:AppThemeColor, nil];
    [_buyNowmultiColorLoader setFrame:CGRectMake((delegate.windowWidth/2)-7.5, (delegate.windowHeight/2)-15, 30, 30)];
    [_buyNowmultiColorLoader startAnimation];
    [_buyNowmultiColorLoader setHidden:YES];
    [_buyNowmultiColorLoader stopAnimation];
    [self.view addSubview:_buyNowmultiColorLoader];
}

-(void) startBuynowLoading
{
    [_buyNowmultiColorLoader setHidden:NO];
    [_buyNowmultiColorLoader startAnimation];
    [self.view setUserInteractionEnabled:NO];
}
-(void) stopBuynowLoading
{
    [_buyNowmultiColorLoader setHidden:YES];
    [_buyNowmultiColorLoader stopAnimation];
    [self.view setUserInteractionEnabled:YES];
}

#pragma mark  Parsing Function for chat id make offer
-(void) getChatIdValue_chat
{
    
    
    
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@getchatid",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    //    NSString *userUpdate =[NSString stringWithFormat:@"%@&sender_id=%@&receiver_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"seller_id"]];
    
    NSString *userUpdate =[NSString stringWithFormat:@"%@&sender_id=%@&receiver_id=%@&product_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"seller_id"],[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"id"]];
    
    
    
    
    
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
            NSLog(@"responseDictionary, getchat :%@",responseDictionary);
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                productBlocked = NO;
                if([[responseDictionary objectForKey:@"product_blocked"] isEqualToString:@"true"]){
                    productBlocked = YES;
                }
                dispatch_async(dispatch_get_main_queue(), ^{
                    chatIDValue = [responseDictionary objectForKey:@"chat_id"];
                });
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
//                [HSUtility adminDisable];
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
-(void) getChatIdValue
{
    
    
    
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@getchatid",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    //    NSString *userUpdate =[NSString stringWithFormat:@"%@&sender_id=%@&receiver_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"seller_id"]];
    
    NSString *userUpdate =[NSString stringWithFormat:@"%@&sender_id=%@&receiver_id=%@&product_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"seller_id"],[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"id"]];
    
    
    
    
    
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
            NSLog(@"responseDictionary, getchat2 :%@",responseDictionary);
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                productBlocked = NO;
                if([[responseDictionary objectForKey:@"product_blocked"] isEqualToString:@"true"]){
                    productBlocked = YES;
                }
                dispatch_async(dispatch_get_main_queue(), ^{
                    chatIDValue = [responseDictionary objectForKey:@"chat_id"];
                    [self sendChatAfterId];
                });
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
//                [HSUtility adminDisable];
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

#pragma mark - redirect to Other class
#pragma mark  Comment Perfomance

-(void) commentButtonTapped:(id) sender
{
    
    NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
    if ([defaultuser objectForKey:@"USERID"]!=NULL)
    {
        reloadFlag = YES;
        CommentPage * commentPagePageObj = [[CommentPage alloc]initWithNibName:@"CommentPage" bundle:nil];
        [commentPagePageObj loadingComment:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"id"]];
        
        [self.navigationController pushViewController:commentPagePageObj animated:NO];
        [commentPagePageObj release];
    }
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

#pragma mark Edit product

-(void)editButtonTapped:(id)sender
{
    
    NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
    if ([defaultuser objectForKey:@"USERID"]!=NULL)
    {
        
        [self.tabBarController.tabBar setHidden:YES];
        [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
        delegate.editFlag = YES;
        delegate.superstr = @"";
        delegate.filterchk = @"";
        [[NSUserDefaults standardUserDefaults] setValue:@"edit" forKey:@"view_from"];
        [delegate.removedItemArray removeAllObjects];
        AddProductDetails * addproductPageDetailsObj = [[AddProductDetails alloc]initWithNibName:@"AddProductDetails" bundle:nil];
        [self.navigationController pushViewController:addproductPageDetailsObj animated:YES];
        [addproductPageDetailsObj release];
    }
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

- (void)loadAdMobIntersBanner
{
    //    admob1 = [[NSUserDefaults standardUserDefaults] objectForKey:@"interstitial_key"];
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

#pragma mark  redirect to profile

-(void)usergesterAction:(UITapGestureRecognizer *) sender
{
    if([[NSString stringWithFormat:@"%ld",(long)(UIGestureRecognizer*)[sender.view tag]] intValue]==0){
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                     message:[delegate.languageDict objectForKey:@"user_not_registered_yet"]
                                     preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
        }];
        [alert addAction:yesButton];
        [self presentViewController:alert animated:YES completion:nil];
        
        
    }else{
        if(itemEnableFlag){
            reloadFlag = NO;
            
            //        UINavigationController * vc = [delegate.tabViewControllerObj.tabBarController.viewControllers objectAtIndex:delegate.tabID];
            [delegate.userIDArray removeAllObjects];
            [delegate.userIDArray addObject:[NSString stringWithFormat:@"%ld",(long)(UIGestureRecognizer*)[sender.view tag]]];
            ProfileDetailPage * newprofilePageObj = [[ProfileDetailPage alloc]init] ;
            [newprofilePageObj loadingUserDetails:[NSString stringWithFormat:@"%ld",(long)(UIGestureRecognizer*)[sender.view tag]]];
            
            [self.navigationController pushViewController:newprofilePageObj animated:NO];
        }else{
            [delegate.userIDArray removeAllObjects];
            [delegate.userIDArray addObject:[NSString stringWithFormat:@"%ld",(long)(UIGestureRecognizer*)[sender.view tag]]];
            ProfileDetailPage * newprofilePageObj = [[ProfileDetailPage alloc]init] ;
            [newprofilePageObj pageFrom: @"item"];
            [newprofilePageObj loadingUserDetails:[NSString stringWithFormat:@"%ld",(long)(UIGestureRecognizer*)[sender.view tag]]];
            [self.navigationController pushViewController:newprofilePageObj animated:NO];
            ProfilePopUp = TRUE;
        }}
}

#pragma mark  redirect to messagedetailpage for chat with seller

-(void)contactSellerPopup
{
    
    if(!ifchatButtonTapped)
    {
        ifchatButtonTapped = YES;
        if ([[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]!=NULL)
        {
            
            NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
            NSString *urlString = [NSString stringWithFormat:@"%@pendingcount",restSiteURL];
            NSURL *url = [NSURL URLWithString:urlString];
            NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&seller_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"seller_id"]];
            NSLog(@"userUpdate1234 :%@",userUpdate);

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
                NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                NSLog(@"responseDictionary, contactseller :%@",responseDictionary);
                if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                {
                    dispatch_async(dispatch_get_main_queue(), ^{
                        allow_user     =  [responseDictionary objectForKey:@"allow_user"];
                        NSLog(@"allow_user :%@",allow_user);
                        if ([[responseDictionary objectForKey:@"allow_user"]isEqualToString:@"true"]){
                            
                            delegate.backact = NO;
                          
                            [self showchatPopup:YES];
                        
                        }
                        else{
    //                        UIAlertController *controller = [UIAlertController alertControllerWithTitle:[delegate.languageDict objectForKey:@"alertss"]
    //                                                                                            message:@"You have Reached Maximum Communication Limit , Try tomorrow." preferredStyle: UIAlertControllerStyleAlert];
    //                        UIAlertAction *alertAction = [UIAlertAction actionWithTitle: [delegate.languageDict objectForKey:@"ok"]
    //                                                                              style: UIAlertActionStyleDestructive
    //                                                                            handler: ^(UIAlertAction *action) {
    //                        }];
    //                        [controller addAction: alertAction];
    //                        [self presentViewController: controller animated: YES completion: nil];
                            [self closealertpopup];
                        }
                            
                      
                        
                    });
                    
                }
            }];
            [dataTask resume];
        }   
    }
}

#pragma mark  Show Sucessful popup

-(void) showchatPopup:(BOOL) approveflag
{
//    [_popupShow hideAnimated:YES];

    chatIDValue = @"";
    //  [delegate adminchecking];
//    [self performSelectorOnMainThread:@selector(getChatIdValue_chat) withObject:nil waitUntilDone:YES];
//    [self getChatIdValue_chat];
    PopupView = [[[UIView alloc] init] autorelease];
    [PopupView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight)];
    [PopupView setBackgroundColor:[UIColor colorWithRed:0/255.0f green:0/255.0f blue:0/255.0f alpha:0.7f]];
//    [self.navigationController setNavigationBarHidden:YES];
//    [self.tabBarController.tabBar setHidden:YES];
//    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
//    [self.view addSubview:PopupView];
    
    self.popupShow = [KOPopupView popupView];
    [self.popupShow hideAnimated:YES];
    [self.popupShow.handleView addSubview:PopupView];
    PopupView.center = CGPointMake(self.popupShow.handleView.frame.size.width/2.0,
                                       self.popupShow.handleView.frame.size.height/2.0);
    [_popupShow show];
    UIView *callView = [[UIView alloc]init];
    [callView setBackgroundColor:[UIColor whiteColor]];
    [callView setFrame:CGRectMake(10, (delegate.windowHeight/2)-240, delegate.windowWidth-20, 480)];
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

    NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
    paragraphStyle.lineSpacing = 50;
    NSString *size = @"<header><meta name='viewport' content='width=device-width, initial-scale=1.0, maximum-scale=1.0, minimum-scale=1.0, user-scalable=no'></header>";
    NSString *htmlString = [[delegate.privacyDetailsDict objectForKey:@"privacy_content"]objectForKey:@"content"];
    [webView loadHTMLString:[size stringByAppendingString:htmlString] baseURL:nil];
    [callView addSubview:webView];
    
    //        UITextView * couriernamelbl = [[[UITextView alloc] init] autorelease];
    ////        [couriernamelbl setFont:[UIFont fontWithName:appFontRegular size:20]];
    ////    couriernamelbl.font = [UIFont fontWithName:appFontRegular size:22];
    //        [couriernamelbl setTextColor:headercolor];
    //        NSString *htmlString = [NSString stringWithFormat:@"%@",[[delegate.privacyDetailsDict objectForKey:@"privacy_content"]objectForKey:@"content"]];
    //            NSAttributedString *attributedString = [[NSAttributedString alloc]
    //                      initWithData: [htmlString dataUsingEncoding:NSUnicodeStringEncoding]
    //                           options: @{ NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType }
    //                documentAttributes: nil
    //                             error: nil
    //            ];
    //        [couriernamelbl setAttributedText:attributedString];
    //        NSString *textViewText = couriernamelbl.text;
    //
    //           NSMutableAttributedString *attriString = [[NSMutableAttributedString alloc] initWithString:textViewText];
    //           NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
    //           paragraphStyle.lineSpacing = 15;
    //           NSDictionary *dict = @{NSParagraphStyleAttributeName : paragraphStyle };
    //           [attriString addAttributes:dict range:NSMakeRange(0, [textViewText length])];
    //
    //           couriernamelbl.attributedText = attriString;
    //    //    [couriernamelbl setText:[NSString stringWithFormat:@"%@",[[delegate.privacyDetailsDict objectForKey:@"privacy_content"]objectForKey:@"content"]]];
    //
    //        [couriernamelbl setEditable:NO];
    //    //    [couriernamelbl setTag:101];
    //        [couriernamelbl setFrame:CGRectMake(0, 60, 315 , 210)];
    //        [couriernamelbl setDelegate:self];
    //        [callView addSubview:couriernamelbl];
    
    
    UIButton *close_Btn = [[UIButton alloc]init];
    [close_Btn setFrame:CGRectMake(0, 440, callView.frame.size.width, 40)];
    [close_Btn setBackgroundColor:JoysaleColor];
//    close_Btn.layer.cornerRadius = 3.0f;
    close_Btn.clipsToBounds = true;
    [close_Btn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:16]];
    [close_Btn setTitleColor:whitecolor forState:UIControlStateNormal];
    [close_Btn setTitle:@"Ok continue to chat or call" forState:UIControlStateNormal];
    //    [close_Btn setImage:[UIImage imageNamed:@"close-gray.png"] forState:UIControlStateNormal];
    [close_Btn addTarget:self action:@selector(closechatPopup) forControlEvents:UIControlEventTouchUpInside];
    [callView addSubview:close_Btn];
    
    
}


-(void)closechatPopup
{
//    PopupView.hidden = YES;
//    [self.navigationController setNavigationBarHidden:NO];
    [self.popupShow hideAnimated:YES];
//    [self.view setUserInteractionEnabled:NO];
    if ([[NSUserDefaults standardUserDefaults] objectForKey:@"USERID"]!=NULL)
    {
        if([[NSString stringWithFormat:@"%@",chatIDValue] isEqualToString:@""]){        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
            NSString *urlString = [NSString stringWithFormat:@"%@getchatid",restSiteURL];
            NSURL *url = [NSURL URLWithString:urlString];
        //    NSString *userUpdate =[NSString stringWithFormat:@"%@&sender_id=%@&receiver_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"seller_id"]];
            
                NSString *userUpdate =[NSString stringWithFormat:@"%@&sender_id=%@&receiver_id=%@&product_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"seller_id"],[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"id"]];

            
            
            
            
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
                    NSLog(@"responseDictionary, closechat :%@",responseDictionary);
                    if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                    {
                        productBlocked = NO;
                        if([[responseDictionary objectForKey:@"product_blocked"] isEqualToString:@"true"]){
//                            productBlocked = YES;
                        }
                        dispatch_async(dispatch_get_main_queue(), ^{
                            chatIDValue = [responseDictionary objectForKey:@"chat_id"];
                            [self ClosechatIDpopup];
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
        }else{
            delegate.hideBarFromDetailpage = YES;
            welcomeScreen * pageObj = [[welcomeScreen alloc]initWithNibName:@"welcomeScreen" bundle:nil];
            [pageObj setModalPresentationStyle:UIModalPresentationFullScreen];
            
            [self.view.window.rootViewController presentViewController:pageObj animated:YES completion:nil];
            //        [self.navigationController pushViewController:pageObj animated:YES];
            //        [pageObj release];
        }
    }else{
        delegate.hideBarFromDetailpage = YES;
        welcomeScreen * pageObj = [[welcomeScreen alloc]initWithNibName:@"welcomeScreen" bundle:nil];
        [pageObj setModalPresentationStyle:UIModalPresentationFullScreen];
        [self.view.window.rootViewController presentViewController:pageObj animated:YES completion:nil];
    }
    
    ifchatButtonTapped = NO;
}
-(void)ClosechatIDpopup{
    
    PopupView.hidden = YES;
    //    [self.navigationController setNavigationBarHidden:NO];
    NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
    [self.view setUserInteractionEnabled:YES];

    if ([defaultuser objectForKey:@"USERID"]!=NULL)
    {
        [self closePopup];
        
        if(productBlocked){
            [self showPendingapprovalAlert];
        }else{
        [delegate.receiverdataArray replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"seller_id"]]];
        [delegate.receiverdataArray replaceObjectAtIndex:1 withObject:[NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"seller_name"]]];
//        [delegate.receiverdataArray replaceObjectAtIndex:2 withObject:[NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"seller_img"]]];
            [delegate.receiverdataArray replaceObjectAtIndex:2 withObject:[NSString stringWithFormat:@"%@",[[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"photos"]objectAtIndex:0]objectForKey:@"item_url_main_350"]]];
            
        [delegate.receiverdataArray replaceObjectAtIndex:3 withObject:[NSString stringWithFormat:@"item"]];
        [delegate.receiverdataArray replaceObjectAtIndex:4 withObject:[NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"id"]]];
        [delegate.receiverdataArray replaceObjectAtIndex:5 withObject:[NSString stringWithFormat:@"%@",[[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"photos"] objectAtIndex:0] objectForKey:@"item_url_main_350"]]];
        [delegate.receiverdataArray replaceObjectAtIndex:6 withObject:[NSString stringWithFormat:@"%@",[delegate attributestringtostring:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"item_title"]]]];
        [delegate.receiverdataArray replaceObjectAtIndex:7 withObject:[NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"seller_name"]]];
        [delegate.receiverdataArray replaceObjectAtIndex:8 withObject:[NSString stringWithFormat:@"%@",chatIDValue]];

        delegate.sendAboutMessage = YES;
            reloadFlag = YES;
        MessageDetailPage * messageDetailPageObj = [[MessageDetailPage alloc]initWithNibName:@"MessageDetailPage" bundle:nil];
        [messageDetailPageObj getChatId:delegate.receiverdataArray index:0 pageFrom:@"item"];
        messageDetailPageObj.view_from = @"item";
        [self.navigationController pushViewController:messageDetailPageObj animated:YES];
        [messageDetailPageObj release];
        }
    }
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
#pragma  mark  redirect to CreateExchange

-(void) swapButtonTapped
{
    [self closePopup];
    NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
    
    reloadFlag = NO;
    if ([defaultuser objectForKey:@"USERID"]!=NULL)
    {
        if (itemEnableFlag) {
            if(delegate.interstitialAdFlag){
            [self loadAdMobIntersBannerAd];
            }else{
                CreateExchangePage * createExchangePageObj = [[CreateExchangePage alloc]initWithNibName:@"CreateExchangePage" bundle:nil];
            [createExchangePageObj getExchangePageDate:[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]];
            [self.navigationController pushViewController:createExchangePageObj animated:YES];
            [createExchangePageObj release];
            }
            
        }
        
    }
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
- (void)loadAdMobIntersBannerAd
{
 //markmsdsolai
    GADRequest *request = [GADRequest request];
    
    [GADInterstitialAd loadWithAdUnitID:view_on_mapads
                                request:request
                      completionHandler:^(GADInterstitialAd *ad, NSError *error) {
      if (error) {
        //NSLog(@"Failed to load interstitial ad with error: %@", [error localizedDescription]);
        return;
      }
      self.interstitial = ad;
      self.interstitial.fullScreenContentDelegate = self;
        [_interstitial presentFromRootViewController:self];

    }];

}

/// Tells the delegate that the ad failed to present full screen content.
- (void)ad:(nonnull id<GADFullScreenPresentingAd>)ad
didFailToPresentFullScreenContentWithError:(nonnull NSError *)error {
    //NSLog(@"Ad did fail to present full screen content.");
}

/// Tells the delegate that the ad presented full screen content.
- (void)adDidPresentFullScreenContent:(nonnull id<GADFullScreenPresentingAd>)ad {
    //NSLog(@"Ad did present full screen content.");
}

/// Tells the delegate that the ad dismissed full screen content.
- (void)adDidDismissFullScreenContent:(nonnull id<GADFullScreenPresentingAd>)ad {
    //ad dismissed
    if(Interestialad){
        Interestialad = NO;
        [self.popup setHidden:YES];
            double latitude = self.latitude;  // Change to your desired latitude
            double longitude = self.longitude;  // Change to your desired longitude
            NSLog(@"ExtractedLatitude: %f", self.latitude);
            NSLog(@"Extractedlongitude: %f", self.longitude);
        
            // Google Maps URL scheme
            NSString *googleMapsUrlString = [NSString stringWithFormat:@"comgooglemaps://?q=%f,%f", latitude, longitude];
            NSURL *googleMapsUrl = [NSURL URLWithString:googleMapsUrlString];
        
            if ([[UIApplication sharedApplication] canOpenURL:googleMapsUrl]) {
                // Google Maps is installed
                [[UIApplication sharedApplication] openURL:googleMapsUrl options:@{} completionHandler:nil];
            } else {
                // If Google Maps isn't installed, open in Safari
                NSString *safariUrlString = [NSString stringWithFormat:@"https://maps.google.com/?q=%f,%f", latitude, longitude];
                NSURL *safariUrl = [NSURL URLWithString:safariUrlString];
        
                [[UIApplication sharedApplication] openURL:safariUrl options:@{} completionHandler:nil];
            }
    }else{
        CreateExchangePage * createExchangePageObj = [[CreateExchangePage alloc]initWithNibName:@"CreateExchangePage" bundle:nil];
        [createExchangePageObj getExchangePageDate:[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]];
        [self.navigationController pushViewController:createExchangePageObj animated:YES];
        [createExchangePageObj release];
    }
    
   
}

#pragma  mark  redirect To PromotionPage (User promoted product detail)

-(void) redirectToPromoPage
{
    NSMutableArray * productDetailArray = [[[NSMutableArray alloc] init] autorelease];
    [productDetailArray addObject:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"id"]];
    [productDetailArray addObject:[delegate attributestringtostring:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"item_title"]]];
    if([[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"photos"] count]==0){
        [productDetailArray addObject:@""];
    }else{
        [productDetailArray addObject:[[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"photos"] objectAtIndex:0] objectForKey:@"item_url_main_350"]];
    }
    
    //    UINavigationController * vc = [delegate.tabViewControllerObj.tabBarController.viewControllers objectAtIndex:delegate.tabID];
    
    
    createPromotion * pageObj = [[createPromotion alloc]initWithNibName:@"createPromotion" bundle:nil];
    [pageObj loadproductHeaderValues:productDetailArray];
    [self.navigationController pushViewController:pageObj animated:FALSE];
    [pageObj release];
}
#pragma  mark  buynow (dataparsing)

-(void) redirectBuynow
{
    
    
    NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
    if ([defaultuser objectForKey:@"USERID"]!=NULL)
    {
        if(buyNowFlag){
            if (itemEnableFlag)
            {
                buyNowFlag = NO; //disable
                [self performSelectorOnMainThread:@selector(startBuynowLoading) withObject:nil waitUntilDone:YES];
                //NSLog(@"[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]:%@",[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]);
                
                [self apigetShippingAddress:apiusername api_password:apipassword user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] item_id:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex] objectForKey:@"id"]];
           
                
            }
            else
            {
//                [self performSelectorOnMainThread:@selector(showPendingapprovalAlert) withObject:nil waitUntilDone:YES];
            }
        }
        
    }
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
-(void) apigetShippingAddress:(NSString *)api_username api_password:(NSString *)api_password user_id:(NSString *)user_id item_id:(NSString *)item_id
{
    delegate.offerPayment = NO;
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@getShippingAddress",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&item_id=%@",restAuth,user_id,item_id];
    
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
            NSLog(@"responseDictionary, shippingaddress :%@",responseDictionary);
            if(!buyNowFlag)
            {
                buyNowFlag=YES;
                NSMutableDictionary * buynowDict = [[NSMutableDictionary alloc]init];
                [buynowDict setObject:[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex] forKey:@"item"];
                [buynowDict setObject:@"" forKey:@"address"];
                [delegate.buynowArray removeAllObjects];
                [delegate.buynowArray addObject:buynowDict];
                if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                {
                    dispatch_async(dispatch_get_main_queue(), ^{
                        [self redirecttoSelectShipping];
                    });
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
//                    [HSUtility adminDisable];
                    if ([responseDictionary objectForKey:@"deleted_user"] != nil) {
                        deleted_user = [responseDictionary objectForKey:@"deleted_user"];
                        if (deleted_user) {
                            [HSUtility DeletedAccount];
                        }
                        
                    }else{
                        [HSUtility adminDisable];
                    }
                }else{
                    dispatch_async(dispatch_get_main_queue(), ^{
                        buyNowFlag=YES;
                        [self redirecttoaddShipping];
                    });
                }
            }
        }
    }];
    [dataTask resume];
}

#pragma  mark  redirect To buynow (shipping/addshipping)

-(void) redirecttoSelectShipping
{
    //    NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
    //    if ([defaultuser objectForKey:@"USERID"]!=NULL)
    //    {
    //                selectShipping * ShowAddressPageObj = [[selectShipping alloc]init];
    //                [self.navigationController pushViewController:ShowAddressPageObj animated:YES];
    //                [ShowAddressPageObj release];
    //    }
}
-(void) redirecttoaddShipping
{
    //    NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
    //    if ([defaultuser objectForKey:@"USERID"]!=NULL)
    //    {
    //                AddEditAddress * addeditAddressObj = [[AddEditAddress alloc]initWithNibName:@"AddEditAddress" bundle:nil];
    //                addeditAddressObj.isFirst = true;
    //                NSMutableArray * newaddress = [[NSMutableArray alloc] init];
    //                [addeditAddressObj loadaddressValues:newaddress type:@"new" buynow:@"YES"];
    //                [self.navigationController pushViewController:addeditAddressObj animated:YES];
    //                [addeditAddressObj release];
    //    }
}
#pragma  mark  redirect To PromotionPage (Promote own product)

-(void) redirectToPromoDetailPage
{
    PromotionDetail * pageObj = [[PromotionDetail alloc]initWithNibName:@"PromotionDetail" bundle:nil];
    [pageObj loadPromoteValues:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"id"]];
    [self.navigationController pushViewController:pageObj animated:FALSE];
    [pageObj release];
}

#pragma  mark  redirect To Insights (view details)

-(void) redirectToInsightsPage
{
    InsightsPage * pageObj = [[InsightsPage alloc]initWithNibName:@"InsightsPage" bundle:nil];
    pageObj.item_id = [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"id"];
    pageObj.promoted = insightPromotion;
    
    [self.navigationController pushViewController:pageObj animated:FALSE];
    [pageObj release];
}


#pragma  mark - Again sell sold out products

-(void) backToSale
{
    
    [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
    if([[NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"item_status"]] isEqualToString:@"Expired"])
    {
        [self expiredToBacktoSale];
    }
    
    else
    {
        [self closePopup];
        
        
        NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
        
        if ([defaultuser objectForKey:@"USERID"]!=NULL)
        {
            
            NSString * message;
            
            message = @"Kindly buy the Ad subscription to reactivate your Ad OR if you already have subscription balance it will be deducted \n\nClick OK to continue";
            
            
    //        UIAlertController * alert = [UIAlertController
    //                                         alertControllerWithTitle:message
    //                                         message:[message lowercaseString]
    //                                         preferredStyle:UIAlertControllerStyleAlert];
    //
    //
    //
    //            NSMutableParagraphStyle *paraStyle = [[NSMutableParagraphStyle alloc] init];
    //            paraStyle.alignment = NSTextAlignmentLeft;
    //
    //            NSMutableAttributedString *atrStr = [[NSMutableAttributedString alloc] initWithString:[message lowercaseString] attributes:@{NSParagraphStyleAttributeName:paraStyle,NSFontAttributeName:[UIFont systemFontOfSize:13.0]}];
    //
    //            [alert setValue:atrStr forKey:@"attributedMessage"];
    //            [self.view.window.rootViewController presentViewController:alert animated:YES completion:nil];
            
            UIAlertController * alert = [UIAlertController
                                         alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                         message:message
                                         preferredStyle:UIAlertControllerStyleAlert];
          
          NSMutableParagraphStyle *paraStyle = [[NSMutableParagraphStyle alloc] init];
          paraStyle.alignment = NSTextAlignmentLeft;

          NSMutableAttributedString *atrStr = [[NSMutableAttributedString alloc] initWithString:message attributes:@{NSParagraphStyleAttributeName:paraStyle,NSFontAttributeName:[UIFont systemFontOfSize:13.0]}];

          [alert setValue:atrStr forKey:@"attributedMessage"];
          
            UIAlertAction* yesButton = [UIAlertAction
                                        actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                        style:UIAlertActionStyleDefault
                                        handler:^(UIAlertAction * action) {
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@solditem",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate =[NSString stringWithFormat:@"%@&value=0&item_id=%@&user_id=%@",restAuth,[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"id"],[[NSUserDefaults standardUserDefaults] objectForKey:@"USERID"]];
        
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
                NSLog(@"responseDictionary, backtosale :%@",responseDictionary);
                if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                {
                    dispatch_async(dispatch_get_main_queue(), ^{
                        if([[NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"item_status"]] isEqualToString:@"onsale"]){
                            [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]setObject:@"sold" forKey:@"item_status"];
                        }else{
                            [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]setObject:@"onsale" forKey:@"item_status"];
                            [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]setObject:@"Normal" forKey:@"promotion_type"];
                        }
                        [self settingSubViewsToMainView];
                        [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                        
                    });
                    
                }
                //no subscription plan redirect page
                else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"false"])
                {
                    
                    //   [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                    
                    dispatch_async(dispatch_get_main_queue(), ^{
                        
                        Addproductpromo * obj = [[Addproductpromo alloc]initWithNibName:@"Addproductpromo" bundle:nil];
                        [self.navigationController pushViewController:obj animated:YES];
                        [obj release];
                        
                    });
                }
                else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                    [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                    
                }
            }
        }];
        [dataTask resume];
            }];
            [alert addAction:yesButton];
            
            
            //
            UIAlertAction* noButton = [UIAlertAction
                                       actionWithTitle:[delegate.languageDict objectForKey:@"cancel"]
                                       style:UIAlertActionStyleCancel
                                       handler:^(UIAlertAction * action) {
                //Handle no, thanks button
                [self stopLoading];
            }];
            
            [alert addAction:noButton];
            [self.view.window.rootViewController presentViewController:alert animated:YES completion:nil];
        }
        
    }
}

#pragma  mark  Mark product as sold and end promotion

-(void) markAsSold

{
    [self closePopup];
    [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@solditem",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&value=1&item_id=%@",restAuth,[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"id"]];
    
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
            NSLog(@"responseDictionary, markassold :%@",responseDictionary);
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                dispatch_async(dispatch_get_main_queue(), ^{
                    if([[NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"item_status"]] isEqualToString:@"onsale"]){
                        [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]setObject:@"sold" forKey:@"item_status"];
                    }else{
                        [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]setObject:@"onsale" forKey:@"item_status"];
                        [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]setObject:@"Normal" forKey:@"promotion_type"];
                    }
                    [self settingSubViewsToMainView];
                    
                    [self performSelectorInBackground:@selector(stopLoading) withObject:nil];
                    
                });
                
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                [HSUtility adminDisable];
                
                [self performSelectorInBackground:@selector(stopLoading) withObject:nil];
                
            }
        }
    }];
    [dataTask resume];
}

#pragma  mark  Delete own products

-(void) deleteProduct
{
    UIAlertController * alert = [UIAlertController
                                 alertControllerWithTitle:@""
                                 message:[delegate.languageDict objectForKey:@"contact admin to delete or click mark as sold to deactivate ad"]
                                 preferredStyle:UIAlertControllerStyleAlert];
    UIAlertAction* yesButton = [UIAlertAction
                                actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                style:UIAlertActionStyleDefault
                                handler:^(UIAlertAction * action) {
        //                                    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        //                                    NSString *urlString = [NSString stringWithFormat:@"%@deleteproduct",restSiteURL];
        //                                    NSURL *url = [NSURL URLWithString:urlString];
        //                                    NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&item_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"id"]];
        //
        //                                    //create the Method "GET" or "POST"
        //                                    [urlRequest setHTTPMethod:@"POST"];
        //                                    [urlRequest setURL:url];
        //                                    //Convert the String to Data
        //                                    NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
        //
        //                                    //Apply the data to the body
        //                                    [urlRequest setHTTPBody:data1];
        //
        //                                    NSURLSession *session = [NSURLSession sharedSession];
        //                                    NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        //                                        if(data!=nil){
        //                                            NSError *parseError = nil;
        //                                            NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
        //                                            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
        //                                            {
        //                                                dispatch_async(dispatch_get_main_queue(), ^{
        //                                                    if([[responseDictionary objectForKey:@"status"] isEqualToString:@"true"]){
        //                                                        delegate.deleteProduct=@"YES";
        //                                                    }
        //
        //                                                    UIAlertController * alert = [UIAlertController
        //                                                                                 alertControllerWithTitle:nil
        //                                                                                 message:[delegate.languageDict objectForKey:@"product_deleted_duccessfully"]
        //                                                                                 preferredStyle:UIAlertControllerStyleAlert];
        //                                                    UIAlertAction* yesButton = [UIAlertAction
        //                                                                                actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
        //                                                                                style:UIAlertActionStyleDefault
        //                                                                                handler:^(UIAlertAction * action) {
        //                                                                                    //for ok
        //                                                                                    [self.tabBarController.tabBar setHidden:NO];
        //                                                                                    [delegate.tabViewControllerObj.tabBarController showNewTabBar];
        //                                                                                    [self.navigationController popViewControllerAnimated:YES];
        //                                                                                }];
        //
        //                                                    [alert addAction:yesButton];
        //                                                    [self presentViewController:alert animated:YES completion:nil];
        //
        //
        //                                                });
        //                                            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
        //                                                [HSUtility adminDisable];
        //                                            }
        //                                        }
        //                                    }];
        //                                    [dataTask resume];
    }];
    [alert addAction:yesButton];
    //    UIAlertAction* noButton = [UIAlertAction
    //                                actionWithTitle:[delegate.languageDict objectForKey:@"cancel"]
    //                                style:UIAlertActionStyleDefault
    //                                handler:^(UIAlertAction * action) {
    //                                }];
    //    [alert addAction:noButton];
    [self presentViewController:alert animated:YES completion:nil];
    
    
    [self closePopup];
}

#pragma  mark - Update product Views

-(void) increaseViewCount
{
    
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@updateview",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate ;
    if ([[NSUserDefaults standardUserDefaults] objectForKey:@"USERID"]!=NULL){
        userUpdate =[NSString stringWithFormat:@"%@&item_id=%@&user_id=%@",restAuth,[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"id"],[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]];
    }else{
        userUpdate =[NSString stringWithFormat:@"%@&item_id=%@&user_id=",restAuth,[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"id"]];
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
            NSError *parseError = nil;
            NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
            NSLog(@"responseDictionary, increaseviewcount :%@",responseDictionary);
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                dispatch_async(dispatch_get_main_queue(), ^{
                });
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
//                [HSUtility adminDisable];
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


#pragma  mark - Scroll Delegate

-(void) scrollViewDidScroll:(UIScrollView *)scrollView
{
    if (scrollView == itemImageScrollView){
        if (scrollView.tag==1212)
        {
            int page;
            CGFloat pageWidth = scrollView.frame.size.width;
            page = floor((scrollView.contentOffset.x - pageWidth / 2) / pageWidth)+1;
            if(page >= [[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"photos"]count] || page < 0 || page == pagenumber) {
                return;
            }
            pagenumber = page;
            galleryCountLbl.text = [NSString stringWithFormat:@"%d/%lu",pagenumber+1,[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"photos"]count]];
        }
    }
    float titleYpos = ItemTitleView.frame.origin.y + 30;
    if (scrollView.contentOffset.y>titleYpos) {
        itemNameLabel.hidden = false;
    }else{
        itemNameLabel.hidden = true;
    }
}
#pragma mark  if no more items found reduce scroll size
-(void) showOrHideMoreFunction
{
    //    CGPoint scrolloffset = mainPageScrollView.contentOffset;
    
    if ([moreItemsArray count]==0)
    {
        [moreItemsView setFrame:CGRectMake(0,UserView.frame.size.height+UserView.frame.origin.y+5,delegate.windowWidth,0)];
        [moreItemsView setHidden:YES];
        [reportItemLabel setFrame:CGRectMake(5,moreItemsView.frame.size.height+moreItemsView.frame.origin.y+10,200,25)];
        //        [mainPageScrollView setContentSize:CGSizeMake(0,_relatedItemsgridView.frame.size.height+_relatedItemsgridView.frame.origin.y+200)];
        //        [mainPageScrollView setContentOffset:scrolloffset];
        
    }
    else
    {
        [moreItemsView setHidden:NO];
        [moreItemsView setFrame:CGRectMake(0,UserView.frame.size.height+UserView.frame.origin.y+5,delegate.windowWidth,290)];//300
        [reportItemLabel setFrame:CGRectMake(5,moreItemsView.frame.size.height+moreItemsView.frame.origin.y+40,200,25)];
        //        [mainPageScrollView setContentSize:CGSizeMake(0,_relatedItemsgridView.frame.size.height+_relatedItemsgridView.frame.origin.y+200)];
        //        [mainPageScrollView setContentOffset:scrolloffset];
        
    }
    [self performSelectorOnMainThread:@selector(getRelatedProduct) withObject:nil waitUntilDone:YES];
    
}

-(void)showOrHideRelatedItems{
    //    CGPoint scrolloffset = mainPageScrollView.contentOffset;
    if ([relatedItemsArray count]==0)
    {
        [relatedItemsView setFrame:CGRectMake(0,moreItemsView.frame.size.height+moreItemsView.frame.origin.y+20,delegate.windowWidth,0)];
        [relatedItemsView setHidden:YES];
        [reportItemLabel setFrame:CGRectMake(5,moreItemsView.frame.size.height+moreItemsView.frame.origin.y+10,200,25)];
        [mainPageScrollView setContentSize:CGSizeMake(0,relatedItemsView.frame.size.height+relatedItemsView.frame.origin.y+140)];

        //        [mainPageScrollView setContentOffset:scrolloffset];
    }
    else
    {
        
        [relatedItemsView setHidden:NO];
        [relatedItemsView setFrame:CGRectMake(0,moreItemsView.frame.size.height+moreItemsView.frame.origin.y+5,delegate.windowWidth,320)];
        [mainPageScrollView setContentSize:CGSizeMake(0,relatedItemsView.frame.size.height+relatedItemsView.frame.origin.y+130)];

        //        [mainPageScrollView setContentOffset:scrolloffset];
        
    }
}
#pragma mark - ParsingFunction

-(void) loadingsimalarPageData
{
    
    @try
    {
        callSimilarDataFunction = YES;
        if ([[NSUserDefaults standardUserDefaults] objectForKey:@"USERID"]==NULL)
        {

        [self apiCallingFunction:apiusername api_password:apipassword type:@"moreitems" price:@"" search_key:@"" category_id:@"" subcategory_id:@"" user_id:@"" item_id:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"id"] seller_id:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"seller_id"] sorting_id:@"" offset:@"0" limit:@"20" lat:@"" lon:@"" posted_within:@""distance:@"" distance_type:@"" lang_type:[delegate languageSelected]];
        }else{
            
            [self apiCallingFunction:apiusername api_password:apipassword type:@"moreitems" price:@"" search_key:@"" category_id:@"" subcategory_id:@"" user_id:[[NSUserDefaults standardUserDefaults] objectForKey:@"USERID"] item_id:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"id"] seller_id:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"seller_id"] sorting_id:@"" offset:@"0" limit:@"20" lat:@"" lon:@"" posted_within:@""distance:@"" distance_type:@"" lang_type:[delegate languageSelected]];

        }
    }
    @catch (NSException * e) {
        //NSLog(@"Exception: %@", e);
    }
}
#pragma mark CallingApiModal
-(void) apiCallingFunction:(NSString*)api_username api_password:(NSString*)api_password type:(NSString *)type price:(NSString *)price search_key:(NSString *)search_key category_id:(NSString *)category_id subcategory_id:(NSString *)subcategory_id user_id:(NSString *)user_id item_id:(NSString *)item_id seller_id:(NSString *)seller_id sorting_id:(NSString *)sorting_id offset:(NSString *)offset limit:(NSString *)limit lat:(NSString *)lat lon:(NSString *)lon posted_within:(NSString *)posted_within distance:(NSString*)distance distance_type:(NSString *)distance_type lang_type:(NSString*)lang_type
{
    
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@getItems",restSiteURL];
    
    NSURL *url = [NSURL URLWithString:urlString];
    
    NSLog(@"getitem :%@",url);
    NSString *userUpdate =[NSString stringWithFormat:@"%@&type=%@&price=%@&search_key=%@&category_id=%@&subcategory_id=%@&user_id=%@&item_id=%@&seller_id=%@&sorting_id=%@&offset=%@&limit=%@&lat=%@&lon=%@&posted_within=%@&distance=%@&distance_type=%@&product_type=%@&lang_type=%@",restAuth,type,price,search_key,category_id,subcategory_id,user_id,item_id,seller_id,sorting_id,offset,limit,lat,lon,posted_within,distance,distance_type,@"Active",lang_type];
    
    
    
    
    NSLog(@"getitemparam :%@",userUpdate);
    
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
            NSLog(@"responseDictionarygetitem :%@",responseDictionary);
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                dispatch_async(dispatch_get_main_queue(), ^{
                    NSMutableDictionary * temp = [[NSMutableDictionary alloc]init];
                    [temp addEntriesFromDictionary:responseDictionary];
                    NSMutableDictionary * defaultDict = [[NSMutableDictionary alloc]init];
                    [defaultDict addEntriesFromDictionary:[delegate.defensiveClassObj testingHomePageData:temp type:@""]];
                    [moreItemsArray removeAllObjects];
                    [moreItemsArray addObjectsFromArray:[[defaultDict objectForKey:@"result"]objectForKey:@"items"]];
                    admin_viewmap = [responseDictionary objectForKey:@"admin_viewmap"];
                    admin_interstial = [responseDictionary objectForKey:@"admin_interstial"];
                    view_on_mapads = [responseDictionary objectForKey:@"view_on_mapads"];
                    NSLog(@"admin_viewmap :%@",admin_viewmap);
                    NSLog(@"admin_interstial :%@",admin_interstial);
                    NSLog(@"view_on_mapads :%@",view_on_mapads);
                    [self settingSubViewsToMainView];
                    [_moreItemsgridView reloadData];
                    
                    //                    if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
                    //                        _moreItemsgridView.contentSize = CGSizeMake(_moreItemsgridView.frame.size.width, _moreItemsgridView.frame.size.height*[moreItemsArray count]);
                    //                    }else{
                    //
                    //                    }
                    [self performSelectorOnMainThread:@selector(showOrHideMoreFunction) withObject:nil waitUntilDone:YES];
                    [_moreItemLoader stopAnimation];
                    
                });
                
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
//                [HSUtility adminDisable];
                if ([responseDictionary objectForKey:@"deleted_user"] != nil) {
                    deleted_user = [responseDictionary objectForKey:@"deleted_user"];
                    if (deleted_user) {
                        [HSUtility DeletedAccount];
                    }
                    
                }else{
                    [HSUtility adminDisable];
                }
            }else{
                [self performSelectorOnMainThread:@selector(showOrHideMoreFunction) withObject:nil waitUntilDone:YES];
                
            }
        }
        [_moreItemLoader stopAnimation];
        
    }];
    [dataTask resume];
}

-(void)getRelatedProduct{
    
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@getuserproducts",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    
    NSString *userUpdate =[NSString stringWithFormat:@"%@&category_id=%@&subcategory_id=%@&user_id=%@&product_id=%@&lang_type=%@&lat=9.925201&lon=78.119775",restAuth,[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"category_id"],[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"subcat_id"],[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"id"],[delegate languageSelected]];

//    //NSLog(@"RELATED PRODUCT REQUEST %@",userUpdate);
    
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
            NSLog(@"responseDictionary, getrelated :%@",responseDictionary);
            //NSLog(@"RELATED PRODUCT RESPONSE %@",responseDictionary);
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                
                dispatch_async(dispatch_get_main_queue(), ^{
                    NSMutableDictionary * temp = [[NSMutableDictionary alloc]init];
                    [temp addEntriesFromDictionary:responseDictionary];
                    NSMutableDictionary * defaultDict = [[NSMutableDictionary alloc]init];
                    [defaultDict addEntriesFromDictionary:[delegate.defensiveClassObj testingHomePageData:temp type:@""]];
                    [relatedItemsArray removeAllObjects];
                    [relatedItemsArray addObjectsFromArray:[[defaultDict objectForKey:@"result"]objectForKey:@"items"]];
                    [_relatedItemsgridView reloadData];
                    [self performSelectorOnMainThread:@selector(showOrHideRelatedItems) withObject:nil waitUntilDone:YES];
                    [_relatedItemLoader stopAnimation];
                    
                });
                
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
//                [HSUtility adminDisable];
                if ([responseDictionary objectForKey:@"deleted_user"] != nil) {
                    deleted_user = [responseDictionary objectForKey:@"deleted_user"];
                    if (deleted_user) {
                        [HSUtility DeletedAccount];
                    }
                    
                }else{
                    [HSUtility adminDisable];
                }
            }else{
                [self performSelectorOnMainThread:@selector(showOrHideRelatedItems) withObject:nil waitUntilDone:YES];
                
            }
        }
        [_relatedItemLoader stopAnimation];
        
    }];
    [dataTask resume];
}

#pragma mark - Data parsing
- (void) loadUserProfile
{
    
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@profile",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&user_name=",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]];
    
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
            NSLog(@"responseDictionary, loaduserprofile :%@",responseDictionary);
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                
                dispatch_async(dispatch_get_main_queue(), ^{
                    
                    
                    [delegate.UserDetailArray removeAllObjects];
                    [delegate.UserDetailArray addObjectsFromArray:[delegate.defensiveClassObj profileParsing:[responseDictionary objectForKey:@"result"]]];
                    [delegate.userDetailTempArray removeAllObjects];
                    [delegate.userDetailTempArray addObjectsFromArray:[delegate.defensiveClassObj profileParsing:[responseDictionary objectForKey:@"result"]]];
                    [[NSUserDefaults standardUserDefaults]setObject:[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"remaining_paid_post"] forKey:@"remaining_free_post"];
                    [[NSUserDefaults standardUserDefaults]setObject:[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"remaining_free_post"] forKey:@"remaining_free_post"];
                });
            }
        }
    }];
    [dataTask resume];
}

#pragma mark - LIKE button performance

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
    
    NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
    
    if ([defaultuser objectForKey:@"USERID"]!=NULL)
    {
        if (itemEnableFlag)
        {
            if(Likeflag){
                Likeflag = NO;
                [likeButton setImage:[UIImage imageNamed:@"unlikeitem.png"] forState:UIControlStateNormal];
                likeButton.alpha = 1.0f;
            }
            else
            {
                Likeflag = YES;
                [likeButton setImage:[UIImage imageNamed:@"likeitem.png"] forState:UIControlStateNormal];
                likeButton.alpha = 1.0f;
            }
            //        [self startFlashingbutton];
            //            [self performSelectorInBackground:@selector(LikeItemAPI) withObject:nil];
            [self performSelectorOnMainThread:@selector(LikeItemAPI) withObject:nil waitUntilDone:YES];
        }
        else
        {
            
//            [self performSelectorOnMainThread:@selector(showPendingapprovalAlert) withObject:nil waitUntilDone:YES];
        }
        
    }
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
    NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&item_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"id"]];
    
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
            NSLog(@"responseDictionary, likeitem :%@",responseDictionary);
            int likecount=[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex] objectForKey:@"likes_count"] intValue];
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                if([[responseDictionary objectForKey:@"result"]isEqualToString:@"Item Liked Successfully"])
                {
                    likecount=likecount+1;
                    dispatch_async(dispatch_get_main_queue(), ^{
                        
                        [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]setObject:@"yes" forKey:@"liked"];
                        [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]setObject:[NSString stringWithFormat:@"%d",likecount] forKey:@"likes_count"];
                        if([[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"likes_count"]intValue]==0){
                            [likeCountLbl setText:[NSString stringWithFormat:@"%@ %@",[self abbreviateNumber:[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"likes_count"]intValue] withDecimal:2],[delegate.languageDict objectForKey:@"likes"]]];
                        }else{
                            [likeCountLbl setText:[NSString stringWithFormat:@"%@ %@",[self abbreviateNumber:[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"likes_count"]intValue] withDecimal:2],[delegate.languageDict objectForKey:@"likes"]]];
                        }
                        //[likeButton setImage:[UIImage imageNamed:@"like.png"] forState:UIControlStateNormal];
                    });
                }else{
                    likecount=likecount-1;
                    dispatch_async(dispatch_get_main_queue(), ^{
                        [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]setObject:@"no" forKey:@"liked"];
                        [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]setObject:[NSString stringWithFormat:@"%d",likecount] forKey:@"likes_count"];
                        if([[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"likes_count"]intValue]==0){
                            [likeCountLbl setText:[NSString stringWithFormat:@"%@ %@",[self abbreviateNumber:[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"likes_count"]intValue] withDecimal:2],[delegate.languageDict objectForKey:@"likes"]]];
                        }else{
                            [likeCountLbl setText:[NSString stringWithFormat:@"%@ %@",[self abbreviateNumber:[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"likes_count"]intValue] withDecimal:2],[delegate.languageDict objectForKey:@"likes"]]];
                        }
                    });
                }
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
//                [HSUtility adminDisable];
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


#pragma mark - OMNIGridView

- (OmniGridCell *)gridCellAt:(OmniGridLoc *)gridLoc inGridView:(OmniGridView *)gridView {
    OmniGridCell *gridCell = [gridView dequeueReusableGridCell];
    if (!gridCell)
    {
        gridCell = [[OmniGridCell alloc] init];
        
    }
    NSMutableArray * resultArray = [[NSMutableArray alloc] init];
    if (gridView.tag == 7000) {
        resultArray = moreItemsArray;
    }else{
        resultArray = relatedItemsArray;
    }
    if ([delegate connectedToNetwork] && [resultArray count]!=0 && [resultArray count]>gridLoc.col)
    {
        float gridWidth = (delegate.windowWidth/2)-25;
        if (gridLoc.col==0)
        {
            gridWidth = (delegate.windowWidth/2)-10;
        }
        else
        {
            gridWidth = (delegate.windowWidth/2)-10;
        }
        float gridHeight = 250.0;
        UIScrollView * itemScrollView = [[UIScrollView alloc]init];
        if(gridLoc.col==0)
        {
            [itemScrollView setFrame:CGRectMake(5,0, gridWidth-5,gridHeight)];
        }
        else
        {
            [itemScrollView setFrame:CGRectMake(5,0, gridWidth-5,gridHeight)];
        }
        [itemScrollView setUserInteractionEnabled:YES];
        [itemScrollView setBackgroundColor:whitecolor];
        itemScrollView.layer.cornerRadius=2;
        itemScrollView.layer.masksToBounds=YES;
        
        
        UIImageView * imageView = [[[UIImageView alloc]init]autorelease];
        [imageView setBackgroundColor:whitecolor];
        [imageView setFrame:CGRectMake(0,0,itemScrollView.frame.size.width,gridHeight-88)];
        [imageView setContentMode:UIViewContentModeScaleAspectFill];
        [imageView setTag:66];
        [imageView setUserInteractionEnabled:YES];
        imageView.layer.masksToBounds=YES;
        if ([[[resultArray objectAtIndex:gridLoc.col]objectForKey:@"photos"]count]!=0)
        {
            [imageView sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[[[resultArray objectAtIndex:gridLoc.col]objectForKey:@"photos"]objectAtIndex:0] objectForKey:@"item_url_main_350"]]]];
        }
        [imageView setContentMode:UIViewContentModeScaleAspectFill];
        imageView.layer.masksToBounds=YES;
        [itemScrollView addSubview:imageView];
        
        UIImageView * PlaceholderImage =[[[UIImageView alloc]init] autorelease];
        [PlaceholderImage setImage:[UIImage imageNamed:@"ItemTransparentImg"]];
        [PlaceholderImage setFrame:CGRectMake(0, imageView.frame.size.height-50, itemScrollView.frame.size.width,50 )];
        [itemScrollView addSubview:PlaceholderImage];
        
        UILabel * productType = [[[UILabel alloc] init] autorelease];
        [productType setFont:[UIFont fontWithName:appFontRegular size:12]];
        [productType setTextColor:whitecolor];
        [productType setBackgroundColor:clearcolor];
        [productType setTextAlignment:NSTextAlignmentCenter];
        productType.layer.cornerRadius=2;
        productType.layer.masksToBounds=YES;
        productType.numberOfLines=2;
        
        
        if([[NSString stringWithFormat:@"%@",[[resultArray objectAtIndex:gridLoc.col]objectForKey:@"item_status"]] isEqualToString:@"onsale"]){
            if(![[NSString stringWithFormat:@"%@",[[resultArray objectAtIndex:gridLoc.col] objectForKey:@"promotion_type"]] isEqualToString:@"Normal"]&&delegate.promotionModuleFlag){
                
                [productType setText:[NSString stringWithFormat:@"%@",[[resultArray objectAtIndex:gridLoc.col]objectForKey:@"promotion_type"]]];
                
                if([[NSString stringWithFormat:@"\n%@",[[resultArray objectAtIndex:gridLoc.col]objectForKey:@"promotion_type"]] isEqualToString:@"\nUrgent"]){
                    [productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"urgent"]]];
                    [productType setBackgroundColor:redcolor];
                }else if([[NSString stringWithFormat:@"\n%@",[[resultArray objectAtIndex:gridLoc.col]objectForKey:@"promotion_type"]] isEqualToString:@"\nAd"]){
                    [productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"ad"]]];
                    [productType setBackgroundColor:NameColor];
                }else if([[NSString stringWithFormat:@"\n%@",[[resultArray objectAtIndex:gridLoc.col]objectForKey:@"promotion_type"]] isEqualToString:@"\nonsale"]){
                    [productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"onsale"]]];
                    [productType setBackgroundColor:NameColor];
                }
                
            }else{
                [productType setText:@""];
                [productType setBackgroundColor:clearcolor];
                
            }
        }
        
//        else if([[NSString stringWithFormat:@"%@",[[resultArray objectAtIndex:gridLoc.col]objectForKey:@"item_status"]] isEqualToString:@"Expired"])
//        {
//            [productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"expired"]]];
//            [productType setBackgroundColor:[UIColor blackColor]];
//        }
        
        else if([[NSString stringWithFormat:@"%@",[[resultArray objectAtIndex:gridLoc.col]objectForKey:@"item_status"]] isEqualToString:@"onsale"]){
            
            [productType setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"sold"]]];
            [productType setBackgroundColor:soldOutColor];
            
            
        }
        
        [productType setFrame:CGRectMake(itemScrollView.frame.size.width-(productType.intrinsicContentSize.width+15), -1, productType.intrinsicContentSize.width+10, 20)];
        
        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            //            [productType setFrame:CGRectMake(15, -2, productType.intrinsicContentSize.width+10, 30)];
        }
        [itemScrollView addSubview:productType];
        
        UILabel * PostedTime = [[[UILabel alloc] init] autorelease];
        [PostedTime setFont:[UIFont fontWithName:appFontRegular size:13]];
        [PostedTime setTextColor:whitecolor];
        [PostedTime setBackgroundColor:clearcolor];
        [PostedTime setTextAlignment:NSTextAlignmentRight];
//        double unixTimeStamp =[[[resultArray objectAtIndex:gridLoc.col]objectForKey:@"posted_time"] doubleValue];
//        NSTimeInterval timeInterval=unixTimeStamp;
//        NSDate *date = [NSDate dateWithTimeIntervalSince1970:timeInterval];
//        NSString *dateString=[dateFormatter1 stringFromDate:date];
//        [PostedTime setText:[NSDate dateDiff:dateString]];
        [PostedTime setText:[NSString stringWithFormat:@"%@",[[resultArray objectAtIndex:gridLoc.col]objectForKey:@"posted_time"]]];
        
        [PostedTime setFrame:CGRectMake(0, imageView.frame.size.height-30,  itemScrollView.frame.size.width-5,30)];
        [itemScrollView addSubview:PostedTime];
        
        UIView * headerView = [[[UIView alloc]init]autorelease];
        [headerView setBackgroundColor:[UIColor whiteColor]];
        [headerView setFrame:CGRectMake(0,gridHeight-88,itemScrollView.frame.size.width,88)];
        [itemScrollView addSubview:headerView];
        
        NSArray * currency =[[[resultArray objectAtIndex:gridLoc.col]objectForKey:@"currency_code"] componentsSeparatedByString:@"-"];
//        //NSLog(@"currency:%@",currency);
        NSString * currencyformat = [NSString stringWithFormat:@"%@ ",[currency objectAtIndex:0]];
        
        UILabel * priceLable = [[[UILabel alloc]init]autorelease];
        [priceLable setTag:22];
        [priceLable setFrame:CGRectMake(10, 0, itemScrollView.frame.size.width-10, 30)];
        [priceLable setTextColor:AppTextColor];
        if ([[[resultArray objectAtIndex:gridLoc.col]objectForKey:@"price"]floatValue]!=0)
        {
            priceLable.text = [NSString stringWithFormat:@"%@%@",currencyformat,[[resultArray objectAtIndex:gridLoc.col]objectForKey:@"price"]];
            BOOL formatFlag;
            formatFlag = false;
            NSString *price = [NSString stringWithFormat:@"%@",[[resultArray objectAtIndex:gridLoc.col]objectForKey:@"price"]];
            NSUInteger characterCount = [price length];
            NSNumberFormatter *formatter = [[NSNumberFormatter new] autorelease];
            [formatter setNumberStyle:NSNumberFormatterDecimalStyle];
            // this line is important!
            
            priceLable.text = [NSString stringWithFormat:@"%@%@",currencyformat,[[resultArray objectAtIndex:gridLoc.col]objectForKey:@"price"]];
            NSMutableString *formatted = [NSMutableString stringWithString:price];;
            if(characterCount>3){
                formatFlag = true;
                //                formatted = [formatter stringFromNumber:[NSNumber numberWithInteger:[price doubleValue]]];
                //                if(characterCount==10){
                //                    formatted = [formatted stringByReplacingCharactersInRange:NSMakeRange(1,1) withString:@""];
                //                }
                //                if(characterCount==11){
                //                    formatted = [formatted stringByReplacingCharactersInRange:NSMakeRange(2,1) withString:@""];
                //                }
                //                if(characterCount==12){
                //                    formatted = [formatted stringByReplacingCharactersInRange:NSMakeRange(1,1) withString:@""];
                //                    formatted = [formatted stringByReplacingCharactersInRange:NSMakeRange(3,1) withString:@""];
                //
                //                }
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
                [priceLable setText:[NSString stringWithFormat:@"%@%@",currencyformat,[delegate currency_separation:[[resultArray objectAtIndex:gridLoc.col]objectForKey:@"price"] :@"editing"]]];
                
                //  priceLable.text = [NSString stringWithFormat:@"%@%@",currencyformat,formatted];
                
            }
        }
        else
        {
            priceLable.text = [NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"giving_away"]];
            [priceLable setTextColor:JoysaleColor];
            
        }
        [priceLable setFont:[UIFont fontWithName:appFontBold size:14]];
        [priceLable setBackgroundColor:clearcolor];
        [headerView addSubview:priceLable];
        
        UILabel * itemnameLable = [[[UILabel alloc]init]autorelease];
        [itemnameLable setTag:11];
        
        NSString * itemtitle  = [[resultArray objectAtIndex:gridLoc.col]objectForKey:@"item_title"];
        
        [itemnameLable setFont:[UIFont fontWithName:appFontRegular size:12]];
        [itemnameLable setTextColor:AppTextColor];
        
        if (itemtitle != nil && itemtitle.length > 0) { // newly added for resolve safe handle avoid crash
            NSError *error = nil;
            NSData *data = [itemtitle dataUsingEncoding:NSUTF8StringEncoding];
            
            if (data) {
                NSMutableAttributedString *tittleattributedString = [[NSMutableAttributedString alloc]
                                                                      initWithData:data
                                                                      options:@{NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType}
                                                                      documentAttributes:nil
                                                                      error:&error];
                
                NSMutableParagraphStyle *style = [[NSMutableParagraphStyle alloc] init];
                [style setLineSpacing:1];
                [tittleattributedString addAttribute:NSFontAttributeName value:[UIFont fontWithName:appFontRegular size:12] range:NSMakeRange(0, tittleattributedString.string.length)];

                [tittleattributedString addAttribute:NSParagraphStyleAttributeName
                    value:style
                    range:NSMakeRange(0, tittleattributedString.string.length)];

        //        return tittleattributedString.string;
                
        //        [cell.productTitleLbl setText:[delegate attributestringtostring:[[homePageArray objectAtIndex:indexpathrow]objectForKey:@"item_title"]]];
                [itemnameLable setNumberOfLines:2];
                [itemnameLable setLineBreakMode:NSLineBreakByWordWrapping];
                [itemnameLable setAttributedText:tittleattributedString];
                if (error) {
                    NSLog(@"Failed to create attributed string: %@", error.localizedDescription);
                } else {
                    // Successfully created attributed string, proceed with using it
                    // e.g., assign it to a label
                    // myLabel.attributedText = tittleattributedString;
                }
            } else {
                NSLog(@"Failed to encode itemtitle to data");
            }
        } else {
            NSLog(@"itemtitle is nil or empty");
        }

        /*NSMutableAttributedString *tittleattributedString = [[NSMutableAttributedString alloc]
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
        
//        [cell.productTitleLbl setText:[delegate attributestringtostring:[[homePageArray objectAtIndex:indexpathrow]objectForKey:@"item_title"]]];
        [itemnameLable setNumberOfLines:2];
        [itemnameLable setLineBreakMode:NSLineBreakByWordWrapping];
        [itemnameLable setAttributedText:tittleattributedString];*/
       

        CGSize nicknameLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:itemnameLable.text font:[UIFont fontWithName:appFontRegular size:12] lableWidth:itemScrollView.frame.size.width-10 lableHeight:FLT_MAX];
        int labelheight = 30;
        if(nicknameLblSuggestedSize.height>20){
            labelheight=40;
        }

        [itemnameLable setFrame:CGRectMake(10, 18, itemScrollView.frame.size.width-10,labelheight )];

        
        [itemnameLable setBackgroundColor:clearcolor];
        [headerView addSubview:itemnameLable];
        
        UIView * bottomView = [[[UIView alloc]init]autorelease];
        [bottomView setFrame:CGRectMake(0, 58, itemScrollView.frame.size.width, 1)];
        [bottomView setBackgroundColor:BackGroundColor];
        [headerView addSubview:bottomView];
        
        UILabel * locationLable = [[[UILabel alloc]init]autorelease];
        [locationLable setTag:11];
        [locationLable setFrame:CGRectMake(10, 58, itemScrollView.frame.size.width-10,30 )];
        locationLable.text  = [[resultArray objectAtIndex:gridLoc.col]objectForKey:@"show_location"];
        [locationLable setFont:[UIFont fontWithName:appFontRegular size:12]];
        [locationLable setTextColor:ThirdryTextColor];
        [locationLable setBackgroundColor:clearcolor];
        [headerView addSubview:locationLable];
        
        UIButton *likeButton = [[UIButton alloc] init];
        [headerView addSubview:likeButton];

        if (![[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]isEqualToString:[[resultArray objectAtIndex:gridLoc.col]objectForKey:@"seller_id"]]) {
            [likeButton setHidden:NO];
            [likeButton setImage:[UIImage imageNamed:@"unlikeitem.png"] forState:UIControlStateNormal];
        }else{
            [likeButton setHidden:YES];

        }
        
        if([[[resultArray objectAtIndex:gridLoc.col] objectForKey:@"liked"] isEqualToString:@"yes"]){
            [likeButton setImage:[UIImage imageNamed:@"like.png"] forState:UIControlStateNormal];
        }
        else{
            [likeButton setImage:[UIImage imageNamed:@"unlike.png"] forState:UIControlStateNormal];
        }
        [likeButton.imageView setContentMode:UIViewContentModeScaleAspectFit];

        [likeButton setTag:gridLoc.col];
        [likeButton setFrame:CGRectMake(itemScrollView.frame.size.width-30,2, 30, 20)];
        if (gridView.tag == 7000) {
            [likeButton addTarget:self action:@selector(morelikeButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
        }else{
            [likeButton addTarget:self action:@selector(relatedlikeButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
        }
        
        
        [itemImageScrollView setUserInteractionEnabled:YES];
        [gridCell addSubview:itemScrollView];
        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            
            [priceLable setTextAlignment:NSTextAlignmentRight];
            [itemnameLable setTextAlignment:NSTextAlignmentRight];
            [locationLable setTextAlignment:NSTextAlignmentRight];
            
            [productType  setTransform:CGAffineTransformMakeScale(-1, 1)];
            [priceLable  setTransform:CGAffineTransformMakeScale(-1, 1)];
            [locationLable  setTransform:CGAffineTransformMakeScale(-1, 1)];
            [itemnameLable  setTransform:CGAffineTransformMakeScale(-1, 1)];
            [PostedTime setFrame:CGRectMake(10, imageView.frame.size.height-30,  itemScrollView.frame.size.width-5,30)];
            [PostedTime  setTransform:CGAffineTransformMakeScale(-1, 1)];
            
        }else{
            [priceLable setTextAlignment:NSTextAlignmentLeft];
            [itemnameLable setTextAlignment:NSTextAlignmentLeft];
            [locationLable setTextAlignment:NSTextAlignmentLeft];
        }
        
        if (gridView.tag == 7000) {
            UITapGestureRecognizer *rec = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(moreitemGestureAction:)];
            [gridCell addGestureRecognizer:rec];
        }else{
            UITapGestureRecognizer *rec = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(relateditemGestureAction:)];
            [gridCell addGestureRecognizer:rec];
        }
        
        gridCell.userInteractionEnabled = YES;
        [gridCell setTag:gridLoc.col];
        
    }
    return gridCell;
}


- (float)gridCellHeightInGridView:(OmniGridView *)gridView {
    return 250;
}

- (float)gridCellWidthInGridView:(OmniGridView *)gridView {
    
    return (delegate.windowWidth/2)-10;
}

- (int)numberOfGridCellsInRow:(int)row inGridView:(OmniGridView *)gridView
{
    return 1;
    
}

- (int)numberOfRowsInGridView:(OmniGridView *)gridView {
    
    NSMutableArray * resultArray = [[NSMutableArray alloc] init];
    if (gridView.tag == 7000) {
        resultArray = moreItemsArray;
    }else{
        resultArray = relatedItemsArray;
    }
    
    if ([resultArray count]==0)
    {
        return 1;
        
    }
    else
    {
        return (int)[resultArray count];
    }
}
-(void)gridView:(OmniGridView *)gridView didSelectCellAtLoc:(OmniGridLoc *)gridLoc
{
    if (!moreItemDetailEnable) {
        moreItemDetailEnable =  true;
        reloadFlag = NO;
        ItemDetailPage * detailPage = [[ItemDetailPage alloc]initWithNibName:@"ItemDetailPage" bundle:nil];
        
        NSMutableArray * resultArray = [[NSMutableArray alloc] init];
        if (gridView.tag == 7000) {
            resultArray = moreItemsArray;
        }else{
            resultArray = relatedItemsArray;
        }
        
        int viewCount =[[[resultArray objectAtIndex:(int)gridLoc.col]objectForKey:@"views_count"]intValue];
        viewCount = viewCount+1;
        
        if ([NSString stringWithFormat:@"%d",viewCount] != (NSString*)[NSNull null])
        {
            [[resultArray objectAtIndex:(int)gridLoc.col]setObject:[NSString stringWithFormat:@"%d",viewCount] forKey:@"views_count"];
        }
        
        [detailPage detailPageArray:resultArray selectedIndex:(int)gridLoc.col];
        
        [self.navigationController pushViewController:detailPage animated:YES];
        [detailPage release];
    }
}

#pragma mark  select more item Gesture Action
-(void)moreitemGestureAction:(UITapGestureRecognizer *) sender
{
    if (!moreItemDetailEnable) {
        moreItemDetailEnable =  true;
        
        reloadFlag = NO;
        int viewCount =[[[moreItemsArray objectAtIndex:(int)(UIGestureRecognizer*)[sender.view tag]]objectForKey:@"views_count"]intValue];
        viewCount = viewCount+1;
        if ([NSString stringWithFormat:@"%d",viewCount] != (NSString*)[NSNull null])
        {
            [[moreItemsArray objectAtIndex:(int)(UIGestureRecognizer*)[sender.view tag]]setObject:[NSString stringWithFormat:@"%d",viewCount] forKey:@"views_count"];
        }
        ItemDetailPage * detailPage = [[ItemDetailPage alloc]initWithNibName:@"ItemDetailPage" bundle:nil];
        [detailPage detailPageArray:moreItemsArray selectedIndex:(int)(UIGestureRecognizer*)[sender.view tag]];
        
        [self.navigationController pushViewController:detailPage animated:YES];
        [detailPage release];
    }
}
-(void)relateditemGestureAction:(UITapGestureRecognizer *) sender
{
    if (!moreItemDetailEnable) {
        moreItemDetailEnable =  true;
        
        reloadFlag = NO;
        int viewCount =[[[relatedItemsArray objectAtIndex:(int)(UIGestureRecognizer*)[sender.view tag]]objectForKey:@"views_count"]intValue];
        viewCount = viewCount+1;
        if ([NSString stringWithFormat:@"%d",viewCount] != (NSString*)[NSNull null])
        {
            [[relatedItemsArray objectAtIndex:(int)(UIGestureRecognizer*)[sender.view tag]]setObject:[NSString stringWithFormat:@"%d",viewCount] forKey:@"views_count"];
        }
        /*
        NSDictionary * dict = [relatedItemsArray objectAtIndex:[sender.view tag]];
        NSString *ID = [dict valueForKey:@"item_id"];
        int index = [relatedItemsArray indexOfObjectPassingTest:^BOOL(NSDictionary *items, NSUInteger idx, BOOL *stop) {
            return [[items objectForKey:@"item_id"] isEqualToString:ID];
                }];
        NSLog(@"The dictionary: %@ with id: %d",dict,(int)index);
        */
        ItemDetailPage * detailPage = [[ItemDetailPage alloc]initWithNibName:@"ItemDetailPage" bundle:nil];
        [detailPage detailPageArray:relatedItemsArray selectedIndex:(int)(UIGestureRecognizer*)[sender.view tag]];
        
        [self.navigationController pushViewController:detailPage animated:YES];
        [detailPage release];
    }
}

-(void)expiredToBacktoSale
{
    
    
    [self closePopup];
    
    
    NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
    
    if ([defaultuser objectForKey:@"USERID"]!=NULL)
    {
        
        NSString * message;
        
        message = @"Kindly buy the Ad subscription to reactivate your Ad OR if you already have subscription balance it will be deducted \n\nClick OK to continue";
        
        
//        UIAlertController * alert = [UIAlertController
//                                         alertControllerWithTitle:message
//                                         message:[message lowercaseString]
//                                         preferredStyle:UIAlertControllerStyleAlert];
//
//
//
//            NSMutableParagraphStyle *paraStyle = [[NSMutableParagraphStyle alloc] init];
//            paraStyle.alignment = NSTextAlignmentLeft;
//
//            NSMutableAttributedString *atrStr = [[NSMutableAttributedString alloc] initWithString:[message lowercaseString] attributes:@{NSParagraphStyleAttributeName:paraStyle,NSFontAttributeName:[UIFont systemFontOfSize:13.0]}];
//
//            [alert setValue:atrStr forKey:@"attributedMessage"];
//            [self.view.window.rootViewController presentViewController:alert animated:YES completion:nil];
        
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                     message:message
                                     preferredStyle:UIAlertControllerStyleAlert];
      
      NSMutableParagraphStyle *paraStyle = [[NSMutableParagraphStyle alloc] init];
      paraStyle.alignment = NSTextAlignmentLeft;

      NSMutableAttributedString *atrStr = [[NSMutableAttributedString alloc] initWithString:message attributes:@{NSParagraphStyleAttributeName:paraStyle,NSFontAttributeName:[UIFont systemFontOfSize:13.0]}];

      [alert setValue:atrStr forKey:@"attributedMessage"];
      
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
            
            NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
            NSString *urlString = [NSString stringWithFormat:@"%@changeexpiredstatus",restSiteURL];
            NSURL *url = [NSURL URLWithString:urlString];
            
            NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&item_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"id"]];
            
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
                    
                    NSLog(@"Check expired response=%@", responseDictionary);
                    
                    //you have subscription plan so we deduct
                    if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                    {
                        dispatch_async(dispatch_get_main_queue(), ^{
                            
                            //NSLog(@"%@", [responseDictionary objectForKey:@"message"]);
                            
                            [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]setObject:@"onsale" forKey:@"item_status"];
                            [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]setObject:@"Normal" forKey:@"promotion_type"];
                            [self settingSubViewsToMainView];
                            
                        });
                        [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                        
                    }
                    //no subscription plan redirect page
                    else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"false"])
                    {
                        
                        //   [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                        
                        dispatch_async(dispatch_get_main_queue(), ^{
                            
                            Addproductpromo * obj = [[Addproductpromo alloc]initWithNibName:@"Addproductpromo" bundle:nil];
                            [self.navigationController pushViewController:obj animated:YES];
                            [obj release];
                            
                        });
                    }
                    else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                        
                        [HSUtility adminDisable];
                        [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                        
                    }
                }
            }];
            [dataTask resume];
            
        }];
        [alert addAction:yesButton];
        
        
        //
        UIAlertAction* noButton = [UIAlertAction
                                   actionWithTitle:[delegate.languageDict objectForKey:@"cancel"]
                                   style:UIAlertActionStyleCancel
                                   handler:^(UIAlertAction * action) {
            //Handle no, thanks button
            [self stopLoading];
        }];
        
        [alert addAction:noButton];
        [self.view.window.rootViewController presentViewController:alert animated:YES completion:nil];
    }
    
}

#pragma mark - Report product

-(void)reportThisItem
{
    
    [self closePopup];
    NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
    if ([defaultuser objectForKey:@"USERID"]!=NULL)
    {
        //
        
        NSString * message;
        if ([[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"report"]uppercaseString]isEqualToString:@"YES"])
        {
            message = [delegate.languageDict objectForKey:@"Did you like to undo report this item?"];
            {
                NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
                NSString *urlString = [NSString stringWithFormat:@"%@reportitem",restSiteURL];
                NSURL *url = [NSURL URLWithString:urlString];
                NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&item_id=%@&report_content=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"id"],[[NSUserDefaults standardUserDefaults]objectForKey:@"reportContent"]];
                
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
                        NSLog(@"responseDictionary, report :%@",responseDictionary);
                        if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                        {
                            dispatch_async(dispatch_get_main_queue(), ^{
                                
                                if ([[responseDictionary objectForKey:@"message"]isEqualToString:@"Reported Successfully"]) {
                                    [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]setObject:@"yes" forKey:@"report"];
                                    [reportItemLabel setText:[delegate.languageDict objectForKey:@"undo_report"]];
                                    [reportBtn setTitle:[delegate.languageDict objectForKey:@"undo_report"] forState:UIControlStateNormal];
                                    [self showAlertconroll:[delegate.languageDict objectForKey:@"reported_successfully"] tag:0];
                                    
                                }
                                else
                                {
                                    [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]setObject:@"no" forKey:@"report"];
                                    
                                    [reportItemLabel setText:[delegate.languageDict objectForKey:@"report_product"]];
                                    [reportBtn setTitle:[delegate.languageDict objectForKey:@"report_ad"] forState:UIControlStateNormal];

                                    
                                    [self showAlertconroll:[delegate.languageDict objectForKey:@"unreported_successfully"] tag:0];
                                    [[NSUserDefaults standardUserDefaults]setObject:@"" forKey:@"reportContent"];
                                    //[self viewDidLoad];
                                }
                            });
                        }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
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
        else
        {
            message = [delegate.languageDict objectForKey:@"Did you like to report this item?"];
            ReportPage * ReportpageObj = [[ReportPage alloc]initWithNibName:@"ReportPage" bundle:nil];
            [ReportpageObj pageFromMethod:@"item" itemArray:[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]];
            [self.navigationController pushViewController:ReportpageObj animated:YES];
            [ReportpageObj release];
            
        }

        
    }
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

-(void)reportThisItem1
{
    
    [self closePopup];
    NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
    if ([defaultuser objectForKey:@"USERID"]!=NULL)
    {
        //
        
        NSString * message;
        if ([[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"report"]uppercaseString]isEqualToString:@"YES"])
        {
            message = [delegate.languageDict objectForKey:@"Did you like to undo report this item?"];
            
        }
        else
        {
            message = [delegate.languageDict objectForKey:@"Did you like to report this item?"];
        }
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                     message:message
                                     preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
            if (message == [delegate.languageDict objectForKey:@"Did you like to report this item?"]){
                ReportPage * ReportpageObj = [[ReportPage alloc]initWithNibName:@"ReportPage" bundle:nil];
                [ReportpageObj pageFromMethod:@"item" itemArray:[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]];
                [self.navigationController pushViewController:ReportpageObj animated:YES];
                [ReportpageObj release];
            }
            else{
                NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
                NSString *urlString = [NSString stringWithFormat:@"%@reportitem",restSiteURL];
                NSURL *url = [NSURL URLWithString:urlString];
                NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&item_id=%@&report_content=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"id"],[[NSUserDefaults standardUserDefaults]objectForKey:@"reportContent"]];
                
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
                        NSLog(@"responseDictionary, report1 :%@",responseDictionary);
                        if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                        {
                            dispatch_async(dispatch_get_main_queue(), ^{
                                
                                if ([[responseDictionary objectForKey:@"message"]isEqualToString:@"Reported Successfully"]) {
                                    [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]setObject:@"yes" forKey:@"report"];
                                    [reportItemLabel setText:[delegate.languageDict objectForKey:@"undo_report"]];
                                    [reportButton setTitle:[delegate.languageDict objectForKey:@"undo_report"] forState:UIControlStateNormal];
                                    [self showAlertconroll:[delegate.languageDict objectForKey:@"reported_successfully"] tag:0];
                                    
                                }
                                else
                                {
                                    [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]setObject:@"no" forKey:@"report"];
                                    
                                    [reportItemLabel setText:[delegate.languageDict objectForKey:@"report_product"]];
                                    [reportButton setTitle:[delegate.languageDict objectForKey:@"report_ad"] forState:UIControlStateNormal];
                                    [self showAlertconroll:[delegate.languageDict objectForKey:@"unreported_successfully"] tag:0];
                                    [[NSUserDefaults standardUserDefaults]setObject:@"" forKey:@"reportContent"];
                                }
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
            
            
        }];
        [alert addAction:yesButton];
        //
        UIAlertAction* noButton = [UIAlertAction
                                   actionWithTitle:[delegate.languageDict objectForKey:@"cancel"]
                                   style:UIAlertActionStyleCancel
                                   handler:^(UIAlertAction * action) {
            //Handle no, thanks button
        }];
        
        [alert addAction:noButton];
        [self presentViewController:alert animated:YES completion:nil];
        //        NSString * message;
        //        if ([[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"report"]uppercaseString]isEqualToString:@"YES"])
        //        {
        //            message = [delegate.languageDict objectForKey:@"Did you like to undo report this item?"];
        //        }
        //        else
        //        {
        //            message = [delegate.languageDict objectForKey:@"Did you like to report this item?"];
        //        }
        //        UIAlertController * alert = [UIAlertController
        //                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
        //                                     message:message
        //                                     preferredStyle:UIAlertControllerStyleAlert];
        //        UIAlertAction* yesButton = [UIAlertAction
        //                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
        //                                    style:UIAlertActionStyleDefault
        //                                    handler:^(UIAlertAction * action) {
        //                                        //-(void)reportitem:(NSString *)api_username :(NSString *)api_password :(NSString *)user_id :(NSString *)item_id ;
        //
        //                                        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        //                                        NSString *urlString = [NSString stringWithFormat:@"%@reportitem",restSiteURL];
        //                                        NSURL *url = [NSURL URLWithString:urlString];
        //                                        NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&item_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"id"]];
        //
        //                                        //create the Method "GET" or "POST"
        //                                        [urlRequest setHTTPMethod:@"POST"];
        //                                        [urlRequest setURL:url];
        //                                        //Convert the String to Data
        //                                        NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
        //
        //                                        //Apply the data to the body
        //                                        [urlRequest setHTTPBody:data1];
        //
        //                                        NSURLSession *session = [NSURLSession sharedSession];
        //                                        NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        //                                            if(data!=nil){
        //                                                NSError *parseError = nil;
        //                                                NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
        //                                                if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
        //                                                {
        //                                                    dispatch_async(dispatch_get_main_queue(), ^{
        //
        //                                                        if ([[responseDictionary objectForKey:@"message"]isEqualToString:@"Reported Successfully"]) {
        //                                                            [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]setObject:@"yes" forKey:@"report"];
        //                                                            [reportItemLabel setText:[delegate.languageDict objectForKey:@"undo_report"]];
        //                                                            [reportBtn setTitle:[delegate.languageDict objectForKey:@"undo_report"] forState:UIControlStateNormal];
        //                                                            [self showAlertconroll:[delegate.languageDict objectForKey:@"reported_successfully"] tag:0];
        //
        //                                                        }
        //                                                        else
        //                                                        {
        //                                                            [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]setObject:@"no" forKey:@"report"];
        //
        //                                                            [reportItemLabel setText:[delegate.languageDict objectForKey:@"report_product"]];
        //                                                            [reportBtn setTitle:[delegate.languageDict objectForKey:@"report_product"] forState:UIControlStateNormal];
        //                                                            [self showAlertconroll:[delegate.languageDict objectForKey:@"unreported_successfully"] tag:0];
        //                                                        }
        //                                                    });
        //                                                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
        //                                                    [HSUtility adminDisable];
        //                                                }
        //                                            }
        //                                        }];
        //                                        [dataTask resume];
        //                                    }];
        //        [alert addAction:yesButton];
        //
        //        UIAlertAction* noButton = [UIAlertAction
        //                                   actionWithTitle:[delegate.languageDict objectForKey:@"cancel"]
        //                                   style:UIAlertActionStyleCancel
        //                                   handler:^(UIAlertAction * action) {
        //                                       //Handle no, thanks button
        //                                   }];
        //
        //        [alert addAction:noButton];
        //        [self presentViewController:alert animated:YES completion:nil];
        
    }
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

#pragma mark - TextView Delegates
- (void)textFieldDidBeginEditing:(UITextField *)textField
{
    if (textField.tag == 10) {
        numberToolbar.hidden = NO;
        // [textField setKeyboardType:UIKeyboardTypeDecimalPad];
        [textField setKeyboardType:UIKeyboardTypeNumberPad];
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector (keyboardWillShow:) name: UIKeyboardWillShowNotification object:nil];
        
    }else{
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector (keyboardWillShow:) name: UIKeyboardWillShowNotification object:nil];
        
    }
    
}
-(void)textFieldDidEndEditing:(UITextField *)textField
{
    [self.view endEditing:YES];
    
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector (keyboardWillHide:)
                                                 name: UIKeyboardWillHideNotification object:nil];
    [self.view endEditing:YES];
}
- (BOOL)textFieldShouldReturn:(UITextField *)textField
{
    [textField resignFirstResponder];
    [self.view endEditing:YES];
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector (keyboardWillHide:)
                                                 name: UIKeyboardWillHideNotification object:nil];
    
    [self.view endEditing:YES];
    
    return YES;
}

-(BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string
{
    NSString *resultText = [textField.text stringByReplacingCharactersInRange:range withString:string];
    
    //NSLog(@"Length=>%lu", (unsigned long)[resultText length]);
    
    
    if(textField.tag==10){
        
        //        NSString *newString = [textField.text stringByReplacingCharactersInRange:range withString:string];
        
        NSCharacterSet *nonNumberSet = [[NSCharacterSet characterSetWithCharactersInString:@"0123456789."] invertedSet];
        
        // allow backspace
        if (range.length == 0 && [string length] == 0){
            return YES;
        }
        if ([string isEqualToString:@"."] ){
            if (range.location == 0) {
                return NO;
            }
            if(dotLocation == 0){
                dotLocation = range.location;
                return YES;
            }
            else{
                return NO;
            }
        }
        if (range.location == dotLocation && string.length==0) {
            dotLocation = 0;
        }
        if (dotLocation > 0 && range.location > dotLocation+2) {
            return NO;
        }
        if(range.location >= 15)
        {
            //dotLocation = range.location;
            if (dotLocation>=10 || string.length==0) {
                return YES;
            }
            else if(range.location > dotLocation+2){
                return NO;
            }
            
        }
        
        NSString *newValue = [[textField text] stringByReplacingCharactersInRange:range withString:string];
        newValue = [[newValue componentsSeparatedByCharactersInSet:nonNumberSet] componentsJoinedByString:@""];
        textField.text = newValue;
        
        typeYourOfferTxtView.text = [NSString stringWithFormat:@"%@", [delegate currency_separation:textField.text :@"editing"]];
        
        NSString * offer = [NSString stringWithFormat:@"%@", [delegate currency_separation:textField.text :@"editing"]];
        //NSLog(@"type your offer==> %@", offer);
        return NO;
        
        
        //return resultText.length <= 9;
    }
    else{
        return YES;
    }
    
}

- (BOOL)textView:(UITextView *)textView shouldChangeTextInRange:(NSRange)range replacementText:(NSString *)text
{
    
    if([textView.text length]>0){
        NSString *lastChar = [textView.text substringFromIndex:[textView.text length] - 1];
        if([lastChar isEqualToString:@" "]){
            if([text isEqualToString:lastChar]){
                return NO;
            }
        }
    }
    if([text isEqualToString:@"\n"])
    {
        [textView resignFirstResponder];
        return NO;
    }
    return makeAnOfferTxtView.text.length + (text.length - range.length) <= 180;
    return YES;
}


-(void) textViewDidChange:(UITextView *)textView
{
    CGFloat fixedWidth = textView.frame.size.width;
    CGSize newSize = [textView sizeThatFits:CGSizeMake(fixedWidth, MAXFLOAT)];
    CGRect newFrame = textView.frame;
    newFrame.size = CGSizeMake(fmaxf(newSize.width, fixedWidth), newSize.height);
    textView.frame = newFrame;
    if(![textView hasText])
    {
        lblPlaceholder.hidden = NO;
    }
    else
    {
        lblPlaceholder.hidden = YES;
    }
    
}


- (BOOL) textViewShouldBeginEditing:(UITextView *)textView {
    
    UITextView *dummyTxtView = [self.view viewWithTag:101];
    UITextView *dummyTxtView1 = [self.view viewWithTag:201];
    UITextView *dummyTxtView2 = [self.view viewWithTag:202];
    
    
    if (dummyTxtView)
    {
        
        dummyTxtView.text = textView.text;
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector (keyboardWillShow:) name: UIKeyboardWillShowNotification object:nil];
        
    }
    
    //    if (dummyTxtView1){
    //        //        textView.text = @"";
    //        dummyTxtView2.text = [delegate.languageDict objectForKey:@"type_your_message"];
    //
    //        [[NSNotificationCenter defaultCenter] addObserver:self
    //                                                 selector:@selector (keyboardWillShow:) name: UIKeyboardWillShowNotification object:nil];
    //
    //    }
    
    if (dummyTxtView2){
        //        textView.text = @"";//
        dummyTxtView1.text = [delegate.languageDict objectForKey:@"type_your_offer"];
        
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector (keyboardWillShow:) name: UIKeyboardWillShowNotification object:nil];
        
    }
    
    
    if (![textView hasText])
    {
        lblPlaceholder.hidden = NO;
    }
    else
    {
        lblPlaceholder.hidden = YES;
    }
    return YES;
    
    
}

-(BOOL) textViewShouldEndEditing:(UITextView *)textView
{
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector (keyboardWillHide:)
                                                 name: UIKeyboardWillHideNotification object:nil];
    return YES;
    
}


- (void) keyboardWillShow:(NSNotification *)note
{
    // Assign new frame to your view
    if (typeYourOfferTxtView) {
        [makeAnOfferBG setFrame:CGRectMake(0, -255, delegate.windowWidth, delegate.windowHeight)];
        
        //here taken -110 for example i.e. your view will be scrolled to -110. change its value according to your requirement.
        
    }
    
    //    if (makeAnOfferTxtView) {
    //        [makeAnOfferBG setFrame:CGRectMake(0, -210, delegate.windowWidth, delegate.windowHeight)]; //here taken -110 for example i.e. your view will be scrolled to -110. change its value according to your requirement.
    //
    //    }
    
    
}

- (void) keyboardWillHide:(NSNotification *)note
{
    //  [makeAnOfferBG setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight)];
    
}




#pragma mark - Alert
-(void) showAlertconroll:(NSString*)message tag:(int)tag
{
    UIAlertController *controller = [UIAlertController alertControllerWithTitle: @""
                                                                        message: message
                                                                 preferredStyle: UIAlertControllerStyleAlert];
    UIAlertAction *alertAction = [UIAlertAction actionWithTitle: [delegate.languageDict objectForKey:@"ok"]
                                                          style: UIAlertActionStyleDestructive
                                                        handler: ^(UIAlertAction *action) {
        
    }];
    [controller addAction: alertAction];
    [self.view.window.rootViewController presentViewController: controller animated: YES completion: nil];
}




- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldReceiveTouch:(UITouch *)touch
{
    //NSLog(@"shouldReceiveTouch");
    
    
    return YES;
}

#pragma mark TableViewDelagate
-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 1;
}


-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    return 30;
}
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return 0;
}
-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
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
    return cell;
    
}
#pragma mark TableViewDataSource
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
}


#pragma  mark - Dealloc and memory Warning

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}
- (void)dealloc {
    [super dealloc];
    [makeAnOfferBG release];
    [makeAnOffUserImageView release];
    [typeYourOfferTxtView release];
    [makeAnOfferTxtView release];
    [makeoffersendBtn release];
    [makeANOfferUserNameLabel release];
    [makeOffbgBtn release];
    [makeAnView release];
    [_offerCustomView release];
    [makeanOfferBorderView release];
}

/**
 Right now we are not using this function it will be used in the future
 */

-(void) detailPageArray:(NSMutableArray*)locdetailPageArray selectedIndex:(int)selectedIndex
{
    //NSLog(@"Selected ItemDetails=> %@",locdetailPageArray);
    
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    detailSelectedIndex = selectedIndex;
    detailItemsArray = [[NSMutableArray alloc]initWithCapacity:0];
    [detailItemsArray addObjectsFromArray:locdetailPageArray];
    delegate.detailArraySelectedIndex = selectedIndex;
    [delegate.detailPageArray removeAllObjects];
    [delegate.detailPageArray addObjectsFromArray:detailItemsArray];
}

- (void)dismisspage {
    //NSLog(@"dismisspage");
}

-(void) morelikeButtonTapped:(id)sender
{
    int index=(int)[sender tag];
    NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
    
    if ([defaultuser objectForKey:@"USERID"]!=NULL)
    {
        int likecount = [[[moreItemsArray objectAtIndex:index] objectForKey:@"likes_count"] intValue];
            if([[[moreItemsArray objectAtIndex:index] objectForKey:@"liked"] isEqualToString:@"yes"]){
                [[moreItemsArray objectAtIndex:index] setObject:@"no" forKey:@"liked"];
                likecount = likecount -1;
            }
            else
            {
                likecount = likecount +1;

                [[moreItemsArray objectAtIndex:index] setObject:@"yes" forKey:@"liked"];
            }
        [[moreItemsArray objectAtIndex:index] setObject:[NSString stringWithFormat:@"%d",likecount] forKey:@"likes_count"];

        [_moreItemsgridView reloadData];
        morelikeindex = index;
        [self performSelectorOnMainThread:@selector(moreLikeItemAPI) withObject:nil waitUntilDone:YES];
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

-(void) moreLikeItemAPI
{

    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@Itemlike",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&item_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[moreItemsArray objectAtIndex:morelikeindex]objectForKey:@"id"]];
    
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
            NSLog(@"responseDictionary, morelike :%@",responseDictionary);
            int likecount=[[[moreItemsArray objectAtIndex:morelikeindex] objectForKey:@"likes_count"] intValue];
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
//                [HSUtility adminDisable];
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
-(void) relatedlikeButtonTapped:(id)sender
{
    int index=(int)[sender tag];
    NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
    
    if ([defaultuser objectForKey:@"USERID"]!=NULL)
    {
        int likecount = [[[relatedItemsArray objectAtIndex:index] objectForKey:@"likes_count"] intValue];
            if([[[relatedItemsArray objectAtIndex:index] objectForKey:@"liked"] isEqualToString:@"yes"]){
                [[relatedItemsArray objectAtIndex:index] setObject:@"no" forKey:@"liked"];
                likecount = likecount -1;
            }
            else
            {
                likecount = likecount +1;

                [[relatedItemsArray objectAtIndex:index] setObject:@"yes" forKey:@"liked"];
            }
        [[relatedItemsArray objectAtIndex:index] setObject:[NSString stringWithFormat:@"%d",likecount] forKey:@"likes_count"];

        [_relatedItemsgridView reloadData];
        relatedlikeindex = index;
        [self performSelectorOnMainThread:@selector(relatedmoreLikeItemAPI) withObject:nil waitUntilDone:YES];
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

-(void) relatedmoreLikeItemAPI
{

    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@Itemlike",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&item_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[relatedItemsArray objectAtIndex:relatedlikeindex]objectForKey:@"id"]];
    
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
            NSLog(@"responseDictionary, relatedmorelike :%@",responseDictionary);
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
//                [HSUtility adminDisable];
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
@end


