//
//  AddBannerPage.m
//  HSJoysale
//
//  Created by HTS-Product on 12/07/19.
//  Copyright © 2019 Hitasoft. All rights reserved.
//

#import "AddBannerPage.h"
#import "EditProfileImagePage.h"
#import "IQKeyboardManager/IQKeyboardManager.h"
#import "UILabel+Boldify.h"
//#import <PlugNPlay/PlugNPlay.h>
#import <CommonCrypto/CommonDigest.h>
#import "EditProfile.h"
#import "AdvertiseHistory.h"
#import "PickLocation.h"
#import <PayUCheckoutProKit/PayUCheckoutProKit.h>
#import <PayUCheckoutProBaseKit/PayUCheckoutProBaseKit.h>
#import <PayUParamsKit/PayUParamsKit.h>
#import "Utils.h"

#import <Razorpay/Razorpay-Swift.h>


static const CGFloat KEYBOARD_ANIMATION_DURATION = 0.3;
static const CGFloat MINIMUM_SCROLL_FRACTION = 0.2;
static const CGFloat MAXIMUM_SCROLL_FRACTION = 0.8;
static const CGFloat PORTRAIT_KEYBOARD_HEIGHT = 216;
static const CGFloat LANDSCAPE_KEYBOARD_HEIGHT = 162;
CGFloat animatedDistance;

@interface AddBannerPage ()<UINavigationControllerDelegate,UIImagePickerControllerDelegate,UIActionSheetDelegate,UITextFieldDelegate,locationDelegate,PayUCheckoutProDelegate,RazorpayPaymentCompletionProtocolWithData>
{
    UIScrollView *scrlView;
    NSString * transactionID;
    CGFloat total_price;
    NSString * total_price1;
    NSString * number;
    NSString * email;
}


@end
RazorpayCheckout *razorpaytwo;
@implementation AddBannerPage


- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
    [self initialSetup];
    
    razorpaytwo = [RazorpayCheckout initWithKey:pay_key andDelegateWithData:self];
    
    if (delegate.currentlatitude!=0)
    {
        [delegate.postProductArray replaceObjectAtIndex:7 withObject:[NSString stringWithFormat:@"%@",[delegate.selectedLocationArray objectAtIndex:2]]];
        [delegate.postProductArray replaceObjectAtIndex:10 withObject:[NSString stringWithFormat:@"%@",[delegate.selectedLocationArray objectAtIndex:0]]];
        [delegate.postProductArray replaceObjectAtIndex:11 withObject:[NSString stringWithFormat:@"%@",[delegate.selectedLocationArray objectAtIndex:1]]];
    }
    delegate.location_address = @"WorldWide";
    delegate.location_lat = 0;
    delegate.location_lng = 0;
    invoicenumber = [[NSMutableArray alloc] init];
    BucketID = [[NSMutableArray alloc] init];
    [BucketID addObject:@""];
    [BucketID addObject:@""];
    [invoicenumber addObject:@""];
    [self getinvoicenumber];
    state = [[NSMutableArray alloc] init];
    [state addObject:@""];
    gst_tin = [[NSMutableArray alloc] init];
    [gst_tin addObject:@""];
    [self userProfileBillingAddress];
//    delegate.location_address = @"WorldWide";
//    delegate.location_lat = 0;
//    delegate.location_lng = 0;
     
     
     
}
-(void)getinvoicenumber{
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@get_invoicenumber",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate ;
    
    
    userUpdate = [NSString stringWithFormat:@"%@&user_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]];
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
                [invoicenumber replaceObjectAtIndex:0 withObject:[responseDictionary objectForKey:@"message"]];
            }
        }
    }];
    [dataTask resume];

}
- (void) userProfileBillingAddress
{
    //    [self performSelectorOnMainThread:@selector(startLoading) withObject:nil waitUntilDone:YES];
    
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@profile",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]];
    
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
                    [self performSelectorInBackground:@selector(stopLoading) withObject:nil];
                    //modified-AS
                NSMutableDictionary *datainclution;
                datainclution = [responseDictionary objectForKey:@"result"];
                [state replaceObjectAtIndex:0 withObject:[datainclution objectForKey:@"state_list"]];
                [gst_tin replaceObjectAtIndex:0 withObject:[datainclution objectForKey:@"gstin_no"]];
//                        gst_tin = [NSString stringWithFormat:@"%@",[[responseDictionary objectForKey:@"result"] objectForKey:@"gstin_no"]];
//                        state = [NSString stringWithFormat:@"%@",[[responseDictionary objectForKey:@"result"] objectForKey:@"state_list"]];
                        NSLog(@"billig_address");
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                dispatch_async(dispatch_get_main_queue(), ^{
                    [self performSelectorInBackground:@selector(stopLoading) withObject:nil];
                });
//                [HSUtility adminDisable];
            }
        }
    }];
    [dataTask resume];
}
-(void)userMobilecheck{
        
    UIAlertController * alert = [UIAlertController alertControllerWithTitle:@"Alert" message:@"user must update the mobile number for further process" preferredStyle:UIAlertControllerStyleAlert];
                           UIAlertAction* yesButton = [UIAlertAction actionWithTitle:@"update" style:UIAlertActionStyleDefault handler:^(UIAlertAction * action) {
                                                            NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
                                                               if ([defaultuser objectForKey:@"USERID"]!=NULL)
                                                               {
                                                                   EditProfile * EditProfilePageObj = [[EditProfile alloc]initWithNibName:@"EditProfile" bundle:nil];
                                                                   [self.navigationController pushViewController:EditProfilePageObj animated:YES];
                                                                   [EditProfilePageObj release];
                                                               }
                           }];
                           [alert addAction:yesButton];
                           [self presentViewController:alert animated:YES completion:nil];

}


-(void) viewWillAppear:(BOOL)animated{
    
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }else{
        if([delegate.userMobileNumber isEqualToString:@""]){
        [self performSelector:@selector(userMobilecheck) withObject:nil afterDelay:2];
        }
        
    //    delegate.dismissTag = NO;
            
        CLAuthorizationStatus status = [CLLocationManager authorizationStatus];
        // If the status is  granted for when in use, display an current loc
        if (( status == kCLAuthorizationStatusAuthorizedWhenInUse) && (!delegate.dismissTag))
            {
                  //  [self currntLocationConfig];
            }
        
    [[IQKeyboardManager sharedManager] setEnable:true];
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
        
    [self setNeedsStatusBarAppearanceUpdate];
    
    if ([self.navigationController respondsToSelector:@selector(interactivePopGestureRecognizer)]) {
        self.navigationController.interactivePopGestureRecognizer.enabled = NO;
    }
        


    [self.navigationController setNavigationBarHidden:NO];
    [self barButtonFunction];
    

        
    [super viewWillAppear:YES];
        
        
    }
}

#pragma mark - config initia set up
-(void)initialSetup{
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    paytype = [delegate.adminDict objectForKey:@"payment_type"];
    pay_key =  [delegate.adminDict objectForKey:@"razorpayment_key"];;
}
-(void)setInfo:(NSDictionary * )info{
    self.infoDict = [[NSDictionary alloc] init];
    self.infoDict = info;
    [self configDesign];
    [self getBraintreeToken];
}

#pragma mark - Navigation Items

-(void) barButtonFunction
{
    UIView * leftNaviNaviButtonView = [[UIView alloc] initWithFrame:CGRectMake(0, 0,delegate.windowWidth, 44)];
    [leftNaviNaviButtonView setBackgroundColor:AppThemeColor];
    self.navigationController.view.backgroundColor = AppThemeColor;

    UIBarButtonItem * negativeSpacer = [[[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFixedSpace target:nil action:nil]autorelease];
    if (isAboveiOSVersion7){
        negativeSpacer.width = -20;
    }else{
        negativeSpacer.width = -10;
    }
    
    UIButton *backBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [backBtn setBackgroundColor:clearcolor];
    [backBtn setTag:1000];
    [backBtn setFrame:CGRectMake(0+[HSUtility adjustablePadding],2,45,40)];
    backBtn.imageEdgeInsets = UIEdgeInsetsMake(8, 0, 8, 0);
    [backBtn setImage:[UIImage imageNamed:@"back_btnitem.png"] forState:UIControlStateNormal];
    [backBtn setImage:[UIImage imageNamed:@"back_btnitem.png"] forState:UIControlStateHighlighted];
    [backBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [backBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [backBtn addTarget:self action:@selector(backBtnClicked) forControlEvents:UIControlEventTouchUpInside];
    [leftNaviNaviButtonView addSubview:backBtn];
    
    UILabel * UserName = [[[UILabel alloc]init]autorelease];
    [UserName setText:[delegate.languageDict valueForKey:@"ad_banner"]];
    [UserName setTextColor:whitecolor];
    [UserName setBackgroundColor:clearcolor];
    [UserName setFont:[UIFont fontWithName:appFontRegular size:20]];
    [UserName setFrame:CGRectMake(0,5,delegate.windowWidth,34)];
    [UserName setTextAlignment:NSTextAlignmentCenter];
    [leftNaviNaviButtonView addSubview:UserName];
    
    
    [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:leftNaviNaviButtonView]autorelease], nil]];
    [leftNaviNaviButtonView release];
}

#pragma mark ButtonAction
-(void) backBtnClicked{
    delegate.dismissTag = NO;
    [self.navigationController popViewControllerAnimated:YES];
}


-(void) currntLocationConfig
{
    
        [self.view endEditing:YES];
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
        
            [self presentViewController:alert animated:true completion:nil];
        
    }else{
        [self configLocationManager ];
    }
}

//config default location manager
   -(void)configLocationManager{
       locationManager = [[CLLocationManager alloc] init];
       locationManager.delegate = self;
       locationManager.distanceFilter = kCLDistanceFilterNone;
       locationManager.desiredAccuracy = kCLLocationAccuracyHundredMeters;
       [locationManager startUpdatingLocation];
       if ([[[UIDevice currentDevice] systemVersion] floatValue] >= 8.0)
           [locationManager requestWhenInUseAuthorization];
   }

- (void)locationManager:(CLLocationManager *)manager didUpdateLocations:(NSArray *)locations{
    
    CLLocation *location = [locations objectAtIndex:0];
    current_location = location.coordinate;
    [self getAddress:current_location];
    [locationManager stopUpdatingLocation];

}


-(void)getAddress:(CLLocationCoordinate2D )coordinate {

    [[GMSGeocoder geocoder] reverseGeocodeCoordinate:coordinate completionHandler:^(GMSReverseGeocodeResponse* response, NSError* error) {
        if ([[response results] count] != 0) {
        GMSAddress * addressObj = [[response results] firstObject];
        NSLog(@"coordinate.latitude=%f", addressObj.coordinate.latitude);
        NSLog(@"coordinate.longitude=%f", addressObj.coordinate.longitude);
        NSLog(@"thoroughfare=%@", addressObj.thoroughfare);
        NSLog(@"locality=%@", addressObj.locality);
        NSLog(@"subLocality=%@", addressObj.subLocality);
        NSLog(@"administrativeArea=%@", addressObj.administrativeArea);
        NSLog(@"postalCode=%@", addressObj.postalCode);
        NSLog(@"country=%@", addressObj.country);
        NSLog(@"lines=%@", addressObj.lines);


            [[NSUserDefaults standardUserDefaults]setObject:[addressObj.lines objectAtIndex:0] forKey:@"fetchcurrent_location"];
            [[NSUserDefaults standardUserDefaults]setObject:[NSString stringWithFormat:@"%f", addressObj.coordinate.latitude]  forKey:@"fetchcurrent_lat"];
            [[NSUserDefaults standardUserDefaults]setObject:[NSString stringWithFormat:@"%f", addressObj.coordinate.longitude] forKey:@"fetchcurrent_lng"];

            NSLog(@"Banner Current locatation is : %@",[[NSUserDefaults standardUserDefaults]objectForKey:@"fetchcurrent_location"]);
            
            [SelectedLocationLbl setText:[[NSUserDefaults standardUserDefaults] objectForKey:@"fetchcurrent_location"]];
            
            if (![delegate.bannerShortAddress isEqualToString:@""])
            {
                [SelectedLocationLbl setText: delegate.bannerShortAddress];

            }

            [SelectedLocationLbl setTextColor:headercolor];

            [self stopLoading];
        }
    }];
}


-(void)configDesign{
    
    [self showDatePicker];
    self.view.backgroundColor = lineviewColor;
    UIView * mainView = [[UIView alloc] init];
    if(is_iPhoneX) {
      [mainView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-168)];
    }
    else {
        [mainView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-100)];

    }
      [mainView.layer setMasksToBounds:YES];
      [self.view addSubview:mainView];
    scrlView = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight)];
    [scrlView setBackgroundColor:lineviewColor];
    [scrlView setDelegate:self];
    [mainView addSubview:scrlView];
    
    
    CGFloat width = (delegate.windowWidth-30)/2;
    webImgView = [[UIImageView alloc] initWithFrame:CGRectMake(10, 10, width, 100)];
    [webImgView setContentMode:UIViewContentModeScaleAspectFill];
    [webImgView setBackgroundColor:whitecolor];
    webImgView.layer.cornerRadius = 5.0f;
    webImgView.clipsToBounds = TRUE;
    [scrlView addSubview:webImgView];
    
    webBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [webBtn setFrame:CGRectMake(10, 10, width, 100)];
    [webBtn setImage:[UIImage imageNamed:@"plus_sign.png"] forState:UIControlStateNormal];
    [webBtn setImageEdgeInsets:UIEdgeInsetsMake(20, 55, 20, 55)];
    [webBtn addTarget:self action:@selector(addWebImg:) forControlEvents:UIControlEventTouchUpInside];
    [scrlView addSubview:webBtn];
    
    webCloseBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [webCloseBtn setFrame:CGRectMake(width-25, 20, 25, 25)];
    [webCloseBtn setImage:[UIImage imageNamed:@"delete.png"] forState:UIControlStateNormal];
    [webCloseBtn addTarget:self action:@selector(deleteWebImg:) forControlEvents:UIControlEventTouchUpInside];
    [scrlView addSubview:webCloseBtn];
    
    
    webInfoLbl = [[UILabel alloc]initWithFrame:CGRectMake(10,115,width,30)];
    [webInfoLbl setText:[delegate.languageDict valueForKey:@"web_banner_size"]];
    [webInfoLbl setTextColor:headercolor];
    [webInfoLbl setBackgroundColor:clearcolor];
    [webInfoLbl setFont:[UIFont fontWithName:appFontRegular size:10]];
    [webInfoLbl setTextAlignment:NSTextAlignmentCenter];
    [scrlView addSubview:webInfoLbl];
    
    //app image view
    appImgView = [[UIImageView alloc] initWithFrame:CGRectMake(webImgView.frame.origin.x+width+10, 10, width, 100)];
    [appImgView setContentMode:UIViewContentModeScaleAspectFill];
    [appImgView setBackgroundColor:whitecolor];
    appImgView.layer.cornerRadius = 5.0f;
    appImgView.clipsToBounds = TRUE;
    [scrlView addSubview:appImgView];
    
    
    appBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [appBtn setFrame:CGRectMake(webImgView.frame.origin.x+width+10, 10, width, 100)];
    [appBtn setImage:[UIImage imageNamed:@"plus_sign.png"] forState:UIControlStateNormal];
    [appBtn setImageEdgeInsets:UIEdgeInsetsMake(20, 55, 20, 55)];
    [appBtn addTarget:self action:@selector(addAppImg:) forControlEvents:UIControlEventTouchUpInside];
    [scrlView addSubview:appBtn];
    
    appCloseBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [appCloseBtn setFrame:CGRectMake(delegate.windowWidth-45, 20, 25, 25)];
    [appCloseBtn setImage:[UIImage imageNamed:@"delete.png"] forState:UIControlStateNormal];
    [appCloseBtn addTarget:self action:@selector(deleteAppImg:) forControlEvents:UIControlEventTouchUpInside];
    [scrlView addSubview:appCloseBtn];
    
    appInfoLbl = [[UILabel alloc]initWithFrame:CGRectMake(webImgView.frame.origin.x+width+10, 115, width, 30)];
    [appInfoLbl setText:[delegate.languageDict valueForKey:@"app_banner_size"]];
    [appInfoLbl setTextColor:headercolor];
    [appInfoLbl setBackgroundColor:clearcolor];
    [appInfoLbl setFont:[UIFont fontWithName:appFontRegular size:10]];
    [appInfoLbl setTextAlignment:NSTextAlignmentCenter];
    [scrlView addSubview:appInfoLbl];
    if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
        
        webInfoLbl.frame = CGRectMake(webImgView.frame.origin.x+width+10, 115, width, 30);
        [webCloseBtn setFrame:CGRectMake(delegate.windowWidth-45, 20, 25, 25)];
        [webBtn setFrame:CGRectMake(webImgView.frame.origin.x+width+10, 10, width, 100)];
        webImgView.frame = CGRectMake(webImgView.frame.origin.x+width+10, 10, width, 100);
        
        appInfoLbl.frame = CGRectMake(10,115,width,30);
        [appBtn setFrame:CGRectMake(10, 10, width, 100)];
        [appCloseBtn setFrame:CGRectMake(width-25, 20, 25, 25)];
        appImgView.frame = CGRectMake(10, 10, width, 100);
        
    }
    
    // banner link
    
    UILabel * bannerLinkLbl = [[UILabel alloc]initWithFrame:CGRectMake(10, 150, delegate.windowWidth-20, 30)];
    [bannerLinkLbl setText:[[delegate.languageDict valueForKey:@"banner_link"] uppercaseString]];
    [bannerLinkLbl setTextColor:SecondaryTextColor];
    [bannerLinkLbl setBackgroundColor:clearcolor];
    [bannerLinkLbl setFont:[UIFont fontWithName:appFontRegular size:14]];
    [bannerLinkLbl setTextAlignment:NSTextAlignmentLeft];
    [scrlView addSubview:bannerLinkLbl];
    
    UIView *paddingView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 10, 50)];
    
    webLinkLabel = [[[UILabel alloc]init ] autorelease];
    [webLinkLabel setFrame:CGRectMake(0, 185, 100, 50)];
    [webLinkLabel setFont:[UIFont fontWithName:appFontRegular size:16]];
    [webLinkLabel setTextAlignment:NSTextAlignmentCenter];
    [webLinkLabel setBackgroundColor:whitecolor];
    [webLinkLabel setTextColor:headercolor];
    [webLinkLabel setText:@"Web Link"];
    [scrlView addSubview:webLinkLabel];

    
    webLinktTF = [[[UITextField alloc] init] autorelease];
    webLinktTF.tag = 501;
    webLinktTF.autocorrectionType = NO;
    [webLinktTF setFrame:CGRectMake(100, 185, delegate.windowWidth-100, 50)];
    [webLinktTF setTextColor:Placeholdercolor];
    [webLinktTF setPlaceholder:[delegate.languageDict objectForKey:@"web_link"]];
    [webLinktTF setTextColor:headercolor];
    [webLinktTF setFont:[UIFont fontWithName:appFontRegular size:16]];
    [webLinktTF setDelegate:self];
    [webLinktTF setTextAlignment:NSTextAlignmentLeft];
    [webLinktTF setBackgroundColor:whitecolor];
    [webLinktTF setKeyboardType:UIKeyboardTypeURL];
    [webLinktTF setText:@"https://"];

    if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
        webLinktTF.rightView = paddingView;
        webLinktTF.rightViewMode = UITextFieldViewModeAlways;
    }else{
        webLinktTF.leftView = paddingView;
        webLinktTF.leftViewMode = UITextFieldViewModeAlways;
    }
    [scrlView addSubview:webLinktTF];
    
    
    appLinkLabel = [[[UILabel alloc]init ] autorelease];
    [appLinkLabel setFrame:CGRectMake(0, 240, 100, 50)];
    [appLinkLabel setTextAlignment:NSTextAlignmentCenter];
    [appLinkLabel setBackgroundColor:whitecolor];
    [appLinkLabel setTextColor:headercolor];
    [appLinkLabel setFont:[UIFont fontWithName:appFontRegular size:16]];

    [appLinkLabel setText:@"App Link"];
    [scrlView addSubview:appLinkLabel];
    appLinktTF = [[[UITextField alloc] init] autorelease];
    appLinktTF.tag = 502;
    appLinktTF.autocorrectionType = NO;
    [appLinktTF setFrame:CGRectMake(100, 240, delegate.windowWidth-100, 50)];
    [appLinktTF setTextColor:Placeholdercolor];
    [appLinktTF setPlaceholder:[delegate.languageDict objectForKey:@"app_link"]];
    [appLinktTF setTextColor:headercolor];
    [appLinktTF setBackgroundColor:whitecolor];
    [appLinktTF setFont:[UIFont fontWithName:appFontRegular size:16]];
    [appLinktTF setDelegate:self];
    [appLinktTF setKeyboardType:UIKeyboardTypeURL];
    [appLinktTF setText:@"https://"];
    [appLinktTF setTextAlignment:NSTextAlignmentLeft];
    UIView * appPaddingView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 10, 50)];
    if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
        appLinktTF.rightView = appPaddingView;
        appLinktTF.rightViewMode = UITextFieldViewModeAlways;
    }else{
        appLinktTF.leftView = appPaddingView;
        appLinktTF.leftViewMode = UITextFieldViewModeAlways;
    }
    [scrlView addSubview:appLinktTF];
    
    UILabel *  locationLbl = [[UILabel alloc]initWithFrame:CGRectMake(10, appLinktTF.frame.origin.y+appLinktTF.frame.size.height+5, delegate.windowWidth-50, 30)];
    [locationLbl setText:[[delegate.languageDict valueForKey:@"location"]uppercaseString]];
    [locationLbl setTextColor:headercolor];
    [locationLbl setBackgroundColor:clearcolor];
    [locationLbl setFont:[UIFont fontWithName:appFontRegular size:14]];
    [locationLbl setTextAlignment:NSTextAlignmentLeft];
    [scrlView addSubview:locationLbl];
    
    UIView * locationView = [[UIView alloc] initWithFrame:CGRectMake(0, locationLbl.frame.origin.y+locationLbl.frame.size.height+5, delegate.windowWidth , 50)];
    [locationView setBackgroundColor:whitecolor];
    [scrlView addSubview:locationView];
    
   SelectedLocationLbl = [[[UILabel alloc] init] autorelease];
    [SelectedLocationLbl setFrame:CGRectMake(16, 10, delegate.windowWidth - 50 , 30)];
    [SelectedLocationLbl setNumberOfLines:2];
    
    if([[delegate.postProductArray objectAtIndex:7] isEqualToString:@""] || [[delegate.postProductArray objectAtIndex:7] isEqualToString:@"North Atlantic Ocean"]){
        [SelectedLocationLbl setText:[delegate.languageDict objectForKey:@"change_location"]];
        [SelectedLocationLbl setTextColor:headercolor];
          // [SelectedLocationLbl setFont:placeholderFont];
       }
    
    else if(delegate.dismissTag)
    {
        delegate.dismissTag = NO;
        [SelectedLocationLbl setText:[NSString stringWithFormat:@"%@", delegate.location_address]];
        if (![delegate.bannerShortAddress isEqualToString:@""])
        {
            [SelectedLocationLbl setText: delegate.bannerShortAddress];

        }

        [SelectedLocationLbl setTextColor:headercolor];
       
       // [SelectedLocationLbl setFont:placeholderFont];
    }
    else if(!delegate.dismissTag){
          // [SelectedLocationLbl setText:[[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_address"]];
        
//        [SelectedLocationLbl setText:[[NSUserDefaults standardUserDefaults]objectForKey:@"fetchcurrent_location"]];
//        delegate.location_lat = [[[NSUserDefaults standardUserDefaults]objectForKey:@"fetchcurrent_lat"]floatValue];
//        delegate.location_lng = [[[NSUserDefaults standardUserDefaults]objectForKey:@"fetchcurrent_lng"]floatValue];
       // [SelectedLocationLbl setTextColor:headercolor];
        if(delegate.currentaddress)
        {
            
            [SelectedLocationLbl setText:@"Set Location"];
//            delegate.location_address = delegate.currentaddress;
//            delegate.location_lat = delegate.currentlatitude;
//            delegate.location_lng = delegate.currentlongitude;
        }
        else if([delegate.currentaddress isEqualToString:@"WorldWide"]){
        
        [SelectedLocationLbl setText:[delegate.languageDict objectForKey:@"change_location"]];
        [SelectedLocationLbl setTextColor:headercolor];
        }
        else{
            
            [SelectedLocationLbl setText:[delegate.languageDict objectForKey:@"change_location"]];
            [SelectedLocationLbl setTextColor:headercolor];
          
        }
     //   [[NSUserDefaults standardUserDefaults] setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"fetchcurrent_location"] forKey:@"dismiss_loc"];
        
         
       }
   

    [SelectedLocationLbl setTextAlignment:NSTextAlignmentLeft];
    [SelectedLocationLbl setBackgroundColor:clearcolor];
    [locationView addSubview:SelectedLocationLbl];
    
    UIImageView *LocationdropdwnImg = [[[UIImageView alloc] init] autorelease];
    [LocationdropdwnImg setFrame:CGRectMake(delegate.windowWidth-25, 15, 20, 20)];
    [LocationdropdwnImg setImage:[UIImage imageNamed:@"InArrowImg.png"]];
    [LocationdropdwnImg setContentMode:UIViewContentModeScaleAspectFit];
    [locationView addSubview:LocationdropdwnImg];
    
    UIButton *LocationBtn = [[[UIButton alloc] init] autorelease];
    [LocationBtn setFrame:CGRectMake(0, 10, delegate.windowWidth, 50)];
    [LocationBtn addTarget:self action:@selector(redirectTomap) forControlEvents:UIControlEventTouchUpInside];
    [locationView addSubview:LocationBtn];

    
    UILabel *  dateHeaderLbl = [[UILabel alloc]initWithFrame:CGRectMake(10, locationView.frame.origin.y+locationView.frame.size.height+5, delegate.windowWidth-100, 30)];
    [dateHeaderLbl setText:[[delegate.languageDict valueForKey:@"when_banner_display"]uppercaseString]];
    [dateHeaderLbl setTextColor:headercolor];
    [dateHeaderLbl setBackgroundColor:clearcolor];
    [dateHeaderLbl setFont:[UIFont fontWithName:appFontRegular size:14]];
    [dateHeaderLbl setTextAlignment:NSTextAlignmentLeft];
    [scrlView addSubview:dateHeaderLbl];
    
    UILabel *  priceLbl = [[UILabel alloc]initWithFrame:CGRectMake(delegate.windowWidth-210, locationView.frame.origin.y+locationView.frame.size.height+5, 200, 30)];
    [priceLbl setText:[NSString stringWithFormat:@"%@%@ %@",[self.infoDict valueForKey:@"currency_symbol"],[NSString stringWithFormat:@"%@",[self.infoDict valueForKey:@"price_per_day"]],[delegate.languageDict valueForKey:@"per_day"]]];
    [priceLbl setTextColor:redcolor];
    [priceLbl setBackgroundColor:clearcolor];
    [priceLbl setFont:[UIFont fontWithName:appFontRegular size:14]];
    [priceLbl setTextAlignment:NSTextAlignmentRight];
    [scrlView addSubview:priceLbl];
    
    //date picker view
    UIView * datePickerView = [[UIView alloc] initWithFrame:CGRectMake(0, priceLbl.frame.origin.y+priceLbl.frame.size.height+5, delegate.windowWidth, 101)];
    [datePickerView setBackgroundColor:whitecolor];
    
    
    UIButton * dateFromBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [dateFromBtn setFrame:CGRectMake(delegate.windowWidth-30, 15, 20,20)];
    [dateFromBtn setImage:[UIImage imageNamed:@"calender_gray.png"] forState:UIControlStateNormal];
    [dateFromBtn addTarget:self action:@selector(addAppImg:) forControlEvents:UIControlEventTouchUpInside];
    [datePickerView addSubview:dateFromBtn];
    
    UIView *startDatePadding = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 10, 50)];
    startDateTF = [[[UITextField alloc] init] autorelease];
    [startDateTF setFrame:CGRectMake(0,0,delegate.windowWidth,50)];
    [startDateTF setTextColor:Placeholdercolor];
    [startDateTF setPlaceholder:[delegate.languageDict valueForKey:@"start_date"]];
    [startDateTF setTextColor:headercolor];
    [startDateTF setFont:[UIFont fontWithName:appFontRegular size:16]];
    [startDateTF setTextAlignment:NSTextAlignmentLeft];
    [startDateTF setBackgroundColor:clearcolor];
    if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
        startDateTF.rightView = startDatePadding;
        startDateTF.rightViewMode = UITextFieldViewModeAlways;
        [dateFromBtn setFrame:CGRectMake(10, 15, 20,20)];
        [startDateTF setTextAlignment:NSTextAlignmentRight];
    }else{
        startDateTF.leftView = startDatePadding;
        startDateTF.leftViewMode = UITextFieldViewModeAlways;
    }
    [startDateTF setDelegate:self];
    startDateTF.inputView = startDatePicker;
    startDateTF.inputAccessoryView = doneToolBar;
    [datePickerView addSubview:startDateTF];
    
    UILabel * separtorLbl = [[UILabel alloc] initWithFrame:CGRectMake(0, 50, delegate.windowWidth, 1)];
    [separtorLbl setBackgroundColor:lineviewColor];
    [datePickerView addSubview:separtorLbl];
    
    
    
    UIButton * dateToBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [dateToBtn setFrame:CGRectMake(delegate.windowWidth-30, 66, 20,20)];
    [dateToBtn setImage:[UIImage imageNamed:@"calender_gray.png"] forState:UIControlStateNormal];
    [datePickerView addSubview:dateToBtn];
    
    UIView * endDatePadding = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 10, 50)];
    endDateTF = [[[UITextField alloc] init] autorelease];
    [endDateTF setFrame:CGRectMake(0,51,delegate.windowWidth-10,50)];
    [endDateTF setTextColor:Placeholdercolor];
    [endDateTF setPlaceholder:[delegate.languageDict valueForKey:@"end_date"]];
    [endDateTF setTextColor:headercolor];
    [endDateTF setFont:[UIFont fontWithName:appFontRegular size:16]];
    [endDateTF setTextAlignment:NSTextAlignmentLeft];
    [endDateTF setBackgroundColor:clearcolor];
    if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
        endDateTF.rightView = endDatePadding;
        endDateTF.rightViewMode = UITextFieldViewModeAlways;
        [endDateTF setTextAlignment:NSTextAlignmentRight];
        [dateToBtn setFrame:CGRectMake(10, 66, 20,20)];
        
    }else{
        endDateTF.leftView = endDatePadding;
        endDateTF.leftViewMode = UITextFieldViewModeAlways;
    }
    endDateTF.inputView = endDatePicker;
    endDateTF.inputAccessoryView = doneToolBar;
    [endDateTF setDelegate:self];
    [datePickerView addSubview:endDateTF];
    
    [scrlView addSubview:datePickerView];
    
    
    //detail label
    detailLbl = [[UILabel alloc]initWithFrame:CGRectMake(10, datePickerView.frame.origin.y+datePickerView.frame.size.height+5, delegate.windowWidth-20, 60)];
    [detailLbl setTextColor:headercolor];
    [detailLbl setBackgroundColor:clearcolor];
    [detailLbl setNumberOfLines:3];
    [detailLbl setFont:[UIFont fontWithName:appFontRegular size:16]];
    [detailLbl setTextAlignment:NSTextAlignmentCenter];
    [scrlView addSubview:detailLbl];
    
    [detailLbl setText:[NSString stringWithFormat:@"%@ 0 days. %@ 0.",[delegate.languageDict valueForKey:@"ads_run"],[delegate.languageDict valueForKey:@"spend"]]];
    NSString * dates = @"0 days.";
    NSString * validity = @"0.";
    
    [detailLbl boldSubstring:dates];
    [detailLbl boldSubstring:validity];
    
    UIView * bottomView = [[UIView alloc] init];
    if (is_iPhoneX) {
        bottomView.frame = CGRectMake(0,delegate.windowHeight-160,delegate.windowWidth,80);
    }else{
        bottomView.frame = CGRectMake(0,delegate.windowHeight-120,delegate.windowWidth,60);
    }
    [bottomView setBackgroundColor:whitecolor];
    //pay now btn
    UIButton * payBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [payBtn setFrame:CGRectMake(10,10,delegate.windowWidth-20,40)];
    payBtn.layer.cornerRadius = 5.0f;
    payBtn.clipsToBounds = true;
    [payBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
    [payBtn.titleLabel setTextColor:headercolor];
    [payBtn setBackgroundColor:AppThemeColor];
    [payBtn addTarget:self action:@selector(payBtnTap:) forControlEvents:UIControlEventTouchUpInside];
    [payBtn setTitle:[delegate.languageDict valueForKey:@"pay_now"] forState:UIControlStateNormal];
    [payBtn setTitleColor:whitecolor forState:UIControlStateNormal];
    [bottomView addSubview:payBtn];
    [self.view addSubview:bottomView];
    
    if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
        [appLinktTF setTextAlignment:NSTextAlignmentRight];
        [webLinktTF setTextAlignment:NSTextAlignmentRight];
        [bannerLinkLbl setTextAlignment:NSTextAlignmentRight];
        [dateHeaderLbl setFrame:CGRectMake(delegate.windowWidth-210, appLinktTF.frame.origin.y+appLinktTF.frame.size.height+5, 200, 30)];
        [priceLbl setFrame:CGRectMake(10, appLinktTF.frame.origin.y+appLinktTF.frame.size.height+5, delegate.windowWidth-100, 30)];
        [priceLbl setTextAlignment:NSTextAlignmentLeft];
        [dateHeaderLbl setTextAlignment:NSTextAlignmentRight];
    }
    webCloseBtn.hidden = true;
    appCloseBtn.hidden = true;
    [self loadingIndicator];
    [scrlView setScrollEnabled:YES];
    [scrlView setContentSize:CGSizeMake(delegate.windowWidth, detailLbl.frame.size.height+detailLbl.frame.origin.y+120)];
    
}

#pragma mark  redirect to map
-(void) redirectTomap{
    
    [self.view endEditing:YES];
//    if(delegate.googlemapFlag)
//    {
//    CLAuthorizationStatus status = [CLLocationManager authorizationStatus];
//    // If the status is denied or only granted for when in use, display an alert
//    if (status == kCLAuthorizationStatusDenied) {
//        NSString *title;
//        title = [delegate.languageDict valueForKey:@"alert"];
//        NSString *message = [delegate.languageDict valueForKey:@"location_permission"];
//        UIAlertController * alert = [UIAlertController
//                                     alertControllerWithTitle:title
//                                     message:message
//                                     preferredStyle:UIAlertControllerStyleAlert];
//        UIAlertAction* yesButton = [UIAlertAction
//                                    actionWithTitle:@"Settings"
//                                    style:UIAlertActionStyleDefault
//                                    handler:^(UIAlertAction * action) {
//                                        [[UIApplication sharedApplication] openURL:[NSURL  URLWithString:UIApplicationOpenSettingsURLString] options:@{} completionHandler:nil];}];
//        [alert addAction:yesButton];
//
//        UIAlertAction* noButton = [UIAlertAction
//                                   actionWithTitle:[delegate.languageDict objectForKey:@"cancel"]
//                                   style:UIAlertActionStyleDefault
//                                   handler:^(UIAlertAction * action) {
//                                       //Handle no, thanks button
//                                   }];
//        [alert addAction:noButton];
//
//        [self.navigationController presentViewController:alert animated:true completion:nil];
//
//    }else{
//    PickLocation * mapViewObj = [[PickLocation alloc] initWithNibName:@"PickLocation" bundle:nil];
//    mapViewObj.view_from = @"addbanner";
//    mapViewObj.delegate = self;
//    [self.navigationController pushViewController:mapViewObj animated:NO];
//    [mapViewObj release];
//    }
//    }
//    else{
    PickLocation * mapViewObj = [[PickLocation alloc] initWithNibName:@"PickLocation" bundle:nil];
    mapViewObj.view_from = @"addbanner";
    mapViewObj.delegate = self;
    [self.navigationController pushViewController:mapViewObj animated:NO];
    [mapViewObj release];
   // }
}

-(void) scrollViewDidScroll:(UIScrollView *)scrollView{
    NSLog(@"scrollll....");
}

- (void)dismissWithLocation:(NSString *)address lat:(CGFloat)lat lng:(CGFloat)lng{
    
    delegate.dismissTag = YES;
    NSLog(@"dismiss address in banner = %@",address);
    NSLog(@"dismiss lati in banner =%f",lat);
    NSLog(@"dismiss longi in banner =%f",lng);
    
    if (![delegate.bannerShortAddress isEqualToString:@""])
    {
        [SelectedLocationLbl setText: delegate.bannerShortAddress];

    }
    
    delegate.location_address = address;
   // [[NSUserDefaults standardUserDefaults]setObject:address forKey:@"dismiss_loc"];
    
    //    lati = delegate.location_lat;
    //    longi = delegate.location_lng;
    delegate.location_lat = lat;
    delegate.location_lng = lng;
//    [addproductTableView reloadData];
}

-(void)showDatePicker{
    
    startDatePicker=[[UIDatePicker alloc]init];
   
    if (@available(iOS 13.4, *)) {
        startDatePicker.preferredDatePickerStyle = UIDatePickerModeDate;
    } else {
        
        // Fallback on earlier versions
    }

    startDatePicker.datePickerMode=UIDatePickerModeDate;
    startDatePicker.minimumDate = [NSDate date];
    [startDatePicker addTarget:self action:@selector(onStartDatePickerValueChanged) forControlEvents:UIControlEventValueChanged];
    
    endDatePicker=[[UIDatePicker alloc]init];
 
    if (@available(iOS 13.4, *)) {
        endDatePicker.preferredDatePickerStyle = UIDatePickerModeDate;
    } else {
        
        // Fallback on earlier versions
    }

    endDatePicker.datePickerMode=UIDatePickerModeDate;
    endDatePicker.minimumDate = [NSDate date];
    [endDatePicker addTarget:self action:@selector(onEndDatePickerValueChanged) forControlEvents:UIControlEventValueChanged];
    
    doneToolBar = [[UIToolbar alloc]initWithFrame:CGRectMake(0, 0, self.view.frame.size.width, 44)];
    doneToolBar.barTintColor = AppThemeColor;
    UIBarButtonItem *doneBtn=[[UIBarButtonItem alloc]initWithTitle:[delegate.languageDict valueForKey:@"Done"] style:UIBarButtonItemStylePlain target:self action:@selector(dismissEditing)];
    [doneBtn setTitleTextAttributes:[NSDictionary dictionaryWithObjectsAndKeys:
                                     [UIFont fontWithName:appFontBold size:17.0], NSFontAttributeName,
                                     whitecolor, NSForegroundColorAttributeName,
                                     nil] forState:UIControlStateNormal];
    UIBarButtonItem *space=[[UIBarButtonItem alloc]initWithBarButtonSystemItem:UIBarButtonSystemItemFlexibleSpace target:nil action:nil];
    [doneToolBar setItems:[NSArray arrayWithObjects:space,doneBtn, nil]];
}
-(void)dismissEditing{
    
    if([startDateTF.text isEqualToString:@""]){
        NSDateFormatter * format = [[NSDateFormatter alloc] init];
        format.dateFormat = @"dd-MMM-yyyy";
        startDateTF.text = [format stringFromDate:startDatePicker.date];
        startDate = [[NSString alloc] initWithFormat: @"%@", [self UTCFormat:startDatePicker.date]];
        endDatePicker.minimumDate = startDatePicker.date;
        endDateTF.text = @"";
        endDate = @"";
    }
    else if ([endDateTF.text isEqualToString:@""]){
        NSDateFormatter * format = [[NSDateFormatter alloc] init];
        format.dateFormat = @"dd-MMM-yyyy";
        endDateTF.text = [format stringFromDate:endDatePicker.date];
        endDate = [[NSString alloc] initWithFormat: @"%@", [self UTCFormat:endDatePicker.date]];
        [self compareDates];
    }
    
    [self.view endEditing:YES];
}
- (void)onStartDatePickerValueChanged{
    NSDateFormatter * format = [[NSDateFormatter alloc] init];
    format.dateFormat = @"dd-MMM-yyyy";
    startDateTF.text = [format stringFromDate:startDatePicker.date];
    startDate = [[NSString alloc] initWithFormat: @"%@", [self UTCFormat:startDatePicker.date]];
    endDatePicker.minimumDate = startDatePicker.date;
    endDateTF.text = @"";
    endDate = @"";
    
    
}
- (void)onEndDatePickerValueChanged{
    NSDateFormatter * format = [[NSDateFormatter alloc] init];
    format.dateFormat = @"dd-MMM-yyyy";
    endDateTF.text = [format stringFromDate:endDatePicker.date];
    endDate = [[NSString alloc] initWithFormat: @"%@", [self UTCFormat:endDatePicker.date]];
    [self compareDates];
}

-(void)compareDates{
    NSCalendar *gregorianCalendar = [[NSCalendar alloc] initWithCalendarIdentifier:NSCalendarIdentifierGregorian];
    NSLog(@"start date %@ end date %@",startDatePicker.date,endDatePicker.date);
    //    NSDateComponents *components = [gregorianCalendar components:NSCalendarUnitDay
    //                                                        fromDate:startDatePicker.date
    //                                                          toDate:endDatePicker.date
    //                                                         options:0];
    
    
    
    
    NSDate *fromDate;
    NSDate *toDate;
    
    NSCalendar *calendar = [NSCalendar currentCalendar];
    
    [calendar rangeOfUnit:NSCalendarUnitDay startDate:&fromDate
                 interval:NULL forDate:startDatePicker.date];
    [calendar rangeOfUnit:NSCalendarUnitDay startDate:&toDate
                 interval:NULL forDate:endDatePicker.date];
    
    NSDateComponents *difference = [calendar components:NSCalendarUnitDay
                                               fromDate:fromDate toDate:toDate options:0];
    
    
    
    CGFloat price_per_day = [[self.infoDict valueForKey:@"price_per_day"] floatValue];
    NSInteger number_of_day = [difference day]+1;
    total_price = number_of_day * price_per_day;
    NSString * days = [NSString stringWithFormat:@"%ld days.",(long)number_of_day];
    
    NSLog(@"compare dates %ld",(long)number_of_day);
    NSString * validity = [NSString stringWithFormat:@"%@ %.02f",[self.infoDict valueForKey:@"currency_symbol"],total_price];
    NSString * validityone = [NSString stringWithFormat:@"%.02f",total_price];
    
    [detailLbl setText:[NSString stringWithFormat:@"%@ %@ %@ %@",[delegate.languageDict valueForKey:@"ads_run"],days,[delegate.languageDict valueForKey:@"spend"],validity]];
    [detailLbl boldSubstring:days];
    [detailLbl boldSubstring:validity];
    
    
    
    
}
#pragma banner page
-(void) addAppImg:(id)sender{
    pickFor = @"app";
    [self showMenu];
    
}
#pragma banner page
-(void) addWebImg:(id)sender{
    pickFor = @"web";
    [self showMenu];
}

#pragma pay btn tapped
-(void)payBtnTap:(id)sender{
   
    if (!webImgUploaded) {
        [self showMsg:[delegate.languageDict valueForKey:@"upload_web"]];
    }else if(!appImgUploaded){
        [self showMsg:[delegate.languageDict valueForKey:@"upload_app"]];
    }else if([webLinktTF.text isEqualToString:@""]){
        [self showMsg:[delegate.languageDict valueForKey:@"enter_weblink"]];
    }else if(![HSUtility validateUrl:webLinktTF.text]){
        [self showMsg:[delegate.languageDict valueForKey:@"enter_valid_weblink"]];
    }else if([appLinktTF.text isEqualToString:@""]){
        [self showMsg:[delegate.languageDict valueForKey:@"enter_applink"]];
    }else if(![HSUtility validateUrl:appLinktTF.text]){
        [self showMsg:[delegate.languageDict valueForKey:@"enter_valid_applink"]];
    }else if([startDateTF.text isEqualToString:@""]){
        [self showMsg:[delegate.languageDict valueForKey:@"choose_start_date"]];
    }else if([endDateTF.text isEqualToString:@""]){
        [self showMsg:[delegate.languageDict valueForKey:@"choose_end_date"]];
    }else if([SelectedLocationLbl.text isEqualToString:@""] || [SelectedLocationLbl.text isEqualToString:@"Change Location"])
        [self showMsg:[delegate.languageDict valueForKey:@"selectlocation"]];
    else{
       
        //[self checkAvailablity];
        [self razorbannerapicall];
        [self.view setUserInteractionEnabled:NO];
    }
}


#pragma payu process
-(void)payuprocess{
    [self userProfileBillingAddress];
    NSString *billedAddress = @"";
    
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }
    else{
                   amount = [NSString stringWithFormat:@"%.02f",total_price];
                   NSLog(@"amount: %@",amount);
                  NSString *str_productInfo = [NSString stringWithFormat:@"Subscription - Address: %@",billedAddress];
                  NSTimeInterval milisecondedDate = ([[NSDate date] timeIntervalSince1970] * 1000);
                  NSString *Time = [NSString stringWithFormat:@"%.f",milisecondedDate];
                transactionID = [NSString stringWithFormat:@"fskpayutxn%@",Time];
                PayUPaymentParam *paymentParam;
//        NSString * number;
//        if ([delegate.userMobileNumber containsString:@"+91"]){
//            number = [delegate.userMobileNumber stringByReplacingOccurrencesOfString:@"+91" withString:@""];
//        }else if ([delegate.userMobileNumber containsString:@"91"]){
//            number = [delegate.userMobileNumber stringByReplacingOccurrencesOfString:@"91" withString:@""];
//        }else{
//            number = delegate.userMobileNumber;
//        }
        
        int integerValue = 13;

        NSUInteger num;
        num = ([delegate.userMobileNumber length]);
            if (num == integerValue) {
                number = [delegate.userMobileNumber stringByReplacingOccurrencesOfString:@"+91" withString:@""];
                NSLog(@"solaitest");
            } else {
                number = [delegate.default_phonenumber stringByReplacingOccurrencesOfString:@"+91" withString:@""];
                NSLog(@"Converted Integer is not greater than integer");
            }
        
            if(delegate.payuTestFlag){

                 paymentParam = [[PayUPaymentParam alloc] initWithKey:[delegate.adminDict objectForKey:@"payu_merchant_key"]
                transactionId:transactionID
                amount:amount
                productInfo:str_productInfo
                firstName:@"Fasak"
                email:[[NSUserDefaults standardUserDefaults]objectForKey:@"EMAIL"]
//                str = [str stringByReplacingOccurrencesOfString:@"@" withString:@""];
                phone:number
//                surl:@"https://www.payumoney.com/mobileapp/payumoney/success.php"
//                furl:@"https://www.payumoney.com/mobileapp/payumoney/failure.php"
                surl:[[NSUserDefaults standardUserDefaults]valueForKey:@"ios_surl"]
                furl:[[NSUserDefaults standardUserDefaults]valueForKey:@"ios_furl"]
                environment:EnvironmentTest /*EnvironmentProduction or EnvironmentTest*/

             ];
                
            }
                
            else {
                
                paymentParam = [[PayUPaymentParam alloc] initWithKey:[delegate.adminDict objectForKey:@"payu_merchant_key"]
                                
                transactionId:transactionID
                amount:amount
                productInfo:str_productInfo
                firstName:@"Fasak"
                email:[[NSUserDefaults standardUserDefaults]objectForKey:@"EMAIL"]
                phone:number
                surl:[[NSUserDefaults standardUserDefaults]valueForKey:@"ios_surl"]
                furl:[[NSUserDefaults standardUserDefaults]valueForKey:@"ios_furl"]
                environment:EnvironmentProduction
                ];
            }
            paymentParam.additionalParam = [[NSDictionary alloc] initWithObjectsAndKeys:
            @"Banner Ad",PaymentParamConstant.udf1,
            [[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],PaymentParamConstant.udf2,[invoicenumber objectAtIndex:0],PaymentParamConstant.udf3,[state objectAtIndex:0],PaymentParamConstant.udf4,[gst_tin objectAtIndex:0],PaymentParamConstant.udf5,nil
            ];
                PayUCheckoutProConfig *config = [PayUCheckoutProConfig new];
                config.merchantName = @"Fasak";
              config.merchantLogo = [UIImage imageNamed:@"payumoney.png"];

                config.paymentModesOrder = [self getPreferredPaymentMode];
//                config.autoSelectOtp = true;
                config.merchantResponseTimeout = 1;
//                config.offerDetails = [self getOfferDetails];
               
            [config customiseUIWithPrimaryColor:AppThemeColor secondaryColor:[UIColor whiteColor]];

                [PayUCheckoutPro openOn:self paymentParam:paymentParam config:config delegate:self];

//        }
       /* else{
             NSString * amount=@"";
                    
                    amount = [NSString stringWithFormat:@"%.02f",total_price];
                    NSLog(@"amount: %@",amount);
                    
            //        [PlugNPlay setButtonColor:AppThemeColor];
            //        [PlugNPlay setButtonTextColor:[UIColor blackColor]];
            //        [PlugNPlay setTopBarColor:AppThemeColor];
            //        [PlugNPlay setTopTitleTextColor:[UIColor blackColor]];
                    [PlugNPlay setMerchantDisplayName:@"    "];


                    
                    PUMTxnParam *parameters = [[PUMTxnParam alloc]init];
                                            parameters.merchantid = [delegate.adminDict objectForKey:@"payu_merchant_id"];
                                            parameters.key = [delegate.adminDict objectForKey:@"payu_merchant_key"];
//                                        parameters.merchantid = @"4914106";
//                                        parameters.key = @"mdyCKV";
//                                        parameters.merchantid = [delegate.adminDict objectForKey:@"payu_merchant_id"];
//                                        parameters.key = [delegate.adminDict objectForKey:@"payu_merchant_key"];
            
            NSTimeInterval milisecondedDate = ([[NSDate date] timeIntervalSince1970] * 1000);
            
            NSString *Time = [NSString stringWithFormat:@"%.f",milisecondedDate];

                                        parameters.txnID = [NSString stringWithFormat:@"fsk_payu_txn%@",Time];
                                        parameters.email = [[NSUserDefaults standardUserDefaults]objectForKey:@"EMAIL"];
                                        parameters.phone = delegate.userMobileNumber;;
            
                                    if ([delegate.payU_billing_address isEqualToString:@""]) {
                                        billedAddress = [NSString stringWithFormat:@"User did not update address"];
                                    }else{
                                        billedAddress = delegate.payU_billing_address;
                                    }
                                        NSString *str_productInfo = [NSString stringWithFormat:@"Banner Advertisement - Address: %@",billedAddress];
                                        parameters.productInfo = str_productInfo;
                                        transactionID = parameters.txnID;
                                        parameters.firstname = @"Agroow";
                                        parameters.surl = @"https://www.payumoney.com/mobileapp/payumoney/success.php";
                                        parameters.furl = @"https://www.payumoney.com/mobileapp/payumoney/failure.php";
                                        parameters.amount = amount;
                                        if(delegate.payuTestFlag){
                                                               parameters.environment = PUMEnvironmentTest;
                                                }
                                        else{
                                    parameters.environment = PUMEnvironmentProduction;
                                                           }
            
                                        parameters.udf1 = @"";
                                        parameters.udf2=@"";
                                        parameters.udf3=@"";
                                        parameters.udf4 = @"";
                                        parameters.udf5 = @"";
                                        parameters.udf6 = @"";
                                        parameters.udf7=@"";
                                        parameters.udf8=@"";
                                        parameters.udf9=@"";
                                        parameters.udf10=@"";
                    //                    parameters.hashValue =  @"HashFromServer";
                                        parameters.hashValue = [self getHashForPaymentParams:parameters];
            //                            paymentFlag = YES;
                                        
                                        [PlugNPlay presentPaymentViewControllerWithTxnParams:parameters onViewController:self withCompletionBlock:^(NSDictionary *paymentResponse, NSError *error, id extraParam)  {
                                            
                                            if (error) {
                                                
            //                                    paymentFlag = NO;
                                                NSLog(@"Error %@",error.localizedDescription);
//                                        UIAlertController * alert = [UIAlertController alertControllerWithTitle:@"Transaction Failed" message:error.localizedDescription preferredStyle:UIAlertControllerStyleAlert];
//                                                                            UIAlertAction* yesButton = [UIAlertAction actionWithTitle:@"Okay..." style:UIAlertActionStyleDefault handler:^(UIAlertAction * action) {
//                                                                            }];
//                                                                            [alert addAction:yesButton];
//                                                                            [self presentViewController:alert animated:YES completion:nil];
            //                                   .
                                                [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                                            }
                                            else
                                            {
                                                
                                                  if ([[[paymentResponse objectForKey:@"result"]objectForKey:@"status"]isEqualToString:@"success"]) {
                                                dispatch_async(dispatch_get_main_queue(), ^{
                                                           NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
                                                           NSString *urlString = [NSString stringWithFormat:@"%@payubanner",restSiteURL];
                                                    
            //                                        “Api_username” : “joysale”,
            //                                        “Api_password” : “o0Oxy232bidc”
            //                                        “User_id” : “28”,
            //                                        “paid_amount” : “120”,
            //                                        “txn_id” : “0Bx78347783f67”,
            //                                        “App_banner_url” : “testurl/image.jpg”,
            //                                        “Web_banner_url” : “testurl/image.png”,
            //                                        “App_banner_link” : “www.fasak.com”,
            //                                        “Web_banner_link” : “www.fasak.com”,
            //                                        “Start_date” : “13128934”,
            //                                        “End_date” : “121321”

                                                           NSURL *url = [NSURL URLWithString:urlString];
                                                    
                                                    NSString *userUpdate = [NSString stringWithFormat:@"%@&user_id=%@&paid_amount=%@&txn_id=%@&app_banner_url=%@&web_banner_url=%@&app_banner_link=%@&web_banner_link=%@&start_date=%@&end_date=%@&address=%@&lat=%f&lon=%fprice=%@&udf2=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],amount,transactionID,self.appBannerName,self.webBannerName,appLinktTF.text,webLinktTF.text,startDate,endDate,SelectedLocationLbl.text,delegate.location_lat,delegate.location_lng,[self.infoDict valueForKey:@"price_per_day"],[invoicenumber objectAtIndex:0]];
            //                                               NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&currency_code=%@&nonce=%@&price=%@&app_banner_url=%@&web_banner_url=%@&app_banner_link=%@&web_banner_link=%@&start_date=%@&end_date=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[self.infoDict valueForKey:@"currency_code"],total_price1,[self.infoDict valueForKey:@"price_per_day"],self.appBannerName,self.webBannerName,appLinktTF.text,webLinktTF.text,startDate,endDate];
                                                           NSLog(@"REQUEST: %@ ",userUpdate);
                                                           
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
                                                                   
                                                                   dispatch_async(dispatch_get_main_queue(), ^{
                                                                   
                                                                   NSError *parseError = nil;
                                                                   
                                                                   NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                                                                   NSLog(@"RESPONSE %@ ",responseDictionary);
                                                                   if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                                                                   {
                                                                       UIAlertController *actionSheet = [UIAlertController alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"] message:[responseDictionary valueForKey:@"message"] preferredStyle:UIAlertControllerStyleAlert];
                                                                       [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"ok"] style:UIAlertActionStyleCancel handler:^(UIAlertAction *action) {
//                                                                           AdvertiseHistory * obj = [[AdvertiseHistory alloc]init];
//                                                                           [self.navigationController pushViewController:obj animated:YES];
//                                                                           [obj release];
                                                                           //[self.navigationController popViewControllerAnimated:true];
                                                                           [self.navigationController popViewControllerAnimated:YES];

                                                                           
                                                                       }]];
                                                                       
                                                                       // Present action sheet.
                                                                       dispatch_async(dispatch_get_main_queue(), ^{
                                                                       [self.navigationController presentViewController:actionSheet animated:YES completion:nil];
                                                                           
                                                                       });
//                                                                       AdvertiseHistory * obj = [[AdvertiseHistory alloc]init];
//                                                                       [self.navigationController pushViewController:obj animated:YES];
//                                                                       [obj release];

                                                                   }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                                                                       [HSUtility adminDisable];
                                                                   }
                                                                   //                    [self stopLoading];
                                                                   });
                                                                   }
                                                               
                                                           }];
                                                           [dataTask resume];
                                                });}

                                            }
                                        }];
        }*/
       
        }
}

/*-(NSString*)getHashForPaymentParams:(PUMTxnParam*)txnParam {
    NSString *salt = [delegate.adminDict objectForKey:@"payu_merchant_salt"];
//    salt = @"Je7q3652";
    NSString *hashSequence = [NSString stringWithFormat:@"%@|%@|%@|%@|%@|%@|%@|%@|%@|%@|%@|%@|%@|%@|%@|%@|%@",txnParam.key,txnParam.txnID,txnParam.amount,txnParam.productInfo,txnParam.firstname,txnParam.email,txnParam.udf1,txnParam.udf2,txnParam.udf3,txnParam.udf4,txnParam.udf5,txnParam.udf6,txnParam.udf7,txnParam.udf8,txnParam.udf9,txnParam.udf10, salt];
    
    NSString *hash = [[[[[self createSHA512:hashSequence] description]stringByReplacingOccurrencesOfString:@"<" withString:@""]stringByReplacingOccurrencesOfString:@">" withString:@""]stringByReplacingOccurrencesOfString:@" " withString:@""];
    
    return hash;
}*/

//add new payment

-(void) payumoney {
               NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
               NSString *urlString = [NSString stringWithFormat:@"%@payubanner",restSiteURL];
               NSURL *url = [NSURL URLWithString:urlString];
NSString *userUpdate = [NSString stringWithFormat:@"%@&user_id=%@&paid_amount=%@&txn_id=%@&app_banner_url=%@&web_banner_url=%@&app_banner_link=%@&web_banner_link=%@&start_date=%@&end_date=%@&address=%@&lat=%f&lon=%fprice=%@&udf2=%@&BucketId=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],amount,transactionID,self.appBannerName,self.webBannerName,appLinktTF.text,webLinktTF.text,startDate,endDate,SelectedLocationLbl.text,delegate.location_lat,delegate.location_lng,[self.infoDict valueForKey:@"price_per_day"],[invoicenumber objectAtIndex:0],[BucketID componentsJoinedByString:@","]];
               NSLog(@"REQUEST: %@ ",userUpdate);
               [urlRequest setHTTPMethod:@"POST"];
               [urlRequest setURL:url];
               //Convert the String to Data
               NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
               
               //Apply the data to the body
               [urlRequest setHTTPBody:data1];
               
               NSURLSession *session = [NSURLSession sharedSession];
               NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
                   if(data!=nil){
                       
                       dispatch_async(dispatch_get_main_queue(), ^{
                       
                       NSError *parseError = nil;
                       
                       NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                       NSLog(@"RESPONSE %@ ",responseDictionary);
                       if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                       {
                           UIAlertController *actionSheet = [UIAlertController alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"] message:[responseDictionary valueForKey:@"message"] preferredStyle:UIAlertControllerStyleAlert];
                           [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"ok"] style:UIAlertActionStyleCancel handler:^(UIAlertAction *action) {
                               AdvertiseHistory * obj = [[AdvertiseHistory alloc]init];
                               obj.view_from = @"addbanner";
                            [self.navigationController pushViewController:obj animated:YES];
                                [obj release];
                           }]];
                           
                           // Present action sheet.
                           dispatch_async(dispatch_get_main_queue(), ^{
                           [self.navigationController presentViewController:actionSheet animated:YES completion:nil];
                               
                           });

                       }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                           [HSUtility adminDisable];
                       }
                       //                    [self stopLoading];
                       });
                       }
                   
               }];
               [dataTask resume];
    
    
}
- (PayUSIParams *) siParams {
    PayUSIParams *siParams = [[PayUSIParams alloc] initWithBillingAmount:@"123"
                                                        paymentStartDate:[[NSDate date] dateByAddingTimeInterval:123111]
                                                          paymentEndDate:[[NSDate date] dateByAddingTimeInterval:42312312]
                                                            billingCycle:PayUBillingCycleDaily
                                                         billingInterval: [NSNumber numberWithInt:12]];
    return siParams;
}
- (NSArray<PaymentMode *> *) getPreferredPaymentMode {
    return @[
                [[PaymentMode alloc] initWithPaymentType:PaymentTypeUpi paymentOptionID: BankCodes.gPayUPI],
                [[PaymentMode alloc] initWithPaymentType:PaymentTypeWallet paymentOptionID: BankCodes.paytmWallet],
                [[PaymentMode alloc] initWithPaymentType:PaymentTypeWallet paymentOptionID: BankCodes.phonePeWallet],
        [[PaymentMode alloc] initWithPaymentType:PaymentTypeNetBanking paymentOptionID:nil],
//        [[PaymentMode alloc] initWithPaymentType:PaymentTypeWallet paymentOptionID: BankCodes.gPayUPI],
    ];
}
/// This function is called when we successfully process the payment
/// @param response  success response
- (void)onPaymentSuccessWithResponse:(id _Nullable)response {
    
    NSLog(@"Res %@",response);
    
        
    [self performSelectorOnMainThread:@selector(payumoney) withObject:nil waitUntilDone:YES];

    

//    Txnid = [[responseDictionary objectForKey:@"payuResponse"] objectForKey:@"txnid"];
}

/// This function is called when we get failure while processing the payment
/// @param response failure response
- (void)onPaymentFailureWithResponse:(id _Nullable)response {
    
    [self.view setUserInteractionEnabled:YES];
    dispatch_async(dispatch_get_main_queue(), ^{
        
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"] message:[delegate.languageDict objectForKey:@"payment_failed"] preferredStyle:UIAlertControllerStyleAlert];
        
        UIAlertAction *ok = [UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action){
            [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                             }];
        [alert addAction:ok];
        [self presentViewController: alert animated: YES completion: nil];

        });

}

/// This function is called when the user cancel’s the transaction
/// @param isTxnInitiated tells whether payment cancelled after reaching bankPage
- (void)onPaymentCancelWithIsTxnInitiated:(BOOL)isTxnInitiated {
//    [Utils presentAlertOn:self title:@"Cancel" message:[NSString stringWithFormat:@"%d",isTxnInitiated]];
    [self.view setUserInteractionEnabled:YES];
    dispatch_async(dispatch_get_main_queue(), ^{
        
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"] message:[delegate.languageDict objectForKey:@"payment_cancell"] preferredStyle:UIAlertControllerStyleAlert];
        
        UIAlertAction *ok = [UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action){
//            [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                             }];
        [alert addAction:ok];
        [self presentViewController: alert animated: YES completion: nil];

        });
    



}

/// This function is called when we encounter some error while fetching payment options or there is some validation error
/// @param error This contains error information
- (void)onError:(NSError * _Nullable)error {
    [Utils presentAlertOn:self title:@"Error" message:[NSString stringWithFormat:@"%@",error.localizedDescription]];

}
- (void)generateHashFor:(NSDictionary<NSString *,NSString *> * _Nonnull)param onCompletion:(void (^ _Nonnull)(NSDictionary<NSString *,NSString *> * _Nonnull))onCompletion {
    NSString *commandName = [param objectForKey:HashConstant.hashName];
    NSString *hashStringWithoutSalt = [param objectForKey:HashConstant.hashString];
    // get hash for "commandName" from server
    // get hash for "hashStringWithoutSalt" from server
    
    
    // After fetching hash set its value in below variable "hashValue"
    if(delegate.payuTestFlag)  {
    NSString *hashValue = [Utils getHash:[NSString stringWithFormat:@"%@%@",hashStringWithoutSalt,[delegate.adminDict objectForKey:@"payu_merchant_saltV2"]]];
    NSDictionary *dict = [NSDictionary dictionaryWithObjectsAndKeys:hashValue, commandName, nil];
    onCompletion(dict);
    }
    else {
        NSString *hashValue = [Utils getHash:[NSString stringWithFormat:@"%@%@",hashStringWithoutSalt,[delegate.adminDict objectForKey:@"payu_merchant_saltV2"]]];
        NSDictionary *dict = [NSDictionary dictionaryWithObjectsAndKeys:hashValue, commandName, nil];
        onCompletion(dict);

        
    }
}




//- (NSString*) createSHA512:(NSString *)source {
//
//    const char *cstr = [source cStringUsingEncoding:NSUTF8StringEncoding];
//    NSData *data = [NSData dataWithBytes:cstr length:source.length];
//    uint8_t digest[CC_SHA512_DIGEST_LENGTH];
//    CC_SHA512(data.bytes, (CC_LONG)data.length, digest);
//    NSMutableString* output = [NSMutableString  stringWithCapacity:CC_SHA512_DIGEST_LENGTH * 2];
//
//    for(int i = 0; i < CC_SHA512_DIGEST_LENGTH; i++)
//        [output appendFormat:@"%02x", digest[i]];
//
//    NSString *hash =  [[[output stringByReplacingOccurrencesOfString:@"<" withString:@""]stringByReplacingOccurrencesOfString:@">" withString:@""]stringByReplacingOccurrencesOfString:@" " withString:@""];
//
//    return hash;
//}
//- (NSString *)getRandomString:(NSInteger)length
//{
//    NSMutableString *returnString = [NSMutableString stringWithCapacity:length];
//
//    NSString *numbers = @"0123456789";
//
//    // First number cannot be 0
//    [returnString appendFormat:@"%C", [numbers characterAtIndex:(arc4random() % ([numbers length]-1))+1]];
//
//    for (int i = 1; i < length; i++) {
//        [returnString appendFormat:@"%C", [numbers characterAtIndex:arc4random() % [numbers length]]];
//    }
//
//    return returnString;
//}

-(void)paymentProcess{
    [self stopLoading];
//    BTDropInRequest *request = [[BTDropInRequest alloc] init];
//
//    dispatch_async(dispatch_get_main_queue(), ^{
//        BTDropInController *dropIn = [[BTDropInController alloc] initWithAuthorization:self.braintreeClient request:request handler:^(BTDropInController * _Nonnull controller, BTDropInResult * _Nullable result, NSError * _Nullable error)
//                                      {
//                                          
//                                          
//                                          if (error != nil) {
//                                              [self stopLoading];
//                                          }
//                                          else if (result.cancelled)
//                                          {
//                                              [self stopLoading];
//                                              [self dismissViewControllerAnimated:YES completion:nil];
//                                          } else
//                                          {
//                                              
//                                              [self dismissViewControllerAnimated:YES completion:nil];
//                                              [self performSelectorOnMainThread:@selector(startLoading) withObject:nil waitUntilDone:YES];
//                                              [self addBannerService:result.paymentMethod.nonce];
//                                              
//                                          }
//                                      }];
//        [self presentViewController:dropIn animated:YES completion:nil];
//    });
    
}

-(void)deleteAppImg:(id)sender{
    [appBtn setImage:[UIImage imageNamed:@"plus_sign.png"] forState:UIControlStateNormal];
    appImgView.image = nil;
    appImgUploaded = FALSE;
    appCloseBtn.hidden = true;
}
-(void)deleteWebImg:(id)sender{
    webImgView.image = nil;
    webImgUploaded = FALSE;
    [webBtn setImage:[UIImage imageNamed:@"plus_sign.png"] forState:UIControlStateNormal];
    webCloseBtn.hidden = true;
}

-(void)showMenu{
    
    UIAlertController *actionSheet = [UIAlertController alertControllerWithTitle:nil message:nil preferredStyle:UIAlertControllerStyleActionSheet];
    
    [actionSheet addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:^(UIAlertAction *action) {
        
        // Cancel button tappped.
        [self dismissViewControllerAnimated:YES completion:nil];
    }]];
    
    [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"gallery"] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        [self dismissViewControllerAnimated:YES completion:nil];
        [self pickPhoto];
    }]];
    
    // Present action sheet.
    [self presentViewController:actionSheet animated:YES completion:nil];
    
}
//-(void)openCamera{
//    UIImagePickerController *picker = [[UIImagePickerController alloc] init];
//    picker.delegate = self;
//    picker.sourceType = UIImagePickerControllerSourceTypeCamera;
//    picker.cameraDevice = UIImagePickerControllerCameraDeviceFront;
//    picker.showsCameraControls = YES;
//    [self presentViewController:picker animated:YES completion:nil];
//}
-(void) pickPhoto
{
    UIImagePickerController *picker ;
    picker = [[UIImagePickerController alloc] init];
    picker.delegate = self;
    
    if([UIImagePickerController isSourceTypeAvailable:UIImagePickerControllerSourceTypePhotoLibrary])
    {
        picker.sourceType = UIImagePickerControllerSourceTypePhotoLibrary;
    }
    else
    {
        picker.sourceType = UIImagePickerControllerSourceTypeSavedPhotosAlbum;
    }
    picker.modalPresentationStyle = UIModalPresentationFullScreen;
    [self presentViewController:picker animated:YES completion:nil];
}

-(void) imagePickerController:(UIImagePickerController *)picker didFinishPickingMediaWithInfo:(NSDictionary *)info{
    UIImage *image;
    image=(UIImage *)[info valueForKey:UIImagePickerControllerOriginalImage];
    
    CGFloat widthInPixel = image.size.width * image.scale;
    CGFloat heightInPixel = image.size.height * image.scale;
    
    NSLog(@"HEIGHT %f WIDTH %f",heightInPixel,widthInPixel);
    
    if ([pickFor isEqualToString:@"app"]) {
        if (heightInPixel == 500 && widthInPixel == 1024){
            appInfoLbl.textColor = headercolor;
            appImgUploaded = TRUE;
            appImgView.image = image;
            [appBtn setImage:nil forState:UIControlStateNormal];
            appCloseBtn.hidden = false;
            [self uploadBanner:image];
        }else{
            appInfoLbl.textColor = redcolor;
            [self showMsg:[NSString stringWithFormat:@"%@ 1024px X 500px",[delegate.languageDict valueForKey:@"image_size_alert"]]];
        }
    }else if ([pickFor isEqualToString:@"web"]){
        
        if (heightInPixel == 400 && widthInPixel == 1920){
            webInfoLbl.textColor = headercolor;
            webImgUploaded = TRUE;
            webImgView.image = image;
            [webBtn setImage:nil forState:UIControlStateNormal];
            webCloseBtn.hidden = false;
            [self uploadWebBanner:image];
        }else{
            webInfoLbl.textColor = redcolor;
            [self showMsg:[NSString stringWithFormat:@"%@ 1920px X 400px",[delegate.languageDict valueForKey:@"image_size_alert"]]];
            
        }
    }
    [self dismissViewControllerAnimated:YES completion:nil];

    
}
- (void)imagePickerControllerDidCancel:(UIImagePickerController *)picker
{
    [self dismissViewControllerAnimated:YES completion:nil];

}

//upload banner
-(void)uploadBanner:(UIImage *)img{
    NSMutableDictionary* _params = [[NSMutableDictionary alloc] init];
    [_params setObject:pickFor forKey:@"type"];
    [_params setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] forKey:@"user_id"];

    NSLog(@"UPLOAD BANNER PARAMS %@",_params);
    
    // the boundary string : a random string, that will not repeat in post data, to separate post data fields.
    NSString *BoundaryConstant = @"----------V2ymHFg03ehbqgZCaKO6jy";
    
    // string constant for the post parameter 'file'. My server uses this name: `file`. Your's may differ
    NSString* FileParamConstant = @"images";
    
    // the server url to which the image (or the media) is uploaded. Use your server url here
    NSURL* requestURL = [NSURL URLWithString:uploadImageURL];
    
    // create request
    NSMutableURLRequest *request = [[NSMutableURLRequest alloc] init];
    [request setCachePolicy:NSURLRequestReloadIgnoringLocalCacheData];
    [request setHTTPShouldHandleCookies:NO];
    [request setTimeoutInterval:30];
    [request setHTTPMethod:@"POST"];
    
    // set Content-Type in HTTP header
    NSString *contentType = [NSString stringWithFormat:@"multipart/form-data; boundary=%@", BoundaryConstant];
    [request setValue:contentType forHTTPHeaderField: @"Content-Type"];
    
    // post body
    NSMutableData *body = [NSMutableData data];
    
    // add params (all params are strings)
    for (NSString *param in _params) {
        [body appendData:[[NSString stringWithFormat:@"--%@\r\n", BoundaryConstant] dataUsingEncoding:NSUTF8StringEncoding]];
        [body appendData:[[NSString stringWithFormat:@"Content-Disposition: form-data; name=\"%@\"\r\n\r\n", param] dataUsingEncoding:NSUTF8StringEncoding]];
        [body appendData:[[NSString stringWithFormat:@"%@\r\n", [_params objectForKey:param]] dataUsingEncoding:NSUTF8StringEncoding]];
    }
    
    // add image data
    NSData *imageData = UIImageJPEGRepresentation(img, 1.0);
    if (imageData) {
        [body appendData:[[NSString stringWithFormat:@"--%@\r\n", BoundaryConstant] dataUsingEncoding:NSUTF8StringEncoding]];
        [body appendData:[[NSString stringWithFormat:@"Content-Disposition: form-data; name=\"%@\"; filename=\"image.jpg\"\r\n", FileParamConstant] dataUsingEncoding:NSUTF8StringEncoding]];
        [body appendData:[@"Content-Type: image/jpeg\r\n\r\n" dataUsingEncoding:NSUTF8StringEncoding]];
        [body appendData:imageData];
        [body appendData:[[NSString stringWithFormat:@"\r\n"] dataUsingEncoding:NSUTF8StringEncoding]];
    }
    [body appendData:[[NSString stringWithFormat:@"--%@--\r\n", BoundaryConstant] dataUsingEncoding:NSUTF8StringEncoding]];
    // setting the body of the post to the reqeust
    [request setHTTPBody:body];
    // set the content-length
    NSString *postLength = [NSString stringWithFormat:@"%lu", (unsigned long)[body length]];
    [request setValue:postLength forHTTPHeaderField:@"Content-Length"];
    
    // set URL
    [request setURL:requestURL];
    NSURLSession *session = [NSURLSession sharedSession];
    NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:request completionHandler:^(NSData *data, NSURLResponse *response, NSError *error)
                                      {
                                          if(data!=nil){
                                              
                                              dispatch_async(dispatch_get_main_queue(), ^{
                                                  
                                              NSError *parseError = nil;
                                              NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                                              NSLog(@"UPLOADED %@",responseDictionary);
                                              if ([[responseDictionary valueForKey:@"status"] isEqualToString:@"true"]) {
                                                  NSLog(@"app banner type");
                                                  NSLog(@"app banner entered");
                                                  self.appBannerName = [[NSString alloc] initWithFormat:@"%@",[responseDictionary valueForKeyPath:@"banner.app_banner_url"]];
                                                  [BucketID replaceObjectAtIndex:1 withObject:[responseDictionary valueForKeyPath:@"banner.BucketId"]];

                                                  NSLog(@"app banner link %@",self.appBannerName);
                                              }
                                              });
                                          }
                                      }];
    [dataTask resume];
    
}

//upload banner
-(void)uploadWebBanner:(UIImage *)img{
    NSMutableDictionary* _params = [[NSMutableDictionary alloc] init];
    [_params setObject:pickFor forKey:@"type"];
    [_params setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] forKey:@"user_id"];

    NSLog(@"UPLOAD BANNER PARAMS %@",_params);
    
    // the boundary string : a random string, that will not repeat in post data, to separate post data fields.
    NSString *BoundaryConstant = @"----------V2ymHFg03ehbqgZCaKO6jy";
    
    // string constant for the post parameter 'file'. My server uses this name: `file`. Your's may differ
    NSString* FileParamConstant = @"images";
    
    // the server url to which the image (or the media) is uploaded. Use your server url here
    NSURL* requestURL = [NSURL URLWithString:uploadImageURL];
    
    // create request
    NSMutableURLRequest *request = [[NSMutableURLRequest alloc] init];
    [request setCachePolicy:NSURLRequestReloadIgnoringLocalCacheData];
    [request setHTTPShouldHandleCookies:NO];
    [request setTimeoutInterval:30];
    [request setHTTPMethod:@"POST"];
    
    // set Content-Type in HTTP header
    NSString *contentType = [NSString stringWithFormat:@"multipart/form-data; boundary=%@", BoundaryConstant];
    [request setValue:contentType forHTTPHeaderField: @"Content-Type"];
    
    // post body
    NSMutableData *body = [NSMutableData data];
    
    // add params (all params are strings)
    for (NSString *param in _params) {
        [body appendData:[[NSString stringWithFormat:@"--%@\r\n", BoundaryConstant] dataUsingEncoding:NSUTF8StringEncoding]];
        [body appendData:[[NSString stringWithFormat:@"Content-Disposition: form-data; name=\"%@\"\r\n\r\n", param] dataUsingEncoding:NSUTF8StringEncoding]];
        [body appendData:[[NSString stringWithFormat:@"%@\r\n", [_params objectForKey:param]] dataUsingEncoding:NSUTF8StringEncoding]];
    }
    
    // add image data
    NSData *imageData = UIImageJPEGRepresentation(img, 1.0);
    if (imageData) {
        [body appendData:[[NSString stringWithFormat:@"--%@\r\n", BoundaryConstant] dataUsingEncoding:NSUTF8StringEncoding]];
        [body appendData:[[NSString stringWithFormat:@"Content-Disposition: form-data; name=\"%@\"; filename=\"image.jpg\"\r\n", FileParamConstant] dataUsingEncoding:NSUTF8StringEncoding]];
        [body appendData:[@"Content-Type: image/jpeg\r\n\r\n" dataUsingEncoding:NSUTF8StringEncoding]];
        [body appendData:imageData];
        [body appendData:[[NSString stringWithFormat:@"\r\n"] dataUsingEncoding:NSUTF8StringEncoding]];
    }
    
    [body appendData:[[NSString stringWithFormat:@"--%@--\r\n", BoundaryConstant] dataUsingEncoding:NSUTF8StringEncoding]];
    
    // setting the body of the post to the reqeust
    [request setHTTPBody:body];
    
    // set the content-length
    NSString *postLength = [NSString stringWithFormat:@"%lu", (unsigned long)[body length]];
    [request setValue:postLength forHTTPHeaderField:@"Content-Length"];
    
    // set URL
    [request setURL:requestURL];
    NSURLSession *session = [NSURLSession sharedSession];
    NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:request completionHandler:^(NSData *data, NSURLResponse *response, NSError *error)
                                      {
                                          if(data!=nil){
                                              dispatch_async(dispatch_get_main_queue(), ^{
                                              
                                              NSError *parseError = nil;
                                              NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                                              NSLog(@"UPLOADED %@",responseDictionary);
                                              if ([[responseDictionary valueForKey:@"status"] isEqualToString:@"true"]) {
                                                  NSLog(@"web banner type");
                                                  self.webBannerName = [[NSString alloc] initWithFormat:@"%@",[responseDictionary valueForKeyPath:@"banner.web_banner_url"]];
                                                  [BucketID replaceObjectAtIndex:0 withObject:[responseDictionary valueForKeyPath:@"banner.BucketId"]];
                                                  NSLog(@"web banner link %@",self.webBannerName);
                                              }
                                              });
                                          }
                                      }];
    [dataTask resume];
    
}
//-(BOOL) textFieldShouldBeginEditing:(UITextField*)textField{
//    if (textField == startDateTF) {
//        dateFrom = @"start";
//    }else if (textField == endDateTF){
//        dateFrom = @"end";
//    }
//    CGRect textFieldRect = [self.view.window convertRect:textField.bounds fromView:textField];
//    CGRect viewRect = [self.view.window convertRect:self.view.bounds fromView:self.view];
//    CGFloat midline = textFieldRect.origin.y + 0.5 * textFieldRect.size.height;
//    CGFloat numerator =  midline - viewRect.origin.y  - MINIMUM_SCROLL_FRACTION * viewRect.size.height;
//    CGFloat denominator = (MAXIMUM_SCROLL_FRACTION - MINIMUM_SCROLL_FRACTION)
//    * viewRect.size.height;
//    CGFloat heightFraction = numerator / denominator;
//    if (heightFraction < 0.0)
//    {
//        heightFraction = 0.0;
//    }
//    else if (heightFraction > 1.0)
//    {
//        heightFraction = 1.0;
//    }
//    UIInterfaceOrientation orientation = [[UIApplication sharedApplication] statusBarOrientation];
//    if (orientation == UIInterfaceOrientationPortrait ||
//        orientation == UIInterfaceOrientationPortraitUpsideDown)
//    {
//        animatedDistance = floor(PORTRAIT_KEYBOARD_HEIGHT * heightFraction);
//    }
//    else
//    {
//        animatedDistance = floor(LANDSCAPE_KEYBOARD_HEIGHT * heightFraction);
//    }
//    CGRect viewFrame = self.view.frame;
//    viewFrame.origin.y -= animatedDistance;
//
//    [UIView beginAnimations:nil context:NULL];
//    [UIView setAnimationBeginsFromCurrentState:YES];
//    [UIView setAnimationDuration:KEYBOARD_ANIMATION_DURATION];
//    [scrlView setFrame:viewFrame];
//    [UIView commitAnimations];
//
//    return YES;
//}
- (void)textFieldDidBeginEditing:(UITextField *)textField {
    if(textField.tag==501 || textField.tag==502){
           
       }else{
           if (textField == startDateTF) {
        dateFrom = @"start";
        
    }else if (textField == endDateTF){
        dateFrom = @"end";
    }
    CGRect textFieldRect = [self.view.window convertRect:textField.bounds fromView:textField];
    CGRect viewRect = [self.view.window convertRect:self.view.bounds fromView:self.view];
    CGFloat midline = textFieldRect.origin.y + 0.5 * textFieldRect.size.height;
    CGFloat numerator =  midline - viewRect.origin.y  - MINIMUM_SCROLL_FRACTION * viewRect.size.height;
    CGFloat denominator = (MAXIMUM_SCROLL_FRACTION - MINIMUM_SCROLL_FRACTION)
    * viewRect.size.height;
    CGFloat heightFraction = numerator / denominator;
    if (heightFraction < 0.0)
    {
        heightFraction = 0.0;
    }
    else if (heightFraction > 1.0)
    {
        heightFraction = 1.0;
    }
    UIInterfaceOrientation orientation = [[UIApplication sharedApplication] statusBarOrientation];
    if (orientation == UIInterfaceOrientationPortrait ||
        orientation == UIInterfaceOrientationPortraitUpsideDown)
    {
        animatedDistance = floor(PORTRAIT_KEYBOARD_HEIGHT * heightFraction);
    }
    else
    {
        animatedDistance = floor(LANDSCAPE_KEYBOARD_HEIGHT * heightFraction);
    }
    CGRect viewFrame = self.view.frame;
    viewFrame.origin.y -= animatedDistance;
    
    [UIView beginAnimations:nil context:NULL];
    [UIView setAnimationBeginsFromCurrentState:YES];
    [UIView setAnimationDuration:KEYBOARD_ANIMATION_DURATION];
    dispatch_time_t deferTime = 2.0f;
    dispatch_after(deferTime, dispatch_get_main_queue(), ^{
        [scrlView setFrame:viewFrame];
    });
    
    [UIView commitAnimations];
    
       }
}
- (BOOL) textFieldShouldEndEditing:(UITextField*)textField
{
    if(textField.tag == 501){
        if(![webLinktTF.text isEqualToString:@""]){
         if(![HSUtility validateUrl:webLinktTF.text]){
        [self showMsg:[delegate.languageDict valueForKey:@"enter_valid_weblink"]];
        return YES;
        }
    }
    }
    if(textField.tag == 502){
        if(![appLinktTF.text isEqualToString:@""]){
        if(![HSUtility validateUrl:appLinktTF.text]){
        [self showMsg:[delegate.languageDict valueForKey:@"enter_valid_applink"]];
         return YES;
        }
     }
    }
    [textField resignFirstResponder];
    [scrlView setContentSize:CGSizeMake(delegate.windowWidth, detailLbl.frame.size.height+detailLbl.frame.origin.y+120)];
//    [scrlView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight)];
    CGFloat viewFrame = scrlView.frame.size.height;
        [scrlView setFrame:CGRectMake(0, 0, delegate.windowWidth, viewFrame)];

    return YES;
}


-(void)razorbannerapicall{
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@razorbanner",restSiteURL];
    NSLog(@"razorbannerapi=> %@", urlString);
    NSURL *url = [NSURL URLWithString:urlString];
    NSString * validitytwo = [NSString stringWithFormat:@"%.02f",total_price];
    /* // Sathish for showing full location address
     
     
    NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&currency=%@&price=%@&app_banner_url=%@&web_banner_url=%@&app_banner_link=%@&web_banner_link=%@&start_date=%@&end_date=%@&udf2=%@&type=%@&amount=%@&address=%@&lat=%f&lon=%f",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[self.infoDict valueForKey:@"currency_code"],[self.infoDict valueForKey:@"price_per_day"],self.appBannerName,self.webBannerName,appLinktTF.text,webLinktTF.text,startDate,endDate,[invoicenumber objectAtIndex:0],@"banner",validitytwo,SelectedLocationLbl.text,delegate.location_lat,delegate.location_lng];
    */
    
    NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&currency=%@&price=%@&app_banner_url=%@&web_banner_url=%@&app_banner_link=%@&web_banner_link=%@&start_date=%@&end_date=%@&udf2=%@&type=%@&amount=%@&address=%@&lat=%f&lon=%f&BucketId=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[self.infoDict valueForKey:@"currency_code"],[self.infoDict valueForKey:@"price_per_day"],self.appBannerName,self.webBannerName,appLinktTF.text,webLinktTF.text,startDate,endDate,[invoicenumber objectAtIndex:0],@"banner",validitytwo,delegate.bannerShortAddress/*[[NSUserDefaults standardUserDefaults] objectForKey:@"fetchcurrent_location"]*/,delegate.location_lat,delegate.location_lng,[BucketID componentsJoinedByString:@","]];
     NSLog(@"razorbannerapiparams=> %@", userUpdate);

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
            NSLog(@"razorbannerresponse=> %@", responseDictionary);
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                orderid = [responseDictionary objectForKey:@"order_id"];
                NSLog(@"orrfre=> %@", orderid);
                [self showPaymentForm];

            }else{


            }
        }
    }];
    [dataTask resume];

}

-(void)razorsuccesscallapi{
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@requestpayment",restSiteURL];
    NSLog(@"Razorrequestpaymentapi=> %@", urlString);
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate ;
    
    userUpdate = [NSString stringWithFormat:@"%@&user_id=%@&payment_signature=%@&order_id=%@&payment_id=%@&type=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],razorpay_signature,razorpay_order_id,razorpay_payment_id,@"banner"];
     NSLog(@"Razorrequestpaymentparam=> %@", userUpdate);
    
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
            NSLog(@"Razorrequestpaymentresponse=> %@", responseDictionary);
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                dispatch_async(dispatch_get_main_queue(), ^{
                delegate.dismissTag = NO;
                
                NSError *parseError = nil;
                
                NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                NSLog(@"RESPONSE %@ ",responseDictionary);
                if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                {
                    UIAlertController *actionSheet = [UIAlertController alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"] message:[responseDictionary valueForKey:@"message"] preferredStyle:UIAlertControllerStyleAlert];
                    [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"ok"] style:UIAlertActionStyleCancel handler:^(UIAlertAction *action) {

                        AdvertiseHistory * obj = [[AdvertiseHistory alloc]init];
                        
                        obj.view_from = @"addbanner";
                    [self.navigationController pushViewController:obj animated:YES];
                    [obj release];

                        
//                        [self.navigationController popViewControllerAnimated:YES];

                        
                    }]];
                    
                    // Present action sheet.
                    dispatch_async(dispatch_get_main_queue(), ^{
                    [self.navigationController presentViewController:actionSheet animated:YES completion:nil];
                        
                    });
//
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                }
                //                    [self stopLoading];
                });
                
                
                

               
            }else{
                dispatch_async(dispatch_get_main_queue(), ^{
                    NSString*msg = @"Payment Failed";
                    UIAlertView *alert = [[UIAlertView alloc] initWithTitle:[delegate.languageDict objectForKey:@"alert"] message:msg
                                                                   delegate:self
                                                          cancelButtonTitle:[delegate.languageDict objectForKey:@"ok"]
                                                          otherButtonTitles:nil];
                    alert.tag = 100;
                    [alert show];
                    [self stopLoading];
                });
            }
        }
    }];
    [dataTask resume];

}
- (void)showPaymentForm { // called by your app
    email  = [[delegate.UserDetailArray objectAtIndex:0] objectForKey:@"email"];
    currency = [self.infoDict valueForKey:@"currency_code"];
    NSString * validitytwo = [NSString stringWithFormat:@"%.02f",total_price];
    int integerValue = 13;
    NSUInteger num;
    num = ([delegate.userMobileNumber length]);
        if (num == integerValue) {
            number = [delegate.userMobileNumber stringByReplacingOccurrencesOfString:@"+91" withString:@""];
         
            NSLog(@"conditionvalidnumber");
        } else {
            number = [delegate.default_phonenumber stringByReplacingOccurrencesOfString:@"+91" withString:@""];
            NSLog(@"Converted Integer is not greater than integer");
        }
    NSDictionary *options = @{
        @"key": @"",
        @"order_id": orderid,
        @"customer_id": @"",
        @"prefill": @{
            @"contact": number,
            @"email": email,
        },
        @"image": @"",
        @"amount":validitytwo,
        @"currency":  currency,

    };
    NSLog(@"solai: %@",options);
    [razorpaytwo open:options];
}


//check availablity
-(void)checkAvailablity{
    NSLog(@"solaipay123%@", paytype );
    if ([paytype  isEqual: @"razorpay"])  {
        
        
        dispatch_async(dispatch_get_main_queue(), ^{
            NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
            NSString *urlString = [NSString stringWithFormat:@"%@banneravailability",restSiteURL];
            NSURL *url = [NSURL URLWithString:urlString];
            NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&start_date=%@&end_date=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],startDate,endDate];
            NSLog(@"Baseurl: %@",urlString);
            NSLog(@"Params: %@",userUpdate);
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
                    
                    dispatch_async(dispatch_get_main_queue(), ^{
                        
                        NSError *parseError = nil;
                        
                        NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                        NSLog(@"RESPONSE %@ ",responseDictionary);
                        if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                        {
                        [self razorbannerapicall];
                        }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                            [HSUtility adminDisable];
                        }else{
                            [self showMsg:[responseDictionary valueForKey:@"message"]];
                        }
                        
                    });
                }
                
            }];
            [dataTask resume];
        });
        
        
       
        
    }else{
        
        if ([delegate connectedToNetwork] == NO)
        {
            [delegate networkError];
        }
        else
        {
            dispatch_async(dispatch_get_main_queue(), ^{
                NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
                NSString *urlString = [NSString stringWithFormat:@"%@banneravailability",restSiteURL];
                NSURL *url = [NSURL URLWithString:urlString];
                NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&start_date=%@&end_date=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],startDate,endDate];
                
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
                        
                        dispatch_async(dispatch_get_main_queue(), ^{
                            
                            NSError *parseError = nil;
                            
                            NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                            NSLog(@"RESPONSE %@ ",responseDictionary);
                            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                            {
                             
                               
                                [self performSelectorOnMainThread:@selector(payuprocess) withObject:nil waitUntilDone:NO];
                            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                                [HSUtility adminDisable];
                            }else{
                                [self showMsg:[responseDictionary valueForKey:@"message"]];
                            }
                            
                        });
                    }
                    
                }];
                [dataTask resume];
            });
        }
    }
    
    
}

-(void)showMsg:(NSString *)msg{
    UIAlertController *actionSheet = [UIAlertController alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"] message:msg preferredStyle:UIAlertControllerStyleAlert];
    [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"ok"] style:UIAlertActionStyleCancel handler:^(UIAlertAction *action) {
    }]];
    
    // Present action sheet.
    [self presentViewController:actionSheet animated:YES completion:nil];
}
-(void)addBannerService:(NSString *)nonce{
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }
    else
    {
        delegate.dismissTag = NO;
        dispatch_async(dispatch_get_main_queue(), ^{
            NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
            NSString *urlString = [NSString stringWithFormat:@"%@addbanner",restSiteURL];
            NSURL *url = [NSURL URLWithString:urlString];
            NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&currency_code=%@&nonce=%@&price=%@&app_banner_url=%@&web_banner_url=%@&app_banner_link=%@&web_banner_link=%@&start_date=%@&end_date=%@&udf2=%@&BucketId=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[self.infoDict valueForKey:@"currency_code"],nonce,[self.infoDict valueForKey:@"price_per_day"],self.appBannerName,self.webBannerName,appLinktTF.text,webLinktTF.text,startDate,endDate,[invoicenumber objectAtIndex:0],[BucketID componentsJoinedByString:@","]];
            NSLog(@"REQUEST %@ ",userUpdate);
            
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
                    
                    dispatch_async(dispatch_get_main_queue(), ^{
                        
                    NSError *parseError = nil;
                    
                    NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                    NSLog(@"ADD BANNER RESPONSE %@ ",responseDictionary);
                    if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                    {
                        UIAlertController *actionSheet = [UIAlertController alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"] message:[responseDictionary valueForKey:@"message"] preferredStyle:UIAlertControllerStyleAlert];
                        [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"ok"] style:UIAlertActionStyleCancel handler:^(UIAlertAction *action) {
                           
                      
                           [self.navigationController popViewControllerAnimated:true];
                            
                        }]];
                        
                        // Present action sheet.
                        dispatch_async(dispatch_get_main_queue(), ^{
                        [self.navigationController presentViewController:actionSheet animated:YES completion:nil];
                        });
                    }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                        [HSUtility adminDisable];
                    }
                    //                    [self stopLoading];
                    });
                }
                
            }];
            [dataTask resume];
        });
    }
}


-(void)getBraintreeToken{
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@braintreeClientToken",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate = [NSString stringWithFormat:@"%@&currency_code=%@",restAuth,[self.infoDict valueForKey:@"currency_code"]];
    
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
            NSLog(@"BRAINTREE TOKEN %@",responseDictionary);
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                dispatch_async(dispatch_get_main_queue(), ^{
                    self.braintreeClient = [[NSString alloc] initWithFormat:@"%@",[responseDictionary objectForKey:@"token"]];
                });
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                [HSUtility adminDisable];
            }
        }
    }];
    [dataTask resume];
}

-(NSString *)UTCFormat:(NSDate *)date
{
    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
    NSTimeZone *timeZone = [NSTimeZone timeZoneWithName:@"UTC"];
    [dateFormatter setTimeZone:timeZone];
    [dateFormatter setDateFormat:@"yyyy-MM-dd'T'HH:mm:ss.SSS'Z'"];
    NSString *dateString = [dateFormatter stringFromDate:date];
    
    return dateString;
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
    [self.view bringSubviewToFront:_multiColorLoader];
}

-(void) startLoading
{
    dispatch_async(dispatch_get_main_queue(), ^{
        
        [_multiColorLoader setHidden:NO];
        [_multiColorLoader startAnimation];
    });
}

-(void) stopLoading
{
    dispatch_async(dispatch_get_main_queue(), ^{
        
        [_multiColorLoader setHidden:YES];
        [_multiColorLoader stopAnimation];
    });
}
- (void)onPaymentSuccess:(NSString *)payment_id andData:(NSDictionary *)response{
    razorpay_signature = response[@"razorpay_signature"];
    NSLog(@"sign123: %@", razorpay_signature);
    razorpay_order_id = response[@"razorpay_order_id"];
    NSLog(@"order123: %@", razorpay_order_id);
    razorpay_payment_id = response[@"razorpay_payment_id"];
    NSLog(@"pay123: %@", razorpay_payment_id);
   [self razorsuccesscallapi];
    
    [self stopLoading];
}

- (void)onPaymentError:(int32_t)code description:(NSString * _Nonnull)str andData:(NSDictionary * _Nullable)response{
    NSLog(@"falidsd: %@", str);
    [self.view setUserInteractionEnabled:YES];
    UIAlertView *alert = [[UIAlertView alloc] initWithTitle:[delegate.languageDict objectForKey:@"alert"] message:str
                                                   delegate:self
                                          cancelButtonTitle:[delegate.languageDict objectForKey:@"ok"]
                                          otherButtonTitles:nil];
    alert.tag = 100;
    [alert show];
    [self stopLoading];
}

@end
