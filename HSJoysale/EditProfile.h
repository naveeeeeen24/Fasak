//
//  EditProfile.h
//  HSJoysale
//
//  Created by HiatsoftMac1 on 19/08/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "BLMultiColorLoader.h"
#import "KOPopupView/KOPopupView.h"
//#import <AccountKit/AKFAccountKit.h>
//#import <AccountKit/AccountKit.h>
#import "PickLocation.h"
//#import <FirebaseUI/FirebasePhoneAuthUI.h>
#import <FirebasePhoneAuthUI/FirebasePhoneAuthUI.h>

@protocol EditNewNumberDelegate <NSObject>

@optional -(void)didChangeMobileNumber;

@end

@interface EditProfile : UIViewController<UITableViewDelegate,UITableViewDataSource,UITextFieldDelegate,UIImagePickerControllerDelegate,UIGestureRecognizerDelegate,locationDelegate,FIRAuthUIDelegate,FUIAuthDelegate>
{
    //Class Declaration
    AppDelegate * delegate;

    //Variable Declaration
    NSMutableArray * fbVerifyArray;
    BOOL showChange;
    BOOL fbVerifyBtn;
    BOOL editFlag;
    BOOL alertShow;

    UITextField * phoneTextField;
    UITextField * ccTextField;
    UIView *statusBarView;
    UIButton *backBtn;
    UILabel * titleLabel;
    //UI Declaration
    IBOutlet UIView *mainView;
    IBOutlet UITableView *editProfileTableview;
    IBOutlet UIButton *savebtn;
    IBOutlet UIView *bottomView;
    IBOutlet UIButton *cameraBtn;
    IBOutlet UIButton *galleryBtn;
    IBOutlet UIButton *hideGalleryBtn;
    IBOutlet UIView *galleryView;
    IBOutlet UIView *OTPView;
    IBOutlet UIButton *hideOTPviewBtn;
    IBOutlet UITextField *OtpTextField;
    IBOutlet UIButton *OTPBtn;
    UITextField *actifText;
    UIToolbar* numberToolbar;
    IBOutlet UIView *gallerycontentView;
    IBOutlet UIView *OTPcontentView;

    IBOutlet UIImageView *cameraBg;
    UIView * verifyView;
    NSMutableArray * BucketID;
    BOOL allowCallsflag;
    BOOL isMobileEdited;
    NSString *mobile;
    NSString *phoneloginoption;
    NSString *show_location_pop;
    NSString *locationcheck;
    NSString *_authorizationCode;
    NSString * Verifikitsessionid;
    BOOL _showAccountOnAppear;
}

- (IBAction)saveBtnTapped:(id)sender;
- (IBAction)cameraBtnTapped:(id)sender;
- (IBAction)closeOTPView:(id)sender;
- (IBAction)closeGalleryView:(id)sender;
- (IBAction)OTPBtnTapped:(id)sender;
- (IBAction)galleryBtnTapped:(id)sender;
@property (retain, nonatomic) IBOutlet BLMultiColorLoader *multiColorLoader;
//@property (retain, nonatomic) IBOutlet UIView *safeView;
@property (nonatomic, strong) KOPopupView *popup;

@property (nonatomic, weak) id<EditNewNumberDelegate> editdelegate;

@end
