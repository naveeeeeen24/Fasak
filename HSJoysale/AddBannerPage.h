//
//  AddBannerPage.h
//  HSJoysale
//
//  Created by HTS-Product on 12/07/19.
//  Copyright © 2019 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>
//#import "Braintree/BraintreeCore.h"
//#import "BraintreeDropIn/BraintreeDropIn.h"
#import "BLMultiColorLoader.h"
#import "PickLocation.h"
#import <GoogleMaps/GoogleMaps.h>
#import <GooglePlaces/GooglePlaces.h>
#import <CoreLocation/CoreLocation.h>

@interface AddBannerPage : UIViewController<UIScrollViewDelegate,locationDelegate,CLLocationManagerDelegate>
{
    AppDelegate * delegate;
    UIImageView * webImgView;
    UIImageView * appImgView;
    UILabel * webInfoLbl;
    UILabel * appInfoLbl;
    UIButton * webBtn;
    UIButton * appBtn;
    UILabel *  detailLbl;
    BOOL appImgUploaded;
    BOOL webImgUploaded;
    UIButton * webCloseBtn;
    UIButton * appCloseBtn;
    NSString * pickFor;
    UIDatePicker * startDatePicker;
    UIDatePicker * endDatePicker;
    NSString * razorpay_order_id;
    NSString * razorpay_payment_id;
    NSString * razorpay_signature;
    UITextField * startDateTF;
    UITextField * endDateTF;
    UIToolbar * doneToolBar;
    
    NSString * orderid;
    NSString * dateFrom;
    NSString * startDate;
    NSString * endDate;
    UITextField * appLinktTF;
    UITextField * webLinktTF;
    NSString *amount;
    NSString *paytype;
    NSString *pay_key;
    UILabel *webLinkLabel;
    UILabel *appLinkLabel;
    UILabel *SelectedLocationLbl;
    UIView *statusBarView;
    NSMutableArray *profileArray;
    NSString *biling_Address;
    NSMutableArray *state;
    NSMutableArray *gst_tin;
    NSString *currency;
    CLLocationManager *locationManager;
    CLLocationCoordinate2D current_location;
    CLLocationCoordinate2D location_coordinate;
    NSMutableArray * BucketID;

    NSMutableArray * invoicenumber;

}
@property (retain, nonatomic) IBOutlet BLMultiColorLoader *multiColorLoader;
@property (retain, nonatomic) IBOutlet UIScrollView *mainView;

@property (nonatomic) float lati,longi;

@property (nonatomic, assign) NSDictionary * infoDict;
//@property (nonatomic, assign) NSString * startDate;
//@property (nonatomic, assign) NSString * endDate;
@property (nonatomic, assign) NSString * braintreeClient;
@property (nonatomic, assign) NSString * appBannerName;
@property (nonatomic, assign) NSString * webBannerName;

-(void)setInfo:(NSDictionary * )info;
- (void)disableUserInteractionForButton:(UIButton *)button;
@end

