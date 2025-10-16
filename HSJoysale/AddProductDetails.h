//
//  AddProductDetails.h
//  HSJoysale
//
//  Created by BTMANI on 17/07/15.
//  Copyright © 2016 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <MapKit/MapKit.h>
#import "KOPopupView/KOPopupView.h"
#import "BLMultiColorLoader.h"
#import "PickLocation.h"
#import "ZSSRichTextEditor.h"
#import <GoogleMobileAds/GADInterstitialAd.h>
#import <GoogleMobileAds/GoogleMobileAds.h>



@class ZSSBarButtonItem;
@class AppDelegate;
@class PKImagePickerViewController;



@interface AddProductDetails : UIViewController<UITextFieldDelegate,UIPickerViewDataSource,UIPickerViewDelegate,UITextViewDelegate,UITextFieldDelegate,UIActionSheetDelegate,UIScrollViewDelegate, UINavigationControllerDelegate, UIImagePickerControllerDelegate,locationDelegate,GADFullScreenContentDelegate>
{
    //Class Declaration
    AppDelegate * delegate;
    
    MKPointAnnotation *selectedPlaceAnnotation;
    UIToolbar* numberToolbar;
    
    //UI Declaration
    IBOutlet UITableView * addproductTableView;
    IBOutlet UIView *mainView;
    IBOutlet UIButton *Laterbtn;
    IBOutlet UIButton *postBtn;
    IBOutlet UIView *BottomView;
    UIView *statusBarView;

    UIView * moreViewPopup;
    UIView * PickerBGView;
    UIView *pickerview;
    UIView *SucessView;
    UIPickerView *myPickerView;
    //For title and description textview
    UITextField *actifText;
    UITextField *SelectedLocationLbl;
    
    //Variable Declaration
    NSMutableArray * responseStr;
    NSMutableArray * responsebucketStr;
    
    int pickerSelectedIndex;
    int pickerIndex;
    int ImageIndex;
    int item_id;
    
    float editorContentHeight;
    
    BOOL scrollEnabled;
    BOOL addproducutEnable;
    BOOL freeProduct;
    int dotLocation;
    BOOL adminFree;
    NSMutableArray * filterArray;
    NSString * locationVal;
    NSString * adkey;
    UILabel * priceIndicator;
    UIButton *backBtn;
    
}
@property (nonatomic, strong) NSString * view_from;
@property (nonatomic, strong) NSString * view_fromtwo;
@property (nonatomic, strong) KOPopupView *popup;
//For Interstitial Ad
@property(nonatomic, strong) GADInterstitialAd *interstitial;
@property (retain, nonatomic) IBOutlet BLMultiColorLoader *multiColorLoader;
- (IBAction)postBtnTapped:(id)sender;
- (IBAction)LaterBtnTapped:(id)sender;
-(void) keyboardWillHide:(NSNotification *)note;
-(void) keyboardWillShow:(NSNotification *)note;
- (CGFloat)heightForAttribuedString:(NSAttributedString *)text maxWidth:(CGFloat)maxWidth;
@end



