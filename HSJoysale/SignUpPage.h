//
//  SignUpPage.h
//  HSJoysale
//
//  Created by BTMANI on 18/12/14.
//  Copyright (c) 2014 BTMANI. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "BLMultiColorLoader.h"
#import "ACFloatingTextField.h"
//#import <FirebaseUI/FirebasePhoneAuthUI.h>
#import <FirebasePhoneAuthUI/FirebasePhoneAuthUI.h>

#import "PickLocation.h"
#import <GoogleMaps/GoogleMaps.h>
#import <GooglePlaces/GooglePlaces.h>
#import <CoreLocation/CoreLocation.h>
@class AppDelegate;

@interface SignUpPage : UIViewController<UITextFieldDelegate,UIGestureRecognizerDelegate,FUIAuthDelegate,locationDelegate,CLLocationManagerDelegate>
{
    //class Declaration
    AppDelegate * delegate;

    //UI Declaration
    IBOutlet ACFloatingTextField * emailTextField;
    IBOutlet ACFloatingTextField * usernameTextField;
    IBOutlet ACFloatingTextField * fullnameTextField;
    IBOutlet ACFloatingTextField * passwordTextField;
    IBOutlet ACFloatingTextField * cnfpasswordTextField;
    IBOutlet ACFloatingTextField *mobile;
    IBOutlet ACFloatingTextField *locationTextField;

    
    
    IBOutlet UILabel * emailPHLabel;
    IBOutlet UILabel * usernamePHLabel;
    IBOutlet UILabel * fullnamePHLabel;
    IBOutlet UILabel * passwordPHLabel;
    IBOutlet UILabel * cnfpasswordPHLabel;
    IBOutlet UILabel *phonenumber;
    IBOutlet UILabel * locationPHLabel;
    IBOutlet UILabel * locationSelectLabel;

    
    IBOutlet UIButton * loginBtn;
    IBOutlet UIButton * registerBtn;
    IBOutlet UILabel *descriptionLabel;
    IBOutlet UILabel * logoTextLabel;
    IBOutlet UIButton *skipBtn;
    IBOutlet UIButton *locationBtn;
    CLLocationManager *locationManager;
    CLLocationCoordinate2D current_location;
    CLLocationCoordinate2D location_coordinate;
    
    
    CGRect kKeyBoardFrame;
    BOOL firstTime;
    BOOL phonenoCheck;
    NSString *verifyphoneno;
    NSString *phoneloginoption;
    UILabel *locationlbl;
    UIImageView *locImageView;
    NSString *Verifikitsessionid;
    NSString *Verifikitphonenumber;
    NSString *truecallernumber;
    //Variable Declaration
    int numberOfSpaces;
    NSString *modifiedAddress;
    
    NSString * fullSignuplocation;

}
- (IBAction)signupBtnTapped:(id)sender;
- (IBAction)loginBtnTapped:(id)sender;
- (IBAction)skipBtnTapped:(id)sender;
@property (retain, nonatomic) IBOutlet UIView *safeView;

@property (retain, nonatomic) IBOutlet UIScrollView *mainView;
@property (retain, nonatomic) IBOutlet BLMultiColorLoader *multiColorLoader;
@end
