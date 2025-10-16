//
//  welcomeScreen.h
//  HSJoysale
//
//  Created by HiatsoftMac1 on 19/05/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <FBSDKCoreKit/FBSDKCoreKit.h>
#import <FBSDKLoginKit/FBSDKLoginKit.h>
#import <Accounts/Accounts.h>
#import <AuthenticationServices/AuthenticationServices.h>
#import <FirebasePhoneAuthUI/FirebasePhoneAuthUI.h>
//#import <FirebaseUI/FirebasePhoneAuthUI.h>
#import <KILabel/KILabel.h>
@class AppDelegate;
extern NSString* const setCurrentIdentifier;

@interface welcomeScreen : UIViewController<UIGestureRecognizerDelegate,ASAuthorizationControllerPresentationContextProviding,FUIAuthDelegate, FIRAuthUIDelegate>{
    //Class object declaration
    AppDelegate * delegate;
    //UI Declaration
    IBOutlet UIButton *loginBtn;
    IBOutlet UIButton *signupBtn;
    IBOutlet UIButton *skipBtn;
    IBOutlet KILabel *descriptionLabel;
    IBOutlet UIImageView * logoImageView;
    IBOutlet UIButton *phonebtn;
    IBOutlet UIButton * facebookBtn;
    IBOutlet UIButton * newFacebookBtn;
    IBOutlet UIButton * googlePlusBtn;
    IBOutlet UILabel * elseLable;
    IBOutlet UIView*seperator;
    //Variable declaration
    NSMutableArray * userDetailsArray;
    NSString * facebooktypes;
    NSString * newFacebooktypes;
    NSString * googletypes;
    NSString * phoneLogin;
    NSString * phoneloginoption;
    NSMutableArray *facebookArray;
    NSMutableDictionary *defaultTwitDict;
    NSMutableArray*twitter;
    NSString * Verifikitsessionid;
    NSString * truecaller;
    NSMutableDictionary *tureemailsDict;
    int flag;
    BOOL googletype;
    BOOL facebooktype;
    BOOL twitterFlag;
    BOOL truecallertype;
    BOOL isEditMobile;
    NSString * gtype;
    NSString * fbtype;
    NSMutableDictionary *dataDict ;
    NSString * tphonenumber;
    NSString * temail;
    NSString * tfname;
    NSString * tlname;
    NSString * timageurl;
    NSString * turescalleremail;
    
  
    
}
@property (nonatomic, strong) UITextView *appleIDLoginInfoTextView;
@property (retain, nonatomic) IBOutlet UIView *Mainview;
- (IBAction)loginBtnTapped:(id)sender;
- (IBAction)newfbBtnTapped:(id)sender;
- (IBAction)signupBtnTapped:(id)sender;
- (IBAction)skipBtnTapped:(id)sender;
- (IBAction)phonebtntab:(id)sender;


-(IBAction)facebookButtonTapped:(id)sender;
-(IBAction)googleButtonTapped:(id)sender;
@property (nonatomic,retain) ACAccountStore * accountStore;
@property (retain, nonatomic) IBOutlet UIView *safeView;
@property (retain, nonatomic) IBOutlet BLMultiColorLoader *multiColorLoader;
@property (nonatomic, strong) ASAuthorizationAppleIDButton *appleIDButton;




@end
