//
//  SignInFrontPage.h
//  HSJoysale
//
//  Created by BTMANI on 05/12/14.
//  Copyright (c) 2014 BTMANI. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <FBSDKCoreKit/FBSDKCoreKit.h>
#import <FBSDKLoginKit/FBSDKLoginKit.h>
#import <Accounts/Accounts.h>
#import "BLMultiColorLoader.h"
#import "ACFloatingTextField.h"
#import "KOPopupView/KOPopupView.h"
#import "LTLinkTextView.h"
#import <KILabel/KILabel.h>

@class AppDelegate;
@interface SignInFrontPage : UIViewController<UIGestureRecognizerDelegate,UITextFieldDelegate,LTLinkTextViewDelegate>
{
    //class declaration
    AppDelegate * delegate;
    
    //UI declaration
    IBOutlet UIButton *ForgetPassword;
//    IBOutlet UIButton * facebookBtn;
//    IBOutlet UIButton * twitterBtn;
//    IBOutlet UIButton * googlePlusBtn;
    IBOutlet UIButton * signinBtn;
    IBOutlet UIButton * signupBtn;
    IBOutlet UIButton *skipBtn;
    IBOutlet ACFloatingTextField * userNameTextField;
    IBOutlet ACFloatingTextField * passwordTextField;
    IBOutlet UILabel *descriptionLabel;
    IBOutlet UILabel * logoTextLabel;
    IBOutlet UILabel * newUserLabel;
    IBOutlet UIView *signupView;
    IBOutlet UILabel * userPlaceHolderLabel;
    IBOutlet UILabel * passwordPlaceHolderLabel;
    
    UIView *forgetPopUp;
    UITextField *recoverEmail;
    UIScrollView *scrlView;

    //Variable declaration
    NSMutableArray * userDetailsArray;
    NSMutableDictionary *defaultTwitDict;
    NSMutableArray*twitter;
    int flag;
    BOOL twitterFlag;
    BOOL forgotPopupEnable;

}
@property (retain, nonatomic) IBOutlet BLMultiColorLoader *multiColorLoader;
@property (retain, nonatomic) IBOutlet UIView *MainView;
-(IBAction)loginButtonTapped:(id)sender;
-(IBAction)signupButtonTapped:(id)sender;
- (IBAction)skipBtnTapped:(id)sender;
@property (nonatomic,retain) ACAccountStore * accountStore;
@property (nonatomic, strong) KOPopupView *popup;
@property (weak, nonatomic) IBOutlet KILabel *newlable;

@end
