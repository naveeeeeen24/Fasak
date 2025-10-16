//
//  welcomeScreen.m
//  HSJoysale
//
//  Created by HiatsoftMac1 on 19/05/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
/*
 * User login page, if not a user it show. It redirect to login and signup
 */

#import "welcomeScreen.h"
#import "AppDelegate.h"
#import "SignInFrontPage.h"
#import "SignUpPage.h"
#import "HomePage.h"
#import <GoogleSignIn/GoogleSignIn.h>
//#import <FirebaseUI/FirebasePhoneAuthUI.h>
#import <FirebasePhoneAuthUI/FirebasePhoneAuthUI.h>
#import <Twitter/Twitter.h>
#import <Social/Social.h>
#import "HelpDetailPage.h"
#import <Razorpay/Razorpay-Swift.h>
#import <UIKit/UIKit.h>
#import <TrueSDK/TrueSDK.h>

@import VerifyKit;
NSString* const setCurrentIdentifier = @"setCurrentIdentifier";
@interface welcomeScreen ()<FBSDKLoginButtonDelegate>
@end
@interface welcomeScreen ()<VerifyKitObjCDelegate>
@end
@interface welcomeScreen ()<TCTrueSDKDelegate>
@end
@implementation welcomeScreen
@synthesize accountStore;
- (void)viewDidLoad
{
    [super viewDidLoad];
    [TCTrueSDK sharedManager].delegate = self;
    
    // initialize class
    //Class initialization
    //    [FUIAuth defaultAuthUI].delegate = self; // delegate should be retained by you!
    //    FUIPhoneAuth *phoneProvider = [[FUIPhoneAuth alloc] initWithAuthUI:[FUIAuth defaultAuthUI]];
    //    [FUIAuth defaultAuthUI].providers = @[phoneProvider];
    [self.safeView setHidden:YES];
    [facebookBtn setHidden:YES];
    [newFacebookBtn setHidden:YES];
    [googlePlusBtn setHidden:YES];
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];

    NSLog(@"fblog : %@",facebooktypes);
    NSLog(@"phoneloginoption123 : %@",phoneloginoption);
    
    
    delegate.loginFlag= NO;
    userDetailsArray = [[NSMutableArray alloc]initWithCapacity:0];
    facebookArray = [[NSMutableArray alloc]initWithCapacity:0];
    twitter = [[NSMutableArray alloc]initWithCapacity:0];
    [twitter addObject:@""];
    [twitter addObject:@""];
    [twitter addObject:@""];
    [twitter addObject:@""];
    defaultTwitDict = [[NSMutableDictionary alloc]initWithCapacity:0];
    
    
    [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleDefault;
    
    //For google
    [GIDSignInButton class];
    GIDSignIn *gidsignIn = [GIDSignIn sharedInstance];
    //    gidsignIn.shouldFetchBasicProfile = YES;
    //    gidsignIn.delegate = self;
    //    gidsignIn.presentingViewController = self;
    
    //Properties
    [_Mainview setFrame:CGRectMake(0,0,delegate.windowWidth,delegate.windowHeight)];
    
    [skipBtn setTitle:[delegate.languageDict objectForKey:@"skip"] forState:UIControlStateNormal];
    [loginBtn setTitle:[delegate.languageDict objectForKey:@"login"] forState:UIControlStateNormal];
    [signupBtn setTitle:[delegate.languageDict objectForKey:@"signup"] forState:UIControlStateNormal];
    [loginBtn setBackgroundColor:AppThemeColor];
    [signupBtn setBackgroundColor:loginColor];
    [loginBtn setTitleColor:loginColor forState:UIControlStateNormal];
    [signupBtn setTitleColor:AppThemeColor forState:UIControlStateNormal];
    // [loginBtn setTitleColor:whitecolor forState:UIControlStateSelected];
    // [signupBtn setTitleColor:whitecolor forState:UIControlStateSelected];
    
    [skipBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:17]];
    [skipBtn setTitleColor:headercolor forState:UIControlStateNormal];
    
    //    signupBtn.layer.cornerRadius=5;
    //    loginBtn.layer.cornerRadius=5;
    
    [loginBtn.layer setMasksToBounds:YES];
    [signupBtn.layer setMasksToBounds:YES];
    
    [skipBtn setHidden:NO];
    [loginBtn setHidden:NO];
    [signupBtn setHidden:NO];
    [elseLable setHidden:NO];
    [seperator setHidden:NO];
    [self loadingIndicator];
    
    //Appearance
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [self.navigationController setNavigationBarHidden:YES];
    
    [self settingFrame];
    if (@available(iOS 13.0, *)) {
        [self observeAppleSignInState];
        //        [self setupUI];
    }
}

-(void)viewWillAppear:(BOOL)animated{
    [self performSelectorOnMainThread:@selector(checkadmindatasapi) withObject:nil waitUntilDone:YES];
}

//-(void)viewWillAppear:(BOOL)animated{
//    NSLog(delegate.loginFlag?@"loginFlag YES":@"loginFlag NO");
//    if(delegate.loginFlag){
//        [_Mainview removeFromSuperview];
//        [self.view setBackgroundColor:[UIColor clearColor]];
//        delegate.tabID = 0;
//        [self viewWillDisappear:YES];
//        [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleLightContent;
//        [self.view.window.rootViewController dismissViewControllerAnimated:NO completion:nil];
//    }
//}

//-(void)viewWillAppear:(BOOL)animated{
//    [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
//}

-(void)checkadmindatasapi
{
    [self startLoading];
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@admindatas",restSiteURL];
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
        NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error)
    {
        if (data!=nil)
        {

            NSError *parseError = nil;
            NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                dispatch_async(dispatch_get_main_queue(), ^{
                    [self stopLoading];
                        NSLog(@"result:%@",[responseDictionary objectForKey:@"result"]);
                        delegate.adminDict = [[responseDictionary objectForKey:@"result"] mutableCopy];
                    phoneloginoption = [delegate.adminDict objectForKey:@"phoneloginoption"];
                    
                    facebooktypes = [delegate.adminDict objectForKey:@"truecallerlogin"];
                    newFacebooktypes = [delegate.adminDict objectForKey:@"facebooklogin"];
                    googletypes =  [delegate.adminDict objectForKey:@"googlelogin"];;
                    phoneLogin =  [delegate.adminDict objectForKey:@"phoneLogin"];;
                    if ([googletypes  isEqual: @"enable"] ) {
                        [googlePlusBtn setHidden:NO];
                    }else{
                        [googlePlusBtn setHidden:YES];
                    }
                    if ([facebooktypes  isEqual: @"enable"] ){
                        [facebookBtn setHidden:NO];
                    }else{
                        [facebookBtn setHidden:YES];
                    }
                    if ([phoneLogin  isEqual: @"enable"] ) {
                        [phonebtn setHidden:NO];
                    }else{
                        [phonebtn setHidden:YES];
                    }
                    
                    if ([newFacebooktypes  isEqual: @"disable"] ){
                        [newFacebookBtn setHidden:YES];
                    }else{
                        [newFacebookBtn setHidden:NO];
                    }
                    [self settingFrame];
                });
            }
        }
        else
        {
            [self checkadmindatasapi];
        }
        }];
        [dataTask resume];
}

-(void) settingFrame
{
    [skipBtn setHidden:NO];
    [loginBtn setHidden:NO];
    [signupBtn setHidden:NO];
    [elseLable setHidden:NO];
    [seperator setHidden:NO];
    
    float percentage = (delegate.windowHeight*1)/100;
    
    [loginBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:18]];
    [signupBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:18]];
    
    if (is_iPhoneX) {
        skipBtn.frame = CGRectMake(delegate.windowWidth-55, 45, 45, 30);
    }
    descriptionLabel.numberOfLines = 3;
    descriptionLabel.textAlignment = NSTextAlignmentCenter;
    [descriptionLabel setUserInteractionEnabled:YES];
    
    NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
    paragraphStyle.alignment = NSTextAlignmentCenter;
    [paragraphStyle setLineSpacing:3.0];
    [elseLable setText:[delegate.languageDict objectForKey:@"or Continue with email"]];
    [elseLable setFont:[UIFont fontWithName:appFontRegular size:16.0]];
    elseLable.textColor = headercolor;
    
    
    
    
    [logoImageView setFrame:CGRectMake((delegate.windowWidth-200)/2,(percentage*15)+20,200,percentage*25)];
    //    [descriptionLabel  setFrame:CGRectMake(30,logoImageView.frame.size.height+logoImageView.frame.origin.y+(percentage*2)-20,delegate.windowWidth-60,percentage*13)];
    //    [facebookBtn setFrame:CGRectMake(20,percentage*57,delegate.windowWidth-40,40)];
    [facebookBtn setFrame:CGRectMake(20,logoImageView.frame.origin.y+logoImageView.frame.size.height+10,delegate.windowWidth-40,40)];
     [newFacebookBtn setFrame:CGRectMake(20,facebookBtn.frame.size.height+facebookBtn.frame.origin.y+10,delegate.windowWidth-40,40)];
    [googlePlusBtn setFrame:CGRectMake(20,newFacebookBtn.frame.size.height+newFacebookBtn.frame.origin.y+10,delegate.windowWidth-40,40)];
    [phonebtn setFrame:CGRectMake(20, googlePlusBtn.frame.size.height+googlePlusBtn.frame.origin.y+10, delegate.windowWidth-40, 40)];
    [descriptionLabel setFrame:CGRectMake(30, phonebtn.frame.origin.y+phonebtn.frame.size.height+20, delegate.windowWidth-60,  100)];
    
    // Sign In With Apple
    if (@available(iOS 13.0, *)) {
        // Sign In With Apple Button
//        ASAuthorizationAppleIDButton *appleIDButton = [ASAuthorizationAppleIDButton new];
//        [appleIDButton setHidden:NO];
        //    CGPoint origin = CGPointMake(20.0, CGRectGetMidY(self.view.frame));
        //    CGRect frame = appleIDButton.frame;
        //    frame.origin = origin;
        //    appleIDButton.frame = frame;
//        appleIDButton.cornerRadius = 5;
//        [self.view addSubview:appleIDButton];
        if (!self.appleIDButton) {
            self.appleIDButton = [ASAuthorizationAppleIDButton new];
            self.appleIDButton.cornerRadius = 5;
            [self.appleIDButton addTarget:self action:@selector(handleAuthrization:) forControlEvents:UIControlEventTouchUpInside];
            [self.view addSubview:self.appleIDButton];
        }
        self.appleIDButton.hidden = NO;
//        [self.appleIDButton addTarget:self action:@selector(handleAuthrization:) forControlEvents:UIControlEventTouchUpInside];
//        
        if ([facebooktypes  isEqual: @"enable"]&& [googletypes  isEqual: @"disable"] && [newFacebooktypes  isEqual: @"disable"]) {
            [phonebtn setFrame:CGRectMake(20, facebookBtn.frame.size.height+facebookBtn.frame.origin.y+10, delegate.windowWidth-40, 40)];
        }else if ([facebooktypes  isEqual: @"disable"]&& [googletypes  isEqual: @"enable"] && [newFacebooktypes  isEqual: @"disable"]) {
            [googlePlusBtn setFrame:CGRectMake(20,newFacebookBtn.frame.size.height+newFacebookBtn.frame.origin.y+10,delegate.windowWidth-40,40)];
            [phonebtn setFrame:CGRectMake(20, googlePlusBtn.frame.size.height+googlePlusBtn.frame.origin.y+10, delegate.windowWidth-40, 40)];
        }else if ([facebooktypes  isEqual: @"disable"]&& [googletypes  isEqual: @"disable"] && [newFacebooktypes  isEqual: @"enable"]) {
            [newFacebookBtn setFrame:CGRectMake(20,facebookBtn.frame.size.height+facebookBtn.frame.origin.y+10,delegate.windowWidth-40,40)];
            [phonebtn setFrame:CGRectMake(20, newFacebookBtn.frame.size.height+newFacebookBtn.frame.origin.y+10, delegate.windowWidth-40, 40)];
        }else if ([facebooktypes  isEqual: @"enable"]&& [googletypes  isEqual: @"enable"] && [newFacebooktypes  isEqual: @"disable"]) {
            [googlePlusBtn setFrame:CGRectMake(20,facebookBtn.frame.size.height+facebookBtn.frame.origin.y+10,delegate.windowWidth-40,40)];
            [phonebtn setFrame:CGRectMake(20, googlePlusBtn.frame.size.height+googlePlusBtn.frame.origin.y+10, delegate.windowWidth-40, 40)];
        }else if ([facebooktypes  isEqual: @"enable"]&& [googletypes  isEqual: @"disable"] && [newFacebooktypes  isEqual: @"enable"]) {
            [newFacebookBtn setFrame:CGRectMake(20,facebookBtn.frame.size.height+facebookBtn.frame.origin.y+10,delegate.windowWidth-40,40)];
            [phonebtn setFrame:CGRectMake(20, newFacebookBtn.frame.size.height+newFacebookBtn.frame.origin.y+10, delegate.windowWidth-40, 40)];
        }
        else if ([facebooktypes  isEqual: @"disable"]&& [googletypes  isEqual: @"disable"] && [newFacebooktypes  isEqual: @"disable"]) {
            [phonebtn setFrame:CGRectMake(20, facebookBtn.frame.size.height+facebookBtn.frame.origin.y+10, delegate.windowWidth-40, 40)];
        }
        else{
            [facebookBtn setFrame:CGRectMake(20,logoImageView.frame.origin.y+logoImageView.frame.size.height - 20,delegate.windowWidth-40,40)];
            [newFacebookBtn setFrame:CGRectMake(20,facebookBtn.frame.size.height+facebookBtn.frame.origin.y+10,delegate.windowWidth-40,40)];
            [googlePlusBtn setFrame:CGRectMake(20,newFacebookBtn.frame.size.height+newFacebookBtn.frame.origin.y+10,delegate.windowWidth-40,40)];
            [phonebtn setFrame:CGRectMake(20, googlePlusBtn.frame.size.height+googlePlusBtn.frame.origin.y+10, delegate.windowWidth-40, 40)];
        }
        self.appleIDButton.frame =  CGRectMake(20.0, (phonebtn.frame.origin.y + phonebtn.frame.size.height + 10),delegate.windowWidth-40, 40.0);
        
        
        [descriptionLabel  setFrame:CGRectMake(30,self.appleIDButton.frame.size.height+self.appleIDButton.frame.origin.y+(percentage*2)-20+30,delegate.windowWidth-60,100)];
        
        
        
        
    }
    NSString * localizedString = @"By Signing up you agree to our #<tc>  Terms & Conditions, #<pp>Privacy Policy #<ty>and #<cp>Cookie Policy";
    NSArray *localizedStringPieces = [localizedString componentsSeparatedByString:@"#"];
    NSUInteger msgChunkCount = localizedStringPieces ? localizedStringPieces.count : 0;
    CGPoint wordLocation = CGPointMake(0.0, 0.0);
    for (NSUInteger i = 0; i < msgChunkCount; i++)
    {
        NSString *chunk = [localizedStringPieces objectAtIndex:i];
        if ([chunk isEqualToString:@""])
        {
            continue;     // skip this loop if the chunk is empty
        }
        BOOL isTermsOfServiceLink = [chunk hasPrefix:@"<tc>"];
        BOOL isPrivacyPolicyLink  = [chunk hasPrefix:@"<pp>"];
        BOOL isCookiePolicy  = [chunk hasPrefix:@"<cp>"];
        BOOL isLink = (BOOL)(isTermsOfServiceLink || isPrivacyPolicyLink);
        
        UILabel *label = [[UILabel alloc] init];
        label.font = [UIFont fontWithName:appFontRegular size:17.0];
        label.text = chunk;
        label.userInteractionEnabled = isLink;
        if (isTermsOfServiceLink || isPrivacyPolicyLink || isCookiePolicy)
        {
            label.textColor = JoysaleColor;
            UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] init];
            if(isTermsOfServiceLink){
                tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self
                                                                     action:@selector(tapOnTermsOfServiceLink:)];
            }else if(isPrivacyPolicyLink){
                tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self
                                                                     action:@selector(tapOnPrivacyPolicyLink:)];
            }else if(isCookiePolicy){
                tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self
                                                                     action:@selector(tapOnCookiePolicyLink:)];
                label.userInteractionEnabled = YES;
            }
            [label addGestureRecognizer:tapGesture];
            if (isTermsOfServiceLink)
                label.text = [label.text stringByReplacingOccurrencesOfString:@"<tc>" withString:@""];
            if (isPrivacyPolicyLink)
                label.text = [label.text stringByReplacingOccurrencesOfString:@"<pp>" withString:@""];
            if(isCookiePolicy)
                label.text = [label.text stringByReplacingOccurrencesOfString:@"<cp>" withString:@""];
        }
        else
        {
            label.text = [label.text stringByReplacingOccurrencesOfString:@"<ty>" withString:@""];
            label.textColor = AppTextColor;
        }
        [label sizeToFit];
        
        if (descriptionLabel.frame.size.width < wordLocation.x + label.bounds.size.width)
        {
            wordLocation.x = 0.0;                       // move this word all the way to the left...
            wordLocation.y += label.frame.size.height;  // ...on the next line
        }
        label.frame = CGRectMake(wordLocation.x,
                                 wordLocation.y,
                                 label.frame.size.width,
                                 label.frame.size.height);
        if(i==0 || i == msgChunkCount-1){
            label.frame = CGRectMake(wordLocation.x,
                                     wordLocation.y,
                                     descriptionLabel.frame.size.width,
                                     label.frame.size.height);
            [label setTextAlignment:NSTextAlignmentCenter];
        }
        [descriptionLabel addSubview:label];
        wordLocation.x += label.frame.size.width;
    }
    [descriptionLabel setTextAlignment:NSTextAlignmentCenter];
    
    
    
    
    if (is_iPhoneX) {
        [loginBtn setFrame:CGRectMake(0,delegate.windowHeight-70,delegate.windowWidth/2, 50)];
        [signupBtn setFrame:CGRectMake(delegate.windowWidth/2,delegate.windowHeight-70,delegate.windowWidth/2, 50)];
        [elseLable setFrame:CGRectMake(20,delegate.windowHeight-100,delegate.windowWidth-40,20)];
        
    }else{
        [elseLable setFrame:CGRectMake(20,delegate.windowHeight-80,delegate.windowWidth-40,20)];
        [loginBtn setFrame:CGRectMake(0,delegate.windowHeight-50,delegate.windowWidth/2, 50)];
        [signupBtn setFrame:CGRectMake(delegate.windowWidth/2,delegate.windowHeight-50,delegate.windowWidth/2, 50)];
    }
    if (is_iPhoneX) {
        [seperator setFrame:CGRectMake(delegate.windowWidth/2,delegate.windowHeight-55,1,25)];
    }else{
        [seperator setFrame:CGRectMake(delegate.windowWidth/2,delegate.windowHeight-37.5,1,25)];
    }
    [seperator setBackgroundColor:[UIColor colorWithRed:68.0/255.0f green:68.0/255.0f blue:68.0/255.0f alpha:0.3f]];
    CALayer *rightBorder = [CALayer layer];
    rightBorder.frame = CGRectMake(delegate.windowWidth/2, 0,1,50);
    [rightBorder setBackgroundColor:whitecolor.CGColor];
    [self settingLoginButtons];
}
- (void)tapOnTermsOfServiceLink:(UITapGestureRecognizer *)tapGesture
{
    if (tapGesture.state == UIGestureRecognizerStateEnded)
    {
        HelpDetailPage * helpDetailPageObj = [[HelpDetailPage alloc]initWithNibName:@"HelpDetailPage" bundle:nil];
        helpDetailPageObj.view_from = @"welcomeScreen";
        helpDetailPageObj.view_title = @"Terms and Conditions";
        [helpDetailPageObj loadcontent:[delegate.termsAndPrivacyArray objectAtIndex:0]];
        UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:helpDetailPageObj];
        [nav setModalPresentationStyle:UIModalPresentationOverFullScreen];
        [self presentViewController:nav animated:YES completion:nil];
        
        NSLog(@"User tapped on the Terms of Service link");
    }
}


- (void)tapOnPrivacyPolicyLink:(UITapGestureRecognizer *)tapGesture
{
    if (tapGesture.state == UIGestureRecognizerStateEnded)
    {
        NSLog(@"User tapped on the Privacy Policy link");
        HelpDetailPage * helpDetailPageObj = [[HelpDetailPage alloc]initWithNibName:@"HelpDetailPage" bundle:nil];
        helpDetailPageObj.view_from = @"welcomeScreen";
        helpDetailPageObj.view_title = @"Privacy Policy";
        [helpDetailPageObj loadcontent:[delegate.termsAndPrivacyArray objectAtIndex:1]];
        UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:helpDetailPageObj];
        [nav setModalPresentationStyle:UIModalPresentationOverFullScreen];
        [self presentViewController:nav animated:YES completion:nil];
        
    }
}
- (void)tapOnCookiePolicyLink:(UITapGestureRecognizer *)tapGesture
{
    if (tapGesture.state == UIGestureRecognizerStateEnded)
    {
        NSLog(@"User tapped on the Cookie Policy link");
        HelpDetailPage * helpDetailPageObj = [[HelpDetailPage alloc]initWithNibName:@"HelpDetailPage" bundle:nil];
        helpDetailPageObj.view_from = @"welcomeScreen";
        helpDetailPageObj.view_title = @"Cookie Policy";
        [helpDetailPageObj loadcontent:[delegate.termsAndPrivacyArray objectAtIndex:2]];
        UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:helpDetailPageObj];
        [nav setModalPresentationStyle:UIModalPresentationOverFullScreen];
        [self presentViewController:nav animated:YES completion:nil];
    }
}

-(void) settingLoginButtons
{
    UIImageView *fbImage = [[[UIImageView alloc]init]autorelease];
    UIImageView *twittImage = [[[UIImageView alloc]init]autorelease];
    UIImageView *googleImage = [[[UIImageView alloc]init]autorelease];
    UIImageView *phoneImage = [[[UIImageView alloc]init]autorelease];
    
    UILabel * facebookLabel = [[[UILabel alloc]init]autorelease];
    [facebookLabel setFrame:CGRectMake(0,0,facebookBtn.frame.size.width,facebookBtn.frame.size.height)];
    [facebookLabel setTextColor: turecallercolorone];
    [facebookLabel setTextAlignment:NSTextAlignmentCenter];
    [facebookLabel setText:[delegate.languageDict objectForKey:@"Login via Turecaller"]];
    [facebookLabel setFont:[UIFont fontWithName:appFontRegular size:18]];
    [facebookBtn addSubview:facebookLabel];
    
    
    
    UILabel * twitterLabel = [[[UILabel alloc]init]autorelease];
    [twitterLabel setFrame:CGRectMake((facebookBtn.frame.size.width-facebookLabel.intrinsicContentSize.width)/2,0,newFacebookBtn.frame.size.width,newFacebookBtn.frame.size.height)];
    [twitterLabel setTextColor:[UIColor whiteColor]];
    [twitterLabel setTextAlignment:NSTextAlignmentLeft];
    [twitterLabel setText:[delegate.languageDict objectForKey:@"Login via Facebook"]];
    [twitterLabel setFont:[UIFont fontWithName:appFontRegular size:16]];
    [newFacebookBtn addSubview:twitterLabel];
    
    UILabel * googleLabel = [[[UILabel alloc]init]autorelease];
    [googleLabel setFrame:CGRectMake((facebookBtn.frame.size.width-facebookLabel.intrinsicContentSize.width)/2,0,googlePlusBtn.frame.size.width,googlePlusBtn.frame.size.height)];
    [googleLabel setTextColor:[UIColor whiteColor]];
    [googleLabel setTextAlignment:NSTextAlignmentLeft];
    [googleLabel setText:[delegate.languageDict objectForKey:@"Login via Google+"]];
    [googleLabel setFont:[UIFont fontWithName:appFontRegular size:16]];
    [googlePlusBtn addSubview:googleLabel];
    
    UILabel * phoneLabel = [[[UILabel alloc]init]autorelease];
    [phoneLabel setFrame:CGRectMake((facebookBtn.frame.size.width-facebookLabel.intrinsicContentSize.width)/2,0,phonebtn.frame.size.width,phonebtn.frame.size.height)];
    [phoneLabel setTextColor:[UIColor whiteColor]];
    [phonebtn setBackgroundColor:AppTextColor];
    [phoneLabel setTextAlignment:NSTextAlignmentLeft];
    [phoneLabel setText:[delegate.languageDict objectForKey:@"Login via Phone"]];
    [phoneLabel setFont:[UIFont fontWithName:appFontRegular size:16]];
    [phonebtn addSubview:phoneLabel];
    
    [fbImage setFrame:CGRectMake(3,9, facebookBtn.frame.size.height-9, facebookBtn.frame.size.height-19)];
    [twittImage setFrame:CGRectMake(3,9, facebookBtn.frame.size.height-9, facebookBtn.frame.size.height-19)];
    [googleImage setFrame:CGRectMake(6,11, facebookBtn.frame.size.height-9, facebookBtn.frame.size.height-19)];
    [phoneImage setFrame:CGRectMake(3,11, facebookBtn.frame.size.height-9, facebookBtn.frame.size.height-19)];
    if([delegate.languageSelected isEqualToString:@"Arabic"]){
        [fbImage setFrame:CGRectMake(facebookBtn.frame.size.width-(facebookBtn.frame.size.height),5, facebookBtn.frame.size.height-3, facebookBtn.frame.size.height-10)];
        [twittImage setFrame:CGRectMake(facebookBtn.frame.size.width-(facebookBtn.frame.size.height), 5, facebookBtn.frame.size.height-3, facebookBtn.frame.size.height-10)];
        [googleImage setFrame:CGRectMake(facebookBtn.frame.size.width-(facebookBtn.frame.size.height),5, facebookBtn.frame.size.height-3, facebookBtn.frame.size.height-10)];
    }
    [fbImage setImage:[UIImage imageNamed:@"truecaller.png"]];
    [googleImage setImage:[UIImage imageNamed:@"g_icon.png"]];
    [twittImage setImage:[UIImage imageNamed:@"fb_icon.png"]];
    [phoneImage setImage:[UIImage imageNamed:@"phone.png"]];
    [fbImage setContentMode:UIViewContentModeScaleAspectFit];
    [googleImage setContentMode:UIViewContentModeScaleAspectFit];
    [twittImage setContentMode:UIViewContentModeScaleAspectFit];
    [phoneImage setContentMode:UIViewContentModeScaleAspectFit];
    fbImage.layer.cornerRadius = 5.0;  // Sets the corner radius to 10 points
    fbImage.layer.masksToBounds = YES;
    [facebookBtn addSubview:fbImage];
    [newFacebookBtn addSubview:twittImage];
    [googlePlusBtn addSubview:googleImage];
    [phonebtn addSubview:phoneImage];
    
    [facebookBtn setBackgroundColor:turecallercolor];
    [facebookBtn.layer setBorderWidth:3];
    [facebookBtn.layer setBorderColor:turecallercolor.CGColor];
    [facebookBtn.layer setCornerRadius:2];
    
    [newFacebookBtn.layer setCornerRadius:5];
    [googlePlusBtn.layer setCornerRadius:5];
    [phonebtn.layer setCornerRadius:5];
    
    [facebookBtn.layer setMasksToBounds:YES];
    [newFacebookBtn.layer setMasksToBounds:YES];
    [googlePlusBtn.layer setMasksToBounds:YES];
    [phonebtn.layer setMasksToBounds:YES];
    
    
}

#pragma mark - for backNavigation
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldBeRequiredToFailByGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer
{
    return YES;
}
-(void)viewWillDisappear:(BOOL)animated
{
    if(!delegate.hideBarFromDetailpage){
        [self.tabBarController.tabBar setHidden:NO];
        [delegate.tabViewControllerObj.tabBarController showNewTabBar];
        [self.navigationController setNavigationBarHidden:NO];
        [self.navigationController.navigationBar setBottomBorderColor:lineviewColor height:0];
    }
    else
    {
        delegate.hideBarFromDetailpage = NO;
        [self.tabBarController.tabBar setHidden:YES];
        [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
        [self.navigationController.navigationBar setBottomBorderColor:lineviewColor height:0];
        
    }
    
    [super viewWillDisappear:YES];
}

#pragma  mark - Dealloc and memory Warning

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
}

- (void)dealloc
{
    [_Mainview release];
    [loginBtn release];
    [signupBtn release];
    [skipBtn release];
    [descriptionLabel release];
    //    if (@available(iOS 13.0, *)) {
    //        [[NSNotificationCenter defaultCenter] removeObserver:self name:ASAuthorizationAppleIDProviderCredentialRevokedNotification object:nil];
    //    }
    [_safeView release];
    [super dealloc];
    
}

#pragma  mark - redirect to login page

- (IBAction)loginBtnTapped:(id)sender {
    //[self.view.window.rootViewController dismissViewControllerAnimated:NO completion:nil];
    
    SignInFrontPage * pageObj = [[SignInFrontPage alloc]initWithNibName:@"SignInFrontPage" bundle:nil];
    
    // [self.view.window.rootViewController presentModalViewController:pageObj animated:NO];
    
    // [self.navigationController pushViewController:pageObj animated:YES];
    [pageObj setModalPresentationStyle:UIModalPresentationFullScreen];
    [self presentViewController:pageObj animated:YES completion:nil];
    [pageObj release];
    
}

- (IBAction)newfbBtnTapped:(id)sender {
    //[self.view.window.rootViewController dismissViewControllerAnimated:NO completion:nil];
    UIAlertController * alert = [UIAlertController alertControllerWithTitle:@"Alert" message:@"Waiting for Facebook Approval!" preferredStyle:UIAlertControllerStyleAlert];
    UIAlertAction* yesButton = [UIAlertAction actionWithTitle:@"Okay" style:UIAlertActionStyleDefault handler:^(UIAlertAction * action) {
    }];
    [alert addAction:yesButton];
    [self presentViewController:alert animated:YES completion:nil];
    
}

#pragma  mark - redirect to signup page

- (IBAction)signupBtnTapped:(id)sender {
    SignUpPage * signupPageObj = [[SignUpPage alloc]initWithNibName:@"SignUpPage" bundle:nil];
    // [self.navigationController pushViewController:signupPageObj animated:YES];
    [signupPageObj setModalPresentationStyle:UIModalPresentationFullScreen];
    [self presentViewController:signupPageObj animated:YES completion:nil];
    [signupPageObj release];
}

#pragma  mark - redirect to rootViewnavigation

- (IBAction)skipBtnTapped:(id)sender {
    delegate.tabID = 0;
    [self viewWillDisappear:YES];
    
    [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleLightContent;
    
    //    if ([delegate.tabPostFrom isEqualToString:@"tab"]) {
    //    }
    [self.view.window.rootViewController dismissViewControllerAnimated:NO completion:nil];
    
    //    [self.navigationController popToRootViewControllerAnimated:YES];
    //        [delegate.tabViewControllerObj.tabBarController selectTab:0];
    //[self .navigationController popToRootViewControllerAnimated:YES];
}

- (IBAction)phonebtntab:(id)sender {
    
    
    if ([phoneloginoption  isEqual: @"verifykit"])  {
        dispatch_async(dispatch_get_main_queue(), ^{
            
            VerifyKitOptions *options = [[VerifyKitOptions alloc] initWithEnvironment: VerifyKitEnvironmentRelease logActive: YES deviceID: nil];
            VerifyKitInstance *kit = [[VerifyKitInstance alloc] init];
            
            UIViewController<VerifyKitObjCViewController> *controller = [kit viewControllerForLogin_objC];
            
            [controller setKitObjCDelegate: self];
            
            [self presentViewController:controller animated:YES completion:nil];
        });
    }
    //    }else if ([phoneloginoption  isEqual: @"truecallerlogin"])  {
    //
    //        dispatch_async(dispatch_get_main_queue(), ^{
    //            [[TCTrueSDK sharedManager] requestTrueProfile];
    //        });
    //    }
    else {
        NSLog(@"phoneButtonTapped");
        [delegate.socialloginDict removeAllObjects];
        //[self Phonelogin:@"8124206746"];
        [self.view endEditing:YES];
        FUIAuth *authUI = [FUIAuth defaultAuthUI];
        authUI.delegate = self; // delegate should be retained by you!
        //    FUIPhoneAuth *phoneProvider = [[FUIPhoneAuth alloc] initWithAuthUI:authUI];
        FUIPhoneAuth *phoneProvider = [[FUIPhoneAuth alloc] initWithAuthUI:authUI whitelistedCountries:delegate.CountryList];
        authUI.providers = @[phoneProvider];
        [self.safeView setHidden:NO];
        [skipBtn setHidden:YES];
        [loginBtn setHidden:YES];
        [signupBtn setHidden:YES];
        [elseLable setHidden:YES];
        [seperator setHidden:YES];
        [phoneProvider signInWithPresentingViewController:self phoneNumber:nil];
    }
    
    
    
    //    [phoneProvider signInWithPresentingViewController:self phoneNumber:@"+91"];
    
    
    
}
#pragma mark - Facebook Action

-(IBAction)facebookButtonTapped:(id)sender
{
    dispatch_async(dispatch_get_main_queue(), ^{
        [[TCTrueSDK sharedManager] requestTrueProfile];
    });
    //marksolai
    /*
     twitterFlag = NO;
     delegate.facebookflag=YES;
     FBSDKLoginButton *loginButton = [[FBSDKLoginButton alloc] init];
     NSHTTPCookie *cookie;
     NSHTTPCookieStorage *storage = [NSHTTPCookieStorage sharedHTTPCookieStorage];
     for (cookie in [storage cookies])
     {
     NSString* domainName = [cookie domain];
     NSRange domainRange = [domainName rangeOfString:@"facebook"];
     if(domainRange.length > 0)
     {
     [storage deleteCookie:cookie];
     }
     }
     NSArray *permissions = [[NSArray alloc] initWithObjects:
     @"email",
     nil];
     loginButton.permissions = permissions;
     [permissions release];
     [self facebookOpenSession];
     */
    
    
    
    
    
}

- (void)facebookOpenSession
{
    // [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
    
    NSArray *permissions = [[NSArray alloc] initWithObjects:@"public_profile", @"email",nil];
    FBSDKLoginManager *login = [[FBSDKLoginManager alloc] init];
    [login logOut];
    [login logInWithPermissions:permissions fromViewController:self.view.window.rootViewController handler:^(FBSDKLoginManagerLoginResult *result, NSError *error){
        if (error) {
            [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
        } else if (result.isCancelled) {
            [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
        } else {
            if ([result.grantedPermissions containsObject:@"email"])
            {
                FBSDKGraphRequest * graphRequest =[[FBSDKGraphRequest alloc] initWithGraphPath:@"me"
                                                                                    parameters:@{@"fields": @"picture, email,name,first_name,last_name"} ];
                FBSDKGraphRequestConnection *connection = [[FBSDKGraphRequestConnection alloc] init];
                
                
                [connection addRequest:graphRequest completion:^(id<FBSDKGraphRequestConnecting>  _Nullable connection, id  _Nullable result, NSError * _Nullable error) {
                    if(result)
                    {
                        [self newFbLoginFunction:result];
                        
                        if ([result objectForKey:@"id"])
                        {
                            
                            NSLog(@"User id : %@",[result objectForKey:@"id"]);
                            
                        }
                    }else{
                        
                        UIAlertController * alert = [UIAlertController
                                                     alertControllerWithTitle:[[delegate.languageDict objectForKey:@"error"]uppercaseString]
                                                     message:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"mail_permission_denied"]]
                                                     preferredStyle:UIAlertControllerStyleAlert];
                        UIAlertAction* yesButton = [UIAlertAction
                                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                    style:UIAlertActionStyleDefault
                                                    handler:^(UIAlertAction * action) {
                        }];
                        [alert addAction:yesButton];
                        [self presentViewController:alert animated:YES completion:nil];
                        
                    }
                }];
                
                [connection start];
                /*     [connection addRequest:graphRequest completionHandler:^(FBSDKGraphRequestConnection *connection, id result, NSError *error) {
                 
                 if (!error) {
                 if ([result objectForKey:@"email"]!=NULL)
                 {
                 [self newFbLoginFunction:result];
                 }
                 else{
                 
                 UIAlertController * alert = [UIAlertController
                 alertControllerWithTitle:[[delegate.languageDict objectForKey:@"error"]uppercaseString]
                 message:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"mail_permission_denied"]]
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
                 else{
                 }
                 }];*/
                
                //                [[[FBSDKGraphRequest alloc] initWithGraphPath:@"me"
                //                                                   parameters:@{@"fields": @"picture, email,name,first_name,last_name"} ]
                //                 startWithCompletionHandler:^(FBSDKGraphRequestConnection *connection, id result, NSError *error) {
                //                     if (!error) {
                //                         if ([result objectForKey:@"email"]!=NULL)
                //                         {
                //                             [self newFbLoginFunction:result];
                //                         }
                //                         else{
                //
                //                             UIAlertController * alert = [UIAlertController
                //                                                          alertControllerWithTitle:[[delegate.languageDict objectForKey:@"error"]uppercaseString]
                //                                                          message:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"mail_permission_denied"]]
                //                                                          preferredStyle:UIAlertControllerStyleAlert];
                //                             UIAlertAction* yesButton = [UIAlertAction
                //                                                         actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                //                                                         style:UIAlertActionStyleDefault
                //                                                         handler:^(UIAlertAction * action) {
                //                                                         }];
                //                             [alert addAction:yesButton];
                //                             [self presentViewController:alert animated:YES completion:nil];
                //
                //                         }
                //                     }
                //                     else{
                //                     }
                //                 }];
            }
            else
            {
                
                UIAlertController * alert = [UIAlertController
                                             alertControllerWithTitle:[[delegate.languageDict objectForKey:@"error"]uppercaseString]
                                             message:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"FBPermissionError"]]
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
    // [self stopLoading];
}
-(void) newFbLoginFunction:(id)user
{
    
    // [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
    [userDetailsArray addObject:[user objectForKey:@"id"]];
    [userDetailsArray addObject:[user objectForKey:@"name"]];
    [userDetailsArray addObject:[user objectForKey:@"last_name"]];
    [userDetailsArray addObject:[user objectForKey:@"email"]];
    NSUserDefaults *userinfodefaults=[NSUserDefaults standardUserDefaults];
    [[NSUserDefaults standardUserDefaults]synchronize];
    [userinfodefaults setObject:userDetailsArray forKey:@"userinfo"];
    [userinfodefaults synchronize];
    NSString * imageurl = [NSString stringWithFormat:@"http://graph.facebook.com/%@/picture?width=9999",[user objectForKey:@"id"]];
    imageurl =  [imageurl stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLPathAllowedCharacterSet]];
    //    imageurl = [imageurl stringByReplacingPercentEscapesUsingEncoding:NSUTF8StringEncoding];
    
    //    [facebookArray addObject:[user objectForKey:@"id"]];
    //    [facebookArray addObject:[user objectForKey:@"name"]];
    //    [facebookArray addObject:[user objectForKey:@"last_name"]];
    //    [facebookArray addObject:[user objectForKey:@"email"]];
    //    [facebookArray addObject:imageurl];
    
    [delegate.socialloginFBDict setObject:[user valueForKey:@"id"] forKey:@"id"];
    [delegate.socialloginFBDict setObject:[user valueForKey:@"first_name"] forKey:@"firstname"];
    [delegate.socialloginFBDict setObject:@"" forKey:@"lastname"];
    [delegate.socialloginFBDict setObject:[user objectForKey:@"email"] forKey:@"email"];
    [delegate.socialloginFBDict setObject:imageurl forKey:@"imageurl"];
    
    NSLog(@"sociallogin fb array%@", delegate.socialloginFBDict);
    
    
    [self socialloginVerification:@"facebook" sID:[user objectForKey:@"id"] sMail:[user objectForKey:@"email"] imgURL:imageurl];
    
    //    [self socialSignIn:@"facebook" sID:[user objectForKey:@"id"] sFname:[user objectForKey:@"first_name"] sLname:[user objectForKey:@"last_name"] sMail:[user objectForKey:@"email"] imageurl:imageurl];
}
#pragma mark - Google Action
- (void)openGoogleMaps {
    
}
-(IBAction)googleButtonTapped:(id)sender
{
    //  `  [self openGoogleMaps];
    
    
    //    [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
    
    twitterFlag = NO;
    delegate.facebookflag=NO;
    [[GIDSignIn sharedInstance] signOut];
    //    [[GIDSignIn sharedInstance] signIn];
    GIDConfiguration* signInConfig = [[GIDConfiguration alloc] initWithClientID:delegate.kClientID];
    
    [GIDSignIn.sharedInstance signInWithConfiguration:signInConfig
                             presentingViewController:self
                                             callback:^(GIDGoogleUser * _Nullable user,
                                                        NSError * _Nullable error) {
        if (error) {
            //           [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
            [skipBtn setHidden:NO];
            [loginBtn setHidden:NO];
            [signupBtn setHidden:NO];
            [elseLable setHidden:NO];
            [seperator setHidden:NO];
            
            return;
        }
        else{
            [self performSelectorOnMainThread:@selector(startLoading) withObject:nil waitUntilDone:YES];
            
            [self reportAuthStatus];
            [skipBtn setHidden:NO];
            [loginBtn setHidden:NO];
            [signupBtn setHidden:NO];
            [elseLable setHidden:NO];
            [seperator setHidden:NO];
            
            
            
        }
        // If sign in succeeded, display the app's main content View.
    }];
    
    
}
#pragma mark  GIDSignInDelegate

- (void)signIn:(GIDSignIn *)signIn didSignInForUser:(GIDGoogleUser *)user
     withError:(NSError *)error
{
    [self performSelectorOnMainThread:@selector(startLoading) withObject:nil waitUntilDone:YES];
    
    [self reportAuthStatus];
    [skipBtn setHidden:NO];
    [loginBtn setHidden:NO];
    [signupBtn setHidden:NO];
    [elseLable setHidden:NO];
    [seperator setHidden:NO];
    
    
}

- (void)signIn:(GIDSignIn *)signIn didDisconnectWithUser:(GIDGoogleUser *)user
     withError:(NSError *)error
{
    [self reportAuthStatus];
    [skipBtn setHidden:NO];
    [loginBtn setHidden:NO];
    [signupBtn setHidden:NO];
    [elseLable setHidden:NO];
    [seperator setHidden:NO];
    
    
}
- (void)signIn:(GIDSignIn *)signIn presentViewController:(UIViewController *)viewController
{
    [self.view.window.rootViewController dismissViewControllerAnimated:NO completion:nil];
    [viewController setModalPresentationStyle:UIModalPresentationFullScreen];
    [self.view.window.rootViewController presentViewController:viewController animated:YES completion:nil];
}
- (void)signIn:(GIDSignIn *)signIn dismissViewController:(UIViewController *)viewController {
    [self dismissViewControllerAnimated:YES completion:nil];
    [skipBtn setHidden:NO];
    [loginBtn setHidden:NO];
    [signupBtn setHidden:NO];
    [elseLable setHidden:NO];
    [seperator setHidden:NO];
    
}

- (void)presentSignInViewController:(UIViewController *)viewController
{
    [[self navigationController] pushViewController:viewController animated:YES];
}

#pragma mark  Helper methods

// Updates the GIDSignIn shared instance and the GIDSignInButton
// to reflect the configuration settings that the user set
- (void)adoptUserSettings {
    // There should only be one selected color scheme
}

- (void)reportAuthStatus {
    [self refreshUserInfo];
}

// Update the interface elements containing user data to reflect the
// currently signed in user.
- (void)refreshUserInfo
{
    // if already have acct
    if ([GIDSignIn sharedInstance].currentUser.userID!=NULL)
    {
        NSURL *imageURL = [[GIDSignIn sharedInstance].currentUser.profile imageURLWithDimension:500];
        
        NSString * imageurl = [NSString stringWithFormat:@"%@",imageURL];
        //  imageurl = [imageurl stringByReplacingOccurrencesOfString:@"https://" withString:@"http://"];
        //
        [self socialloginVerification:@"google" sID:[GIDSignIn sharedInstance].currentUser.userID sMail:[GIDSignIn sharedInstance].currentUser.profile.email imgURL:imageurl];
        
    }
    else
    {
        [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
    }
}


-(void) verifiedPhone
{
    NSLog(@"Verified mobile==>%@",[[NSUserDefaults standardUserDefaults]objectForKey:@"PHONE_NO"]);
    
    NSLog(@"Verified google profile========>   %@",   [[NSUserDefaults standardUserDefaults] valueForKey:@"google_profile"]);
    
    [self socialSignInVerify:@"google" sID:[GIDSignIn sharedInstance].currentUser.userID sFname:[GIDSignIn sharedInstance].currentUser.profile.name sLname:@"" sMail:[GIDSignIn sharedInstance].currentUser.profile.email imageurl:[[NSUserDefaults standardUserDefaults] valueForKey:@"google_profile"] ];
    
}


-(void) verifiedPhoneFB
{
    [self stopLoading];
    
    NSLog(@"socialloginFB ReqFB=>%@", delegate.socialloginFBDict);
    [self socialSignInVerify:@"facebook" sID:[delegate.socialloginFBDict objectForKey:@"id"]  sFname:[delegate.socialloginFBDict objectForKey:@"firstname"] sLname:[delegate.socialloginFBDict objectForKey:@"lastname"] sMail:[delegate.socialloginFBDict objectForKey:@"email"] imageurl:[delegate.socialloginFBDict objectForKey:@"imageurl"] ];
    
}

-(void) verifyPhoneReqFB
{
    if ([phoneloginoption  isEqual: @"verifykit"])  {
        [self stopLoading];
        dispatch_async(dispatch_get_main_queue(), ^{
            VerifyKitOptions *options = [[VerifyKitOptions alloc] initWithEnvironment: VerifyKitEnvironmentRelease logActive: YES deviceID: nil];
            VerifyKitInstance *kit = [[VerifyKitInstance alloc] init];
            
            UIViewController<VerifyKitObjCViewController> *controller = [kit viewControllerForLogin_objC];
            
            [controller setKitObjCDelegate: self];
            
            [self presentViewController:controller animated:YES completion:nil];
            
        });
    }else if ([phoneloginoption  isEqual: @"truecallerlogin"])  {
        
        dispatch_async(dispatch_get_main_queue(), ^{
            [[TCTrueSDK sharedManager] requestTrueProfile];
        });
    }else{
        [self stopLoading];
        NSLog(@"socialloginFB ReqFB=>%@", delegate.socialloginFBDict);
        FUIAuth *authUI = [FUIAuth defaultAuthUI];
        authUI.delegate = self; // delegate should be retained by you!
        FUIPhoneAuth *phoneProvider = [[FUIPhoneAuth alloc] initWithAuthUI:authUI];
        authUI.providers = @[phoneProvider];
        [skipBtn setHidden:YES];
        [loginBtn setHidden:YES];
        [signupBtn setHidden:YES];
        [elseLable setHidden:YES];
        [seperator setHidden:YES];
        [phoneProvider signInWithPresentingViewController:self phoneNumber:@"+91"];
    }
}

-(void) verifyPhoneReq
{
    if ([phoneloginoption  isEqual: @"verifykit"])  {
        [self stopLoading];
        dispatch_async(dispatch_get_main_queue(), ^{
            
            VerifyKitOptions *options = [[VerifyKitOptions alloc] initWithEnvironment: VerifyKitEnvironmentRelease logActive: YES deviceID: nil];
            VerifyKitInstance *kit = [[VerifyKitInstance alloc] init];
            UIViewController<VerifyKitObjCViewController> *controller = [kit viewControllerForLogin_objC];
            [controller setKitObjCDelegate: self];
            [self presentViewController:controller animated:YES completion:nil];
            [delegate.socialloginDict setObject:[GIDSignIn sharedInstance].currentUser.userID forKey:@"id"];
            [delegate.socialloginDict setObject:[GIDSignIn sharedInstance].currentUser.profile.name forKey:@"firstname"];
            [delegate.socialloginDict setObject:@"" forKey:@"lastname"];
            [delegate.socialloginDict setObject:[GIDSignIn sharedInstance].currentUser.profile.email forKey:@"email"];
            [delegate.socialloginDict setObject:[[NSUserDefaults standardUserDefaults] valueForKey:@"google_profile"] forKey:@"imageurl"];
        });
    }
    
    //    else if ([phoneloginoption  isEqual: @"truecallerlogin"])  {
    //        [self stopLoading];
    //        dispatch_async(dispatch_get_main_queue(), ^{
    //            [[TCTrueSDK sharedManager] requestTrueProfile];
    //            [delegate.socialloginDict setObject:[GIDSignIn sharedInstance].currentUser.userID forKey:@"id"];
    //            [delegate.socialloginDict setObject:[GIDSignIn sharedInstance].currentUser.profile.name forKey:@"firstname"];
    //            [delegate.socialloginDict setObject:@"" forKey:@"lastname"];
    //            [delegate.socialloginDict setObject:[GIDSignIn sharedInstance].currentUser.profile.email forKey:@"email"];
    //            [delegate.socialloginDict setObject:[[NSUserDefaults standardUserDefaults] valueForKey:@"google_profile"] forKey:@"imageurl"];
    //        });
    //    }
    
    
    else{
        [self stopLoading];
        NSLog(@"Not verified google profile========>   %@",   [[NSUserDefaults standardUserDefaults] valueForKey:@"google_profile"]);
        FUIAuth *authUI = [FUIAuth defaultAuthUI];
        authUI.delegate = self; // delegate should be retained by you!
        FUIPhoneAuth *phoneProvider = [[FUIPhoneAuth alloc] initWithAuthUI:authUI];
        authUI.providers = @[phoneProvider];
        [skipBtn setHidden:YES];
        [loginBtn setHidden:YES];
        [signupBtn setHidden:YES];
        [elseLable setHidden:YES];
        [seperator setHidden:YES];
        [phoneProvider signInWithPresentingViewController:self phoneNumber:@"+91"];
        [delegate.socialloginDict setObject:[GIDSignIn sharedInstance].currentUser.userID forKey:@"id"];
        [delegate.socialloginDict setObject:[GIDSignIn sharedInstance].currentUser.profile.name forKey:@"firstname"];
        [delegate.socialloginDict setObject:@"" forKey:@"lastname"];
        [delegate.socialloginDict setObject:[GIDSignIn sharedInstance].currentUser.profile.email forKey:@"email"];
        [delegate.socialloginDict setObject:[[NSUserDefaults standardUserDefaults] valueForKey:@"google_profile"] forKey:@"imageurl"];
    }
    
}

/*
 - (void)authUI:(FUIAuth *)authUI didSignInWithAuthDataResult:(FIRAuthDataResult *)authDataResult error:(NSError *)error
 {
 
 if(error==nil)
 {
 NSString *Mobilenumber;
 isEditMobile = true;
 Mobilenumber = authDataResult.user.phoneNumber;
 NSLog(@"EditMobile ==> %@", authDataResult.user.phoneNumber);
 }
 NSLog(@"Error 1 %@", error.localizedDescription);
 }
 */


#pragma mark - twitter Action

-(BOOL)isEmpty:(NSString *)str{
    if([str isKindOfClass:[NSNull class]] || [str isEqualToString:@""]||[str isEqualToString:@"NULL"]||[str isEqualToString:@"(null)"]||str==nil || [str isEqualToString:@"<null>"]||[str isEqualToString:@"Json Error"]||[str isEqualToString:@"0"]){
        return YES;
    }
    return NO;
}

-(void)GetTwitterUserDetailsAssociateWithTwitterID:(NSString *)userID
{
    
}
- (BOOL)validateEmailWithString:(NSString*)email
{
    NSString *emailRegex = @"[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,4}";
    NSPredicate *emailTest = [NSPredicate predicateWithFormat:@"SELF MATCHES %@", emailRegex];
    return [emailTest evaluateWithObject:email];
}

-(void) twitterTesting:(NSString*) sID
{
    [self socialSignInVerify:@"twitter" sID:sID sFname:[twitter objectAtIndex:2] sLname:[twitter objectAtIndex:2] sMail:@"" imageurl:[twitter objectAtIndex:3]];
}

-(void) showAlert
{
    
    
    UIAlertController * alert = [UIAlertController
                                 alertControllerWithTitle:[[delegate.languageDict objectForKey:@"error"]uppercaseString]
                                 message:[delegate.languageDict objectForKey:@"phonesettingserror"]
                                 preferredStyle:UIAlertControllerStyleAlert];
    UIAlertAction* yesButton = [UIAlertAction
                                actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                style:UIAlertActionStyleDefault
                                handler:^(UIAlertAction * action) {
    }];
    [alert addAction:yesButton];
    [self presentViewController:alert animated:YES completion:nil];
    
}
-(void) alertControlForTwitter
{
    [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
    
    UIAlertController *alertController = [UIAlertController
                                          alertControllerWithTitle:[delegate.languageDict objectForKey:@"twitterlogin"]
                                          message:@""
                                          preferredStyle:UIAlertControllerStyleAlert];
    
    [alertController addTextFieldWithConfigurationHandler:^(UITextField *textField)
     {
        textField.placeholder = NSLocalizedString([delegate.languageDict objectForKey:@"emailaddress"], [delegate.languageDict objectForKey:@"email"]);
    }];
    
    UIAlertAction *okAction = [UIAlertAction
                               actionWithTitle:NSLocalizedString(@"OK", @"OK action")
                               style:UIAlertActionStyleDefault
                               handler:^(UIAlertAction *action)
                               {
        UITextField *login = alertController.textFields.firstObject;
        [login resignFirstResponder];
        if ([delegate validateEmail:login.text])
        {
            [self performSelectorOnMainThread:@selector(startLoading) withObject:nil waitUntilDone:YES];
            [self socialSignInVerify:@"twitter" sID:[twitter objectAtIndex:1] sFname:[twitter objectAtIndex:0] sLname:[twitter objectAtIndex:2] sMail:login.text imageurl:[twitter objectAtIndex:3]];
        }
    }];
    [alertController addAction: okAction];
    [self.view.window.rootViewController presentViewController: alertController animated: YES completion: nil];
}


-(void)socialSignInVerify:(NSString*)type sID:(NSString*)idval sFname:(NSString*)sFname sLname:(NSString*)sLname sMail:(NSString*)sMail imageurl:(NSString*)imageurl
{
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }else
    {
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@sociallogin",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        
        NSString *userUpdate ;
        if ([[[NSUserDefaults standardUserDefaults] valueForKey:@"profile_updated"]isEqualToString:@"true"]) {
            userUpdate =[NSString stringWithFormat:@"%@&type=%@&id=%@&first_name=%@&last_name=%@&email=%@&image_ url=%@&country_name=%@&state_name=%@&city_name=%@",restAuth,type,idval,sFname,sLname,sMail,imageurl,[[NSUserDefaults standardUserDefaults] valueForKey:@"profile_country"],[[NSUserDefaults standardUserDefaults] valueForKey:@"profile_state"],[[NSUserDefaults standardUserDefaults] valueForKey:@"profile_city"]];
        }else{
            if ([type isEqualToString:@"apple"]) {
                userUpdate =[NSString stringWithFormat:@"%@&type=%@&id=%@",restAuth,type,idval];
            } else {
                userUpdate =[NSString stringWithFormat:@"%@&type=%@&id=%@&first_name=%@&last_name=%@&image_url=%@&email=%@",restAuth,type,idval,sFname,sLname,imageurl,sMail];
            }
        }
        
        
        NSLog(@"verify sociallogin=>%@",userUpdate);
        //create the Method "GET" or "POST"
        [urlRequest setHTTPMethod:@"POST"];
        [urlRequest setURL:url];
        //Convert the String to Data
        NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
        
        //Apply the data to the body
        [urlRequest setHTTPBody:data1];
        
        NSURLSession *session = [NSURLSession sharedSession];
        NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
            if(data!=nil)
            {
                NSError *parseError = nil;
                NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                
                NSLog(@"reponse socialverify=%@", responseDictionary);
                if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                {
                    [[NSUserDefaults standardUserDefaults]setObject:sMail forKey:@"EMAIL"];
                    [[NSUserDefaults standardUserDefaults]setObject:[responseDictionary objectForKey:@"user_id"] forKey:@"USERID"];
                    [[NSUserDefaults standardUserDefaults]setObject:[responseDictionary objectForKey:@"YES"] forKey:@"MEMBERFLAG"];
                    [[NSUserDefaults standardUserDefaults]setObject:[responseDictionary objectForKey:@"user_name"] forKey:@"user_name"];
                    [[NSUserDefaults standardUserDefaults]setObject:[responseDictionary objectForKey:@"photo"] forKey:@"photo"];
                    [[NSUserDefaults standardUserDefaults]setObject:[responseDictionary objectForKey:@"full_name"] forKey:@"full_name"];
                    [[NSUserDefaults standardUserDefaults]setObject:[responseDictionary objectForKey:@"rating"] forKey:@"rating"];
                    [[NSUserDefaults standardUserDefaults]setObject:[responseDictionary objectForKey:@"rating_user_count"] forKey:@"rating_user_count"];
                    
                    [[NSUserDefaults standardUserDefaults] synchronize];
                    dispatch_async(dispatch_get_main_queue(), ^{
                        [delegate adminchecking];
                        
                        [self addingDeviceForDeviceToken];
                        [delegate getProfileInfo];
                        [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleLightContent;
                        
                        delegate.tabViewControllerObj = [[TabViewController alloc]initWithNibName:@"TabViewController" bundle:nil];
                        if([[responseDictionary objectForKey:@"user_id"]isEqualToString:[responseDictionary objectForKey:@"user_name"]])
                        {
                            [self alertControlForTwitter];
                        }
                        else
                        {
                            delegate.tabID = 0;
                            delegate.tabViewControllerObj = [[TabViewController alloc]initWithNibName:@"TabViewController" bundle:nil];
                            delegate.navi = [[AHKNavigationController alloc]initWithRootViewController:delegate.tabViewControllerObj];
                            [self stopLoading];
                            [delegate.navi setNavigationBarHidden:YES];
                            delegate.window.rootViewController = delegate.navi;
                            [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleLightContent;
                            
                        }
                    });
                }
                else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                }
                else
                {
                    dispatch_async(dispatch_get_main_queue(), ^{
                        [self showAlertconroll:[responseDictionary objectForKey:@"message"]tag:1];
                        [self stopLoading];
                    });
                }
            }
            else
            {
                [self stopLoading];
            }
        }];
        [dataTask resume];
    }
}


-(void)socialSignIn:(NSString*)type sID:(NSString*)idval sFname:(NSString*)sFname sLname:(NSString*)sLname sMail:(NSString*)sMail imageurl:(NSString*)imageurl phoneNumber: (NSString*)phoneNum
{
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }else
    {
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@sociallogin",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        
        NSString *userUpdate ;
        /*   if ([[[NSUserDefaults standardUserDefaults] valueForKey:@"profile_updated"]isEqualToString:@"true"]) {
         userUpdate =[NSString stringWithFormat:@"%@&type=%@&id=%@&first_name=%@&last_name=%@&email=%@&image_ url=%@&country_name=%@&state_name=%@&city_name=%@",restAuth,type,idval,sFname,sLname,sMail,imageurl,[[NSUserDefaults standardUserDefaults] valueForKey:@"profile_country"],[[NSUserDefaults standardUserDefaults] valueForKey:@"profile_state"],[[NSUserDefaults standardUserDefaults] valueForKey:@"profile_city"]];
         }else{
         
         userUpdate =[NSString stringWithFormat:@"%@&type=%@&id=%@&first_name=%@&last_name=%@&email=%@&image_url=%@&phone_no=%@",restAuth,type,idval,sFname,sLname,sMail,imageurl,phoneNum];
         
         //            userUpdate =[NSString stringWithFormat:@"%@&type=%@&id=%@&first_name=%@&last_name=%@&email=%@&image_url=%@",restAuth,type,idval,sFname,sLname,sMail,imageurl];
         }
         */
        
        
        userUpdate =[NSString stringWithFormat:@"%@&type=%@&id=%@&first_name=%@&last_name=%@&email=%@&image_url=%@&country_name=&state_name=&city_name=&phone_no=%@",restAuth,type,idval,sFname,sLname,sMail,imageurl,phoneNum];
        
        
        
        NSLog(@"sociallogin url==>%@", url);
        
        NSLog(@"Userupdate sociallogin=>%@",userUpdate);
        //create the Method "GET" or "POST"
        [urlRequest setHTTPMethod:@"POST"];
        [urlRequest setURL:url];
        //Convert the String to Data
        NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
        
        //Apply the data to the body
        [urlRequest setHTTPBody:data1];
        
        NSURLSession *session = [NSURLSession sharedSession];
        NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
            if(data!=nil)
            {
                NSError *parseError = nil;
                NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                
                NSLog(@"Socialsignin response=%@", responseDictionary);
                
                if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                {
                    [[NSUserDefaults standardUserDefaults]setObject:sMail forKey:@"EMAIL"];
                    [[NSUserDefaults standardUserDefaults]setObject:[responseDictionary objectForKey:@"user_id"] forKey:@"USERID"];
                    [[NSUserDefaults standardUserDefaults]setObject:[responseDictionary objectForKey:@"YES"] forKey:@"MEMBERFLAG"];
                    [[NSUserDefaults standardUserDefaults]setObject:[responseDictionary objectForKey:@"user_name"] forKey:@"user_name"];
                    [[NSUserDefaults standardUserDefaults]setObject:[responseDictionary objectForKey:@"photo"] forKey:@"photo"];
                    [[NSUserDefaults standardUserDefaults]setObject:[responseDictionary objectForKey:@"full_name"] forKey:@"full_name"];
                    [[NSUserDefaults standardUserDefaults]setObject:[responseDictionary objectForKey:@"rating"] forKey:@"rating"];
                    [[NSUserDefaults standardUserDefaults]setObject:[responseDictionary objectForKey:@"rating_user_count"] forKey:@"rating_user_count"];
                    
                    [[NSUserDefaults standardUserDefaults] synchronize];
                    dispatch_async(dispatch_get_main_queue(), ^{
                        [delegate adminchecking];
                        
                        [self addingDeviceForDeviceToken];
                        [delegate getProfileInfo];
                        [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleLightContent;
                        
                        delegate.tabViewControllerObj = [[TabViewController alloc]initWithNibName:@"TabViewController" bundle:nil];
                        if([[responseDictionary objectForKey:@"user_id"]isEqualToString:[responseDictionary objectForKey:@"user_name"]])
                        {
                            [self alertControlForTwitter];
                        }
                        else
                        {
                            delegate.tabID = 0;
                            delegate.tabViewControllerObj = [[TabViewController alloc]initWithNibName:@"TabViewController" bundle:nil];
                            delegate.navi = [[AHKNavigationController alloc]initWithRootViewController:delegate.tabViewControllerObj];
                            [self stopLoading];
                            [delegate.navi setNavigationBarHidden:YES];
                            delegate.window.rootViewController = delegate.navi;
                            [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleLightContent;
                            
                        }
                    });
                }
                else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"false"]){
                    
                    //                        [self showAlertconroll:[delegate.languageDict objectForKey:@"mobile_number_is_already_exist"]tag:3];
                    dispatch_async(dispatch_get_main_queue(), ^{
                        
                        UIAlertController * alert = [UIAlertController
                                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                                     message:[responseDictionary objectForKey:@"message"]
                                                     preferredStyle:UIAlertControllerStyleAlert];
                        UIAlertAction* yesButton = [UIAlertAction
                                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                    style:UIAlertActionStyleDefault
                                                    handler:^(UIAlertAction * action) {
                        }];
                        [alert addAction:yesButton];
                        //  [self presentViewController:alert animated:YES completion:nil];
                        NSLog(@"already exis");
                        
                        [self presentViewController:alert animated:YES completion:nil];
                    });
                }
                
                else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                }
                else
                {
                    dispatch_async(dispatch_get_main_queue(), ^{
                        [self showAlertconroll:[responseDictionary objectForKey:@"message"]tag:1];
                        [self stopLoading];
                    });
                }
            }
            else
            {
                [self stopLoading];
            }
        }];
        [dataTask resume];
    }
}


-(void)truecallerSignIn:(NSString*)type sID:(NSString*)idval sFname:(NSString*)sFname sLname:(NSString*)sLname sMail:(NSString*)sMail imageurl:(NSString*)imageurl phoneNumber: (NSString*)phoneNum
{
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }else
    {
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@sociallogin",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        
        NSString *userUpdate ;
        /*   if ([[[NSUserDefaults standardUserDefaults] valueForKey:@"profile_updated"]isEqualToString:@"true"]) {
         userUpdate =[NSString stringWithFormat:@"%@&type=%@&id=%@&first_name=%@&last_name=%@&email=%@&image_ url=%@&country_name=%@&state_name=%@&city_name=%@",restAuth,type,idval,sFname,sLname,sMail,imageurl,[[NSUserDefaults standardUserDefaults] valueForKey:@"profile_country"],[[NSUserDefaults standardUserDefaults] valueForKey:@"profile_state"],[[NSUserDefaults standardUserDefaults] valueForKey:@"profile_city"]];
         }else{
         
         userUpdate =[NSString stringWithFormat:@"%@&type=%@&id=%@&first_name=%@&last_name=%@&email=%@&image_url=%@&phone_no=%@",restAuth,type,idval,sFname,sLname,sMail,imageurl,phoneNum];
         
         //            userUpdate =[NSString stringWithFormat:@"%@&type=%@&id=%@&first_name=%@&last_name=%@&email=%@&image_url=%@",restAuth,type,idval,sFname,sLname,sMail,imageurl];
         }
         */
        
        userUpdate =[NSString stringWithFormat:@"%@&type=%@&id=%@&first_name=%@&last_name=%@&email=%@&image_url=%@&country_name=&state_name=&city_name=&phone_no=%@",restAuth,type,idval,sFname,sLname,sMail,imageurl,phoneNum];
        
        
        
        
        NSLog(@"sociallogin url==>%@", url);
        
        NSLog(@"Userupdate sociallogin=>%@",userUpdate);
        //create the Method "GET" or "POST"
        [urlRequest setHTTPMethod:@"POST"];
        [urlRequest setURL:url];
        //Convert the String to Data
        NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
        
        //Apply the data to the body
        [urlRequest setHTTPBody:data1];
        
        NSURLSession *session = [NSURLSession sharedSession];
        NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
            if(data!=nil)
            {
                NSError *parseError = nil;
                NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                
                NSLog(@"Socialsignin response=%@", responseDictionary);
                
                if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                {
                    [[NSUserDefaults standardUserDefaults]setObject:sMail forKey:@"EMAIL"];
                    [[NSUserDefaults standardUserDefaults]setObject:[responseDictionary objectForKey:@"user_id"] forKey:@"USERID"];
                    [[NSUserDefaults standardUserDefaults]setObject:[responseDictionary objectForKey:@"YES"] forKey:@"MEMBERFLAG"];
                    [[NSUserDefaults standardUserDefaults]setObject:[responseDictionary objectForKey:@"user_name"] forKey:@"user_name"];
                    [[NSUserDefaults standardUserDefaults]setObject:[responseDictionary objectForKey:@"photo"] forKey:@"photo"];
                    [[NSUserDefaults standardUserDefaults]setObject:[responseDictionary objectForKey:@"full_name"] forKey:@"full_name"];
                    [[NSUserDefaults standardUserDefaults]setObject:[responseDictionary objectForKey:@"rating"] forKey:@"rating"];
                    [[NSUserDefaults standardUserDefaults]setObject:[responseDictionary objectForKey:@"rating_user_count"] forKey:@"rating_user_count"];
                    
                    [[NSUserDefaults standardUserDefaults] synchronize];
                    dispatch_async(dispatch_get_main_queue(), ^{
                        [delegate adminchecking];
                        
                        [self addingDeviceForDeviceToken];
                        [delegate getProfileInfo];
                        [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleLightContent;
                        
                        delegate.tabViewControllerObj = [[TabViewController alloc]initWithNibName:@"TabViewController" bundle:nil];
                        if([[responseDictionary objectForKey:@"user_id"]isEqualToString:[responseDictionary objectForKey:@"user_name"]])
                        {
                            [self alertControlForTwitter];
                        }
                        else
                        {
                            delegate.tabID = 0;
                            delegate.tabViewControllerObj = [[TabViewController alloc]initWithNibName:@"TabViewController" bundle:nil];
                            delegate.navi = [[AHKNavigationController alloc]initWithRootViewController:delegate.tabViewControllerObj];
                            [self stopLoading];
                            [delegate.navi setNavigationBarHidden:YES];
                            delegate.window.rootViewController = delegate.navi;
                            [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleLightContent;
                            
                        }
                    });
                }
                else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"false"]){
                    
                    //                        [self showAlertconroll:[delegate.languageDict objectForKey:@"mobile_number_is_already_exist"]tag:3];
                    dispatch_async(dispatch_get_main_queue(), ^{
                        
                        UIAlertController * alert = [UIAlertController
                                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                                     message:[responseDictionary objectForKey:@"message"]
                                                     preferredStyle:UIAlertControllerStyleAlert];
                        UIAlertAction* yesButton = [UIAlertAction
                                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                    style:UIAlertActionStyleDefault
                                                    handler:^(UIAlertAction * action) {
                        }];
                        [alert addAction:yesButton];
                        //  [self presentViewController:alert animated:YES completion:nil];
                        NSLog(@"already exis");
                        
                        [self presentViewController:alert animated:YES completion:nil];
                    });
                }
                
                else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                }
                else
                {
                    dispatch_async(dispatch_get_main_queue(), ^{
                        [self showAlertconroll:[responseDictionary objectForKey:@"message"]tag:1];
                        [self stopLoading];
                    });
                }
            }
            else
            {
                [self stopLoading];
            }
        }];
        [dataTask resume];
    }
}


-(void)socialloginVerification:(NSString*)type sID:(NSString*)idval sMail:(NSString*)sMail imgURL:(NSString*)imgURL
{
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }else
    {
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@socialloginverification",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate ;
        userUpdate =[NSString stringWithFormat:@"%@&id=%@&type=%@&email=%@",restAuth,idval,type,sMail];
        NSLog(@"Socialverification params=>%@",userUpdate);
        //create the Method "GET" or "POST"
        [urlRequest setHTTPMethod:@"POST"];
        [urlRequest setURL:url];
        //Convert the String to Data
        NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
        
        //Apply the data to the body
        [urlRequest setHTTPBody:data1];
        
        NSURLSession *session = [NSURLSession sharedSession];
        NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
            if(data!=nil)
            {
                NSError *parseError = nil;
                // mobile number not verify if status==>true
                NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                
                NSLog(@"Socialverification=%@", responseDictionary);
                NSLog(@"imgage URL=> %@",imgURL);
                [[NSUserDefaults standardUserDefaults] setObject:imgURL forKey:@"google_profile"];
                // mobile is not verify
                if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                {
                    
                    dispatch_async(dispatch_get_main_queue(), ^{
                        if([type isEqualToString:@"google"]){
                            googletype = YES;
                            [self verifyPhoneReq];
                        }
                        else
                        {
                            facebooktype = YES;
                            [self verifyPhoneReqFB];
                            
                        }
                        
                    });
                }
                
                //mobile verified
                
                else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"false"])
                {
                    dispatch_async(dispatch_get_main_queue(), ^{
                        
                        [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                    });
                    if([[responseDictionary objectForKey:@"Phone_no"] isEqualToString:@""])
                    {
                        dispatch_async(dispatch_get_main_queue(), ^{
                            
                            if([type isEqualToString:@"google"]){
                                googletype = YES;
                                [self verifyPhoneReq];
                            }
                            else
                            {
                                facebooktype = YES;
                                [self verifyPhoneReqFB];
                                //                                [self performSelector:@selector(verifyPhoneReqFB) withObject:nil afterDelay:2];
                                
                            }
                            
                        });
                    }
                    else{
                        
                        dispatch_async(dispatch_get_main_queue(), ^{
                            
                            if([type isEqualToString:@"google"])
                            {
                                googletype=YES;
                                [self verifiedPhone];
                            }
                            else
                            {
                                [self verifiedPhoneFB];
                            }
                        });
                        [[NSUserDefaults standardUserDefaults]setObject:[responseDictionary objectForKey:@"Phone_no"] forKey:@"PHONE_NO"];
                    }
                }
                
                
                else
                {
                    dispatch_async(dispatch_get_main_queue(), ^{
                        [self showAlertconroll:[responseDictionary objectForKey:@"message"]tag:1];
                        [self stopLoading];
                    });
                }
            }
            else
            {
                [self stopLoading];
            }
        }];
        [dataTask resume];
    }
}

#pragma mark - Loading Progresswheel Initialize

-(void) loadingIndicator
{
    _multiColorLoader=[[BLMultiColorLoader alloc]init];
    _multiColorLoader.lineWidth = 4.0;
    _multiColorLoader.colorArray = [NSArray arrayWithObjects:JoysaleColor, nil];
    [_multiColorLoader setFrame:CGRectMake((delegate.windowWidth-15)/2, (delegate.windowHeight-50)/2, 30, 30)];
    [_multiColorLoader startAnimation];
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
    [self.view addSubview:_multiColorLoader];
}

-(void) startLoading
{
    [delegate.window setUserInteractionEnabled:NO];
    [_multiColorLoader setHidden:NO];
    [_multiColorLoader startAnimation];
    
}
-(void) stopLoading
{
    [delegate.window setUserInteractionEnabled:YES];
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
    
}



-(void) addingDeviceForDeviceToken
{
    if ([delegate.devicetokenArray count]!=0)
    {
        if ([delegate connectedToNetwork] == NO)
        {
            [delegate networkError];
        }else
        {
            UIDevice *device = [UIDevice currentDevice];
            NSString  *currentDeviceId = [[device identifierForVendor]UUIDString];
            
            NSString *refreshedToken = [[FIRMessaging messaging] FCMToken];
            NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
            NSString *urlString = [NSString stringWithFormat:@"%@adddeviceid",restSiteURL];
            NSURL *url = [NSURL URLWithString:urlString];
            NSString *userUpdate =[NSString stringWithFormat:@"%@&deviceId=%@&userid=%@&devicetype=0&deviceToken=%@&devicemode=%@&lang_type=%@",restAuth,currentDeviceId,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],refreshedToken,devicemodeValue,[delegate gettingLanguageCode]];
            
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

#pragma  mark - alert




-(void) showAlertconroll:(NSString*)message tag:(int)tag
{
    NSString * subject = [delegate.languageDict objectForKey:@"alertHeader"];
    if (tag==0)
    {
        subject = [delegate.languageDict objectForKey:@"successHeader"];
    }
    UIAlertController *controller = [UIAlertController alertControllerWithTitle: subject
                                                                        message: message
                                                                 preferredStyle: UIAlertControllerStyleAlert];
    UIAlertAction *alertAction = [UIAlertAction actionWithTitle: [delegate.languageDict objectForKey:@"ok"]
                                                          style: UIAlertActionStyleDestructive
                                                        handler: ^(UIAlertAction *action) {
        
    }];
    [controller addAction: alertAction];
    
    [self.view.window.rootViewController presentViewController: controller animated: YES completion: nil];
}

// APPLE DEVELOPER LOGIN


- (void)observeAppleSignInState {
    if (@available(iOS 13.0, *)) {
        NSNotificationCenter *center = [NSNotificationCenter defaultCenter];
        [center addObserver:self selector:@selector(handleSignInWithAppleStateChanged:) name:ASAuthorizationAppleIDProviderCredentialRevokedNotification object:nil];
    }
}

- (void)handleSignInWithAppleStateChanged:(id)noti {
    NSLog(@"%s", __FUNCTION__);
    NSLog(@"%@", noti);
}

- (void)perfomExistingAccountSetupFlows {
    if (@available(iOS 13.0, *)) {
        // A mechanism for generating requests to authenticate users based on their Apple ID.
        ASAuthorizationAppleIDProvider *appleIDProvider = [ASAuthorizationAppleIDProvider new];
        // An OpenID authorization request that relies on the user’s Apple ID.
        ASAuthorizationAppleIDRequest *authAppleIDRequest = [appleIDProvider createRequest];
        authAppleIDRequest.requestedScopes = @[ASAuthorizationScopeFullName, ASAuthorizationScopeEmail];
        // A mechanism for generating requests to perform keychain credential sharing.
        ASAuthorizationPasswordRequest *passwordRequest = [[ASAuthorizationPasswordProvider new] createRequest];
        
        NSMutableArray <ASAuthorizationRequest *>* mArr = [NSMutableArray arrayWithCapacity:2];
        if (authAppleIDRequest) {
            [mArr addObject:authAppleIDRequest];
        }
        if (passwordRequest) {
            [mArr addObject:passwordRequest];
        }
        // ASAuthorizationRequest：A base class for different kinds of authorization requests.
        NSArray <ASAuthorizationRequest *>* requests = [mArr copy];
        
        // A controller that manages authorization requests created by a provider.
        // Creates a controller from a collection of authorization requests.
        ASAuthorizationController *authorizationController = [[ASAuthorizationController alloc] initWithAuthorizationRequests:requests];
        
        // A delegate that the authorization controller informs about the success or failure of an authorization attempt.
        authorizationController.delegate = self;
        // A delegate that provides a display context in which the system can present an authorization interface to the user.
        authorizationController.presentationContextProvider = self;
        
        // starts the authorization flows named during controller initialization.
        [authorizationController performRequests];
    }
}


#pragma mark - Actions

- (void)handleAuthrization:(UIButton *)sender {
    if (@available(iOS 13.0, *)) {
        // A mechanism for generating requests to authenticate users based on their Apple ID.
        ASAuthorizationAppleIDProvider *appleIDProvider = [ASAuthorizationAppleIDProvider new];
        
        // Creates a new Apple ID authorization request.
        ASAuthorizationAppleIDRequest *request = appleIDProvider.createRequest;
        // The contact information to be requested from the user during authentication.
        request.requestedScopes = @[ASAuthorizationScopeFullName, ASAuthorizationScopeEmail];
        
        // A controller that manages authorization requests created by a provider.
        ASAuthorizationController *controller = [[ASAuthorizationController alloc] initWithAuthorizationRequests:@[request]];
        
        // A delegate that the authorization controller informs about the success or failure of an authorization attempt.
        controller.delegate = self;
        
        // A delegate that provides a display context in which the system can present an authorization interface to the user.
        controller.presentationContextProvider = self;
        
        // starts the authorization flows named during controller initialization.
        [controller performRequests];
    }
}

#pragma mark - Delegate

- (void)authorizationController:(ASAuthorizationController *)controller didCompleteWithAuthorization:(ASAuthorization *)authorization  API_AVAILABLE(ios(13.0)){
    
    NSLog(@"%s", __FUNCTION__);
    NSLog(@"%@", controller);
    NSLog(@"%@", authorization);
    
    NSLog(@"authorization.credential：%@", authorization.credential);
    
    if ([authorization.credential isKindOfClass:[ASAuthorizationAppleIDCredential class]]) {
        // ASAuthorizationAppleIDCredential
        ASAuthorizationAppleIDCredential *appleIDCredential = authorization.credential;
        NSString *user = appleIDCredential.user;
        [[NSUserDefaults standardUserDefaults] setValue:user forKey:setCurrentIdentifier];
        
        [self performSelectorOnMainThread:@selector(startLoading) withObject:nil waitUntilDone:YES];
        [userDetailsArray addObject:appleIDCredential.user];
        if (appleIDCredential.email != nil) {
            [userDetailsArray addObject:appleIDCredential.fullName.givenName];
            [userDetailsArray addObject:appleIDCredential.fullName.familyName];
            [userDetailsArray addObject:appleIDCredential.email];
            
            [[NSUserDefaults standardUserDefaults] setValue:@"true" forKey:@"profile_updated"];
        } else {
            [[NSUserDefaults standardUserDefaults] setValue:@"false" forKey:@"profile_updated"];
        }
        NSUserDefaults *userinfodefaults=[NSUserDefaults standardUserDefaults];
        [[NSUserDefaults standardUserDefaults]synchronize];
        [userinfodefaults setObject:userDetailsArray forKey:@"userinfo"];
        [userinfodefaults synchronize];
        ([[[NSUserDefaults standardUserDefaults] valueForKey:@"profile_updated"]isEqualToString:@"false"]);
        
        
        [self socialSignInVerify:@"apple" sID:appleIDCredential.user sFname:appleIDCredential.fullName.givenName sLname:appleIDCredential.fullName.familyName sMail:appleIDCredential.email imageurl:@""];
        
        
    } else if ([authorization.credential isKindOfClass:[ASPasswordCredential class]]) {
        //        ASPasswordCredential *passwordCredential = authorization.credential;
        //        NSString *user = passwordCredential.user;
        //        NSString *password = passwordCredential.password;
        //        [mStr appendString:user?:@""];
        //        [mStr appendString:password?:@""];
        //        [mStr appendString:@"\n"];
        //        NSLog(@"mStr：%@", mStr);
    } else {
        //         mStr = [@"check" mutableCopy];
    }
}


- (void)authorizationController:(ASAuthorizationController *)controller didCompleteWithError:(NSError *)error  API_AVAILABLE(ios(13.0)){
    
    NSLog(@"%s", __FUNCTION__);
    NSLog(@"error ：%@", error);
    NSString *errorMsg = nil;
    switch (error.code) {
        case ASAuthorizationErrorCanceled:
            errorMsg = @"ASAuthorizationErrorCanceled";
            break;
        case ASAuthorizationErrorFailed:
            errorMsg = @"ASAuthorizationErrorFailed";
            break;
        case ASAuthorizationErrorInvalidResponse:
            errorMsg = @"ASAuthorizationErrorInvalidResponse";
            break;
        case ASAuthorizationErrorNotHandled:
            errorMsg = @"ASAuthorizationErrorNotHandled";
            break;
        case ASAuthorizationErrorUnknown:
            errorMsg = @"ASAuthorizationErrorUnknown";
            break;
    }
    
    //    NSMutableString *mStr = [appleIDLoginInfoTextView.text mutableCopy];
    //    [mStr appendString:errorMsg];
    //    [mStr appendString:@"\n"];
    //    appleIDLoginInfoTextView.text = [mStr copy];
    
    if (errorMsg) {
        return;
    }
    
    if (error.localizedDescription) {
        //        NSMutableString *mStr = [appleIDLoginInfoTextView.text mutableCopy];
        //        [mStr appendString:error.localizedDescription];
        //        [mStr appendString:@"\n"];
        //        appleIDLoginInfoTextView.text = [mStr copy];
    }
    NSLog(@"controller requests：%@", controller.authorizationRequests);
    /*
     ((ASAuthorizationAppleIDRequest *)(controller.authorizationRequests[0])).requestedScopes
     <__NSArrayI 0x2821e2520>(
     full_name,
     email
     )
     */
}

//! Tells the delegate from which window it should present content to the user.
- (ASPresentationAnchor)presentationAnchorForAuthorizationController:(ASAuthorizationController *)controller  API_AVAILABLE(ios(13.0)){
    
    NSLog(@"window：%s", __FUNCTION__);
    return self.view.window;
}

- (void)authUI:(FUIAuth *)authUI didSignInWithAuthDataResult:(FIRAuthDataResult *)authDataResult error:(NSError *)error {
    if (error == nil) {
        //        NSString *storedValue = [defaults objectForKey:@"truecalleremail"];
        //        NSLog(@"Stored value: %@", storedValue);
        
        NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
        NSString *storedEmail = [defaults objectForKey:@"defaultEmail"];
        NSString *Mynumber;
        Mynumber = authDataResult.user.phoneNumber;
        //Mynumber = 8124206746;
        [self.safeView setHidden:YES];
        NSLog(@"%@number------->",authDataResult.user.phoneNumber);
        if (Mynumber!=NULL) {
            
            if(googletype)
            {
                
                if([delegate.socialloginDict count] !=0 )
                {
                    //socialapp login
                    [delegate.socialloginDict setObject:Mynumber forKey:@"phone_no"];
                    
                    NSLog(@"userdetailarray sociallogin==>%@",delegate.socialloginDict);
                    
                    [self socialSignIn:@"google" sID:[delegate.socialloginDict objectForKey:@"id"] sFname:[delegate.socialloginDict objectForKey:@"firstname"] sLname:[delegate.socialloginDict objectForKey:@"lastname"] sMail:[delegate.socialloginDict objectForKey:@"email"] imageurl:[delegate.socialloginDict objectForKey:@"imageurl"] phoneNumber:[delegate.socialloginDict objectForKey:@"phone_no"]];
                    
                }
            }
            else if(facebooktype){
                if([delegate.socialloginFBDict count] !=0 )
                {
                    //socialappFB login
                    [delegate.socialloginFBDict setObject:Mynumber forKey:@"phone_no"];
                    
                    NSLog(@"userdetailarrayFB sociallogin==>%@",delegate.socialloginFBDict);
                    
                    [self socialSignIn:@"facebook" sID:[delegate.socialloginFBDict objectForKey:@"id"] sFname:[delegate.socialloginFBDict objectForKey:@"firstname"] sLname:[delegate.socialloginFBDict objectForKey:@"lastname"] sMail:[delegate.socialloginFBDict objectForKey:@"email"] imageurl:[delegate.socialloginFBDict objectForKey:@"imageurl"] phoneNumber:[delegate.socialloginFBDict objectForKey:@"phone_no"]];
                    
                }
            }
            else if(truecallertype){
                NSLog(@"truecallertype");
                [self truecallerSignIn:@"truecallerlogin" sID:@"" sFname:tfname sLname:tlname sMail:storedEmail imageurl:@"" phoneNumber:Mynumber];
                truecallertype = NO;
                storedEmail = @"";
                
            }
            
            else{
                //Mobile login
                
                [self Phonelogin:Mynumber];
            }
        }
        
        //   [self.view.window.rootViewController dismissViewControllerAnimated:NO completion:nil];
        
        
    }
    [skipBtn setHidden:NO];
    [loginBtn setHidden:NO];
    [signupBtn setHidden:NO];
    [elseLable setHidden:NO];
    [seperator setHidden:NO];
    
    
    NSLog(@"Error 1 %@",error.localizedDescription);
    
    NSLog(@"Error domain: %@", error.domain);
    NSLog(@"Code: %ld", (long)error.code);
    NSLog(@"Description: %@", error.localizedDescription);
    NSLog(@"UserInfo: %@", error.userInfo);
    
}

- (void)authUI:(FUIAuth *)authUI didSignInWithAuthDataResult:(FIRAuthDataResult *)authDataResult URL:(NSURL *)url error:(NSError *)error{
    NSLog(@"Error 2 %@",error.localizedDescription);
    if (error != nil){
        [self.safeView setHidden:YES];
    }
    
    NSLog(@"Error domain: %@", error.domain);
    NSLog(@"Code: %ld", (long)error.code);
    NSLog(@"Description: %@", error.localizedDescription);
    NSLog(@"UserInfo: %@", error.userInfo);
    
}
-(void)authUI:(FUIAuth *)authUI didFinishOperation:(FUIAccountSettingsOperationType)operation error:(NSError *)error
{
    NSLog(@"Error 3 %@",error.localizedDescription);
}


#pragma mark:- Phone login ----------->



-(void)Phonelogin:(NSString *) phonenumbers{
    
    [self.view endEditing:YES];
    twitterFlag = NO;
    
    if (phonenumbers.length!=0)
    {
        if ([delegate connectedToNetwork] == NO)
        {
            [delegate networkError];
        }else
        {
            NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
            NSString *urlString = [NSString stringWithFormat:@"%@phonelogin",restSiteURL];
            NSURL *url = [NSURL URLWithString:urlString];
            NSString *userUpdate =[NSString stringWithFormat:@"%@&phone=%@",restAuth,phonenumbers];
            NSLog(@"ApiUrl: %@",url);
            NSLog(@"Apiparam: %@",userUpdate);
            //create the Method "GET" or "POST"
            [urlRequest setHTTPMethod:@"POST"];
            [urlRequest setURL:url];
            //Convert the String to Data
            NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
            //Apply the data to the body
            [urlRequest setHTTPBody:data1];
            
            NSURLSession *session = [NSURLSession sharedSession];
            NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
                if(data!=nil)
                {
                    NSError *parseError = nil;
                    NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                    NSLog(@"Response dictionary : %@",responseDictionary);
                    
                    if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                    {
                        
                        NSMutableDictionary *tempDict = [[NSMutableDictionary alloc]init];
                        [tempDict addEntriesFromDictionary:responseDictionary];
                        dispatch_async(dispatch_get_main_queue(), ^{
                            
                            NSMutableDictionary * defaultDict = [[NSMutableDictionary alloc]init];
                            [defaultDict addEntriesFromDictionary:[tempDict objectForKey:@"result"]];
                            
                            NSLog(@"%@",responseDictionary);
                            
                            
                            dispatch_async(dispatch_get_main_queue(), ^{
                                
                                [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                                
                                [[NSUserDefaults standardUserDefaults]setObject:[responseDictionary objectForKey:@"user_id"] forKey:@"USERID"];
                                [[NSUserDefaults standardUserDefaults]setObject:[responseDictionary objectForKey:@"YES"] forKey:@"MEMBERFLAG"];
                                [[NSUserDefaults standardUserDefaults]setObject:[responseDictionary objectForKey:@"user_name"] forKey:@"user_name"];
                                [[NSUserDefaults standardUserDefaults]setObject:[responseDictionary objectForKey:@"photo"] forKey:@"photo"];
                                [[NSUserDefaults standardUserDefaults]setObject:[responseDictionary objectForKey:@"full_name"] forKey:@"full_name"];
                                [[NSUserDefaults standardUserDefaults]setObject:[responseDictionary objectForKey:@"rating"] forKey:@"rating"];
                                [[NSUserDefaults standardUserDefaults]setObject:[responseDictionary objectForKey:@"premium_user"] forKey:@"premium_user"];
                                [[NSUserDefaults standardUserDefaults]setObject:[responseDictionary objectForKey:@"mobile"] forKey:@"mobile"];
                                
                                
                                [[NSUserDefaults standardUserDefaults] synchronize];
                                [[UIApplication sharedApplication] setStatusBarStyle:UIStatusBarStyleLightContent animated:YES];
                                NSLog(@"USER_IDDDDDD : %@", [[NSUserDefaults standardUserDefaults] objectForKey:@"USERID"]);
                                
                                [self addingDeviceForDeviceToken];
                                [delegate getProfileInfo];
                                
                                delegate.tabViewControllerObj = [[TabViewController alloc]initWithNibName:@"TabViewController" bundle:nil];
                                if([[responseDictionary objectForKey:@"user_id"]isEqualToString:[responseDictionary objectForKey:@"user_name"]])
                                {
                                    //                [self alertControlForTwitter];
                                }
                                else
                                {
                                    delegate.tabID = 0;
                                    delegate.tabViewControllerObj = [[TabViewController alloc]initWithNibName:@"TabViewController" bundle:nil];
                                    delegate.navi = [[AHKNavigationController alloc]initWithRootViewController:delegate.tabViewControllerObj];
                                    [self stopLoading];
                                    [delegate.navi setNavigationBarHidden:YES];
                                    delegate.window.rootViewController = delegate.navi;
                                    [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleLightContent;
                                    
                                }
                            });
                            
                        });
                    }else if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"false"]) {
                        
                        
                        dispatch_async(dispatch_get_main_queue(), ^{
                            
                            UIAlertView *alert = [[UIAlertView alloc] initWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                                                            message:[responseDictionary objectForKey:@"message"]
                                                                           delegate:self
                                                                  cancelButtonTitle:[delegate.languageDict objectForKey:@"ok"]
                                                                  otherButtonTitles:nil];
                            [alert show];
                            
                        });
                    }
                    else{
                        
                        dispatch_async(dispatch_get_main_queue(), ^{
                            
                            UIAlertView *alert = [[UIAlertView alloc] initWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                                                            message:[delegate.languageDict objectForKey:@"phone_number_has_not_register_yet"]
                                                                           delegate:self
                                                                  cancelButtonTitle:[delegate.languageDict objectForKey:@"ok"]
                                                                  otherButtonTitles:nil];
                            [alert show];
                            
                        });
                        
                    }
                    
                }
                
            }];
            [dataTask resume];
        }
        
    }
}



//-(void)truecallerlogin:(NSString *) phonenumbers{


-(void)truecallerlogin:(NSString*)phonenumbers type:(NSString*)type emailid:(NSString*)email fname:(NSString*)fname lastname:(NSString*)lastname imageurl:(NSString*)imageurl{
    
    [self.view endEditing:YES];
    twitterFlag = NO;
    NSLog(@"socialloginnanam10==>%@", temail);
    if (temail!=NULL) {
        
        if (phonenumbers.length!=0)
        {
            if ([delegate connectedToNetwork] == NO)
            {
                [delegate networkError];
            }else
            {
                NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
                NSString *urlString = [NSString stringWithFormat:@"%@phonelogin",restSiteURL];
                NSURL *url = [NSURL URLWithString:urlString];
                NSString *userUpdate =[NSString stringWithFormat:@"%@&phone=%@&type=%@&email=%@&first_name=%@&last_name=%@&imageurl=%@",restAuth,phonenumbers,type,email,fname,lastname,imageurl];
                NSLog(@"ApiUrl: %@",url);
                NSLog(@"Apiparam: %@",userUpdate);
                //create the Method "GET" or "POST"
                [urlRequest setHTTPMethod:@"POST"];
                [urlRequest setURL:url];
                //Convert the String to Data
                NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
                //Apply the data to the body
                [urlRequest setHTTPBody:data1];
                
                NSURLSession *session = [NSURLSession sharedSession];
                NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
                    if(data!=nil)
                    {
                        NSError *parseError = nil;
                        NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                        NSLog(@"Response dictionary : %@",responseDictionary);
                        
                        if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                        {
                            if ([[responseDictionary objectForKey:@"User_login_status"]isEqualToString:@"true"]){
                                NSMutableDictionary *tempDict = [[NSMutableDictionary alloc]init];
                                [tempDict addEntriesFromDictionary:responseDictionary];
                                dispatch_async(dispatch_get_main_queue(), ^{
                                    
                                    NSMutableDictionary * defaultDict = [[NSMutableDictionary alloc]init];
                                    [defaultDict addEntriesFromDictionary:[tempDict objectForKey:@"result"]];
                                    
                                    NSLog(@"%@",responseDictionary);
                                    
                                    
                                    dispatch_async(dispatch_get_main_queue(), ^{
                                        
                                        [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                                        
                                        [[NSUserDefaults standardUserDefaults]setObject:[responseDictionary objectForKey:@"user_id"] forKey:@"USERID"];
                                        [[NSUserDefaults standardUserDefaults]setObject:[responseDictionary objectForKey:@"YES"] forKey:@"MEMBERFLAG"];
                                        [[NSUserDefaults standardUserDefaults]setObject:[responseDictionary objectForKey:@"user_name"] forKey:@"user_name"];
                                        [[NSUserDefaults standardUserDefaults]setObject:[responseDictionary objectForKey:@"photo"] forKey:@"photo"];
                                        [[NSUserDefaults standardUserDefaults]setObject:[responseDictionary objectForKey:@"full_name"] forKey:@"full_name"];
                                        [[NSUserDefaults standardUserDefaults]setObject:[responseDictionary objectForKey:@"rating"] forKey:@"rating"];
                                        [[NSUserDefaults standardUserDefaults]setObject:[responseDictionary objectForKey:@"premium_user"] forKey:@"premium_user"];
                                        [[NSUserDefaults standardUserDefaults]setObject:[responseDictionary objectForKey:@"mobile"] forKey:@"mobile"];
                                        
                                        
                                        [[NSUserDefaults standardUserDefaults] synchronize];
                                        [[UIApplication sharedApplication] setStatusBarStyle:UIStatusBarStyleLightContent animated:YES];
                                        NSLog(@"USER_IDDDDDD : %@", [[NSUserDefaults standardUserDefaults] objectForKey:@"USERID"]);
                                        
                                        [self addingDeviceForDeviceToken];
                                        [delegate getProfileInfo];
                                        
                                        delegate.tabViewControllerObj = [[TabViewController alloc]initWithNibName:@"TabViewController" bundle:nil];
                                        if([[responseDictionary objectForKey:@"user_id"]isEqualToString:[responseDictionary objectForKey:@"user_name"]])
                                        {
                                            //                [self alertControlForTwitter];
                                        }
                                        else
                                        {
                                            delegate.tabID = 0;
                                            delegate.tabViewControllerObj = [[TabViewController alloc]initWithNibName:@"TabViewController" bundle:nil];
                                            delegate.navi = [[AHKNavigationController alloc]initWithRootViewController:delegate.tabViewControllerObj];
                                            [self stopLoading];
                                            [delegate.navi setNavigationBarHidden:YES];
                                            delegate.window.rootViewController = delegate.navi;
                                            [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleLightContent;
                                            
                                        }
                                    });
                                    
                                });
                                
                                
                            }
                            else if ([[responseDictionary objectForKey:@"User_login_status"]isEqualToString:@"false"]) {
                                
                                [self stopLoading];
                                if ([phoneloginoption  isEqual: @"verifykit"])  {
                                    dispatch_async(dispatch_get_main_queue(), ^{
                                        //
                                        VerifyKitOptions *options = [[VerifyKitOptions alloc] initWithEnvironment: VerifyKitEnvironmentRelease logActive: YES deviceID: nil];
                                        VerifyKitInstance *kit = [[VerifyKitInstance alloc] init];
                                        UIViewController<VerifyKitObjCViewController> *controller = [kit viewControllerForLogin_objC];
                                        [controller setKitObjCDelegate: self];
                                        [self presentViewController:controller animated:YES completion:nil];
                                        turescalleremail = [responseDictionary objectForKey:@"email"];
                                        NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
                                        [defaults setObject:turescalleremail forKey:@"defaultEmail"];
                                        [defaults synchronize];
                                        
                                    });
                                    
                                }else{
                                    [self stopLoading];
                                    dispatch_async(dispatch_get_main_queue(), ^{
                                        // To ensure the key exists in the dictionary
                                        
                                        FUIAuth *authUI = [FUIAuth defaultAuthUI];
                                        authUI.delegate = self; // delegate should be retained by you!
                                        FUIPhoneAuth *phoneProvider = [[FUIPhoneAuth alloc] initWithAuthUI:authUI];
                                        authUI.providers = @[phoneProvider];
                                        [skipBtn setHidden:YES];
                                        [loginBtn setHidden:YES];
                                        [signupBtn setHidden:YES];
                                        [elseLable setHidden:YES];
                                        [seperator setHidden:YES];
                                        [phoneProvider signInWithPresentingViewController:self phoneNumber:@"+91"];
                                        turescalleremail = [responseDictionary objectForKey:@"email"];
                                        
                                        NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
                                        [defaults setObject:turescalleremail forKey:@"defaultEmail"];
                                        [defaults synchronize];
                                        NSLog(@"turescalleremailcjkkl==>%@",turescalleremail);
                                        
                                        
                                    });
                                }
                                
                            }
                            
                        }else if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"false"]) {
                            
                            
                            
                        }
                        
                        
                    }
                    
                }];
                [dataTask resume];
            }
            
        }
    }else{
        dispatch_async(dispatch_get_main_queue(), ^{
            UIAlertView *alert = [[UIAlertView alloc] initWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                                            message:[delegate.languageDict objectForKey:@"truecallersetemail"]
                                                           delegate:self
                                                  cancelButtonTitle:[delegate.languageDict objectForKey:@"ok"]
                                                  otherButtonTitles:nil];
            [alert show];
            
        });
    }
}



-(void)Verifykitsuccessapicall{
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@verifykit",restSiteURL];
    NSLog(@"Razorrequestpaymentapi=> %@", urlString);
    NSURL *url = [NSURL URLWithString:urlString];
    
    NSString *userUpdate ;
    userUpdate =[NSString stringWithFormat:@"%@&sessionId=%@",restAuth,Verifikitsessionid];
    
    NSLog(@"Razorrequestpaymentparam=> %@", userUpdate);
    
    [urlRequest setHTTPMethod:@"POST"];
    [urlRequest setURL:url];
    //Convert the String to Data
    NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
    
    //Apply the data to the body
    [urlRequest setHTTPBody:data1];
    
    NSURLSession *session = [NSURLSession sharedSession];
    NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
        NSString *storedEmail = [defaults objectForKey:@"defaultEmail"];
        if(data!=nil){
            NSError *parseError = nil;
            NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
            NSLog(@"Razorrequestpaymentresponse=> %@", responseDictionary);
            NSLog(@"veesss=> %@", [responseDictionary objectForKey:@"status"]);
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"success"])
            {
                NSString * phoneno;
                phoneno = [responseDictionary objectForKey:@"phoneNumber"];
                NSLog(@"phoneNumberchk123",phoneno);
                if (phoneno!=NULL) {
                    if(googletype)
                    {
                        NSLog(@"googletypechk");
                        dispatch_async(dispatch_get_main_queue(), ^{
                            NSLog(@"socialloginDictchk1");
                            if([delegate.socialloginDict count] !=0 )
                            {
                                NSLog(@"socialloginDictchk2");
                                //socialapp login
                                [delegate.socialloginDict setObject:phoneno forKey:@"phone_no"];
                                NSLog(@"userdetailarray sociallogin==>%@",delegate.socialloginDict);
                                [self socialSignIn:@"google" sID:[delegate.socialloginDict objectForKey:@"id"] sFname:[delegate.socialloginDict objectForKey:@"firstname"] sLname:[delegate.socialloginDict objectForKey:@"lastname"] sMail:[delegate.socialloginDict objectForKey:@"email"] imageurl:[delegate.socialloginDict objectForKey:@"imageurl"] phoneNumber:[delegate.socialloginDict objectForKey:@"phone_no"]];
                            }
                        });
                        
                    }
                    else if(facebooktype){
                        NSLog(@"facebooktype");
                        if([delegate.socialloginFBDict count] !=0 )
                        {
                            NSLog(@"socialloginFBDict");
                            //socialappFB login
                            [delegate.socialloginFBDict setObject:phoneno forKey:@"phone_no"];
                            NSLog(@"userdetailarrayFB sociallogin==>%@",delegate.socialloginFBDict);
                            [self socialSignIn:@"facebook" sID:[delegate.socialloginFBDict objectForKey:@"id"] sFname:[delegate.socialloginFBDict objectForKey:@"firstname"] sLname:[delegate.socialloginFBDict objectForKey:@"lastname"] sMail:[delegate.socialloginFBDict objectForKey:@"email"] imageurl:[delegate.socialloginFBDict objectForKey:@"imageurl"] phoneNumber:[delegate.socialloginFBDict objectForKey:@"phone_no"]];
                        }
                    }
                    
                    else if(truecallertype){
                        NSLog(@"truecallertype");
                        NSLog(@"TruecallerDict");
                        [self socialSignIn:@"truecallerlogin" sID:@"" sFname:tfname sLname:tlname sMail:storedEmail imageurl:timageurl phoneNumber:phoneno];
                            truecallertype = NO;
                            storedEmail = @"";
                    }
                    //
                    else{
                        NSLog(@"elsechk");
                        //Mobile login
                        [self Phonelogin:phoneno];
                    }
                }
                
            }else{
                dispatch_async(dispatch_get_main_queue(), ^{
                });
            }
        }
    }];
    [dataTask resume];
}


- (void)didFailWith:(VerifyKitNSError *)nsError{
    NSLog(@"%@error1", nsError.description);
    NSLog(@"%@error2", nsError.localizedDescription);
    
}

//initWithDomain
- (void)didSuccessWith:(NSString * _Nonnull)sessionCode {
    Verifikitsessionid = sessionCode;
    [self Verifykitsuccessapicall];
    NSLog(@"%@printsessionCode", sessionCode);
}

//truecallersdk

- (void)didReceiveTrueProfile:(nonnull TCTrueProfile *)profile {
    NSLog(@"%@didReceiveTrueProfile",profile.firstName);
    NSLog(@"%@didReceiveTrueProfileurl",profile.avatarURL);
    NSLog(@"%@didReceiveTrueProfileurl",profile.email);
    //    if(googletype)
    //    {
    //
    //        if([delegate.socialloginDict count] !=0 )
    //        {
    //            //socialapp login
    //            [delegate.socialloginDict setObject:profile.phoneNumber forKey:@"phone_no"];
    //
    //            NSLog(@"userdetailarray sociallogin==>%@",delegate.socialloginDict);
    //
    //            [self socialSignIn:@"google" sID:[delegate.socialloginDict objectForKey:@"id"] sFname:[delegate.socialloginDict objectForKey:@"firstname"] sLname:[delegate.socialloginDict objectForKey:@"lastname"] sMail:[delegate.socialloginDict objectForKey:@"email"] imageurl:[delegate.socialloginDict objectForKey:@"imageurl"] phoneNumber:[delegate.socialloginDict objectForKey:@"phone_no"]];
    //
    //        }
    //    }else{
    
    //    }
    tphonenumber = profile.phoneNumber;
    tfname = profile.firstName;
    tlname = profile.lastName;
    temail = profile.email;
    // Example of initializing a dictionary and setting values
    NSLog(@"socialloginnanam==>%@", temail);
    timageurl = profile.avatarURL;
    //    [self truecallerlogin:profile.phoneNumber];
    
    [self truecallerlogin:profile.phoneNumber type:@"truecallerlogin" emailid:profile.email fname:profile.firstName lastname:profile.lastName imageurl:profile.avatarURL];
    truecallertype = YES;
    
}
- (void)didFailToReceiveTrueProfileWithError:(nonnull TCError *)error {
    NSLog(@"%@didReceiveTrueProfile",error.localizedDescription);
    dispatch_async(dispatch_get_main_queue(), ^{
        UIAlertView *alert = [[UIAlertView alloc] initWithTitle:NSLocalizedString(@"alert", nil)
                                                        message:error.localizedDescription
                                                       delegate:self
                                              cancelButtonTitle:NSLocalizedString(@"ok", nil)
                                              otherButtonTitles:nil];
        [alert show];
    });
}

//didReceiveTrueProfileResponse

@end






