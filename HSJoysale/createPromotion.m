//
//  createPromotion.m
//  HSJoysale
//
//  Created by HiatsoftMac1 on 27/06/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//

/*
 * Login user's product can promote by two types urgent and advertisement
 * Using cards, paypal account, This page call from itemDetail page, post product also.
 */

#import "createPromotion.h"
#import "ProfileDetailPage.h"
//#import <PlugNPlay/PlugNPlay.h>
#import <CommonCrypto/CommonDigest.h>
#import "EditProfile.h"
#import "UIImage+GIF.h"
#import "UIImage+animatedGIF.h"
#import "FLAnimatedImage/FLAnimatedImage.h"
#import <PayUCheckoutProKit/PayUCheckoutProKit.h>
#import <PayUCheckoutProBaseKit/PayUCheckoutProBaseKit.h>
#import <PayUParamsKit/PayUParamsKit.h>
#import "Utils.h"

#import <Razorpay/Razorpay-Swift.h>

@interface createPromotion ()<PayUCheckoutProDelegate>
@end
@interface createPromotion () <RazorpayPaymentCompletionProtocolWithData>

{
    //For Brain tree
    NSMutableArray *tokenArray;
    NSString * transactionID;
   
    NSString * number;
}
#define opwhitecolor [UIColor colorWithRed:255.0/255.0 green:255.0/255.0 blue:255.0/255.0 alpha:0.9]

@end
RazorpayCheckout *razorpay;
@implementation createPromotion

- (void)viewDidLoad
{
    //Initialization

    
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
//
    
    paytype = [delegate.adminDict objectForKey:@"payment_type"];
    pay_key =  [delegate.adminDict objectForKey:@"razorpayment_key"];;
    NSLog(@"solaichkemail%@", [[delegate.UserDetailArray objectAtIndex:0] objectForKey:@"email"]);
//    razorpay = [RazorpayCheckout initWithKey:@"rzp_test_RONOVCqbswJTbu" andDelegate:self];
    razorpay = [RazorpayCheckout initWithKey:pay_key andDelegateWithData:self];
    
    //Appearance
    
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
  
    [self.navigationController setNavigationBarHidden:NO];
    self.navigationController.navigationBar.barTintColor = AppThemeColor;
    invoicenumber = [[NSMutableArray alloc] init];
    [invoicenumber addObject:@""];
    
    
    statusBarView = [UIView new];
    [statusBarView setFrame:CGRectMake(0, -64, delegate.windowWidth, 20)];
    if(is_iPhoneX)
    {
        [statusBarView setFrame:CGRectMake(0, -145, delegate.windowWidth, 44)];
        
    }
    [statusBarView setBackgroundColor:AppThemeColor];
    [self.view addSubview:statusBarView];
    //Properties
    
    [MainView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-64)];
    // [MainView setBackgroundColor:redcolor];
    [ButtonView setFrame:CGRectMake(0, 0, delegate.windowWidth, 50)];
    [ButtonView setBackgroundColor:AppThemeColor];
    
    [UrgentTableview setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-100)];
    
    if (is_iPhoneX) {
        [AdvertisementTableview setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-210)];
    }else{
        [AdvertisementTableview setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-177)];
    }
    [self getinvoicenumber];
    
    
    [UrgentTableview setBackgroundColor:BackGroundColor];
    [AdvertisementTableview setBackgroundColor:BackGroundColor];
    [UrgentTableview setTag:100];
    [AdvertisementTableview setTag:101];
    [AdvertisementTableview setHidden:YES];
    [UrgentTableview reloadData];
    
    [UrgentBtn setFrame:CGRectMake(0, 0, delegate.windowWidth/2, 50)];
    UrgentBtn.contentHorizontalAlignment = UIControlContentHorizontalAlignmentCenter;
    UrgentBtn.contentEdgeInsets = UIEdgeInsetsMake(0, 0, 0, 20);
    UrgentBtn.titleLabel.font = [UIFont fontWithName:appFontRegular size:17];
    [UrgentBtn setTitleColor:JoysaleColor forState:UIControlStateNormal];
    [AdvBtn setTitleColor:filterHeadercolor forState:UIControlStateNormal];
    [UrgentBtn setTitle:[delegate.languageDict objectForKey:@"urgent"] forState:UIControlStateNormal];
    
    [AdvBtn setFrame:CGRectMake(delegate.windowWidth/2, 0, delegate.windowWidth/2, 50)];
    AdvBtn.contentHorizontalAlignment = UIControlContentHorizontalAlignmentCenter;
    AdvBtn.contentEdgeInsets = UIEdgeInsetsMake(0, 10, 0, 0);
    AdvBtn.titleLabel.font = [UIFont fontWithName:appFontRegular size:17];
    [UrgentBtn setTitleColor:JoysaleColor forState:UIControlStateNormal];
    [AdvBtn setTitle:[delegate.languageDict objectForKey:@"advertisement"] forState:UIControlStateNormal];
    
    [promoteBtn setTitle:[delegate.languageDict objectForKey:@"pay_and_highlight"] forState:UIControlStateNormal];
    [promoteBtn setTitleColor:loginColor forState:UIControlStateNormal];
    promoteBtn.layer.cornerRadius=2;
    promoteBtn.layer.masksToBounds=YES;
    [PromoteView setHidden:YES];
    
    [promoteBtn setBackgroundColor:AppThemeColor];
    [promoteBtn.titleLabel setFont:ButtonFont];
    [promoteBtn setHidden:YES];
    [UrgentBtn setHidden:YES];
    [AdvBtn setHidden:YES];
    //PayU integration
    [payuBtn setTitle:[delegate.languageDict objectForKey:@"pay_and_highlight"] forState:UIControlStateNormal];
    [payuBtn setTitleColor:loginColor forState:UIControlStateNormal];
    payuBtn.layer.cornerRadius=2;
    payuBtn.layer.masksToBounds=YES;
    [PromoteView setHidden:YES];
    if (is_iPhoneX) {
        PromoteView.frame = CGRectMake(0, delegate.windowHeight-160, delegate.windowWidth, 60);
        payuBtn.frame =  CGRectMake(10, 10, delegate.windowWidth-20, 40);
    }
    
    [MainView addSubview:PromoteView];
    
    [payuBtn addTarget:self action:@selector(payuBtnTapped:) forControlEvents:UIControlEventTouchUpInside];
    
    
    [payuBtn setBackgroundColor:AppThemeColor];
    [payuBtn.titleLabel setFont:ButtonFont];
    
    //Functionalties
    
    selectedPlan=-1;
    planFlag = YES;
    paymentFlag = NO;
    
    //FunctionCall
   
    [self barButtonFunction];
    
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }else{
        
        [self loadingUserAddedData];
    }
    state = [[NSMutableArray alloc] init];
    [state addObject:@""];
    gst_tin = [[NSMutableArray alloc] init];
    [gst_tin addObject:@""];
    [self userProfileBillingAddress];
    [super viewDidLoad];
}
#pragma mark - for backNavigation
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldBeRequiredToFailByGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer
{
    return YES;
}
- (UIStatusBarStyle)preferredStatusBarStyle
{
    
    return UIStatusBarStyleLightContent;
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


-(void)viewWillAppear:(BOOL)animated{
    
    [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }else{
        if([delegate.userMobileNumber isEqualToString:@""]){
            [self performSelector:@selector(userMobilecheck) withObject:nil afterDelay:1];
        }
        if ([self.navigationController respondsToSelector:@selector(interactivePopGestureRecognizer)]) {
            self.navigationController.interactivePopGestureRecognizer.enabled = NO;
        }
        self.navigationController.navigationBar.barTintColor = AppThemeColor;
        
        
        
        [self setNeedsStatusBarAppearanceUpdate];
        
        if([promoteArray count]>0){
            [PromoteView setHidden:NO];
        }else{
            [PromoteView setHidden:YES];
        }
        if(paymentFlag){
            //[self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
        }
        [self.tabBarController.tabBar setHidden:YES];
        [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
        [self.navigationController setNavigationBarHidden:NO];
    }
    
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    
    if ([self.navigationController respondsToSelector:@selector(interactivePopGestureRecognizer)]) {
        self.navigationController.interactivePopGestureRecognizer.enabled = YES;
    }
}

#pragma mark - Navigation Items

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
        negativeSpacer.width = -10;
    }
    
    backBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [backBtn setBackgroundColor:clearcolor];
    [backBtn setTag:1000];
    [backBtn setFrame:CGRectMake(0+[HSUtility adjustablePadding],2,45,40)];
    backBtn.imageEdgeInsets = UIEdgeInsetsMake(8, 0, 8, 0);
    [backBtn setImage:[UIImage imageNamed:@"back_btn.png"] forState:UIControlStateNormal];
    [backBtn setImage:[UIImage imageNamed:@"back_btn.png"] forState:UIControlStateHighlighted];
    [backBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [backBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [backBtn addTarget:self action:@selector(backBtnClicked) forControlEvents:UIControlEventTouchUpInside];
    [leftNaviNaviButtonView addSubview:backBtn];
    
    UILabel * PromotionTitle = [[[UILabel alloc]init]autorelease];
    [PromotionTitle setText:@"Promotion options"];
    [PromotionTitle setTextColor:loginColor];
    [PromotionTitle setBackgroundColor:AppThemeColor];
    [PromotionTitle setFont:[UIFont fontWithName:appFontRegular size:20]];
    [PromotionTitle setFrame:CGRectMake(50+[HSUtility adjustablePadding],5,delegate.windowWidth-100,34)];
    [PromotionTitle setTextAlignment:NSTextAlignmentCenter];
    [leftNaviNaviButtonView addSubview:PromotionTitle];
    
    [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:leftNaviNaviButtonView]autorelease], nil]];
    [leftNaviNaviButtonView release];
}
#pragma  mark -  Back Button Action Performed

-(void) backBtnClicked
{
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [self.navigationController setNavigationBarHidden:YES];
    if([delegate.fromAddproduct isEqualToString:@"YES"]){
        delegate.fromAddproduct = @"NO";
        [self.navigationController popToRootViewControllerAnimated:YES];
    }else{
        [self.navigationController popViewControllerAnimated:YES];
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
    [self.view bringSubviewToFront:_multiColorLoader];
}
-(void) startLoadig
{
    [_multiColorLoader setHidden:NO];
    [_multiColorLoader startAnimation];
}

-(void) stopLoading
{
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
}

#pragma mark - product HeaderValue (for navigationbar)

-(void)loadproductHeaderValues:(NSMutableArray*)productDetailarray;
{
    productDetailArray = [[NSMutableArray alloc] init];
    [productDetailArray addObjectsFromArray:productDetailarray];
}

#pragma mark - Data parsing
- (void) loadUserProfile
{
    [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
    
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@profile",restSiteURL];
    
    NSURL *url = [NSURL URLWithString:urlString];
    NSLog(@"arun1: %@",url);
    NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&user_name=",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]];
    NSLog(@"arun2: %@",userUpdate);
    //create the Method "GET" or "POST"
    [urlRequest setHTTPMethod:@"POST"];
    [urlRequest setURL:url];
    //Convert the String to Data
    NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
    NSLog(@"arun3: %@",data1);
    //Apply the data to the body
    [urlRequest setHTTPBody:data1];
    
    NSURLSession *session = [NSURLSession sharedSession];
    NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        if(data!=nil){
            NSLog(@"arun4: %@",response);
            NSError *parseError = nil;
            NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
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
                    [[NSUserDefaults standardUserDefaults]setObject:[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"gstin_no"] forKey:@"gstin_no"];
                    [[NSUserDefaults standardUserDefaults]setObject:[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"billing_address"] forKey:@"profile_billing_address"];
                    
                    [[NSUserDefaults standardUserDefaults] synchronize];
                    
                    [[NSUserDefaults standardUserDefaults]setObject:[[delegate.UserDetailArray objectAtIndex:0]objectForKey:@"mobile_no"] forKey:@"mobile_no"];
                    [[NSUserDefaults standardUserDefaults]setObject:[[delegate.UserDetailArray objectAtIndex:0]objectForKey:@"user_img"] forKey:@"photo"];
                    [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                });
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                [HSUtility adminDisable];
            }
        }
    }];
    [dataTask resume];
}


- (void)showPaymentForm { // called by your app
    NSString *currenctData = [[promoteArray objectAtIndex:0] objectForKey:@"currency_code"];
 email  = [[delegate.UserDetailArray objectAtIndex:0] objectForKey:@"email"];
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
    NSString *itemid  = [productDetailArray objectAtIndex:0];
    NSLog(@"itemidprint: %@",itemid);
    NSLog(@"muthu: %@",dummyone);
    NSLog(@"kumkar: %@",orderid);
    NSDictionary *options = @{
        @"key": @"",
        @"order_id": orderid,
        @"customer_id": @"",
        @"prefill": @{
            @"contact": number,
            @"email": email,
        },
        @"image": @"",
        @"amount": dummyone,
        
        @"currency": currenctData,
      
    };
    NSLog(@"solai: %@",options);
    [razorpay open:options];
   
}



#pragma mark - Payment Button tapped
//- (void)payuBtnTapped:(id)sender{
//    NSLog(@"solaipay123%@", paytype );
//    if ([paytype  isEqual: @"razorpay"])  {
//        NSString * message=@"";
//        if (selectedPlan < 0) {
//            message=@"Please select the Promotion, you like to pay for";
//            UIAlertView *alert = [[UIAlertView alloc] initWithTitle:[delegate.languageDict objectForKey:@"alert"] message:message
//                                                           delegate:self
//                                                  cancelButtonTitle:[delegate.languageDict objectForKey:@"ok"]
//                                                  otherButtonTitles:nil];
//            alert.tag = 100;
//            [alert show];
//        }else{
//
//            [self razorpromotionapicall];
//            [self.view setUserInteractionEnabled:NO];
//        }
//    }else{
//
//        NSString *billedAddress = @"";
//        BOOL validNumber = NO;
//        if(![delegate.userMobileNumber isEqualToString:@""]){
//            if ([delegate.userMobileNumber containsString:@"+"]){
//                NSUInteger num;
//                num = [delegate.userMobileNumber length];
//                if (num == 13){
//                    validNumber = YES;
//                }else{
//                    validNumber = NO;
//                }
//            }else if (![delegate.userMobileNumber containsString:@"+"]){
//                NSUInteger num;
//                num = [delegate.userMobileNumber length];
//                if (num == 10){
//                    validNumber = YES;
//                }else{
//                    validNumber = NO;
//                }
//            }else{
//                validNumber = NO;
//            }
//        }
//        if ([delegate connectedToNetwork] == NO)
//        {
//            [delegate networkError];
//        }
//
//        else if (validNumber){
//            if([[NSString stringWithFormat:@"%@",[[promoteArray objectAtIndex:0] objectForKey:@"currency_code"]] containsString:@"INR"]){
//                NSString * message=@"";
//                if(planFlag == NO)
//                {
//                    if([promoteArray count]>0){
//                        //                    message=@"";
//                        amount = [NSString stringWithFormat:@"%.2f",[[[promoteArray objectAtIndex:0] objectForKey:@"urgent"] doubleValue]];
//                        NSLog(@"amount: %@",amount);
//                        descript = @"Urgent";
//
//                    }else{
//                        message=@"Please try after some minute!";
//                    }
//                }
//                else
//                {
//                    if (selectedPlan < 0) {
//                        message=@"Please select the Promotion, you like to pay for";
//                    }else{
//                        amount = [NSString stringWithFormat:@"%.2f",[[[[[promoteArray objectAtIndex:0] objectForKey:@"other_promotions"] objectAtIndex:selectedPlan] objectForKey:@"price"] doubleValue]];
//                        descript = @"Promotion";
//                    }
//                }
//                if(![message isEqualToString: @""]){
//                    UIAlertView *alert = [[UIAlertView alloc] initWithTitle:[delegate.languageDict objectForKey:@"alert"] message:message
//                                                                   delegate:self
//                                                          cancelButtonTitle:[delegate.languageDict objectForKey:@"ok"]
//                                                          otherButtonTitles:nil];
//                    alert.tag = 100;
//                    [alert show];
//
//                }else{
//                    if ([delegate.payU_billing_address isEqualToString:@""]) {
//                        billedAddress = [NSString stringWithFormat:@"User did not update address"];
//                    }else{
//                        billedAddress = delegate.payU_billing_address;
//                    }
//                    NSTimeInterval milisecondedDate = ([[NSDate date] timeIntervalSince1970] * 1000);
//
//                    NSString *Time = [NSString stringWithFormat:@"%.f",milisecondedDate];
//
//                    transactionID = [NSString stringWithFormat:@"fskpayutxn%@",Time];
//
//                    NSString *str_productInfo = [NSString stringWithFormat:@"%@ - Address: %@",descript,billedAddress];
//
//                    PayUPaymentParam *paymentParam;
//                    NSString * number;
//                    if ([delegate.userMobileNumber containsString:@"+91"]){
//                        number = [delegate.userMobileNumber stringByReplacingOccurrencesOfString:@"+91" withString:@""];
//                    }else if ([delegate.userMobileNumber containsString:@"91"]){
//                        number = [delegate.userMobileNumber stringByReplacingOccurrencesOfString:@"91" withString:@""];
//                    }else{
//                        number = delegate.userMobileNumber;
//                    }
//
//                    NSLog(@"promotionapi123 %@",number);
//
//                    if(delegate.payuTestFlag){
//                        paymentParam = [[PayUPaymentParam alloc] initWithKey:[delegate.adminDict objectForKey:@"payu_merchant_key"]
//                                                               transactionId:transactionID
//                                                                      amount:amount
//                                                                 productInfo:[NSString stringWithFormat:@"%@ - Address: %@",descript,billedAddress]
//                                                                   firstName:@"Fasak"
//                                                                       email:[[NSUserDefaults standardUserDefaults]objectForKey:@"EMAIL"]
//                                        //                                                                   phone:delegate.userMobileNumber
//                                                                       phone:number
//                                        //
//                                                                        surl:[[NSUserDefaults standardUserDefaults]valueForKey:@"ios_surl"]
//                                                                        furl:[[NSUserDefaults standardUserDefaults]valueForKey:@"ios_furl"]
//                                                                 environment:EnvironmentTest /*EnvironmentProduction or EnvironmentTest*/
//
//                        ];
//
//                    }
//                    else{
//                        paymentParam = [[PayUPaymentParam alloc] initWithKey:[delegate.adminDict objectForKey:@"payu_merchant_key"]
//                                                               transactionId:transactionID
//                                                                      amount:amount
//                                                                 productInfo:[NSString stringWithFormat:@"%@ - Address: %@",descript,billedAddress]
//                                                                   firstName:@"Fasak"
//                                                                       email:[[NSUserDefaults standardUserDefaults]objectForKey:@"EMAIL"]
//                                        //                                                                   phone:delegate.userMobileNumber
//                                                                       phone:number
//                                        //
//                                                                        surl:[[NSUserDefaults standardUserDefaults]valueForKey:@"ios_surl"]
//                                                                        furl:[[NSUserDefaults standardUserDefaults]valueForKey:@"ios_furl"]
//                                                                 environment:EnvironmentProduction /*EnvironmentProduction or EnvironmentTest*/
//
//                        ];
//
//                    }
//                    paymentParam.additionalParam = [[NSDictionary alloc] initWithObjectsAndKeys:
//                                                        [NSString stringWithFormat:@"%@",[productDetailArray objectAtIndex:0]],PaymentParamConstant.udf1,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],PaymentParamConstant.udf2,[invoicenumber objectAtIndex:0],PaymentParamConstant.udf3,[state objectAtIndex:0],PaymentParamConstant.udf4,[gst_tin objectAtIndex:0],PaymentParamConstant.udf5,nil
//                    ];
//                    PayUCheckoutProConfig *config = [PayUCheckoutProConfig new];
//                    config.merchantName = @"Fasak";
//                    config.merchantLogo = [UIImage imageNamed:@"payumoney.png"];
//                    config.paymentModesOrder = [self getPreferredPaymentMode];
//                    config.showExitConfirmationOnCheckoutScreen = true;
//                    config.showExitConfirmationOnPaymentScreen = true;
//                    config.merchantResponseTimeout = 1;
//                    [config customiseUIWithPrimaryColor:AppThemeColor secondaryColor:[UIColor whiteColor]];
//                    [PayUCheckoutPro openOn:self paymentParam:paymentParam config:config delegate:self];
//
//
//
//                }
//
//
//
//            }else{
//                UIAlertView *alert = [[UIAlertView alloc] initWithTitle:[delegate.languageDict objectForKey:@"failed"]
//                                                                message:@"PayUmoney supports INR currency only"
//                                                               delegate:nil
//                                                      cancelButtonTitle:[delegate.languageDict objectForKey:@"ok"]
//                                                      otherButtonTitles:nil];
//                [alert show];
//            }
//        }
//        else{
//            dispatch_async(dispatch_get_main_queue(), ^{
//
//                UIAlertController *alert = [UIAlertController alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"] message:[delegate.languageDict objectForKey:@"valid_number"] preferredStyle:UIAlertControllerStyleAlert];
//
//                UIAlertAction *ok = [UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action){
//                    //                [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
//                    [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:NO];
//                }];
//                [alert addAction:ok];
//                [self presentViewController: alert animated: YES completion: nil];
//
//            });
//        }
//    }
//
//}



- (void)payuBtnTapped:(id)sender{

    NSLog(@"solaipay123%@", paytype );
    number = delegate.userMobileNumber;
    if ([paytype  isEqual: @"razorpay"])  {
        NSString * message=@"";
        if (selectedPlan < 0) {
            message=@"Please select the Promotion, you like to pay for";
            UIAlertView *alert = [[UIAlertView alloc] initWithTitle:[delegate.languageDict objectForKey:@"alert"] message:message
                                                           delegate:self
                                                  cancelButtonTitle:[delegate.languageDict objectForKey:@"ok"]
                                                  otherButtonTitles:nil];
            alert.tag = 100;
            [alert show];
        }else{

            [self razorpromotionapicall];
            [self.view setUserInteractionEnabled:NO];
        }
    }else{

        NSString *billedAddress = @"";
        BOOL validNumber = YES;
        //        if(![delegate.userMobileNumber isEqualToString:@""]){
        //            if ([delegate.userMobileNumber containsString:@"+"]){
        //                NSUInteger num;
        //                num = [delegate.userMobileNumber length];
        //                if (num == 13){
        //                    validNumber = YES;
        //                }else{
        //                    validNumber = NO;
        //                }
        //            }else if (![delegate.userMobileNumber containsString:@"+"]){
        //                NSUInteger num;
        //                num = [delegate.userMobileNumber length];
        //                if (num == 10){
        //                    validNumber = YES;
        //                }else{
        //                    validNumber = NO;
        //                }
        //            }else{
        //                validNumber = NO;
        //            }
        //        }
        if ([delegate connectedToNetwork] == NO)
        {
            [delegate networkError];
        }

        else if (validNumber){
            if([[NSString stringWithFormat:@"%@",[[promoteArray objectAtIndex:0] objectForKey:@"currency_code"]] containsString:@"INR"]){
                NSString * message=@"";
                if(planFlag == NO)
                {
                    if([promoteArray count]>0){
                        //                    message=@"";
                        amount = [NSString stringWithFormat:@"%.2f",[[[promoteArray objectAtIndex:0] objectForKey:@"urgent"] doubleValue]];
                        NSLog(@"amount: %@",amount);
                        descript = @"Urgent";

                    }else{
                        message=@"Please try after some minute!";
                    }
                }
                else
                {
                    if (selectedPlan < 0) {
                        message=@"Please select the Promotion, you like to pay for";
                    }else{
                        amount = [NSString stringWithFormat:@"%.2f",[[[[[promoteArray objectAtIndex:0] objectForKey:@"other_promotions"] objectAtIndex:selectedPlan] objectForKey:@"price"] doubleValue]];
                        descript = @"Promotion";
                    }
                }
                if(![message isEqualToString: @""]){
                    UIAlertView *alert = [[UIAlertView alloc] initWithTitle:[delegate.languageDict objectForKey:@"alert"] message:message
                                                                   delegate:self
                                                          cancelButtonTitle:[delegate.languageDict objectForKey:@"ok"]
                                                          otherButtonTitles:nil];
                    alert.tag = 100;
                    [alert show];

                }else{

                    if ([delegate.payU_billing_address isEqualToString:@""]) {
                        billedAddress = [NSString stringWithFormat:@"User did not update address"];
                    }else{
                        billedAddress = delegate.payU_billing_address;
                    }

                    NSTimeInterval milisecondedDate = ([[NSDate date] timeIntervalSince1970] * 1000);
                    NSString *Time = [NSString stringWithFormat:@"%.f",milisecondedDate];
                    transactionID = [NSString stringWithFormat:@"fskpayutxn%@",Time];
                    NSString *str_productInfo = [NSString stringWithFormat:@"%@ - Address: %@",descript,billedAddress];
                    PayUPaymentParam *paymentParam;
                    //                    NSString * number = nil;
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
//                    });
                    if(delegate.payuTestFlag){
                        paymentParam = [[PayUPaymentParam alloc] initWithKey:[delegate.adminDict objectForKey:@"payu_merchant_key"]
                                                               transactionId:transactionID
                                                                      amount:amount
                                                                 productInfo:[NSString stringWithFormat:@"%@ - Address: %@",descript,billedAddress]
                                                                   firstName:@"Fasak"
                                                                       email:[[NSUserDefaults standardUserDefaults]objectForKey:@"EMAIL"]
                                        //                                                                   phone:delegate.userMobileNumber
                                                                       phone:number
                                        //
                                                                        surl:[[NSUserDefaults standardUserDefaults]valueForKey:@"ios_surl"]
                                                                        furl:[[NSUserDefaults standardUserDefaults]valueForKey:@"ios_furl"]
                                                                 environment:EnvironmentTest /*EnvironmentProduction or EnvironmentTest*/

                        ];


                        NSLog(@"solaiurlchksucce1 %@",[[NSUserDefaults standardUserDefaults]valueForKey:@"ios_surl"]);
                        NSLog(@"solaiurlchkfail1 %@",[[NSUserDefaults standardUserDefaults]valueForKey:@"ios_furl"]);

                    }
                    else{
                        
                        paymentParam = [[PayUPaymentParam alloc] initWithKey:[delegate.adminDict objectForKey:@"payu_merchant_key"]
                                                               transactionId:transactionID
                                                                      amount:amount
                                                                 productInfo:[NSString stringWithFormat:@"%@ - Address: %@",descript,billedAddress]
                                                                   firstName:@"Fasak"
                                                                       email:[[NSUserDefaults standardUserDefaults]objectForKey:@"EMAIL"]
                                                                       phone:number
                                                                        surl:[[NSUserDefaults standardUserDefaults]valueForKey:@"ios_surl"]
                                                                        furl:[[NSUserDefaults standardUserDefaults]valueForKey:@"ios_furl"]
                                                                 environment:EnvironmentTest /*EnvironmentProduction or EnvironmentTest*/

                        ];
                        NSLog(@"solaiurlchksucce2 %@",[[NSUserDefaults standardUserDefaults]valueForKey:@"ios_surl"]);
                        NSLog(@"solaiurlchkfail2 %@",[[NSUserDefaults standardUserDefaults]valueForKey:@"ios_furl"]);
                        NSLog(@"number789 %@",number);
                    }
                    paymentParam.additionalParam = [[NSDictionary alloc] initWithObjectsAndKeys:
                                                        [NSString stringWithFormat:@"%@",[productDetailArray objectAtIndex:0]],PaymentParamConstant.udf1,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],PaymentParamConstant.udf2,[invoicenumber objectAtIndex:0],PaymentParamConstant.udf3,[state objectAtIndex:0],PaymentParamConstant.udf4,[gst_tin objectAtIndex:0],PaymentParamConstant.udf5,nil
                    ];
                    PayUCheckoutProConfig *config = [PayUCheckoutProConfig new];
                    config.merchantName = @"Fasak";
                    config.merchantLogo = [UIImage imageNamed:@"payumoney.png"];
                    config.paymentModesOrder = [self getPreferredPaymentMode];
                    config.showExitConfirmationOnCheckoutScreen = true;
                    config.showExitConfirmationOnPaymentScreen = true;
                    config.merchantResponseTimeout = 1;
                    [config customiseUIWithPrimaryColor:AppThemeColor secondaryColor:[UIColor whiteColor]];
                    [PayUCheckoutPro openOn:self paymentParam:paymentParam config:config delegate:self];


                    //ssssss
                }



            }else{
                UIAlertView *alert = [[UIAlertView alloc] initWithTitle:[delegate.languageDict objectForKey:@"failed"]
                                                                message:@"PayUmoney supports INR currency only"
                                                               delegate:nil
                                                      cancelButtonTitle:[delegate.languageDict objectForKey:@"ok"]
                                                      otherButtonTitles:nil];
                [alert show];
            }
        }
        else{
            dispatch_async(dispatch_get_main_queue(), ^{

                UIAlertController *alert = [UIAlertController alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"] message:[delegate.languageDict objectForKey:@"valid_number"] preferredStyle:UIAlertControllerStyleAlert];

                UIAlertAction *ok = [UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action){
                    //                [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                    [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:NO];
                }];
                [alert addAction:ok];
                [self presentViewController: alert animated: YES completion: nil];

            });
        }

    }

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
//add new pay

-(void)payumoney {
    
    [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
                paymentFlag = YES;
    
                    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
                    NSString *urlString = [NSString stringWithFormat:@"%@payupromotion",restSiteURL];
    NSLog(@"promotionapi %@",urlString);
                    NSURL *url = [NSURL URLWithString:urlString];
                    NSString *userUpdate ;
                    NSString *currenctData = [[promoteArray objectAtIndex:0] objectForKey:@"currency_code"];
                    NSString *curreny_str = [currenctData stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
                    //  if (UrgentTableview.hidden == NO)
                    if( planFlag == NO)
                    {
                        userUpdate = [NSString stringWithFormat:@"%@&user_id=%@&item_id=%@&txn_id=%@&paid_amount=%@&promotion_id=0&udf2=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[productDetailArray objectAtIndex:0],transactionID,amount,[invoicenumber objectAtIndex:0]];
                        NSLog(@"userUpdate %@",userUpdate);
                    }
                    else
                    {
                        userUpdate = [NSString stringWithFormat:@"%@&user_id=%@&item_id=%@&txn_id=%@&paid_amount=%@&promotion_id=%@&udf2=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[productDetailArray objectAtIndex:0],transactionID,amount,[[[[promoteArray objectAtIndex:0] objectForKey:@"other_promotions"] objectAtIndex:selectedPlan] objectForKey:@"id"],[invoicenumber objectAtIndex:0]];
                        NSLog(@"userUpdatemani %@",userUpdate);
                        
                    }
    NSLog(@"promotionapiparams %@",userUpdate);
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
                                    
                                    UIAlertController *alert = [UIAlertController alertControllerWithTitle:[delegate.languageDict objectForKey:@"success"] message:[delegate.languageDict objectForKey:@"your_promotion_was_activated_successfully"] preferredStyle:UIAlertControllerStyleAlert];
                                    
                                    UIAlertAction *ok = [UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action){
                                        [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                                        [UrgentTableview reloadData];
                                        [AdvertisementTableview reloadData];
                                        [backBtn setEnabled:YES];
                                        delegate.fromAddproduct = @"NO";
                                        delegate.redirectViewListing = true;      [self.navigationController popToRootViewControllerAnimated:YES];                                                                     }];
                                    [alert addAction:ok];
                                    [self presentViewController: alert animated: YES completion: nil];

                                    
                                    
                                    
                                   
                                });
                                
                            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                                [HSUtility adminDisable];
                                [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                            }else{
                                [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                            }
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
    
//    [self.navigationController popViewControllerAnimated:YES];

    
    [self performSelectorOnMainThread:@selector(payumoney) withObject:nil waitUntilDone:YES];

    

//    Txnid = [[responseDictionary objectForKey:@"payuResponse"] objectForKey:@"txnid"];
}

/// This function is called when we get failure while processing the payment
/// @param response failure response
- (void)onPaymentFailureWithResponse:(id _Nullable)response {
    NSLog(@"Res %@",response);
    dispatch_async(dispatch_get_main_queue(), ^{
        
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"] message:[delegate.languageDict objectForKey:@"payment_failed"] preferredStyle:UIAlertControllerStyleAlert];
        
        UIAlertAction *ok = [UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action){
            [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                             }];
        [alert addAction:ok];
        [self presentViewController: alert animated: YES completion: nil];

        });
    [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
}
//- (void)customiseUIWithPrimaryColor:(UIColor * _Nonnull)primaryColor secondaryColor:(UIColor * _Nonnull)secondaryColor {
//
//    primaryColor = [UIColor redColor];
//    secondaryColor = [UIColor redColor];
//}
/// This function is called when the user cancel’s the transaction
/// @param isTxnInitiated tells whether payment cancelled after reaching bankPage
- (void)onPaymentCancelWithIsTxnInitiated:(BOOL)isTxnInitiated {
//    [Utils presentAlertOn:self title:@"Cancel" message:[NSString stringWithFormat:@"%d",isTxnInitiated]];
    
    dispatch_async(dispatch_get_main_queue(), ^{
        
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"] message:[delegate.languageDict objectForKey:@"payment_cancell"] preferredStyle:UIAlertControllerStyleAlert];
        
        UIAlertAction *ok = [UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action){
            [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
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

/// Use this function to provide hashes
/// @param param NSDictionary that contains key as HashConstant.hashName & HashConstant.hashString
/// @param onCompletion Once you fetch the hash from server, pass that hash with key as param[HashConstant.hashName]
- (void)generateHashFor:(NSDictionary<NSString *,NSString *> * _Nonnull)param onCompletion:(void (^ _Nonnull)(NSDictionary<NSString *,NSString *> * _Nonnull))onCompletion {
    //Done by sathish
    /*
    NSString *key = [param objectForKey:HashConstant.hashString];
    NSArray *listItems = [key componentsSeparatedByString:@"|"];
    NSString *merchantid = [listItems objectAtIndex:0];
    
    NSTimeInterval milisecondedDate = ([[NSDate date] timeIntervalSince1970] * 1000);
    
    NSString *Time = [NSString stringWithFormat:@"%.f",milisecondedDate];

    transactionID = [NSString stringWithFormat:@"fskpayutxn%@",Time];
    
     amount = [NSString stringWithFormat:@"%@ %.2f",[[promoteArray objectAtIndex:0] objectForKey:@"currency_symbol"],[[[[[promoteArray objectAtIndex:0] objectForKey:@"other_promotions"] objectAtIndex:selectedPlan] objectForKey:@"price"] doubleValue]];
    NSString *commandName = [param objectForKey:HashConstant.hashName];
    NSString *txnID = transactionID;
    NSString *charge = amount;
    NSString *productInfo = @"subscription";
    NSString *firstName = @"Fasak";
    NSString *email = [[NSUserDefaults standardUserDefaults]objectForKey:@"EMAIL"];
    NSString *udf1 = @"udf1";
    NSString *udf2 = [[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"];
    NSString *udf3 = [invoicenumber objectAtIndex:0];
    NSString *udf4 = [state objectAtIndex:0];
    NSString *udf5 = [gst_tin objectAtIndex:0];
    NSString *temp = [NSString stringWithFormat: @"%@|%@|%@|%@|%@|%@|%@|%@|%@|%@|%@||||||",merchantid,txnID,charge,productInfo,firstName,email,udf1,udf2,udf3,udf4,udf5];
    NSString *hashStringWithoutSalt = temp;
     */
     
    NSString *commandName = [param objectForKey:HashConstant.hashName];  //by sathish
    NSString *hashStringWithoutSalt = [param objectForKey:HashConstant.hashString];  //by sathish
    // get hash for "commandName" from server
    // get hash for "hashStringWithoutSalt" from server
    
    
    // After fetching hash set its value in below variable "hashValue"
    if(delegate.payuTestFlag) {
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

/*-(NSString*)getHashForPaymentParams:(PUMTxnParam*)txnParam {
    

    //    NSString *salt = @"3vuPwWyomi";
    NSString *salt = [delegate.adminDict objectForKey:@"payu_merchant_salt"];
    //    salt = @"Je7q3652";
    NSString *hashSequence = [NSString stringWithFormat:@"%@|%@|%@|%@|%@|%@|%@|%@|%@|%@|%@|%@|%@|%@|%@|%@|%@",txnParam.key,txnParam.txnID,txnParam.amount,txnParam.productInfo,txnParam.firstname,txnParam.email,txnParam.udf1,txnParam.udf2,txnParam.udf3,txnParam.udf4,txnParam.udf5,txnParam.udf6,txnParam.udf7,txnParam.udf8,txnParam.udf9,txnParam.udf10,salt];

//    NSString *hashSequence = [NSString stringWithFormat:@"%@|%@|%@|%@|%@|%@|%@",txnParam.key,txnParam.txnID,txnParam.amount,txnParam.productInfo,txnParam.firstname,txnParam.email,salt];

    NSLog(@"HASH: %@",hashSequence);

    NSString *hash = [[[[[self createSHA512:hashSequence] description]stringByReplacingOccurrencesOfString:@"<" withString:@""]stringByReplacingOccurrencesOfString:@">" withString:@""]stringByReplacingOccurrencesOfString:@" " withString:@""];
    
    return hash;
}*/

- (NSString*) createSHA512:(NSString *)source {
    
    const char *cstr = [source cStringUsingEncoding:NSUTF8StringEncoding];
    NSData *data = [NSData dataWithBytes:cstr length:source.length];
    uint8_t digest[CC_SHA512_DIGEST_LENGTH];
    CC_SHA512(data.bytes, (CC_LONG)data.length, digest);
    NSMutableString* output = [NSMutableString  stringWithCapacity:CC_SHA512_DIGEST_LENGTH * 2];
    
    for(int i = 0; i < CC_SHA512_DIGEST_LENGTH; i++)
    [output appendFormat:@"%02x", digest[i]];
    
    NSString *hash =  [[[output stringByReplacingOccurrencesOfString:@"<" withString:@""]stringByReplacingOccurrencesOfString:@">" withString:@""]stringByReplacingOccurrencesOfString:@" " withString:@""];
    
    return hash;
}
- (NSString *)getRandomString:(NSInteger)length
{
    NSMutableString *returnString = [NSMutableString stringWithCapacity:length];
    
    NSString *numbers = @"0123456789";
    
    // First number cannot be 0
    [returnString appendFormat:@"%C", [numbers characterAtIndex:(arc4random() % ([numbers length]-1))+1]];
    
    for (int i = 1; i < length; i++) {
        [returnString appendFormat:@"%C", [numbers characterAtIndex:arc4random() % [numbers length]]];
    }
    
    return returnString;
}

#pragma mark - Payment-braintree Button tapped

- (void)promoteBtnTapped:(id)sender
{
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }else{
        NSString * message=@"";
//        NSString * amount=@"";
        if (UrgentTableview.hidden == NO)
        {
            if([promoteArray count]>0){
                message=@"";
                amount = [NSString stringWithFormat:@"%@ %.2f",[[promoteArray objectAtIndex:0] objectForKey:@"currency_symbol"],[[[promoteArray objectAtIndex:0] objectForKey:@"urgent"] doubleValue]];
                NSLog(@"amount: %@",amount);
            }else{
                message=@"Please try after some minute!";
            }
        }
        else
        {
            if (selectedPlan < 0) {
                message=@"Please select the Promotion, you like to pay for";
            }else{
                amount = [NSString stringWithFormat:@"%@ %.2f",[[promoteArray objectAtIndex:0] objectForKey:@"currency_symbol"],[[[[[promoteArray objectAtIndex:0] objectForKey:@"other_promotions"] objectAtIndex:selectedPlan] objectForKey:@"price"] doubleValue]];
            }
        }
        if(![message isEqualToString: @""]){
            
            
            UIAlertController * alert = [UIAlertController
                                         alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                         message:message
                                         preferredStyle:UIAlertControllerStyleAlert];
            
            
            
            UIAlertAction* noButton = [UIAlertAction
                                       actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                       style:UIAlertActionStyleDefault
                                       handler:^(UIAlertAction * action) {
                //Handle no, thanks button
            }];
            
            [alert addAction:noButton];
            
            [self presentViewController:alert animated:YES completion:nil];
            
            
        }else
            
        {
            if(paymentFlag){
                
            }else{
                [self stopLoading];
                
                [backBtn setEnabled:YES];
                // Create a BTDropInViewController
                NSLog(@"%@",self.braintreeClient);
//                BTDropInRequest *request = [[BTDropInRequest alloc] init];
//                BTDropInController *dropIn = [[BTDropInController alloc] initWithAuthorization:self.braintreeClient request:request handler:^(BTDropInController * _Nonnull controller, BTDropInResult * _Nullable result, NSError * _Nullable error)
//                                              {
//                    
//                    
//                    if (error != nil) {
//                        [self stopLoading];
//                        [backBtn setEnabled:YES];
//                    }
//                    else if (result.canceled)
//                    {
//                        
//                        [self stopLoading];
//                        [backBtn setEnabled:YES];[self.tabBarController.tabBar setHidden:YES];
//                        [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
//                        [self.navigationController setNavigationBarHidden:NO];
//                        [self dismissViewControllerAnimated:YES completion:nil];
//                    } else
//                    {
//                        
//                        paymentFlag = YES;
//                        [self dismissViewControllerAnimated:YES completion:nil];
//                        [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
//                        [self postNonceToServer:result.paymentMethod.nonce];
//                        // request.applePayDisabled = NO;
//                        // Use the BTDropInResult properties to update your UI
//                        // result.paymentOptionType
//                        // result.paymentMethod
//                        // result.paymentIcon
//                        // result.paymentDescription
//                    }
//                }];
//                [self presentViewController:dropIn animated:YES completion:nil];
                
                
                
                //            UINavigationController * vc = [delegate.tabViewControllerObj.tabBarController.viewControllers objectAtIndex:delegate.tabID];
                //                vc.navigationItem.leftBarButtonItem.tintColor = [UIColor whiteColor];
                //
                //
                //            [vc pushViewController:dropIn animated:YES];
                
            }
        }
    }
}

#pragma mark payment Cancel

- (void)userDidCancelPayment
{
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [self.navigationController setNavigationBarHidden:NO];
    [self.navigationController popViewControllerAnimated:YES];
    [self stopLoading];
    [backBtn setEnabled:YES];
}

//- (void)dropInViewControllerDidCancel:(__unused BTDropInViewController *)viewController {
//    [delegate.tabViewControllerObj.tabBarController dismissViewControllerAnimated:YES completion:nil];
//}
//
//#pragma mark payment Success
//
//- (void)dropInViewController:(BTDropInViewController *)viewController
//  didSucceedWithTokenization:(BTPaymentMethodNonce *)paymentMethodNonce {
//    // Send payment method nonce to your server for processing
//    paymentFlag = YES;
//    [self.navigationController popViewControllerAnimated:YES];
//    [self postNonceToServer:paymentMethodNonce.nonce];
//    //[self dismissViewControllerAnimated:YES completion:nil];
//
//}

- (void)postNonceToServer:(NSString *)paymentMethodNonce {
    
    
    
    {
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@processingPayment",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate ;
        NSString *currenctData = [[promoteArray objectAtIndex:0] objectForKey:@"currency_code"];
        NSString *curreny_str = [currenctData stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
        if (UrgentTableview.hidden == NO)
        {
            userUpdate = [NSString stringWithFormat:@"%@&user_id=%@&item_id=%@&promotion_id=0&currency_code=%@&pay_nonce=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[productDetailArray objectAtIndex:0],curreny_str,paymentMethodNonce];
        }
        else
        {
            
            userUpdate = [NSString stringWithFormat:@"%@&user_id=%@&item_id=%@&promotion_id=%@&currency_code=%@&pay_nonce=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[productDetailArray objectAtIndex:0],[[[[promoteArray objectAtIndex:0] objectForKey:@"other_promotions"] objectAtIndex:selectedPlan] objectForKey:@"id"],curreny_str,paymentMethodNonce];
            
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
                if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                {
                    dispatch_async(dispatch_get_main_queue(), ^{
                        UIAlertController * alert = [UIAlertController
                                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"success"]
                                                     message:[delegate.languageDict objectForKey:@"your_promotion_was_activated_successfully"]
                                                     preferredStyle:UIAlertControllerStyleAlert];
                                                    UIAlertAction* noButton = [UIAlertAction
                                                   actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                   style:UIAlertActionStyleDefault
                                                    handler:^(UIAlertAction * action) {
                            //Handle no, thanks button
                            [delegate.userIDArray removeAllObjects];
                            [delegate.userIDArray addObject:[[NSUserDefaults standardUserDefaults] objectForKey:@"USERID"]];
                            ProfileDetailPage * newProfilePageObj;
//                            newProfilePageObj.viewtypess = @"multilive";
                            newProfilePageObj = [[ProfileDetailPage alloc]initWithNibName:@"ProfileDetailPage" bundle:nil];
                            [newProfilePageObj loadingUserDetails:[[NSUserDefaults standardUserDefaults] objectForKey:@"USERID"]];
                            [self.navigationController pushViewController:newProfilePageObj animated:NO];
                            delegate.PromotionSuccessFlag = YES;
                            [newProfilePageObj release];
                        }];
                        
                        [alert addAction:noButton];
                        
                        [self presentViewController:alert animated:YES completion:nil];
                        
                        [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                        [UrgentTableview reloadData];
                        [AdvertisementTableview reloadData];
                        [backBtn setEnabled:YES];
                    });
                    
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                    [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                }else{
                    [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                }
            }
        }];
        [dataTask resume];
    }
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

-(void)razorpromotionapicall{
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@razorpromotion",restSiteURL];
    NSLog(@"Razorapi=> %@", urlString);
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate ;
    NSString *currenctData = [[promoteArray objectAtIndex:0] objectForKey:@"currency_code"];
    NSString *curreny_str = [currenctData stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
    if ([adurgentcheck  isEqual: @"other_promotions"])  {
        promotionid =   [[[[promoteArray objectAtIndex:0] objectForKey:@"other_promotions"] objectAtIndex:selectedPlan] objectForKey:@"id"];
    }else{
        promotionid = @"0";
    }
   
    userUpdate = [NSString stringWithFormat:@"%@&user_id=%@&item_id=%@&currency=%@&type=%@&amount=%@&promotion_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[productDetailArray objectAtIndex:0],curreny_str,@"promotion",dummyone,promotionid];
     NSLog(@"Razorapiparams=> %@", userUpdate);
    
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
            NSLog(@"Razorapiresponse=> %@", responseDictionary);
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
    if ([adurgentcheck  isEqual: @"other_promotions"])  {
        promotionid =   [[[[promoteArray objectAtIndex:0] objectForKey:@"other_promotions"] objectAtIndex:selectedPlan] objectForKey:@"id"];
    }else{
        promotionid = @"0";
    }
    userUpdate = [NSString stringWithFormat:@"%@&user_id=%@&item_id=%@&payment_signature=%@&order_id=%@&payment_id=%@&type=%@&promotion_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[productDetailArray objectAtIndex:0],razorpay_signature,razorpay_order_id,razorpay_payment_id,@"promotion",promotionid];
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
                [self stopLoading];
                dispatch_async(dispatch_get_main_queue(), ^{
                    
                    UIAlertController *alert = [UIAlertController alertControllerWithTitle:[delegate.languageDict objectForKey:@"success"] message:[delegate.languageDict objectForKey:@"your_promotion_was_activated_successfully"] preferredStyle:UIAlertControllerStyleAlert];
                    
                    UIAlertAction *ok = [UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action){
                        [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                        [UrgentTableview reloadData];
                        [AdvertisementTableview reloadData];
                        [backBtn setEnabled:YES];
                        delegate.fromAddproduct = @"NO";
                        delegate.redirectViewListing = true;      [self.navigationController popToRootViewControllerAnimated:YES];                                                                     }];
                    [alert addAction:ok];
                    [self presentViewController: alert animated: YES completion: nil];

                    
                    
                    
                   
                });
                
            }else{
                dispatch_async(dispatch_get_main_queue(), ^{
                    NSString*msg = @"Payment Failed";
                    UIAlertController *alert = [UIAlertController alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"] message:msg preferredStyle:UIAlertControllerStyleAlert];
                    UIAlertAction *okay = [UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"ok"] style:UIAlertActionStyleDefault handler:nil];
                    [alert addAction:okay];
                    [self presentViewController:alert animated:true completion:nil];
                    /*
                    UIAlertView *alert = [[UIAlertView alloc] initWithTitle:[delegate.languageDict objectForKey:@"alert"] message:msg
                                                                   delegate:self
                                                          cancelButtonTitle:[delegate.languageDict objectForKey:@"ok"]
                                                          otherButtonTitles:nil];
                    alert.tag = 100;
                    [alert show];
                    */
                    [self stopLoading];
                });
            }
        }
    }];
    [dataTask resume];

}






#pragma mark - Load client token for braintree

-(void)loadingClientToken
{
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@braintreeClientToken",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *foo = [[promoteArray objectAtIndex:0] objectForKey:@"currency_code"];
    NSString *trimmed = [foo stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&currency_code=%@",restAuth,trimmed];
    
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
                    self.braintreeClient = [responseDictionary objectForKey:@"token"];
                    [promoteBtn addTarget:self action:@selector(promoteBtnTapped:) forControlEvents:UIControlEventTouchUpInside];
                });
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                [HSUtility adminDisable];
            }
        }
    }];
    [dataTask resume];
}

#pragma mark - Load Promotion payment amount Details

-(void)loadingUserAddedData
{
    //[backBtn setEnabled:NO];
    
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@getpromotion",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate =[NSString stringWithFormat:@"%@",restAuth];
    NSLog(@"proUTH=> %@", userUpdate);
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
            NSLog(@"promotionarra=> %@", response);
            NSError *parseError = nil;
            NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                dispatch_async(dispatch_get_main_queue(), ^{
                    promoteArray = [[NSMutableArray alloc] init];
                    [promoteArray addObject:[responseDictionary objectForKey:@"result"]];
                    NSLog(@"promotionarra=> %@", responseDictionary);
                    [self loadingClientToken];
                    
                    if([promoteArray count]>0){
                        [PromoteView setHidden:NO];
                        [UrgentTableview reloadData];
                    }else{
                        [PromoteView setHidden:YES];
                    }
                });
                [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                [HSUtility adminDisable];
            }
        }
    }];
    [dataTask resume];
    [self stopLoading];
}

#pragma mark - TableViewDataSource
-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    //urgenst sale tag 100
    //    if(tableView.tag==100){
    //        return 3;
    //    }else{
    //        return 4;
    //    }
    
    // return 1;
    return 9;
}


-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    //  if(tableView.tag==100){
    if(indexPath.section==0){
        
        return 50;
    }
    
    else if(indexPath.section==1)
    {
        NSString *Head = [delegate.languageDict objectForKey:@"promote_tag_features"];
        
        NSString *text = [NSString stringWithFormat:@"%@",Head];
        
        CGRect textRect = [text boundingRectWithSize: CGSizeMake( delegate.windowWidth-40, MAXFLOAT) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:[UIFont fontWithName:appFontRegular size:18]} context:nil];
        return textRect.size.height+50;
        
        // return 80;
    }
    
    else if(indexPath.section==2)
    {
        
        NSString * text=@"";
        CGRect textRect;
        if(indexPath.row==0)
        {
            
            //                 NSString *Description = [delegate.languageDict objectForKey:@"premium_ads_highlighted"];
            //
            //                 NSString *Price = @"";
            //
            //                 NSString *text = [NSString stringWithFormat:@"%@%@",Description,Price];
            //
            //                 CGRect textRect = [text boundingRectWithSize: CGSizeMake( delegate.windowWidth-40, MAXFLOAT) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:[UIFont fontWithName:appFontRegular size:14]} context:nil];
            //                 return textRect.size.height+50;
            return 0;;
        }
        else{
            
            textRect = [text boundingRectWithSize: CGSizeMake(delegate.windowWidth-60, MAXFLOAT) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:[UIFont fontWithName:appFontRegular size:14]} context:nil];
            
            if(indexPath.row==1){
                text =[delegate.languageDict objectForKey:@"promote_feature_list1"];
            }else if(indexPath.row==2){
                text =[delegate.languageDict objectForKey:@"promote_feature_list2"];
            }else if(indexPath.row==3){
                text =[delegate.languageDict objectForKey:@"promote_feature_list3"];
            }else if(indexPath.row==4){
                text =[delegate.languageDict objectForKey:@"promote_feature_list4"];
            }
        }
        
        return textRect.size.height+20;
        
    }
    
    else if(indexPath.section==3 || indexPath.section==7)
    {
        //premium image section
        return 320;
    }
    
    else if(indexPath.section==4){
        
        //Cost and validity of Adpremium
        if(indexPath.row==0)
        {
            return 111;
        }else{
            
            return 71;
        }
        
    }
    else if(indexPath.section==5)   // Header of urgent sale
    {
        return 80;
        
    }
    else if(indexPath.section==6){
        
        return 110;   //urgent sale 1plan
    }
    else if(indexPath.section==8){
        
        NSString * text=@"";
        CGRect textRect;
        if(indexPath.row==0)
        {
            
            NSString *Head = [delegate.languageDict objectForKey:@"urgent_tag_features"];
            
            NSString *text = [NSString stringWithFormat:@"%@",Head];
            
            CGRect textRect = [text boundingRectWithSize: CGSizeMake( delegate.windowWidth-40, MAXFLOAT) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:[UIFont fontWithName:appFontRegular size:18]} context:nil];
            return textRect.size.height+50;
            
        }
        else{
            
            textRect = [text boundingRectWithSize: CGSizeMake(delegate.windowWidth-60, MAXFLOAT) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:[UIFont fontWithName:appFontRegular size:14]} context:nil];
            
            if(indexPath.row==1){
                text =[delegate.languageDict objectForKey:@"promote_feature_list1"];
            }else if(indexPath.row==2){
                text =[delegate.languageDict objectForKey:@"promote_feature_list2"];
            }else if(indexPath.row==3){
                text =[delegate.languageDict objectForKey:@"promote_feature_list3"];
            }else if(indexPath.row==4){
                text =[delegate.languageDict objectForKey:@"promote_feature_list4"];
            }
        }
        
        return textRect.size.height+20;
        
    }
    else{
        return 260;
    }
    
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    
    
    if(section==0 )
    {
        return 1;
    }
    else if(section==1)
    {
        return 1;
    }
    else if(section==2)
    {
        return 5;   //content of ads plan
    }
    else if(section==3 || section==5)
    {
        return 1;
    }
    else if(section==6)
    {
        if([promoteArray count]!=0){
        return 1;
        }else{
            return 0;
        }//urgent sale 1plan
    }
    else if(section==7)
    {
        return 1;
    }
    else if(section==8)
    {
        if(is_iPhoneX)
        {
            return 7;
        }
        else{
            return 6;
        }//content of urgent sale
    }
    else{
        return [[[promoteArray objectAtIndex:0] objectForKey:@"other_promotions"] count]; //for section==4 premium plans
    }
    //    if(tableView.tag==100){
    //        if([promoteArray count]>0){
    //            if(section==1){
    //                return 5;
    //            }else{
    //                return 1;
    //            }
    //
    //        }else{
    //            return 0;
    //        }
    //    }else{
    //        if(section==0 || section ==3){
    //            return 1;
    //        }if(section==2){
    //            return 5;
    //        }else{
    //            return [[[promoteArray objectAtIndex:0] objectForKey:@"other_promotions"] count];
    //        }
    //    }
    return 30;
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
    [cell setSelectionStyle:UITableViewCellSelectionStyleNone];
    [cell setBackgroundColor:clearcolor];
    
    
    [[cell.contentView subviews] makeObjectsPerformSelector:@selector(removeFromSuperview)];
    
    UIView * contentView = [[[UIView alloc] init] autorelease];
    [contentView setBackgroundColor:clearcolor];
    
    UIView * urgentView = [[[UIView alloc] init] autorelease];
    [urgentView setBackgroundColor:clearcolor];
    
    
    if(indexPath.section==0)
    {
        [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, 50)];
        
        UIView *headerAds = [[[UIView alloc]init]autorelease];
        [headerAds setFrame:CGRectMake(0, 0, delegate.windowWidth, 50)];
        [headerAds setBackgroundColor:loginColor];
        //[MainView addSubview:headerAds];
        
        UILabel *headerAdstxt = [[[UILabel alloc]init]autorelease];
        [headerAdstxt setFrame:CGRectMake(10, 0, delegate.windowWidth-20, 50)];
        [headerAdstxt setText:@"Choose premium Ads Plans"];
        [headerAdstxt setTextAlignment:NSTextAlignmentCenter];
        [headerAdstxt setTextColor:AppThemeColor];
        [headerAdstxt setFont:[UIFont fontWithName:appFontBold size:20]];
        [headerAds addSubview:headerAdstxt];
        [contentView addSubview:headerAds];
        
    }
    
    else if(indexPath.section==1){
        
        [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, 90)];
        
        UILabel * promotetagLbl = [[[UILabel alloc] init] autorelease];
        [promotetagLbl setBackgroundColor:clearcolor];
        promotetagLbl.numberOfLines=0;
        promotetagLbl.lineBreakMode=NSLineBreakByWordWrapping;
        [promotetagLbl setTextAlignment:NSTextAlignmentCenter];
        [promotetagLbl setTextColor:JoysaleColor];
        [promotetagLbl setFont:[UIFont fontWithName:appFontBold size:20]];
        CGRect textRect = [[delegate.languageDict objectForKey:@"promote_tag_features"] boundingRectWithSize: CGSizeMake(delegate.windowWidth-50, MAXFLOAT) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:[UIFont fontWithName:appFontBold size:18]} context:nil];
        [promotetagLbl setFrame:CGRectMake(30, 20, delegate.windowWidth-50, textRect.size.height)];
        
        [promotetagLbl setText:[delegate.languageDict objectForKey:@"promote_tag_features"]];
        
        
        UILabel *tagLine = [[UILabel alloc]init];
        [tagLine setBackgroundColor:JoysaleColor];
        [tagLine setText:@""];
        [tagLine setFrame:CGRectMake(160, promotetagLbl.frame.size.height+promotetagLbl.frame.origin.y+20, delegate.windowWidth-320, 5)];
        
        [urgentView addSubview:tagLine];
        
        [contentView addSubview:promotetagLbl];
        
        
    }else if(indexPath.section==2){
        
        if(indexPath.row==0)
        {
            [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, 0)];
            NSString *Description = [delegate.languageDict objectForKey:@"premium_ads_highlighted"];
            
            NSString *Price = @"";
            
            NSString *text = [NSString stringWithFormat:@"%@%@",Description,Price];
            
            CGRect textRect = [text boundingRectWithSize: CGSizeMake( delegate.windowWidth-60, MAXFLOAT) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:[UIFont fontWithName:appFontRegular size:14]} context:nil];
            
            
            // Define general attributes for the entire text
            NSDictionary *attribs = @{
                NSForegroundColorAttributeName:headercolor,
                NSFontAttributeName: [UIFont fontWithName:appFontRegular size:14]
            };
            NSMutableAttributedString *attributedText = [[NSMutableAttributedString alloc] initWithString:text attributes:attribs];
            
            
            UIFont *boldFont = [UIFont fontWithName:appFontRegular size:14.0];
            NSRange range = [text rangeOfString:Price];
            [attributedText setAttributes:@{NSForegroundColorAttributeName: JoysaleColor,
                                            NSFontAttributeName:boldFont} range:range];
            
            NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
            [paragraphStyle setAlignment:NSTextAlignmentCenter];
            [paragraphStyle setLineSpacing:3.5];
            [attributedText addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, [text length])];
            
            
            UILabel * DescriptionLabel = [[[UILabel alloc] init] autorelease];
            [DescriptionLabel setBackgroundColor:clearcolor];
            DescriptionLabel.numberOfLines=0;
            DescriptionLabel.lineBreakMode=NSLineBreakByWordWrapping;
            [DescriptionLabel setTextAlignment:NSTextAlignmentCenter];
            [DescriptionLabel setTextColor:headercolor];
            [DescriptionLabel setFrame:CGRectMake(30, 0, delegate.windowWidth-60, textRect.size.height+50)];
            //                [contentView addSubview:DescriptionLabel];
            DescriptionLabel.attributedText = attributedText;
        }
        else{
            UIImageView *mobileImgView = [[[UIImageView alloc] init] autorelease];
            [mobileImgView setImage:[UIImage imageNamed:@"tick-red.png"]];
            [mobileImgView setBackgroundColor:clearcolor];
            [mobileImgView setContentMode:UIViewContentModeScaleAspectFit];
            [mobileImgView setFrame:CGRectMake(30, 10, 15, 15)];
            [contentView addSubview:mobileImgView];
            NSString * text=@"";
            if(indexPath.row==1){
                text =[delegate.languageDict objectForKey:@"promote_feature_list1"];
            }else if(indexPath.row==2){
                text =[delegate.languageDict objectForKey:@"promote_feature_list2"];
            }else if(indexPath.row==3){
                text =[delegate.languageDict objectForKey:@"promote_feature_list3"];
            }else if(indexPath.row==4){
                text =[delegate.languageDict objectForKey:@"promote_feature_list4"];
            }
            
            
            CGRect textRect = [text boundingRectWithSize: CGSizeMake(delegate.windowWidth-60, MAXFLOAT) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:[UIFont fontWithName:appFontRegular size:14]} context:nil];
            
            UILabel * DescriptionLabel = [[[UILabel alloc] init] autorelease];
            [DescriptionLabel setBackgroundColor:clearcolor];
            DescriptionLabel.numberOfLines=0;
            DescriptionLabel.lineBreakMode=NSLineBreakByWordWrapping;
            [DescriptionLabel setTextAlignment:NSTextAlignmentCenter];
            [DescriptionLabel setTextColor:headercolor];
            [DescriptionLabel setFrame:CGRectMake(60, 5, delegate.windowWidth-60, textRect.size.height+5)];
            [DescriptionLabel setText:text];
            [DescriptionLabel setFont:[UIFont fontWithName:appFontRegular size:14]];
            [DescriptionLabel setTextAlignment:NSTextAlignmentLeft];
            [contentView addSubview:DescriptionLabel];
        }
        
        
    }
    else if(indexPath.section==3){
        
        [contentView setFrame:CGRectMake(0, 10, delegate.windowWidth, 260)];
        // contentView.layer.masksToBounds=YES;
        
        NSURL *url = [[NSBundle mainBundle] URLForResource:@"ios-premium-ad" withExtension:@"gif"];
        NSData *data = [NSData dataWithContentsOfURL:url];
        
        FLAnimatedImage *image = [FLAnimatedImage animatedImageWithGIFData:data];
        FLAnimatedImageView *imageView = [[FLAnimatedImageView alloc] init];
        imageView.contentMode = UIViewContentModeScaleAspectFit;
        
        dispatch_async(dispatch_get_main_queue(), ^{
            
            imageView.animatedImage = image;
        });
//        [imageView setFrame:CGRectMake(20, 0, delegate.windowWidth-40, 260)];
        [imageView setFrame:CGRectMake(0, 0, delegate.windowWidth,280)];

        [contentView addSubview:imageView];
        
        //            UILabel * productType = [[[UILabel alloc] init] autorelease];
        //            [productType setFont:[UIFont fontWithName:appFontRegular size:12]];
        //            [productType setTextColor:whitecolor];
        //            [productType setTextAlignment:NSTextAlignmentCenter];
        //            productType.layer.cornerRadius=2;
        //            productType.layer.masksToBounds=YES;
        //            productType.numberOfLines=2;
        //            [productType setText:[NSString stringWithFormat:@"\n%@",[delegate.languageDict objectForKey:@"urgent"]]];
        //            [productType setBackgroundColor:redcolor];
        //            [productType setFrame:CGRectMake(mobileImgView.frame.size.width-productType.intrinsicContentSize.width-40, 87, productType.intrinsicContentSize.width+10, 30)];
        //            if([delegate.languageSelected isEqualToString:@"Arabic"]){
        //                [productType setFrame:CGRectMake(50, 87, productType.intrinsicContentSize.width+10, 30)];
        //            }
        //
        //            [contentView addSubview:productType];
        [cell.contentView setBackgroundColor:BackGroundColor];
        [cell.contentView addSubview:contentView];
        
    }
    
    else if(indexPath.section==4)
    {
        
        //        [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, 70)];
        //        [contentView setBackgroundColor:redcolor];
        //
        UIView * selectPlan = [[[UIView alloc] init] autorelease];
        [selectPlan setBackgroundColor:clearcolor];
//        [contentView addSubview:selectPlan];
        
        if(indexPath.row==0){
            UIView * select_Plan = [[[UIView alloc] init] autorelease];
        [select_Plan setFrame:CGRectMake(10, 0, delegate.windowWidth-20, 39)];
        [select_Plan setBackgroundColor:whitecolor];
        [contentView addSubview:select_Plan];
        
        UIView * select_Plans = [[[UIView alloc] init] autorelease];
        [select_Plans setFrame:CGRectMake(10, 40, delegate.windowWidth-20, 70)];
        [select_Plans setBackgroundColor:whitecolor];
        [contentView addSubview:select_Plans];
        }else{
            [selectPlan setBackgroundColor:whitecolor];
        }
        [contentView addSubview:selectPlan];
        
        UILabel * PromotePeriodlbl = [[[UILabel alloc] init] autorelease];
        UILabel * pricelabel = [[[UILabel alloc] init] autorelease];
        UILabel * dayslabel = [[[UILabel alloc] init] autorelease];
        
        
        if(indexPath.row==0){
            
            
            [selectPlan setFrame:CGRectMake(10, 0, delegate.windowWidth-20, 110)];
            [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, 110)];
            [PromotePeriodlbl setFrame:CGRectMake(20,50, delegate.windowWidth-40, 20)];
            [pricelabel setFrame:CGRectMake(20,60, delegate.windowWidth-40, 50)];
            [dayslabel setFrame:CGRectMake(selectPlan.frame.size.width-120,40,100, 70)];
            [contentView setBackgroundColor:clearcolor];
            
            UIImageView * triangleimg = [[[UIImageView alloc] init] autorelease];
            [triangleimg setFrame:CGRectMake((selectPlan.frame.size.width/2)-15, 0, 30, 15)];
            [triangleimg setImage:[UIImage imageNamed:@"triangleflow.png"]];
            [selectPlan addSubview:triangleimg];
            [triangleimg setContentMode:UIViewContentModeScaleAspectFit];
            
            
            UILabel * costLbl = [[[UILabel alloc] init] autorelease];
            [costLbl setText:@"Cost"];
            [costLbl setFont:[UIFont fontWithName:appFontBold size:20]];
            //  [costLbl setTextColor:JoysaleColor];
            [costLbl setTextColor:[UIColor colorWithRed:((float)63 /255.0f) green:((float) 0/255.0f) blue:((float) 255 / 255.0f) alpha:1.0f]];
            
            [costLbl setFrame:CGRectMake(20, 10, delegate.windowWidth-40, 20)];
            [selectPlan addSubview:costLbl];
            //    [ValidLabel setBackgroundColor:AppThemeColor];
            
            UILabel * validityLbl = [[[UILabel alloc] init] autorelease];
            [validityLbl setText:@"Validity"];
            [validityLbl setFont:[UIFont fontWithName:appFontBold size:20]];
            [validityLbl setTextColor:[UIColor colorWithRed:((float)63 /255.0f) green:((float) 0/255.0f) blue:((float) 255 / 255.0f) alpha:1.0f]];;
            [validityLbl setFrame:CGRectMake(selectPlan.frame.size.width-85, 10,100, 20)];
            [selectPlan addSubview:validityLbl];
            UILabel * lineLbl = [[[UILabel alloc]init]autorelease];
            [lineLbl setBackgroundColor:BackGroundColor];
            [lineLbl setFrame:CGRectMake(0,40,(delegate.windowWidth-20),0.3)];
//            [selectPlan addSubview:lineLbl]r;
            
        }
        else{
            
            [selectPlan setFrame:CGRectMake(10, 0, delegate.windowWidth-20, 70)];
            [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, 70)];
            
            [PromotePeriodlbl setFrame:CGRectMake(20, 10, delegate.windowWidth-40, 20)];
            [pricelabel setFrame:CGRectMake(20, 20, delegate.windowWidth-40, 50)];
            [dayslabel setFrame:CGRectMake(selectPlan.frame.size.width-120,0,100, 70)];
            
            [contentView setBackgroundColor:clearcolor];
        }
        
        [PromotePeriodlbl setText:[[[[promoteArray objectAtIndex:0] objectForKey:@"other_promotions"] objectAtIndex:indexPath.row] objectForKey:@"name"]];
        [PromotePeriodlbl setFont:[UIFont fontWithName:appFontRegular size:15]];
        [PromotePeriodlbl setTextColor:headercolor];
        [selectPlan addSubview:PromotePeriodlbl];
        
        
        
        [pricelabel setText:[NSString stringWithFormat:@"%@ %.2f",[[promoteArray objectAtIndex:0] objectForKey:@"currency_symbol"],[[[[[promoteArray objectAtIndex:0] objectForKey:@"other_promotions"] objectAtIndex:indexPath.row] objectForKey:@"price"] doubleValue]]];
        
        
        [pricelabel setFont:[UIFont fontWithName:appFontBold size:20]];
        [pricelabel setTextColor:headercolor];
        [selectPlan addSubview:pricelabel];
        //    [ValidLabel setBackgroundColor:AppThemeColor];
        
        
        [dayslabel setText:[NSString stringWithFormat:@"%@ %@",[[[[promoteArray objectAtIndex:0] objectForKey:@"other_promotions"] objectAtIndex:indexPath.row] objectForKey:@"days"],[delegate.languageDict objectForKey:@"days"]]];
        [dayslabel setFont:[UIFont fontWithName:appFontRegular size:15]];
        [dayslabel setTextColor:filterHeadercolor];
        [dayslabel setTextAlignment:NSTextAlignmentRight];
        [selectPlan addSubview:dayslabel];
        
        
        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [PromotePeriodlbl setTextAlignment:NSTextAlignmentRight];
            [pricelabel setTextAlignment:NSTextAlignmentRight];
            [dayslabel setTextAlignment:NSTextAlignmentLeft];
            [dayslabel setFrame:CGRectMake(15, 0, 80, 70)];
        }
        if(selectedPlan==indexPath.row && planFlag==YES){
            UIView * selectedplan = [[[UIView alloc] init] autorelease];
            if(indexPath.row==0)
            {
                if([delegate.languageSelected isEqualToString:@"Arabic"]){
                    [selectedplan setFrame:CGRectMake(delegate.windowWidth-10, 45, 3, 65)];
                }else{
                    [selectedplan setFrame:CGRectMake(0, 45, 3, 65)];
                }
            }
            else{
                if([delegate.languageSelected isEqualToString:@"Arabic"]){
                    [selectedplan setFrame:CGRectMake(delegate.windowWidth-10, 0, 3, 70)];
                }else{
                    [selectedplan setFrame:CGRectMake(0, 0, 3, 70)];
                }
            }
            [selectedplan setBackgroundColor:JoysaleColor];
            [selectPlan addSubview:selectedplan];
            [pricelabel setTextColor:JoysaleColor];
            
        }
        
    }
    
    else if(indexPath.section==5)
    {
        
        [urgentView setFrame:CGRectMake(0, 20, delegate.windowWidth, 50)];
        
        UIView *headerAds = [[[UIView alloc]init]autorelease];
        [headerAds setFrame:CGRectMake(0, 0, delegate.windowWidth, 50)];
        [headerAds setBackgroundColor:loginColor];
        //[MainView addSubview:headerAds];
        
        UILabel *headerAdstxt = [[[UILabel alloc]init]autorelease];
        [headerAdstxt setFrame:CGRectMake(10, 0, delegate.windowWidth-20, 50)];
        [headerAdstxt setText:@"Choose Urgent sale plan"];
        [headerAdstxt setTextAlignment:NSTextAlignmentCenter];
        [headerAdstxt setTextColor:AppThemeColor];
        [headerAdstxt setFont:[UIFont fontWithName:appFontBold size:20]];
        [headerAds addSubview:headerAdstxt];
        [urgentView addSubview:headerAds];
        
        
    }
    
    else if(indexPath.section==6){
        
        [urgentView setFrame:CGRectMake(0, 10, delegate.windowWidth, 100)];
        
        UIView * selectPlan = [[[UIView alloc] init] autorelease];
        [selectPlan setFrame:CGRectMake(10, 0, delegate.windowWidth-20, 100)];
        [selectPlan setBackgroundColor:clearcolor];
        
        if(indexPath.row==0){
 UIView * select_Plan = [[[UIView alloc] init] autorelease];
        [select_Plan setFrame:CGRectMake(10, 0, delegate.windowWidth-20, 39)];
        [select_Plan setBackgroundColor:whitecolor];
        [urgentView addSubview:select_Plan];
        
        UIView * select_Plans = [[[UIView alloc] init] autorelease];
        [select_Plans setFrame:CGRectMake(10, 40, delegate.windowWidth-20, 60)];
        [select_Plans setBackgroundColor:whitecolor];
        [urgentView addSubview:select_Plans];
        }
        [urgentView addSubview:selectPlan];

        if(indexPath.row==0){
            UIImageView * triangleimg = [[[UIImageView alloc] init] autorelease];
            [triangleimg setFrame:CGRectMake((selectPlan.frame.size.width/2)-15, 0, 30, 15)];
            [triangleimg setImage:[UIImage imageNamed:@"triangleflow.png"]];
            [selectPlan addSubview:triangleimg];
            [triangleimg setContentMode:UIViewContentModeScaleAspectFit];
        }
        
        UILabel * costLbl = [[[UILabel alloc] init] autorelease];
        [costLbl setText:@"Cost"];
        [costLbl setFont:[UIFont fontWithName:appFontBold size:20]];
        [costLbl setTextColor:[UIColor colorWithRed:((float)63 /255.0f) green:((float) 0/255.0f) blue:((float) 255 / 255.0f) alpha:1.0f]];
        [costLbl setFrame:CGRectMake(20, 10, delegate.windowWidth-40, 20)];
        [selectPlan addSubview:costLbl];
        //    [ValidLabel setBackgroundColor:AppThemeColor];
        
        UILabel * validityLbl = [[[UILabel alloc] init] autorelease];
        [validityLbl setText:@"Validity"];
        [validityLbl setFont:[UIFont fontWithName:appFontBold size:20]];
        [validityLbl setTextColor:[UIColor colorWithRed:((float)63 /255.0f) green:((float) 0/255.0f) blue:((float) 255 / 255.0f) alpha:1.0f]];
        [validityLbl setFrame:CGRectMake(selectPlan.frame.size.width-85, 10,100, 20)];
        [selectPlan addSubview:validityLbl];
        
        UILabel * lineLbl = [[[UILabel alloc]init]autorelease];
        [lineLbl setBackgroundColor:[UIColor colorWithRed:244/255.0f green:244/255.0f blue:244/255.0f alpha:1.0f]];
        [lineLbl setFrame:CGRectMake(0,35,(delegate.windowWidth-20),0.3)];
//        [selectPlan addSubview:lineLbl];
        
        UILabel * pricelabel = [[[UILabel alloc] init] autorelease];
        [pricelabel setText:[NSString stringWithFormat:@"%@ %.2f",[[promoteArray objectAtIndex:0] objectForKey:@"currency_symbol"],[[[promoteArray objectAtIndex:0] objectForKey:@"urgent"] doubleValue]]];
        [pricelabel setFont:[UIFont fontWithName:appFontBold size:20]];
        [pricelabel setTextColor:headercolor];
        [pricelabel setFrame:CGRectMake(20, 40, delegate.windowWidth-40, 50)];
        [selectPlan addSubview:pricelabel];
        //    [ValidLabel setBackgroundColor:AppThemeColor];
        
        UILabel * dayslabel = [[[UILabel alloc] init] autorelease];
        [dayslabel setText:@"30 Days"];
        [dayslabel setFont:[UIFont fontWithName:appFontRegular size:15]];
        [dayslabel setTextColor:filterHeadercolor];
        [dayslabel setTextAlignment:NSTextAlignmentRight];
        [dayslabel setFrame:CGRectMake(selectPlan.frame.size.width-120, 30,100, 70)];
        [selectPlan addSubview:dayslabel];
        
        
        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            // [PromotePeriodlbl setTextAlignment:NSTextAlignmentRight];
            [pricelabel setTextAlignment:NSTextAlignmentRight];
            [dayslabel setTextAlignment:NSTextAlignmentLeft];
            [dayslabel setFrame:CGRectMake(15, 0, 80, 70)];
        }
        
        if(selectedPlan==indexPath.row && planFlag == NO){
            UIView * selectedplan = [[[UIView alloc] init] autorelease];
            if([delegate.languageSelected isEqualToString:@"Arabic"]){
                [selectedplan setFrame:CGRectMake(delegate.windowWidth-10, 40, 3, 60)];
            }else{
                [selectedplan setFrame:CGRectMake(0, 40, 3, 60)];
            }
            [selectedplan setBackgroundColor:JoysaleColor];
            [selectPlan addSubview:selectedplan];
            [pricelabel setTextColor:JoysaleColor];
            
        }
        
    }
    else if(indexPath.section==7){
        
        [contentView setFrame:CGRectMake(0, 40, delegate.windowWidth, 280)];
        // contentView.layer.masksToBounds=YES;
        //
        NSURL *url = [[NSBundle mainBundle] URLForResource:@"ios-urgent-ad" withExtension:@"gif"];
        NSData *data = [NSData dataWithContentsOfURL:url];
        
        FLAnimatedImage *image = [FLAnimatedImage animatedImageWithGIFData:data];
        FLAnimatedImageView *imageView = [[FLAnimatedImageView alloc] init];
        dispatch_async(dispatch_get_main_queue(), ^{
            
            imageView.animatedImage = image;
        });
        imageView.contentMode = UIViewContentModeScaleAspectFit;
        [imageView setFrame:CGRectMake(0, 0, delegate.windowWidth,280)];
        [contentView addSubview:imageView];
        
        
        //            UILabel * productType = [[[UILabel alloc] init] autorelease];
        //            [productType setFont:[UIFont fontWithName:appFontRegular size:12]];
        //            [productType setTextColor:whitecolor];
        //            [productType setTextAlignment:NSTextAlignmentCenter];
        //            productType.layer.cornerRadius=2;
        //            productType.layer.masksToBounds=YES;
        //            productType.numberOfLines=2;
        //            [productType setText:[NSString stringWithFormat:@"\n%@",[delegate.languageDict objectForKey:@"urgent"]]];
        //            [productType setBackgroundColor:redcolor];
        //            [productType setFrame:CGRectMake(mobileImgView.frame.size.width-productType.intrinsicContentSize.width-40, 87, productType.intrinsicContentSize.width+10, 30)];
        //            if([delegate.languageSelected isEqualToString:@"Arabic"]){
        //                [productType setFrame:CGRectMake(50, 87, productType.intrinsicContentSize.width+10, 30)];
        //            }
        //
        //            [contentView addSubview:productType];
        [cell.contentView setBackgroundColor:BackGroundColor];
        [cell.contentView addSubview:contentView];
        
    }
    
    else if(indexPath.section==8)
    {
        if(indexPath.row==0)
        {
            [urgentView setFrame:CGRectMake(0, 20, delegate.windowWidth, 90)];
            //   [urgentView setBackgroundColor:redcolor];
            UILabel * promotetagLbl = [[[UILabel alloc] init] autorelease];
            [promotetagLbl setBackgroundColor:clearcolor];
            promotetagLbl.numberOfLines=0;
            promotetagLbl.lineBreakMode=NSLineBreakByWordWrapping;
            [promotetagLbl setTextAlignment:NSTextAlignmentCenter];
            [promotetagLbl setTextColor:JoysaleColor];
            [promotetagLbl setFont:[UIFont fontWithName:appFontBold size:20]];
            CGRect textRect = [[delegate.languageDict objectForKey:@"urgent_tag_features"] boundingRectWithSize: CGSizeMake(delegate.windowWidth-50, MAXFLOAT) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:[UIFont fontWithName:appFontBold size:18]} context:nil];
            [promotetagLbl setFrame:CGRectMake(30, 20, delegate.windowWidth-50, textRect.size.height)];
            
            [promotetagLbl setText:[delegate.languageDict objectForKey:@"urgent_tag_features"]];
            
            
            UILabel *tagLine = [[UILabel alloc]init];
            [tagLine setBackgroundColor:JoysaleColor];
            [tagLine setText:@""];
            [tagLine setFrame:CGRectMake(160, promotetagLbl.frame.size.height+promotetagLbl.frame.origin.y+20, delegate.windowWidth-320, 5)];
            
            [urgentView addSubview:tagLine];
            [urgentView addSubview:promotetagLbl];
        }
        
        else if(indexPath.row==4 || indexPath.row==5 || indexPath.row==6 || indexPath.row==7)
        {
            
        }
        
        else{
            
            [urgentView setFrame:CGRectMake(0, 40, delegate.windowWidth, 90)];
            UIImageView *mobileImgView = [[[UIImageView alloc] init] autorelease];
            [mobileImgView setImage:[UIImage imageNamed:@"tick-red.png"]];
            [mobileImgView setContentMode:UIViewContentModeScaleAspectFit];
            [mobileImgView setFrame:CGRectMake(30, 10, 15, 15)];
            [urgentView addSubview:mobileImgView];
            NSString * text=@"";
            if(indexPath.row==1){
                text =[delegate.languageDict objectForKey:@"urgent_feature_list1"];
            }else if(indexPath.row==2){
                text =[delegate.languageDict objectForKey:@"urgent_feature_list2"];
            }else if(indexPath.row==3){
                text =[delegate.languageDict objectForKey:@"urgent_feature_list3"];
            }
            
            CGRect textRect = [text boundingRectWithSize: CGSizeMake(delegate.windowWidth-60, MAXFLOAT) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:[UIFont fontWithName:appFontRegular size:14]} context:nil];
            
            UILabel * DescriptionLabel = [[[UILabel alloc] init] autorelease];
            [DescriptionLabel setBackgroundColor:clearcolor];
            DescriptionLabel.numberOfLines=0;
            DescriptionLabel.lineBreakMode=NSLineBreakByWordWrapping;
            [DescriptionLabel setTextAlignment:NSTextAlignmentCenter];
            [DescriptionLabel setTextColor:headercolor];
            [DescriptionLabel setFrame:CGRectMake(60, 5, delegate.windowWidth-60, textRect.size.height+5)];
            [DescriptionLabel setText:text];
            [DescriptionLabel setFont:[UIFont fontWithName:appFontRegular size:14]];
            [DescriptionLabel setTextAlignment:NSTextAlignmentLeft];
            [urgentView addSubview:DescriptionLabel];
        }
        
    }
    [cell.contentView setBackgroundColor:BackGroundColor];
    [cell.contentView addSubview:contentView];
    
    [cell.contentView addSubview:urgentView];
    //  [cell.contentView setBackgroundColor:redcolor];
    
    return cell;
}


#pragma mark TableViewDelegate
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    //    if(tableView.tag==101){
    //        if(indexPath.section==1){
    //            selectedPlan=(int)indexPath.row;
    //            [AdvertisementTableview reloadData];
    //        }
    //    }
    
    if(indexPath.section==4)
    {
        planFlag = YES;
        selectedPlan = (int)indexPath.row;
        
        selectAmount = [NSString stringWithFormat:@"%@ %.f",[[promoteArray objectAtIndex:0] objectForKey:@"currency_symbol"],[[[[[promoteArray objectAtIndex:0] objectForKey:@"other_promotions"] objectAtIndex:selectedPlan] objectForKey:@"price"] doubleValue]];
        dummyone = [NSString stringWithFormat:@" %.f",[[[[[promoteArray objectAtIndex:0] objectForKey:@"other_promotions"] objectAtIndex:selectedPlan] objectForKey:@"price"] doubleValue]];
        NSLog(@"Select amountnot=> %@", dummyone);
        adurgentcheck = @"other_promotions";
        [payuBtn setTitle:[NSString stringWithFormat:@"%@  %@",@"Pay", selectAmount] forState:UIControlStateNormal];
        
        [tableView reloadSections:[NSIndexSet indexSetWithIndex:indexPath.section] withRowAnimation:UITableViewRowAnimationNone];
        [tableView reloadSections:[NSIndexSet indexSetWithIndex:6] withRowAnimation:UITableViewRowAnimationNone];
    }
    
    else if(indexPath.section==6){
        
        planFlag = NO;
        selectedPlan = (int)indexPath.row;
        adurgentcheck = @"urgent";
        selectAmount = [NSString stringWithFormat:@"%@ %.f",[[promoteArray objectAtIndex:0] objectForKey:@"currency_symbol"],[[[promoteArray objectAtIndex:0] objectForKey:@"urgent"] doubleValue]];
       
       dummyone =  [NSString stringWithFormat:@"%.f",[[[promoteArray objectAtIndex:0] objectForKey:@"urgent"] doubleValue]];
        
        NSLog(@"Selectdummy=> %@", dummyone);
        
        [payuBtn setTitle:[NSString stringWithFormat:@"%@  %@",@"Pay", selectAmount] forState:UIControlStateNormal];
        
        [tableView reloadSections:[NSIndexSet indexSetWithIndex:indexPath.section] withRowAnimation:UITableViewRowAnimationNone];
        [tableView reloadSections:[NSIndexSet indexSetWithIndex:4] withRowAnimation:UITableViewRowAnimationNone];
        
    }
    
    //  [tableView reloadData];
    
    
}


#pragma mark Button Action reload urgent and adv table

- (IBAction)UrgentBtnTapped:(id)sender {
    [UrgentTableview setHidden:NO];
    [AdvertisementTableview setHidden:YES];
    [UrgentTableview reloadData];
    UrgentBtn.titleLabel.font = [UIFont fontWithName:appFontRegular size:17];
    AdvBtn.titleLabel.font = [UIFont fontWithName:appFontRegular size:17];
    [UrgentBtn setTitleColor:JoysaleColor forState:UIControlStateNormal];
    [AdvBtn setTitleColor:filterHeadercolor forState:UIControlStateNormal];
    [promoteBtn setTitle:[delegate.languageDict objectForKey:@"pay_and_highlight"] forState:UIControlStateNormal];
    [promoteBtn setTitleColor:loginColor forState:UIControlStateNormal];
}

- (IBAction)AdvBtnTapped:(id)sender
{
    [AdvertisementTableview setHidden:NO];
    [UrgentTableview setHidden:YES];
    [AdvertisementTableview reloadData];
    UrgentBtn.titleLabel.font = [UIFont fontWithName:appFontRegular size:17];
    AdvBtn.titleLabel.font = [UIFont fontWithName:appFontRegular size:17];
    [UrgentBtn setTitleColor:filterHeadercolor forState:UIControlStateNormal];
    [AdvBtn setTitleColor:JoysaleColor forState:UIControlStateNormal];
    [promoteBtn setTitle:[delegate.languageDict objectForKey:@"pay_and_promote"] forState:UIControlStateNormal];
    [promoteBtn setTitleColor:headercolor forState:UIControlStateNormal];
}

#pragma  mark - Dealloc and memory Warning

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    //  NSURLCache.sharedURLCache.removeAllCachedResponses;
    NSURLCache.sharedURLCache.diskCapacity = 0;
    NSURLCache.sharedURLCache.memoryCapacity = 0;
}

- (void)dealloc {
    [promoteBtn release];
    [PromoteView release];
    [payuBtn release];
    [super dealloc];
}



- (void)onPaymentSuccess:(NSString *)payment_id andData:(NSDictionary *)response{
    razorpay_signature = response[@"razorpay_signature"];
    NSLog(@"sign123: %@", razorpay_signature);
    razorpay_order_id = response[@"razorpay_order_id"];
    NSLog(@"order123: %@", razorpay_order_id);
    razorpay_payment_id = response[@"razorpay_payment_id"];
    NSLog(@"pay123: %@", razorpay_payment_id);
    [self startLoadig];
    [self razorsuccesscallapi];
  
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










