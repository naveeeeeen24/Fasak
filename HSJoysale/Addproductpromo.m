//  Addproductpromo.m
//  HSJoysale
//   srinivas
//  Created by user on 17/01/20.
//  Copyright © 2020 Hitasoft. All rights reserved.
//
#import "Addproductpromo.h"
#import "ProfileDetailPage.h"
#import "currentplan.h"
//#import <PlugNPlay/PlugNPlay.h>
#import <CommonCrypto/CommonDigest.h>
#import "EditProfile.h"
#import <PayUCheckoutProKit/PayUCheckoutProKit.h>
#import <PayUCheckoutProBaseKit/PayUCheckoutProBaseKit.h>
#import <PayUParamsKit/PayUParamsKit.h>
#import "Utils.h"

#import <Razorpay/Razorpay-Swift.h>
@interface Addproductpromo ()<PayUCheckoutProDelegate>
@end
@interface Addproductpromo () <RazorpayPaymentCompletionProtocolWithData>
{
    //For Brain tree
    NSMutableArray *tokenArray;
    NSString *transactionID;
    NSString * number;
    NSString * email;
}

@end
RazorpayCheckout *razorpayone;
@implementation Addproductpromo
- (void)viewDidLoad
{
    //Initialization

    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    
    paytype = [delegate.adminDict objectForKey:@"payment_type"];
    pay_key =  [delegate.adminDict objectForKey:@"razorpayment_key"];;
    //Appearance
   // [needHide setHidden:YES];
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [self.navigationController setNavigationBarHidden:NO];
    invoicenumber = [[NSMutableArray alloc] init];
    [invoicenumber addObject:@""];
    razorpayone = [RazorpayCheckout initWithKey:pay_key andDelegateWithData:self];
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
    [ButtonView setFrame:CGRectMake(0, 0, delegate.windowWidth, 50)];

    state = [[NSMutableArray alloc] init];
    [state addObject:@""];
    gst_tin = [[NSMutableArray alloc] init];
    [gst_tin addObject:@""];
    [self userProfileBillingAddress];


    UILabel * validityTxt = [[[UILabel alloc]init]autorelease];
    [validityTxt setFrame:CGRectMake(30+[HSUtility adjustablePadding],10,delegate.windowWidth-50,34)];
//    [descriptionll setFrame:CGRectMake(30+[HSUtility adjustablePadding], validityTxt.frame.size.height+10, delegate.windowWidth, 60)];
    descriptionll.numberOfLines = 2;
    if (is_iPhoneX) {
        [AdvertisementTableview setFrame:CGRectMake(10, 270, delegate.windowWidth-20, delegate.windowHeight-270-150)];
    }else{
        [AdvertisementTableview setFrame:CGRectMake(10, 270, delegate.windowWidth-20, delegate.windowHeight-270-100)];
    }
    [AdvertisementTableview setSeparatorStyle:UITableViewCellSeparatorStyleNone];
//    if (is_iPhoneX) {
//        [AdvertisementTableview setFrame:CGRectMake(0, 330, delegate.windowWidth, delegate.windowHeight-320)];
//    }else{
//        [AdvertisementTableview setFrame:CGRectMake(0, 330, delegate.windowWidth-10, delegate.windowHeight-280)];
//    }
   /*     if (is_iPhoneX) {
               [validityTxt setFrame:CGRectMake(0, 50, delegate.windowWidth, delegate.windowHeight-210)];
           }else{
               [validityTxt setFrame:CGRectMake(0, -10, delegate.windowWidth-10, delegate.windowHeight-400)];
           }
    */
    [self.view setBackgroundColor:chatBgColor];
    [validityTxt setTextAlignment:NSTextAlignmentCenter];
    [validityTxt setBackgroundColor:chatBgColor];
   // [validityTxt setTextColor:redcolor];
    [validityTxt setText:@"Subscription Plan Validity 30 Days Only"];
    [validityTxt setFont:[UIFont fontWithName:appFontRegular size:16]];
    [descriptionll setFont:[UIFont fontWithName:appFontRegular size:16]];


    NSMutableAttributedString * text = [[NSMutableAttributedString alloc]initWithAttributedString:validityTxt.attributedText];

    [text addAttribute:NSForegroundColorAttributeName value:[UIColor redColor] range:NSMakeRange(0, 34)];
    [validityTxt setAttributedText:text];
    [self.view addSubview:validityTxt];
    [AdvertisementTableview setBackgroundColor:BackGroundColor];
    [AdvertisementTableview setTag:101];
    //    [AdvertisementTableview setHidden:YES];
    [promoteBtn setTitle:[delegate.languageDict objectForKey:@"pay_and_highlight"] forState:UIControlStateNormal];
    promoteBtn.layer.cornerRadius=2;
//    [promoteBtn addTarget:self action:@selector(payuBtnTapped:) forControlEvents:UIControlEventTouchUpInside];
    promoteBtn.layer.masksToBounds=YES;
    [PromoteView setHidden:YES];
    if (is_iPhoneX) {
        PromoteView.frame = CGRectMake(0, delegate.windowHeight-160, delegate.windowWidth, 80);
        promoteBtn.frame =  CGRectMake(10, 10, delegate.windowWidth-20, 40);

        [MainView addSubview:PromoteView];
    }
    [promoteBtn setBackgroundColor:AppThemeColor];
    [promoteBtn.titleLabel setFont:ButtonFont];

    //Functionalties

    selectedPlan=-1;
    paymentFlag = NO;

    //FunctionCall
    [self loadingIndicator];
    [self barButtonFunction];

    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }else{
      //  [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
        [self loadingUserAddedData];
    }
    [self getinvoicenumber];
    AdvertisementTableview.tableFooterView = [[UIView alloc] initWithFrame:CGRectZero];
    AdvertisementTableview.backgroundColor = UIColor .clearColor;

    if([delegate.userMobileNumber isEqualToString:@""]){
        [self performSelector:@selector(userMobilecheck) withObject:nil afterDelay:1];
    }
    [super viewDidLoad];
}

-(void) viewWillAppear:(BOOL)animated
{
    statusBarView = [UIView new];
    [statusBarView setFrame:CGRectMake(0, -64, delegate.windowWidth, 20)];
    if(is_iPhoneX)
    {
        [statusBarView setFrame:CGRectMake(0, -145, delegate.windowWidth, 44)];

    }
    [statusBarView setBackgroundColor:AppThemeColor];
    [self.view addSubview:statusBarView];
//    [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
    self.navigationController.view.backgroundColor = AppThemeColor;
    if (@available(iOS 13.0, *)) {
        self.navigationController.navigationBar.standardAppearance.backgroundColor = AppThemeColor;
    } else {
        // Fallback on earlier versions
    }
    [self.navigationController.navigationBar setBarTintColor:AppThemeColor];
    [self.navigationController.navigationBar setTranslucent:NO];

}

//modified-AR
- (void)viewDidAppear:(BOOL)animated{
    [[NSNotificationCenter defaultCenter]
            postNotificationName:@"change_tabPage_value"
            object:self];
}

-(void)viewDidDisappear:(BOOL)animated
{
    delegate.postFlag = NO;
}
#pragma mark - Loading Progresswheel Initialize

-(void) loadingIndicator
{
    _multiColorLoader=[[BLMultiColorLoader alloc]init];
    _multiColorLoader.lineWidth = 4.0;
    _multiColorLoader.colorArray = [NSArray arrayWithObjects:AppThemeColor, nil];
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
    [PromotionTitle setText:[delegate.languageDict objectForKey:@"choose_ur_plan"]];
    [PromotionTitle setTextColor:loginColor];
    [PromotionTitle setBackgroundColor:AppThemeColor];
    [PromotionTitle setFont:[UIFont fontWithName:appFontRegular size:20]];
    [PromotionTitle setFrame:CGRectMake(50+[HSUtility adjustablePadding],5,delegate.windowWidth-100,34)];
    [PromotionTitle setTextAlignment:NSTextAlignmentCenter];
    [leftNaviNaviButtonView addSubview:PromotionTitle];

    [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:leftNaviNaviButtonView]autorelease], nil]];
    [leftNaviNaviButtonView release];
}
//-(void) backBtnClicked
//{
//    [self.tabBarController.tabBar setHidden:YES];
//    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
//    [self.navigationController setNavigationBarHidden:YES];
//    if([delegate.fromAddproduct isEqualToString:@"YES"]){
//        delegate.fromAddproduct = @"NO";
//        [self.navigationController popToRootViewControllerAnimated:YES];
//    }else{
////        [self.navigationController popViewControllerAnimated:YES];
//        [self.navigationController popViewControllerAnimated:YES];
//    }
//}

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

#pragma mark - Payment Button tapped
- (void)payuBtnTapped:(id)sender
{






    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }else{
        NSString * message=@"";
//        NSString * amount=@"";


        if (selectedPlan < 0) {
            message=@"Please select the Promotion, you like to pay for";
        }else{
            amount = [NSString stringWithFormat:@"%@ %.2f",[[promoteArray objectAtIndex:0] objectForKey:@"currency_symbol"],[[[[[promoteArray objectAtIndex:0] objectForKey:@"subscriptions"] objectAtIndex:selectedPlan] objectForKey:@"price"] doubleValue]];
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
//                    else if (result.cancelled)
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

-(void)razorsubscriptionapicall{
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@razorsubscription",restSiteURL];
    NSLog(@"razorsubscriptionapi=> %@", urlString);
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate ;
    NSString *currenctData = [[promoteArray objectAtIndex:0] objectForKey:@"currency_code"];
    
    NSString *amt =     [NSString stringWithFormat:@"%.2f",[[[[[promoteArray objectAtIndex:0] objectForKey:@"subscriptions"] objectAtIndex:selectedPlan] objectForKey:@"price"] doubleValue]];
    NSString *curreny_str = [currenctData stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
    userUpdate = [NSString stringWithFormat:@"%@&user_id=%@&currency=%@&type=%@&amount=%@&subscription_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],curreny_str,@"paypostplan",amt,[[[[promoteArray objectAtIndex:0] objectForKey:@"subscriptions"] objectAtIndex:selectedPlan] objectForKey:@"id"]];
     NSLog(@"razorsubscriptionapiparams=> %@", userUpdate);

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
            NSLog(@"razorsubscriptionresponse=> %@", responseDictionary);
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
    
    userUpdate = [NSString stringWithFormat:@"%@&user_id=%@&subscription_id=%@&payment_signature=%@&order_id=%@&payment_id=%@&type=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[[[promoteArray objectAtIndex:0] objectForKey:@"subscriptions"] objectAtIndex:selectedPlan] objectForKey:@"id"],razorpay_signature,razorpay_order_id,razorpay_payment_id,@"paypostplan"];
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
                    NSString * msg;
                    msg = @"Your subscription Added Successfully";
                  
                    [[NSUserDefaults standardUserDefaults]setObject:@"0" forKey:@"remaining_free_post"];
                        //                        UIAlertController *actionSheet = [UIAlertController alertControllerWithTitle:[delegate.languageDict objectForKey:@"success"] message:@"Your subscription Activated Successfully" preferredStyle:UIAlertControllerStyleAlert]; //Sathish
                        UIAlertController *actionSheet = [UIAlertController alertControllerWithTitle:[delegate.languageDict objectForKey:@"success"] message:msg preferredStyle:UIAlertControllerStyleAlert];
                    [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"ok"] style:UIAlertActionStyleCancel handler:^(UIAlertAction *action) {
                        if([delegate.fromAddproduct isEqualToString:@"YES"]){
                            
                            delegate.fromAddproduct = @"NO";
                            [self.navigationController popToRootViewControllerAnimated:YES];
                        }else{
                            [self.navigationController popViewControllerAnimated:YES];

                        }

                    }]];


                    [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                    [AdvertisementTableview reloadData];
                    [backBtn setEnabled:YES];

                    [self.navigationController presentViewController:actionSheet animated:YES completion:nil];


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
    NSString *currenctData = [[promoteArray objectAtIndex:0] objectForKey:@"currency_code"];
    NSString *amt =     [NSString stringWithFormat:@"%.2f",[[[[[promoteArray objectAtIndex:0] objectForKey:@"subscriptions"] objectAtIndex:selectedPlan] objectForKey:@"price"] doubleValue]];
    NSDictionary *options = @{
        @"key": @"",
        @"order_id":  orderid,
        @"customer_id": @"",
        @"prefill": @{
            @"contact": number,
            @"email": email,
        },
        @"image": @"",
        @"amount": amt ,

        @"currency":  currenctData,

    };
    NSLog(@"solai: %@",options);
    [razorpayone open:options];
}

- (void)promoteBtnTapped:(id)sender
{

    NSLog(@"solaipay123%@", paytype );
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

            [self razorsubscriptionapicall];
            [self.view setUserInteractionEnabled:NO];

        }
    }else{

        NSString *billedAddress = @"";
        BOOL validNumber = YES;
        NSLog(@"hello");
        NSLog(@"payu");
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
        //    else if([delegate.delegate_profile_billing_address isEqualToString:@""] || delegate.delegate_profile_billing_address == nil){
        //
        //        UIAlertController * alert = [UIAlertController alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"] message:@"Add Billing Address" preferredStyle:UIAlertControllerStyleAlert];
        //        UIAlertAction* yesButton = [UIAlertAction actionWithTitle:@"Okay" style:UIAlertActionStyleDefault handler:^(UIAlertAction * action) {
        //        }];
        //        [alert addAction:yesButton];
        //        [self presentViewController:alert animated:YES completion:nil];
        //
        //    }
        else if (validNumber){
            NSString * message=@"";
            //        NSString * amount=@"";


            if (selectedPlan < 0) {
                message=@"Please select the Promotion, you like to pay for";
            }else{
                amount = [NSString stringWithFormat:@"%@ %.2f",[[promoteArray objectAtIndex:0] objectForKey:@"currency_symbol"],[[[[[promoteArray objectAtIndex:0] objectForKey:@"subscriptions"] objectAtIndex:selectedPlan] objectForKey:@"price"] doubleValue]];
                NSLog(@"amount: %f",[[[[[promoteArray objectAtIndex:0] objectForKey:@"subscriptions"] objectAtIndex:selectedPlan] objectForKey:@"price"] doubleValue]);
                amount = [NSString stringWithFormat:@"%.2f",[[[[[promoteArray objectAtIndex:0] objectForKey:@"subscriptions"] objectAtIndex:selectedPlan] objectForKey:@"price"] doubleValue]];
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


            }
            else{
                if(paymentFlag){

                }
                else {

                    NSString *str_productInfo = [NSString stringWithFormat:@"Subscription - Address: %@",billedAddress];

                    NSTimeInterval milisecondedDate = ([[NSDate date] timeIntervalSince1970] * 1000);

                    NSString *Time = [NSString stringWithFormat:@"%.f",milisecondedDate];

                    transactionID = [NSString stringWithFormat:@"fskpayutxn%@",Time];

                    PayUPaymentParam *paymentParam;
                    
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
                    
//                    NSString * number;
//                    if ([delegate.userMobileNumber containsString:@"+91"]){
//                        number = [delegate.userMobileNumber stringByReplacingOccurrencesOfString:@"+91" withString:@""];
//                    }else if ([delegate.userMobileNumber containsString:@"91"]){
//                        number = [delegate.userMobileNumber stringByReplacingOccurrencesOfString:@"91" withString:@""];
//                    }else{
//                        number = delegate.userMobileNumber;
//                    }
                    if(delegate.payuTestFlag){

                        paymentParam = [[PayUPaymentParam alloc] initWithKey:[delegate.adminDict objectForKey:@"payu_merchant_key"]
                                                               transactionId:transactionID
                                                                      amount:amount
                                                                 productInfo:str_productInfo
                                                                   firstName:@"Fasak"
                                                                       email:[[NSUserDefaults standardUserDefaults]objectForKey:@"EMAIL"]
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
                                        //                    surl:@"https://www.payumoney.com/mobileapp/payumoney/success.php"
                                        //                    furl:@"https://www.payumoney.com/mobileapp/payumoney/failure.php"
                                                                        surl:[[NSUserDefaults standardUserDefaults]valueForKey:@"ios_surl"]
                                                                        furl:[[NSUserDefaults standardUserDefaults]valueForKey:@"ios_furl"]
                                                                 environment:EnvironmentProduction /*EnvironmentProduction or EnvironmentTest*/

                        ];


                    }
                    paymentParam.additionalParam = [[NSDictionary alloc] initWithObjectsAndKeys:
                                                        @"udf1",PaymentParamConstant.udf1,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],PaymentParamConstant.udf2,[invoicenumber objectAtIndex:0],PaymentParamConstant.udf3,[state objectAtIndex:0],PaymentParamConstant.udf4,[gst_tin objectAtIndex:0],PaymentParamConstant.udf5,nil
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


                }
                /*else{
                 [self stopLoading];
                 //                    [PlugNPlay setButtonColor:AppThemeColor];
                 //                    [PlugNPlay setButtonTextColor:[UIColor blackColor]];
                 //                    [PlugNPlay setTopBarColor:AppThemeColor];
                 //                    [PlugNPlay setTopTitleTextColor:[UIColor blackColor]];
                 [PlugNPlay setMerchantDisplayName:@"    "];


                 PUMTxnParam *parameters = [[PUMTxnParam alloc]init];
                 //                        parameters.merchantid = [delegate.adminDict objectForKey:@"payu_merchantid"];
                 //                        parameters.key = [delegate.adminDict objectForKey:@"payu_merchantKey"];
                 //                                        parameters.merchantid = @"4914106";
                 //                                        parameters.key = @"mdyCKV";
                 parameters.merchantid = [delegate.adminDict objectForKey:@"payu_merchant_id"];
                 parameters.key = [delegate.adminDict objectForKey:@"payu_merchant_key"];
                 //                                        parameters.merchantid = [delegate.adminDict objectForKey:@"payu_merchant_id"];
                 //                                        parameters.key = [delegate.adminDict objectForKey:@"payu_merchant_key"];

                 NSTimeInterval milisecondedDate = ([[NSDate date] timeIntervalSince1970] * 1000);

                 NSString *Time = [NSString stringWithFormat:@"%.f",milisecondedDate];

                 parameters.txnID = [NSString stringWithFormat:@"fsk_payu_txn%@",Time];
                 parameters.email = [[NSUserDefaults standardUserDefaults]objectForKey:@"EMAIL"];
                 parameters.phone = delegate.userMobileNumber;
                 if([delegate.payU_billing_address isEqual: [NSNull null]]){

                 }
                 else if ([delegate.payU_billing_address isEqualToString:@""]) {
                 billedAddress = [NSString stringWithFormat:@"User did not update address"];
                 }else{
                 billedAddress = delegate.payU_billing_address;
                 }
                 NSString *str_productInfo = [NSString stringWithFormat:@"Subscription - Address: %@",billedAddress];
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
                 paymentFlag = YES;

                 [PlugNPlay presentPaymentViewControllerWithTxnParams:parameters onViewController:self withCompletionBlock:^(NSDictionary *paymentResponse, NSError *error, id extraParam)  {

                 if (error) {

                 dispatch_async(dispatch_get_main_queue(), ^{

                 paymentFlag = NO;
                 NSLog(@"Error %@",error.localizedDescription);
                 //                        UIAlertController * alert = [UIAlertController alertControllerWithTitle:@"Transaction Failed" message:error.localizedDescription preferredStyle:UIAlertControllerStyleAlert];
                 //                        UIAlertAction* yesButton = [UIAlertAction actionWithTitle:@"Okay..." style:UIAlertActionStyleDefault handler:^(UIAlertAction * action) {
                 //                        }];
                 //                        [alert addAction:yesButton];
                 //                        [self presentViewController:alert animated:YES completion:nil];

                 [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                 });
                 }
                 else
                 {
                 [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
                 NSLog(@"upgraded successfully");
                 NSLog(@"Payment Response: %@",paymentResponse);
                 NSLog(@"Payment Result: %@",[[paymentResponse objectForKey:@"result"]objectForKey:@"status"]);
                 if ([[[paymentResponse objectForKey:@"result"]objectForKey:@"status"]isEqualToString:@"success"]) {
                 paymentFlag = YES;
                 {
                 NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
                 NSString *urlString = [NSString stringWithFormat:@"%@payusubscription",restSiteURL];
                 NSURL *url = [NSURL URLWithString:urlString];
                 NSString *userUpdate ;
                 NSString *currenctData = [[promoteArray objectAtIndex:0] objectForKey:@"currency_code"];
                 NSString *curreny_str = [currenctData stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];

                 //                                userUpdate = [NSString stringWithFormat:@"%@&user_id=%@&subscription_id=%@&paid_amount=%@&txn_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[[[promoteArray objectAtIndex:0] objectForKey:@"subscriptions"] objectAtIndex:selectedPlan] objectForKey:@"id"],amount,transactionID];

                 userUpdate = [NSString stringWithFormat:@"%@&user_id=%@&subscription_id=%@&paid_amount=%@&txn_id=%@&udf2=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[[[promoteArray objectAtIndex:0] objectForKey:@"subscriptions"] objectAtIndex:selectedPlan] objectForKey:@"id"],amount,transactionID,[invoicenumber objectAtIndex:0]];



                 //                                                        userUpdate = [NSString stringWithFormat:@"%@&user_id=%@&subscription_id=%@&currency_code=%@&pay_nonce=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[[[promoteArray objectAtIndex:0] objectForKey:@"subscriptions"] objectAtIndex:selectedPlan] objectForKey:@"id"],curreny_str,amount];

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

                 UIAlertController *actionSheet = [UIAlertController alertControllerWithTitle:[delegate.languageDict objectForKey:@"success"] message:@"Your subscription Activated Successfully" preferredStyle:UIAlertControllerStyleAlert];
                 [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"ok"] style:UIAlertActionStyleCancel handler:^(UIAlertAction *action) {


                 [self.navigationController popToRootViewControllerAnimated:YES];


                 }]];


                 [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                 [AdvertisementTableview reloadData];
                 [backBtn setEnabled:YES];

                 [self.navigationController presentViewController:actionSheet animated:YES completion:nil];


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
                 }else{
                 [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                 }
                 }
                 }];
                 }*/
            }
        }
        else{
            dispatch_async(dispatch_get_main_queue(), ^{

                UIAlertController *alert = [UIAlertController alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"] message:[delegate.languageDict objectForKey:@"valid_number"] preferredStyle:UIAlertControllerStyleAlert];

                UIAlertAction *ok = [UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action){
                    [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                }];
                [alert addAction:ok];
                [self presentViewController: alert animated: YES completion: nil];

            });
        }
    }
}


/*-(NSString*)getHashForPaymentParams:(PUMTxnParam*)txnParam {
    //    NSString *salt = @"3vuPwWyomi";
    NSString *salt = [delegate.adminDict objectForKey:@"payu_merchant_salt"];
    //    salt = @"Je7q3652";
    NSString *hashSequence = [NSString stringWithFormat:@"%@|%@|%@|%@|%@|%@|%@|%@|%@|%@|%@|%@|%@|%@|%@|%@|%@",txnParam.key,txnParam.txnID,txnParam.amount,txnParam.productInfo,txnParam.firstname,txnParam.email,txnParam.udf1,txnParam.udf2,txnParam.udf3,txnParam.udf4,txnParam.udf5,txnParam.udf6,txnParam.udf7,txnParam.udf8,txnParam.udf9,txnParam.udf10, salt];

    NSString *hash = [[[[[self createSHA512:hashSequence] description]stringByReplacingOccurrencesOfString:@"<" withString:@""]stringByReplacingOccurrencesOfString:@">" withString:@""]stringByReplacingOccurrencesOfString:@" " withString:@""];

    return hash;
}*/

-(void) payumoney {

    [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
                paymentFlag = YES;




        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@payusubscription",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate ;
        NSString *currenctData = [[promoteArray objectAtIndex:0] objectForKey:@"currency_code"];
        NSString *curreny_str = [currenctData stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];

//                                userUpdate = [NSString stringWithFormat:@"%@&user_id=%@&subscription_id=%@&paid_amount=%@&txn_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[[[promoteArray objectAtIndex:0] objectForKey:@"subscriptions"] objectAtIndex:selectedPlan] objectForKey:@"id"],amount,transactionID];

        userUpdate = [NSString stringWithFormat:@"%@&user_id=%@&subscription_id=%@&paid_amount=%@&txn_id=%@&udf2=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[[[promoteArray objectAtIndex:0] objectForKey:@"subscriptions"] objectAtIndex:selectedPlan] objectForKey:@"id"],amount,transactionID,[invoicenumber objectAtIndex:0]];



        //                                                        userUpdate = [NSString stringWithFormat:@"%@&user_id=%@&subscription_id=%@&currency_code=%@&pay_nonce=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[[[promoteArray objectAtIndex:0] objectForKey:@"subscriptions"] objectAtIndex:selectedPlan] objectForKey:@"id"],curreny_str,amount];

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
                        NSString * msg;
                        if(_productpromo){
                            msg = @"Your subscription Balance Added Successfully";
                            _productpromo = NO;
                        }else{
                            msg = @"Your subscription Balance Added Successfully \n\nTo Activate ad Click Mark as Available in next page";
                            _productpromo = NO;
                        }
                        [[NSUserDefaults standardUserDefaults]setObject:@"0" forKey:@"remaining_free_post"];
                            //                        UIAlertController *actionSheet = [UIAlertController alertControllerWithTitle:[delegate.languageDict objectForKey:@"success"] message:@"Your subscription Activated Successfully" preferredStyle:UIAlertControllerStyleAlert]; //Sathish
                            UIAlertController *actionSheet = [UIAlertController alertControllerWithTitle:[delegate.languageDict objectForKey:@"success"] message:msg preferredStyle:UIAlertControllerStyleAlert];
                        [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"ok"] style:UIAlertActionStyleCancel handler:^(UIAlertAction *action) {
                            if([delegate.fromAddproduct isEqualToString:@"YES"]){
                                delegate.fromAddproduct = @"NO";
                                [self.navigationController popToRootViewControllerAnimated:YES];
                            }else{
                                [self.navigationController popViewControllerAnimated:YES];

                            }

                        }]];


                        [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                        [AdvertisementTableview reloadData];
                        [backBtn setEnabled:YES];

                        [self.navigationController presentViewController:actionSheet animated:YES completion:nil];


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


    [self performSelectorOnMainThread:@selector(payumoney) withObject:nil waitUntilDone:YES];



//    Txnid = [[responseDictionary objectForKey:@"payuResponse"] objectForKey:@"txnid"];
}

/// This function is called when we get failure while processing the payment
/// @param response failure response
- (void)onPaymentFailureWithResponse:(id _Nullable)response {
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
- (void)generateHashFor:(NSDictionary<NSString *,NSString *> * _Nonnull)param onCompletion:(void (^ _Nonnull)(NSDictionary<NSString *,NSString *> * _Nonnull))onCompletion {
    //Done by Sathish
    /*
    NSString *key = [param objectForKey:HashConstant.hashString];
    NSArray *listItems = [key componentsSeparatedByString:@"|"];
    NSString *merchantid = [listItems objectAtIndex:0];

    NSTimeInterval milisecondedDate = ([[NSDate date] timeIntervalSince1970] * 1000);

    NSString *Time = [NSString stringWithFormat:@"%.f",milisecondedDate];

    transactionID = [NSString stringWithFormat:@"fskpayutxn%@",Time];

    amount = [NSString stringWithFormat:@"%@ %.2f",[[promoteArray objectAtIndex:0] objectForKey:@"currency_symbol"],[[[[[promoteArray objectAtIndex:0] objectForKey:@"subscriptions"] objectAtIndex:selectedPlan] objectForKey:@"price"] doubleValue]];
    NSLog(@"amount: %f",[[[[[promoteArray objectAtIndex:0] objectForKey:@"subscriptions"] objectAtIndex:selectedPlan] objectForKey:@"price"] doubleValue]);
    amount = [NSString stringWithFormat:@"%.2f",[[[[[promoteArray objectAtIndex:0] objectForKey:@"subscriptions"] objectAtIndex:selectedPlan] objectForKey:@"price"] doubleValue]];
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

    // get hash for "commandName" from server
    // get hash for "hashStringWithoutSalt" from server
    NSString *commandName = [param objectForKey:HashConstant.hashName]; //sathish
    NSString *hashStringWithoutSalt = [param objectForKey:HashConstant.hashString]; //sathish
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


                    [[NSUserDefaults standardUserDefaults] synchronize];

                    [[NSUserDefaults standardUserDefaults]setObject:[[delegate.UserDetailArray objectAtIndex:0]objectForKey:@"mobile_no"] forKey:@"mobile_no"];

                    delegate.userMobileNumber = [[responseDictionary objectForKey:@"result"]objectForKey:@"mobile_no"];
                    if (delegate.userMobileNumber.length >10) {
                        delegate.userMobileNumber = [delegate.userMobileNumber stringByReplacingCharactersInRange:NSMakeRange(0,3) withString:@""];
                    }
                    [[NSUserDefaults standardUserDefaults]setObject:[[delegate.UserDetailArray objectAtIndex:0]objectForKey:@"user_img"] forKey:@"photo"];
                });
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                [HSUtility adminDisable];
            }
        }
    }];
    [dataTask resume];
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
- (void)postNonceToServer:(NSString *)paymentMethodNonce {



    {
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@subscriptionPayment",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate ;
        NSString *currenctData = [[promoteArray objectAtIndex:0] objectForKey:@"currency_code"];
        NSString *curreny_str = [currenctData stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];


        userUpdate = [NSString stringWithFormat:@"%@&user_id=%@&subscription_id=%@&currency_code=%@&pay_nonce=%@&udf2=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[[[promoteArray objectAtIndex:0] objectForKey:@"subscriptions"] objectAtIndex:selectedPlan] objectForKey:@"id"],curreny_str,paymentMethodNonce,[invoicenumber objectAtIndex:0]];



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
    
                            [self.navigationController popToRootViewControllerAnimated:YES];
                            delegate.PromotionSuccessFlag = YES;
                        }];

                        [alert addAction:noButton];

                        [self presentViewController:alert animated:YES completion:nil];

                        [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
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
                    //                    [promoteBtn addTarget:self action:@selector(promoteBtnTapped:) forControlEvents:UIControlEventTouchUpInside];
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
    NSString *urlString = [NSString stringWithFormat:@"%@getsubscription",restSiteURL];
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
        if(data!=nil){
            NSError *parseError = nil;
            NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
            NSLog(@"Subscription response=>%@",responseDictionary);
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                dispatch_async(dispatch_get_main_queue(), ^{
                    promoteArray = [[NSMutableArray alloc] init];
                    [promoteArray addObject:[responseDictionary objectForKey:@"result"]];
                    NSLog(@"promoteArray %@",promoteArray);
                    [AdvertisementTableview reloadData];
                    [self loadingClientToken];
                    if([promoteArray count]>0){
                        [PromoteView setHidden:NO];
                    }else{
                        [PromoteView setHidden:YES];
                    }
                });


                [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];

            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                [HSUtility adminDisable];

                [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
            }
        }
    }];
    [dataTask resume];
    [self stopLoading];
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return [[[promoteArray objectAtIndex:0] objectForKey:@"subscriptions"] count ] ;

}
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{

    static NSString *simpleTableIdentifier = @"SimpleTableItem";

    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:simpleTableIdentifier];

    if (cell == nil) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:simpleTableIdentifier];
    }
    UIView * contentView1 = [[[UIView alloc] init] autorelease];
    [contentView1 setBackgroundColor:whitecolor];
//    [contentView1 setFrame:CGRectMake(0, 0, delegate.windowWidth, 90)];
    [contentView1 setFrame:CGRectMake(0, 0, delegate.windowWidth, 70)];
    //     [self.view bringSubviewToFront:contentView1];

    UIView * selectPlan = [[[UIView alloc] init] autorelease];
    [selectPlan setFrame:CGRectMake(5, 0, delegate.windowWidth-10, 70)];
    [selectPlan setBackgroundColor:whitecolor];
    [contentView1 addSubview:selectPlan];

    UILabel * underLine = [[[UILabel alloc] init] autorelease];
    [underLine setBackgroundColor:chatBgColor];
    [underLine setFrame:CGRectMake(0, contentView1.frame.size.height-3, contentView1.frame.size.width, 4)];
    [contentView1 addSubview:underLine];


//    if(indexPath.row==0){
//        UIImageView * triangleimg = [[[UIImageView alloc] init] autorelease];
//        [triangleimg setFrame:CGRectMake((selectPlan.frame.size.width/2)-15, 0, 30, 15)];
//        [triangleimg setImage:[UIImage imageNamed:@"triangleflow.png"]];
//        [selectPlan addSubview:triangleimg];
//        [triangleimg setContentMode:UIViewContentModeScaleAspectFit];
//    }


    UILabel * PromotePeriodlbl = [[[UILabel alloc] init] autorelease];
    [PromotePeriodlbl setText:[[[[promoteArray objectAtIndex:0] objectForKey:@"subscriptions"] objectAtIndex:indexPath.row] objectForKey:@"name"]];
    [PromotePeriodlbl setFont:[UIFont fontWithName:appFontRegular size:12]];
    [PromotePeriodlbl setTextColor:headercolor];
    [PromotePeriodlbl setFrame:CGRectMake(10, 10, delegate.windowWidth-40, 20)];
    //    [itemLabel setBackgroundColor:redcolor];
    [selectPlan addSubview:PromotePeriodlbl];

    UILabel * pricelabel = [[[UILabel alloc] init] autorelease];
    [pricelabel setText:[NSString stringWithFormat:@"%@ %.2f",[[promoteArray objectAtIndex:0] objectForKey:@"currency_symbol"],[[[[[promoteArray objectAtIndex:0] objectForKey:@"subscriptions"] objectAtIndex:indexPath.row] objectForKey:@"price"] doubleValue]]];
    [pricelabel setFont:[UIFont fontWithName:appFontBold size:18]];
    [pricelabel setTextColor:headercolor];
    [pricelabel setFrame:CGRectMake(10, 20, delegate.windowWidth-40, 50)];
    [selectPlan addSubview:pricelabel];

    //    [ValidLabel setBackgroundColor:AppThemeColor];

    UILabel * dayslabel = [[[UILabel alloc] init] autorelease];
    [dayslabel setText:[NSString stringWithFormat:@"%@ %@",[[[[promoteArray objectAtIndex:0] objectForKey:@"subscriptions"] objectAtIndex:indexPath.row] objectForKey:@"listcount"],[delegate.languageDict objectForKey:@"Adss"]]];
    [dayslabel setFont:[UIFont fontWithName:appFontRegular size:17]];
//    [dayslabel setTextColor:filterHeadercolor];
    [dayslabel setTextColor:headercolor];
    [dayslabel setTextAlignment:NSTextAlignmentRight];
    [dayslabel setFrame:CGRectMake(selectPlan.frame.size.width-140, 0,100, 70)];
    [selectPlan addSubview:dayslabel];


    if([delegate.languageSelected isEqualToString:@"Arabic"]){
        [PromotePeriodlbl setTextAlignment:NSTextAlignmentRight];
        [pricelabel setTextAlignment:NSTextAlignmentRight];
        [dayslabel setTextAlignment:NSTextAlignmentLeft];
        [dayslabel setFrame:CGRectMake(15, 0, 80, 70)];
    }
    if(selectedPlan==indexPath.row){
        UIView * selectedplan = [[[UIView alloc] init] autorelease];
        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [selectedplan setFrame:CGRectMake(delegate.windowWidth-10, 0, 3, 70)];
        }else{
            [selectedplan setFrame:CGRectMake(0, 0, 3, 70)];
        }
        [selectedplan setBackgroundColor:JoysaleColor];
        [selectPlan addSubview:selectedplan];
        [pricelabel setTextColor:JoysaleColor];

    }
    [cell.contentView setBackgroundColor:whitecolor];
    [cell.contentView addSubview:contentView1];

    return cell;
}
-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    return 71;
}
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    selectedPlan=(int)indexPath.row;
    [AdvertisementTableview reloadData];


}
//- (void)dealloc {
//    [descriptionll release];
//    [descriptionll release];
////    [needHide release];
//    [super dealloc];
//}
//modified-AR
- (void)dealloc {
    [descriptionll release];
    [promoteBtn release];
    [super dealloc];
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
    [self stopLoading];
    UIAlertView *alert = [[UIAlertView alloc] initWithTitle:[delegate.languageDict objectForKey:@"alert"] message:str
                                                   delegate:self
                                          cancelButtonTitle:[delegate.languageDict objectForKey:@"ok"]
                                          otherButtonTitles:nil];
    [self stopLoading];
    alert.tag = 100;
    [alert show];
    
}


@end



//sotory bord lbl
