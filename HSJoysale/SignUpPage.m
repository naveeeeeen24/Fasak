//
//  SignUpPage.m
//  HSJoysale
//
//  Created by BTMANI on 18/12/14.
//  Copyright (c) 2014 BTMANI. All rights reserved.
//

#import "SignUpPage.h"
#import "AppDelegate.h"
#import "welcomeScreen.h"
#import "TabViewController.h"
#import "SignInFrontPage.h"
#import <IQKeyboardManager/IQKeyboardManager.h>
#import <TrueSDK/TrueSDK.h>

@import VerifyKit;

@interface SignUpPage ()

@end
@interface SignUpPage ()<VerifyKitObjCDelegate>
@end
@interface SignUpPage ()<TCTrueSDKDelegate>
@end
@implementation SignUpPage

- (void)viewDidLoad {
    [super viewDidLoad];

    // Initialization
    [self.safeView setHidden:YES];
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    phoneloginoption = [delegate.adminDict objectForKey:@"phoneloginoption"];
    // Appearance
    [TCTrueSDK sharedManager].delegate = self;
    if (isAboveiOSVersion7)
    {
        self.edgesForExtendedLayout = UIRectEdgeNone;
    }
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [self.view setFrame:CGRectMake(0,0,delegate.windowWidth,delegate.windowHeight+100)];
    
    firstTime = NO;
    
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(keyboardFrameDidChange:)
                                                 name:UIKeyboardWillChangeFrameNotification object:nil];

    [self.view setBackgroundColor:whitecolor];
    [self.mainView setBackgroundColor:whitecolor];
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [self.navigationController setNavigationBarHidden:YES];
//    self.navigationController.interactivePopGestureRecognizer.delegate = self;
    [skipBtn.titleLabel setFont:ButtonFont];
    skipBtn.imageEdgeInsets = UIEdgeInsetsMake(8, 0, 8, 0);
   
    //Functionality
    numberOfSpaces = 0;
    verifyphoneno = @"";
    phonenoCheck = NO;

    //Fuction call
   // [self configLocationManager];
    [self setFrame];
    [self loadingIndicator];
    
    
//    IQToolbar *toolbar = emailTextField.keyboardToolbar;
//    toolbar.barTintColor = UIColor.redColor;
}
-(void)keyboardFrameDidChange:(NSNotification*)notification
{
   
    NSDictionary* info = [notification userInfo];
    kKeyBoardFrame = [[info objectForKey:UIKeyboardFrameEndUserInfoKey] CGRectValue];
    [UIView beginAnimations:nil context:NULL];
    [UIView setAnimationBeginsFromCurrentState:YES];
    [UIView setAnimationDuration:0.3];
    // [_mainView setFrame:CGRectMake(0,0,delegate.windowWidth,delegate.windowHeight-kKeyBoardFrame.size.height)];
    [UIView commitAnimations];
    

    
}

#pragma mark - for backNavigation
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldBeRequiredToFailByGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer
{
    return YES;
}
#pragma mark - Set Frame to main view

-(void) setFrame
{
    float percentage = (delegate.windowHeight*1)/100;
    
    [_mainView setFrame:CGRectMake(0,0,delegate.windowWidth,delegate.windowHeight)];
    
    [logoTextLabel setFrame:CGRectMake(30,(percentage*15)-40,delegate.windowWidth-60,40)];
    [descriptionLabel setFrame:CGRectMake(20,logoTextLabel.frame.size.height+logoTextLabel.frame.origin.y,delegate.windowWidth-40,percentage*5)];
    
    [emailTextField setFrame:CGRectMake(20,descriptionLabel.frame.size.height+descriptionLabel.frame.origin.y+40,delegate.windowWidth-40,40)];
    [usernameTextField setFrame:CGRectMake(20,emailTextField.frame.size.height+emailTextField.frame.origin.y+30,delegate.windowWidth-40,40)];
    [fullnameTextField setFrame:CGRectMake(20,usernameTextField.frame.size.height+usernameTextField.frame.origin.y+30,delegate.windowWidth-40,40)];
    [mobile setFrame:CGRectMake(20, fullnameTextField.frame.size.height+fullnameTextField.frame.origin.y+35, delegate.windowWidth-40, 40)];
    [passwordTextField setFrame:CGRectMake(20,mobile.frame.size.height+mobile.frame.origin.y+30,delegate.windowWidth-40,40)];
    [cnfpasswordTextField setFrame:CGRectMake(20,passwordTextField.frame.size.height+passwordTextField.frame.origin.y+30,delegate.windowWidth-40,40)];
    [locationTextField setFrame:CGRectMake(20, cnfpasswordTextField.frame.size.height+cnfpasswordTextField.frame.origin.y+30, delegate.windowWidth-40, 50)];
//    [locationSelectLabel setFrame:CGRectMake(20,cnfpasswordTextField.frame.size.height+cnfpasswordTextField.frame.origin.y+30,delegate.windowWidth-40,38)];

    

    [emailPHLabel setFrame:CGRectMake(20,descriptionLabel.frame.size.height+descriptionLabel.frame.origin.y+20,delegate.windowWidth-40,20)];
    [usernamePHLabel setFrame:CGRectMake(20,emailTextField.frame.size.height+emailTextField.frame.origin.y+10,delegate.windowWidth-40,20)];
    [fullnamePHLabel setFrame:CGRectMake(20,usernameTextField.frame.size.height+usernameTextField.frame.origin.y+10,delegate.windowWidth-40,20)];
    [phonenumber setFrame:CGRectMake(20,fullnameTextField.frame.size.height+fullnameTextField.frame.origin.y+10,delegate.windowWidth-40,20)];
    [passwordPHLabel setFrame:CGRectMake(20,mobile.frame.size.height+mobile.frame.origin.y+10,delegate.windowWidth-40,20)];
    [cnfpasswordPHLabel setFrame:CGRectMake(20,passwordTextField.frame.size.height+passwordTextField.frame.origin.y+10,delegate.windowWidth-40,20)];
    [locationPHLabel setFrame:CGRectMake(20,cnfpasswordTextField.frame.size.height+cnfpasswordTextField.frame.origin.y+10,delegate.windowWidth-40,20)];
    
    UIView * mapiconView = [[UIView alloc] initWithFrame:CGRectMake(20,cnfpasswordTextField.frame.size.height+cnfpasswordTextField.frame.origin.y+35,40, 40)];
    [mapiconView setBackgroundColor:whitecolor];
    mapiconView.layer.cornerRadius = 5.0f;
    mapiconView.layer.masksToBounds = true;
   
    locImageView = [[UIImageView alloc] init];
    UIImage *locimage = [UIImage imageNamed:@"location@2x.png"];
    locImageView.image = locimage;
    locImageView.frame = CGRectMake(mapiconView.frame.size.width/2-28/2, mapiconView.frame.size.height/2 - 28/2, 28, 28);
    
    [_mainView addSubview:mapiconView];
    [mapiconView addSubview:locImageView];
        
    locationlbl = [[[UILabel alloc]init]autorelease];
    [_mainView addSubview:locationlbl];
    [locationlbl setTextColor:graycolor];
    [locationlbl setFont:[UIFont fontWithName:appFontRegular size:16]];
    [locationlbl setNumberOfLines:2];
    [locationlbl setFrame:CGRectMake(mapiconView.frame.size.width+mapiconView.frame.origin.x+10,cnfpasswordTextField.frame.size.height+cnfpasswordTextField.frame.origin.y+30,280,47)];
        [locationlbl setText:@"Pick Your Location"];

    //  [locationBtn addTarget:self action:@selector(changeLocation) forControlEvents:UIControlEventTouchUpInside];
    [locationBtn addTarget:self action:@selector(LocationTapped) forControlEvents:UIControlEventTouchUpInside];
    [locationBtn setFrame:CGRectMake(20,cnfpasswordTextField.frame.size.height+cnfpasswordTextField.frame.origin.y+32,delegate.windowWidth-40,42)];
    [_mainView addSubview:locationBtn];
    [registerBtn setFrame:CGRectMake(20,locationBtn.frame.size.height+locationBtn.frame.origin.y+20,delegate.windowWidth-40,40)];
    [loginBtn setFrame:CGRectMake(20,registerBtn.frame.size.height+registerBtn.frame.origin.y+10,delegate.windowWidth-40,40)];
    
    [registerBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:17]];
    [loginBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:17]];
    
    [registerBtn.layer setCornerRadius:5];
    [loginBtn.layer setCornerRadius:5];
    [registerBtn setTitleColor:loginColor forState:UIControlStateNormal];

    [registerBtn.layer setMasksToBounds:YES];
    [loginBtn.layer setMasksToBounds:YES];
    if (is_iPhoneX) {
        [skipBtn setFrame:CGRectMake(0,45,50,40)];
    }else{
    [skipBtn setFrame:CGRectMake(0,30,40,40)];
    }
    [skipBtn setImage:[UIImage imageNamed:@"back_btn_login.png"] forState:UIControlStateNormal];
    
    
    [registerBtn setTitle:[delegate.languageDict objectForKey:@"register"] forState:UIControlStateNormal];
    [loginBtn setTitle:[delegate.languageDict objectForKey:@"already_member_login"] forState:UIControlStateNormal];
    [registerBtn setBackgroundColor:AppThemeColor];
    [descriptionLabel setText:[delegate.languageDict objectForKey:@"startmaking"]];
    [logoTextLabel setText:[delegate.languageDict objectForKey:@"register"]];
    
    [fullnameTextField setTag:8];
    [usernameTextField setTag:9];
    [emailTextField setTag:10];
    [passwordTextField setTag:11];
    [cnfpasswordTextField setTag:12];

    [fullnamePHLabel setText:[delegate.languageDict objectForKey:@"fullname"]];
    [usernamePHLabel setText:[delegate.languageDict objectForKey:@"username"]];
    [emailPHLabel setText:[delegate.languageDict objectForKey:@"email"]];
    [phonenumber setText:[delegate.languageDict objectForKey:@"number"]];
    [passwordPHLabel setText:[delegate.languageDict objectForKey:@"password"]];
    [cnfpasswordPHLabel setText:[delegate.languageDict objectForKey:@"confirmpassword"]];
    [locationPHLabel setText:[delegate.languageDict objectForKey:@"location"]];
    
    if([delegate.languageSelected isEqualToString:@"Arabic"]){
        [fullnameTextField setTextAlignment:NSTextAlignmentRight];
        [usernameTextField setTextAlignment:NSTextAlignmentRight];
        [emailTextField setTextAlignment:NSTextAlignmentRight];
        [passwordTextField setTextAlignment:NSTextAlignmentRight];
        [cnfpasswordTextField setTextAlignment:NSTextAlignmentRight];
        [mobile setTextAlignment:NSTextAlignmentRight];
        [locationSelectLabel setTextAlignment:NSTextAlignmentRight];
        
        [fullnamePHLabel setTextAlignment:NSTextAlignmentRight];
        [usernamePHLabel setTextAlignment:NSTextAlignmentRight];
        [emailPHLabel setTextAlignment:NSTextAlignmentRight];
        [passwordPHLabel setTextAlignment:NSTextAlignmentRight];
        [cnfpasswordPHLabel setTextAlignment:NSTextAlignmentRight];
        [phonenumber setTextAlignment:NSTextAlignmentRight];
        [locationPHLabel setTextAlignment:NSTextAlignmentRight];
}
    loginBtn.contentHorizontalAlignment=UIControlContentHorizontalAlignmentCenter;
    
    [_mainView setContentSize:CGSizeMake(0,loginBtn.frame.size.height+loginBtn.frame.origin.y+20)];
    [skipBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];

    [self settingColorForField];
}
-(void)viewWillAppear:(BOOL)animated{
/*
    if(phonenoCheck){
        mobile.text = verifyphoneno;
        phonenoCheck = NO;
    }
    */
[super viewWillAppear:YES];


}

-(void) settingColorForField
{
    [descriptionLabel setFont:[UIFont fontWithName:appFontRegular size:16.0]];
    [logoTextLabel setFont:[UIFont fontWithName:appFontBold size:30.0]];
    [logoTextLabel setTextColor:headercolor];
    [descriptionLabel setTextColor:headercolor];

    [skipBtn setTitleColor:headercolor forState:UIControlStateNormal];
    [skipBtn setTitleColor:headercolor forState:UIControlStateSelected];

    
//    loginBtn.layer.borderWidth = 1;
//    loginBtn.layer.borderColor = SignSignupTextColor.CGColor;
    [loginBtn setTitleColor:AppThemeColor forState:UIControlStateNormal];
    [loginBtn setTitleColor:AppThemeColor forState:UIControlStateSelected];
    [loginBtn setBackgroundColor:loginColor];

    
    [emailTextField setBackgroundColor:[UIColor clearColor]];
    emailTextField.selectedLineColor = lineviewColor;
    emailTextField.placeHolderColor = SignSignupTextColor;
    emailTextField.selectedPlaceHolderColor = SignSignupTextColor;
    emailTextField.textColor = headercolor;
    emailTextField.lineColor = SignSignupTextColor;
    [emailTextField setFont:[UIFont fontWithName:appFontRegular size:18]];

    
    [fullnameTextField setBackgroundColor:[UIColor clearColor]];
    fullnameTextField.selectedLineColor = lineviewColor;
    fullnameTextField.placeHolderColor = SignSignupTextColor;
    fullnameTextField.selectedPlaceHolderColor = SignSignupTextColor;
    fullnameTextField.textColor = headercolor;
    fullnameTextField.lineColor = SignSignupTextColor;
    [fullnameTextField setFont:[UIFont fontWithName:appFontRegular size:18]];

    
    [usernameTextField setBackgroundColor:[UIColor clearColor]];
    usernameTextField.selectedLineColor = lineviewColor;
    usernameTextField.placeHolderColor = SignSignupTextColor;
    usernameTextField.selectedPlaceHolderColor = SignSignupTextColor;
    usernameTextField.textColor = headercolor;
    usernameTextField.lineColor = SignSignupTextColor;
    [usernameTextField setFont:[UIFont fontWithName:appFontRegular size:18]];

    
    [passwordTextField setBackgroundColor:[UIColor clearColor]];
    passwordTextField.selectedLineColor = lineviewColor;
    passwordTextField.placeHolderColor = SignSignupTextColor;
    passwordTextField.selectedPlaceHolderColor = SignSignupTextColor;
    passwordTextField.textColor = headercolor;
    passwordTextField.lineColor = SignSignupTextColor;
    [passwordTextField setFont:[UIFont fontWithName:appFontRegular size:18]];

    
    [cnfpasswordTextField setBackgroundColor:[UIColor clearColor]];
    cnfpasswordTextField.selectedLineColor = lineviewColor;
    cnfpasswordTextField.placeHolderColor = SignSignupTextColor;
    cnfpasswordTextField.selectedPlaceHolderColor = SignSignupTextColor;
    cnfpasswordTextField.textColor = headercolor;
    cnfpasswordTextField.lineColor = SignSignupTextColor;
    [cnfpasswordTextField setFont:[UIFont fontWithName:appFontRegular size:18]];
    
    
    [locationTextField setBackgroundColor:[UIColor clearColor]];
    locationTextField.selectedLineColor = lineviewColor;
//    locationTextField.placeHolderColor = SignSignupTextColor;
//    locationTextField.selectedPlaceHolderColor = SignSignupTextColor;
//    locationTextField.textColor = headercolor;
    locationTextField.lineColor = SignSignupTextColor;
//    [locationTextField setFont:[UIFont fontWithName:appFontRegular size:18]];
    
    [mobile setBackgroundColor:[UIColor clearColor]];
    mobile.selectedLineColor = lineviewColor;
    mobile.placeHolderColor = SignSignupTextColor;
    mobile.selectedPlaceHolderColor = SignSignupTextColor;
    mobile.textColor = headercolor;
    mobile.lineColor = SignSignupTextColor;
    [mobile setFont:[UIFont fontWithName:appFontRegular size:18]];

    
    [usernamePHLabel setFont:[UIFont fontWithName:appFontRegular size:16]];
    [fullnamePHLabel setFont:[UIFont fontWithName:appFontRegular size:16]];
    [emailPHLabel setFont:[UIFont fontWithName:appFontRegular size:16]];
    [passwordPHLabel setFont:[UIFont fontWithName:appFontRegular size:16]];
    [cnfpasswordPHLabel setFont:[UIFont fontWithName:appFontRegular size:16]];
    [phonenumber setFont:[UIFont fontWithName:appFontRegular size:16]];
    [locationPHLabel setFont:[UIFont fontWithName:appFontRegular size:16]];
    [locationSelectLabel setFont:[UIFont fontWithName:appFontRegular size:16]];

    [usernamePHLabel setTextColor:graycolor];
    [fullnamePHLabel setTextColor:graycolor];
    [emailPHLabel setTextColor:graycolor];
    [passwordPHLabel setTextColor:graycolor];
    [cnfpasswordPHLabel setTextColor:graycolor];
    [phonenumber setTextColor:graycolor];
    [locationPHLabel setTextColor:graycolor];
    
    
}

//fetch location --->

-(void)LocationTapped{
    
   // [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
    if (![locationlbl.text isEqualToString:@"Pick Your Location"]) {
        [locationManager stopUpdatingLocation];
    }else{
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
       
//            NSLog(@"Current locatation is ..... : %@",[[NSUserDefaults standardUserDefaults]objectForKey:@"profile_location"]);
//            [locationlbl setText:[[NSUserDefaults standardUserDefaults] objectForKey:@"profile_location"]];
//            [locationlbl setTextColor:headercolor];
  
    }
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
            NSArray *lines = addressObj.lines;
            NSLog(@"Full Address = %@",[NSString stringWithFormat:@"%@",lines[0]]);
//            if ([lines count] > 0) {
//                NSString *firstLine = [lines objectAtIndex:0];
//                NSArray *separatedParts = [firstLine componentsSeparatedByString:@","];
//                if ([separatedParts count] > 1) {
//                    NSArray *modifiedParts = [separatedParts subarrayWithRange:NSMakeRange(1, [separatedParts count] - 1)];
//                    modifiedAddress = [modifiedParts componentsJoinedByString:@","];
//                    NSLog(@"%@Msdckingggg", modifiedAddress);
//                }
//                else
//                {
//                    modifiedAddress = firstLine;
//                }
//            }
            
            NSString * tempLocation = @"";
            if (addressObj.thoroughfare!=NULL)
            {
                tempLocation = addressObj.thoroughfare;
            }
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

            modifiedAddress = [NSString stringWithFormat:@"%@",tempLocation];
            NSLog(@"%@modifiedAddresschkin",tempLocation);

            
            //ads
            
            [[NSUserDefaults standardUserDefaults]setObject:[addressObj.lines objectAtIndex:0] forKey:@"fetchcurrent_location"];
//            [[NSUserDefaults standardUserDefaults]setObject:[NSString stringWithFormat:@"%f", addressObj.coordinate.latitude]  forKey:@"fetchcurrent_lat"];
//            [[NSUserDefaults standardUserDefaults]setObject:[NSString stringWithFormat:@"%f", addressObj.coordinate.longitude] forKey:@"fetchcurrent_lng"];
            NSLog(@"Current locatation is : %@",[[NSUserDefaults standardUserDefaults]objectForKey:@"fetchcurrent_location"]);
            NSLog(@"Profile city is : %@",[[NSUserDefaults standardUserDefaults]objectForKey:@"profile_city"]);
            NSLog(@"Profile state is : %@",[[NSUserDefaults standardUserDefaults]objectForKey:@"profile_state"]);
            NSLog(@"Profile country is : %@",[[NSUserDefaults standardUserDefaults]objectForKey:@"profile_country"]);
           
            
            [locationlbl setText:modifiedAddress];
            [locationlbl setTextColor:headercolor];

            [self stopLoading];
        }
    }];
}

//#pragma mark change language
//
//-(void) changeLocation
//{
//    delegate.signupEnable = YES;
//    [self.view endEditing:YES];
//    CLAuthorizationStatus status = [CLLocationManager authorizationStatus];
//    // If the status is denied or only granted for when in use, display an alert
//    if ( status == kCLAuthorizationStatusDenied) {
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
//                                        [[UIApplication sharedApplication] openURL:[NSURL  URLWithString:UIApplicationOpenSettingsURLString] options:@{} completionHandler:nil];
//
//                                    }];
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
//     PickLocation * mapViewObj = [[PickLocation alloc] initWithNibName:@"PickLocation" bundle:nil];
//        mapViewObj.view_from = @"signup";
//        UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:mapViewObj];
//        [nav setModalPresentationStyle:UIModalPresentationOverFullScreen];
//        mapViewObj.delegate = self;
//
//        [self presentViewController:nav animated:true completion:nil];
//        [mapViewObj release];
//    }
//}
//- (void)dismissWithLocation:(NSString *)address lat:(CGFloat)lat lng:(CGFloat)lng{
//    NSLog(@"address %@",address);
////    [locationPHLabel setText:[[delegate.languageDict objectForKey:@"location"] uppercaseString]];
//
//               UILabel * locationlbl = [[[UILabel alloc]init]autorelease];
//               if ([[[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_address"] isEqualToString:@""])
//               {
//                   [locationSelectLabel setText:[delegate.languageDict objectForKey:@"change_location"]];
//               }
//               else if ([[[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_address"] isEqualToString:@"WorldWide"]){
//                   [locationSelectLabel setText:[delegate.languageDict valueForKey:@"WorldWide"]];
//               }else{
//                   [locationSelectLabel setText:[[NSUserDefaults standardUserDefaults] valueForKey:@"selected_address"]];
//               }
//               [locationlbl setFont:[UIFont fontWithName:appFontRegular size:delegate.headingSize]];
//               [locationlbl setTextAlignment:NSTextAlignmentLeft];
//               [locationlbl setFrame:CGRectMake(15, 32, delegate.windowWidth-30 , 30)];
//               [locationlbl setBackgroundColor:clearcolor];
//
////    [locationSelectLabel setText:[[NSUserDefaults standardUserDefaults] valueForKey:@"profile_location"]];
//}


#pragma mark - Loading Progresswheel Initialize

-(void) loadingIndicator
{
    _multiColorLoader=[[BLMultiColorLoader alloc]init];
    _multiColorLoader.lineWidth = 4.0;
    _multiColorLoader.colorArray = [NSArray arrayWithObjects:JoysaleColor, nil];
    [_multiColorLoader setFrame:CGRectMake((delegate.windowWidth-15)/2, (delegate.windowHeight-150)/2, 30, 30)];
    [_multiColorLoader startAnimation];
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
    [self.view addSubview:_multiColorLoader];
}
-(void) startLoadig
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

#pragma mark - Redirect to mainviewController

- (IBAction)skipBtnTapped:(id)sender {
    delegate.tabID = 0;
    welcomeScreen * signupPageObj = [[welcomeScreen alloc]initWithNibName:@"welcomeScreen" bundle:nil];
    signupPageObj.modalPresentationStyle = UIModalPresentationFullScreen;
    [self presentViewController:signupPageObj animated:YES completion:nil];

   // [delegate.tabViewControllerObj.tabBarController selectTab:0];
}

#pragma mark - TextField Delegate

-(void) textFieldDidBeginEditing:(UITextField *)textField
{
    
    if (textField == mobile) {
        
        //mobile.text = @"8124206746";
        [self.view endEditing:YES];
//        FUIAuth *authUI = [FUIAuth defaultAuthUI];
//        authUI.delegate = self; // delegate should be retained by you!
//        FUIPhoneAuth *phoneProvider = [[FUIPhoneAuth alloc] initWithAuthUI:authUI];
//        authUI.providers = @[phoneProvider];
//        [phoneProvider signInWithPresentingViewController:self phoneNumber:nil];
        
        
        [self MobileNumberAuthentication:textField.text];

    }
    
    if (firstTime)
    {
        if ([phoneloginoption  isEqual: @"verifykit"] ||  ([phoneloginoption  isEqual: @"truecallerlogin"]))  {
            
            
        }else{
            [UIView beginAnimations:nil context:NULL];
            [UIView setAnimationBeginsFromCurrentState:YES];
            [UIView setAnimationDuration:0.3];
            
            [_mainView setContentOffset:CGPointMake(0,textField.frame.origin.y-kKeyBoardFrame.size.height)];
        }
   
   
    }
    else
    {
        firstTime = YES;
    }
    
   /* if (textField.tag==10)
    {
        [_mainView setFrame:CGRectMake(0,0,delegate.windowWidth,delegate.windowHeight)];
    }
    else if (textField.tag==11)
    {
        [_mainView setFrame:CGRectMake(0,-100,delegate.windowWidth,delegate.windowHeight)];
    }
    else if (textField.tag==12)
    {
        [self.view setFrame:CGRectMake(0,-160,delegate.windowWidth,delegate.windowHeight)];
    }
    else
    {
        [self.view setFrame:CGRectMake(0,0,delegate.windowWidth,delegate.windowHeight)];
    }*/
    [UIView commitAnimations];
}


-(void)textFieldDidEndEditing:(UITextField *)textField
{
    [UIView beginAnimations:nil context:NULL];
    [UIView setAnimationBeginsFromCurrentState:YES];
    [UIView setAnimationDuration:0.3];
    [_mainView setContentOffset:CGPointMake(0,0)];
    [_mainView setFrame:CGRectMake(0,0,delegate.windowWidth,delegate.windowHeight)];


    [UIView commitAnimations];
}

-(BOOL)textFieldShouldReturn:(UITextField *)textField
{
    [textField resignFirstResponder];
    return YES;
}

- (BOOL) textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string {
    NSString *resultText = [textField.text stringByReplacingCharactersInRange:range
                                                                   withString:string];
    if (textField == fullnameTextField)
    {
        NSCharacterSet *whitespace = [NSCharacterSet whitespaceAndNewlineCharacterSet];
        if ([string rangeOfCharacterFromSet:whitespace].location != NSNotFound)
        {
            numberOfSpaces = numberOfSpaces+1;
            if (numberOfSpaces > 1)
            {
                
                UIAlertController * alert = [UIAlertController
                                             alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                             message:[delegate.languageDict objectForKey:@"More than one space not allowed"]
                                             preferredStyle:UIAlertControllerStyleAlert];
                UIAlertAction* yesButton = [UIAlertAction
                                            actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                            style:UIAlertActionStyleDefault
                                            handler:^(UIAlertAction * action) {
                                            }];
                [alert addAction:yesButton];
                [self presentViewController:alert animated:YES completion:nil];
         
                return NO;
            }
        }
        else
        {
            numberOfSpaces = 0;
            return YES;
        }
    }
    if (textField == passwordTextField)
    {
        if([delegate.Passwordfilter containsString:string] || string.length==0)
        {
            return resultText.length <= 30;
        }
        else
        {
            return false;
        }
    }
    if (textField == cnfpasswordTextField)
    {
        if([delegate.Passwordfilter containsString:string] || string.length==0)
        {
            return resultText.length <= 30;
        }
        else
        {
            return false;
        }
    }
    else if (textField == usernameTextField)
    {
        NSCharacterSet *whitespace = [NSCharacterSet whitespaceAndNewlineCharacterSet];
        if ([string rangeOfCharacterFromSet:whitespace].location != NSNotFound)
        {
            numberOfSpaces = numberOfSpaces+1;
            if (numberOfSpaces > 0)
            {
                
                UIAlertController * alert = [UIAlertController
                                             alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                             message:[delegate.languageDict objectForKey:@"Space not allowed"]
                                             preferredStyle:UIAlertControllerStyleAlert];
                UIAlertAction* yesButton = [UIAlertAction
                                            actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                            style:UIAlertActionStyleDefault
                                            handler:^(UIAlertAction * action) {
                                            }];
                [alert addAction:yesButton];
                [self presentViewController:alert animated:YES completion:nil];
             
                return NO;
            }
        }
        else
        {
            numberOfSpaces = 0;
            return YES;
        }
    }
    else
    {
        return YES;
    }
    if(textField.tag==8){
        if([delegate.fullnamefilter containsString:string] || string.length==0){
            return resultText.length <= 30;
        }else{
            return false;
        }
    }else if(textField.tag==9){
        if([delegate.usernamefilter containsString:string] || string.length==0){
            return resultText.length <= 30;
        }else{
            return false;
        }
    }
    else{
        return resultText.length <= 50;
    }
    
    return YES;
}

#pragma mark - signup button tapped


- (IBAction)signupBtnTapped:(id)sender
{
    [usernameTextField resignFirstResponder];
    [fullnameTextField resignFirstResponder];
    [cnfpasswordTextField resignFirstResponder];
    [passwordTextField resignFirstResponder];
    [emailTextField resignFirstResponder];
    
    if (fullnameTextField.text==NULL||fullnameTextField.text.length==0)
    {
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                     message:[delegate.languageDict objectForKey:@"fullnamealert"]
                                     preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
                                    }];
        [alert addAction:yesButton];
        [self presentViewController:alert animated:YES completion:nil];
    }
    else if(fullnameTextField.text.length <3 || fullnameTextField.text.length >31)
    {
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                     message:[delegate.languageDict objectForKey:@"First name allows atleast 3 to 30 charcters"]
                                     preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
                                    }];
        [alert addAction:yesButton];
        [self presentViewController:alert animated:YES completion:nil];
        
    
    }
    else if (usernameTextField.text==NULL||usernameTextField.text.length==0)
    {
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                     message:[delegate.languageDict objectForKey:@"Please enter the Username"]
                                     preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
                                    }];
        [alert addAction:yesButton];
        [self presentViewController:alert animated:YES completion:nil];
        


    }
    else if(usernameTextField.text.length <3 || usernameTextField.text.length >31)
    {
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                     message:[delegate.languageDict objectForKey:@"Last name allows atleast 3 to 30 charcters"]
                                     preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
                                    }];
        [alert addAction:yesButton];
        [self presentViewController:alert animated:YES completion:nil];
        
    }

    else if (emailTextField.text==NULL||emailTextField.text.length==0)
    {
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                     message:[delegate.languageDict objectForKey:@"Please enter valid Email address"]
                                     preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
                                    }];
        [alert addAction:yesButton];
        [self presentViewController:alert animated:YES completion:nil];
        

    }
    else if (passwordTextField.text==NULL||passwordTextField.text.length==0)
    {
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                     message:[delegate.languageDict objectForKey:@"Please enter the password"]
                                     preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
                                    }];
        [alert addAction:yesButton];
        [self presentViewController:alert animated:YES completion:nil];
        

    }
    else if (passwordTextField.text.length<6)
    {
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                     message:[delegate.languageDict objectForKey:@"Password should be in minimum six characters"]
                                     preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
                                    }];
        [alert addAction:yesButton];
        [self presentViewController:alert animated:YES completion:nil];
        
        
    }
    else if (![delegate validateEmail:emailTextField.text])
    {
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                     message:[delegate.languageDict objectForKey:@"Please enter valid Email address"]
                                     preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
                                    }];
        [alert addAction:yesButton];
        [self presentViewController:alert animated:YES completion:nil];
        
    }else if (mobile.text.length == 0)
        {
            UIAlertController * alert = [UIAlertController
                                         alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                         message:@"Please enter valid Mobile Number"
                                         preferredStyle:UIAlertControllerStyleAlert];
            UIAlertAction* yesButton = [UIAlertAction
                                        actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                        style:UIAlertActionStyleDefault
                                        handler:^(UIAlertAction * action) {
                                        }];
            [alert addAction:yesButton];
            [self presentViewController:alert animated:YES completion:nil];
        }
    else if ([locationlbl.text isEqualToString:@"Pick Your Location"]) {
                UIAlertController * alert = [UIAlertController
                                            alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                            message:@"Please update the location Address"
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
        if ([passwordTextField.text isEqualToString:cnfpasswordTextField.text]) {
            [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
            if ([delegate connectedToNetwork] == NO)
            {
                [delegate networkError];
            }
            else
            {
                
                NSCharacterSet *set = [NSCharacterSet characterSetWithCharactersInString:@"abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLKMNOPQRSTUVWXYZ0123456789"];
                
                NSString *encodedPassword = [passwordTextField.text stringByAddingPercentEncodingWithAllowedCharacters:set];
                    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
                    NSString *urlString = [NSString stringWithFormat:@"%@signup",restSiteURL];
                    NSURL *url = [NSURL URLWithString:urlString];
                
                  NSString *userUpdate ;
                
                userUpdate =[NSString stringWithFormat:@"%@&user_name=%@&full_name=%@&email=%@&password=%@&country_name=%@&state_name=%@&city_name=%@&phone=%@&location=%@",restAuth,usernameTextField.text,fullnameTextField.text,emailTextField.text,encodedPassword,[[NSUserDefaults standardUserDefaults] valueForKey:@"profile_country"],[[NSUserDefaults standardUserDefaults] valueForKey:@"profile_state"],[[NSUserDefaults standardUserDefaults] valueForKey:@"profile_city"],mobile.text,[[NSUserDefaults standardUserDefaults]objectForKey:@"fetchcurrent_location"]];

//                if ([[[NSUserDefaults standardUserDefaults] valueForKey:@"profile_updated"]isEqualToString:@"true"]) {
//                    userUpdate =[NSString stringWithFormat:@"%@&user_name=%@&full_name=%@&email=%@&password=%@&country_name=%@&state_name=%@&city_name=%@&phone=%@",restAuth,usernameTextField.text,fullnameTextField.text,emailTextField.text,encodedPassword,[[NSUserDefaults standardUserDefaults] valueForKey:@"profile_country"],[[NSUserDefaults standardUserDefaults] valueForKey:@"profile_state"],[[NSUserDefaults standardUserDefaults] valueForKey:@"profile_city"],mobile.text];
//
//                }else{
//
//                     userUpdate =[NSString stringWithFormat:@"%@&user_name=%@&full_name=%@&email=%@&password=%@&phone=%@",restAuth,usernameTextField.text,fullnameTextField.text,emailTextField.text,encodedPassword,mobile.text];
//                }
                NSLog(@"SIGNUP request %@",url);
                NSLog(@"SIGNUP request %@",userUpdate);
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
                                    phonenoCheck = NO;
                                if([[responseDictionary objectForKey:@"message"]isEqualToString:@"account has been created, Amazing products are waiting for you, kindly login."])
                                {
                                    NSString * emailString = self->emailTextField.text;
//                                    NSString * mobile = self->mobile.text;
                                    [[NSUserDefaults standardUserDefaults]setObject:emailString forKey:@"EMAIL"];
//                                    [[NSUserDefaults standardUserDefaults]setObject:mobile forKey:@"MOBILE"];
                                    
                                    UIAlertController * alert = [UIAlertController
                                                                 alertControllerWithTitle:[delegate.languageDict objectForKey:@"success"]
                                                                 message:[responseDictionary objectForKey:@"message"]
                                                                 preferredStyle:UIAlertControllerStyleAlert];
                                    UIAlertAction* yesButton = [UIAlertAction
                                                                actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                                style:UIAlertActionStyleDefault
                                                                handler:^(UIAlertAction * action) {
                                                                    
                                                                    welcomeScreen * signinPageObj = [[welcomeScreen alloc]initWithNibName:@"welcomeScreen" bundle:nil];
                                        signinPageObj.modalPresentationStyle = UIModalPresentationFullScreen;
                                                                    
                                                                    [self presentViewController:signinPageObj animated:YES completion:nil];
                                                                    [signinPageObj release];
                                                                }];
                                    [alert addAction:yesButton];
                                    [self presentViewController:alert animated:YES completion:nil];

                                }
                                else
                                {
                                    
                                    UIAlertController * alert = [UIAlertController
                                                                 alertControllerWithTitle:[delegate.languageDict objectForKey:@"success"]
                                                                 message:[delegate.languageDict objectForKey:@"signup_true_response"]
                                                                 preferredStyle:UIAlertControllerStyleAlert];
                                    UIAlertAction* yesButton = [UIAlertAction
                                                                actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                                style:UIAlertActionStyleDefault
                                                                handler:^(UIAlertAction * action) {
                                                                    welcomeScreen * signinPageObj = [[welcomeScreen alloc]initWithNibName:@"welcomeScreen" bundle:nil];
                                        signinPageObj.modalPresentationStyle = UIModalPresentationFullScreen;

                                                                    
                                                                    [self presentViewController:signinPageObj animated:YES completion:nil];
                                                                    [signinPageObj release];
                                                                }];
                                    [alert addAction:yesButton];
                                    [self presentViewController:alert animated:YES completion:nil];
    
                                }
                                    [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                                });
                            }
                            else if (responseDictionary==nil)
                            {
                                dispatch_async(dispatch_get_main_queue(), ^{
                                    NSString * message =@"" ;
                                                                    message= [delegate.languageDict objectForKey:@"username_already_exists"];
                                                                   passwordTextField.text = @"";
                                                                   cnfpasswordTextField.text = @"";
                                                                   UIAlertController * alert = [UIAlertController
                                                                                                alertControllerWithTitle:[delegate.languageDict objectForKey:@"failed"]
                                                                                                message:message
                                                                                                preferredStyle:UIAlertControllerStyleAlert];
                                                                   UIAlertAction* yesButton = [UIAlertAction
                                                                                               actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                                                               style:UIAlertActionStyleDefault
                                                                                               handler:^(UIAlertAction * action) {
                                                                                               }];
                                                                   [alert addAction:yesButton];
                                                                   [self presentViewController:alert animated:YES completion:nil];
                                                                   
                                                                   [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                                });
                               

                            }
                            else if (responseDictionary==nil){
                                dispatch_async(dispatch_get_main_queue(), ^{
                                    NSString * message =@"" ;
                                     message= [delegate.languageDict objectForKey:@"mobile_number_is_already_exist"];
                                    passwordTextField.text = @"";
                                    cnfpasswordTextField.text = @"";
                                    UIAlertController * alert = [UIAlertController
                                                                 alertControllerWithTitle:[delegate.languageDict objectForKey:@"failed"]
                                                                 message:message
                                                                 preferredStyle:UIAlertControllerStyleAlert];
                                    UIAlertAction* yesButton = [UIAlertAction
                                                                actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                                style:UIAlertActionStyleDefault
                                                                handler:^(UIAlertAction * action) {
                                                                }];
                                    [alert addAction:yesButton];
                                    [self presentViewController:alert animated:YES completion:nil];
                                    
                                    [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                                });
                                

                            }
                            else
                            {
                                dispatch_async(dispatch_get_main_queue(), ^{
                                NSString * message =@"" ;
                                if([[responseDictionary objectForKey:@"message"] isEqualToString:@"Sorry, unable to create user, please try again later"]){
                                    message = [delegate.languageDict objectForKey:@"unable_to_create_user"];
                                }else if([[responseDictionary objectForKey:@"message"] isEqualToString:@"Email already exists"]){
                                    message= [delegate.languageDict objectForKey:@"email_already_exists"];
                                }else if([[responseDictionary objectForKey:@"message"] isEqualToString:@"Username already exists"]){
                                    message= [delegate.languageDict objectForKey:@"username_already_exists"];
                                }else if ([[responseDictionary objectForKey:@"message"]isEqualToString:@"Phonenumber already exists"]){
                                    message = [delegate.languageDict objectForKey:@"mobile_number_is_already_exist"];
                                }else{
                                    message = [responseDictionary objectForKey:@"message"];
                                }
                                
                                    passwordTextField.text = @"";
                                    cnfpasswordTextField.text = @"";
                                    UIAlertController * alert = [UIAlertController
                                                                 alertControllerWithTitle:[delegate.languageDict objectForKey:@"failed"]
                                                                 message:message
                                                                 preferredStyle:UIAlertControllerStyleAlert];
                                    UIAlertAction* yesButton = [UIAlertAction
                                                                actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                                style:UIAlertActionStyleDefault
                                                                handler:^(UIAlertAction * action) {
                                                                }];
                                    [alert addAction:yesButton];
                                    [self presentViewController:alert animated:YES completion:nil];
                        
                                    [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                                });
                            }
                        }
                    }];
                    [dataTask resume];
                }
        }
        else
        {
            [self showAlertconroll:[delegate.languageDict objectForKey:@"Password and confirm password is not matching"]title:[delegate.languageDict objectForKey:@"error"] tag:0];
        }
    }
    
    
}


#pragma mark - Redirect to login page

- (IBAction)loginBtnTapped:(id)sender
{

    phonenoCheck = NO;

    SignInFrontPage * signupPageObj = [[SignInFrontPage alloc]initWithNibName:@"SignInFrontPage" bundle:nil];
    signupPageObj.modalPresentationStyle = UIModalPresentationFullScreen;

    [self presentViewController:signupPageObj animated:YES completion:nil];
    // [self.navigationController pushViewController:signupPageObj animated:YES];
    [signupPageObj release];
//    [self.navigationController pushViewController:signinPageObj animated:YES];
}


-(void) showAlertconroll:(NSString*)message title:(NSString*)title tag:(int)tag
{
    UIAlertController *controller = [UIAlertController alertControllerWithTitle: title
                                                                        message: message
                                                                 preferredStyle: UIAlertControllerStyleAlert];
    
    UIAlertAction *alertAction = [UIAlertAction actionWithTitle: @"Ok"
                                                          style: UIAlertActionStyleDestructive
                                                        handler: ^(UIAlertAction *action) {
                                                        }];
   
    [controller addAction: alertAction];
    [self presentViewController: controller animated: YES completion: nil];
}

-(void) showAlertconroll:(NSString*)message tag:(int)tag
{
    NSString * subject = [delegate.languageDict objectForKey:@"alert"];
    if (tag==0)
    {
        subject = [delegate.languageDict objectForKey:@"success"];
    }
    UIAlertController *controller = [UIAlertController alertControllerWithTitle: subject
                                                                        message: message
                                                                 preferredStyle: UIAlertControllerStyleAlert];
    
    UIAlertAction *alertAction = [UIAlertAction actionWithTitle: @"Ok"
                                                          style: UIAlertActionStyleDestructive
                                                        handler: ^(UIAlertAction *action) {
                                                        }];
    
    [controller addAction: alertAction];
    
    [self.view.window.rootViewController presentViewController: controller animated: YES completion: nil];
}
//[self Phonelogin:phoneno];
#pragma mark - Open Mobile Authentication
-(void)MobileNumberAuthentication:(NSString *) phoneNo{
    
    if ([phoneloginoption  isEqual: @"verifykit"])  {

            VerifyKitOptions *options = [[VerifyKitOptions alloc] initWithEnvironment: VerifyKitEnvironmentRelease logActive: YES deviceID: nil];
            VerifyKitInstance *kit = [[VerifyKitInstance alloc] init];
            UIViewController<VerifyKitObjCViewController> *controller = [kit viewControllerForLogin_objC];
            [controller setKitObjCDelegate: self];
        
            [self presentViewController:controller animated:YES completion:nil];
     
        
    } else if ([phoneloginoption  isEqual: @"truecallerlogin"])  {
        dispatch_async(dispatch_get_main_queue(), ^{
            [[TCTrueSDK sharedManager] requestTrueProfile];
        });
}
    else{
        [self.view endEditing:YES];
        FUIAuth *Auth = [FUIAuth defaultAuthUI];
        [FUIAuth defaultAuthUI].delegate = self;
    //    FUIPhoneAuth *phoneProvider = [[FUIPhoneAuth alloc] initWithAuthUI:Auth];
        FUIPhoneAuth *phoneProvider = [[FUIPhoneAuth alloc] initWithAuthUI:Auth whitelistedCountries:delegate.CountryList];
        [skipBtn setHidden:YES];
        [descriptionLabel setHidden:YES];
        [logoTextLabel setHidden:YES];
        [self.safeView setHidden:NO];
        [FUIAuth defaultAuthUI].providers = @[phoneProvider];
        [self.tabBarController.tabBar setHidden:YES];
        [phoneProvider signInWithPresentingViewController:self phoneNumber:nil];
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
       
        if(data!=nil){
            NSError *parseError = nil;
            NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
            NSLog(@"Razorrequestpaymentresponse=> %@", responseDictionary);
            NSLog(@"veesss=> %@", [responseDictionary objectForKey:@"status"]);
            
            
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"success"])
            {
                    NSString * phoneno;
                phoneno = [responseDictionary objectForKey:@"phoneNumber"];
                    NSLog(@"phoneno123=> %@", phoneno);
                dispatch_async(dispatch_get_main_queue(), ^{
                    mobile.text = phoneno;
                });
            
                
            }else{
                dispatch_async(dispatch_get_main_queue(), ^{
                });
            }
        }
    }];
    [dataTask resume];

}

- (void)authUI:(FUIAuth *)authUI didSignInWithAuthDataResult:(FIRAuthDataResult *)authDataResult error:(NSError *)error {
    if (error == nil) {
        NSString *Mynumber;
        phonenoCheck = YES;
        verifyphoneno = [NSString stringWithFormat:@"%@",authDataResult.user.phoneNumber];
        //NSString *phone;
//        mobile = authDataResult.user.phoneNumber;
        [self.safeView setHidden:YES];
        Mynumber = authDataResult.user.phoneNumber;
        //mobile.text = @"8124206746";
        mobile.text = authDataResult.user.phoneNumber;
//        mobile.text = [[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"mobile_no"];
        NSLog(@"%@number",authDataResult.user.phoneNumber);
    }
    [skipBtn setHidden:NO];
    [descriptionLabel setHidden:NO];
    [logoTextLabel setHidden:NO];

    NSLog(@"Error 1 %@",error.localizedDescription);
    
}

- (void)authUI:(FUIAuth *)authUI didSignInWithAuthDataResult:(FIRAuthDataResult *)authDataResult URL:(NSURL *)url error:(NSError *)error{
    NSLog(@"Error 2 %@",error.localizedDescription);
    [skipBtn setHidden:NO];
    [descriptionLabel setHidden:NO];
    [logoTextLabel setHidden:NO];
    if(error != nil){
        [self.safeView setHidden:YES];
    }

    
}
-(void)authUI:(FUIAuth *)authUI didFinishOperation:(FUIAccountSettingsOperationType)operation error:(NSError *)error
{
    
    
    
    NSLog(@"Error 3 %@",error.localizedDescription);
    [skipBtn setHidden:NO];
    [descriptionLabel setHidden:NO];
    [logoTextLabel setHidden:NO];

}

#pragma  mark - Dealloc and memory Warning

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}
- (void)dealloc {
    [_mainView release];
    [descriptionLabel release];
    [locationTextField release];
    [_safeView release];
    [super dealloc];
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


- (void)didReceiveTrueProfile:(nonnull TCTrueProfile *)profile {
    NSLog(@"%@signuppage123",profile.phoneNumber);
    NSLog(@"%@",profile.avatarURL);
    NSLog(@"%@",profile.email);
    dispatch_async(dispatch_get_main_queue(), ^{
    mobile.text = profile.phoneNumber;
    });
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

@end
