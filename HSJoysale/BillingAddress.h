//  BillingAddress.h
//  HSJoysale
//
//  Created by APPLE on 30/05/20.
//  Copyright © 2020 Hitasoft. All rights reserved.


#import <UIKit/UIKit.h>
#import <GoogleMaps/GoogleMaps.h>
#import <GooglePlaces/GooglePlaces.h>
#import <CoreLocation/CoreLocation.h>
#import "BLMultiColorLoader.h"

NS_ASSUME_NONNULL_BEGIN
@protocol locationDelegate <NSObject>
- (void)dismissWithLocation:(NSString *)address lat:(CGFloat)lat lng:(CGFloat)lng;
@end
@interface BillingAddress : UIViewController<CLLocationManagerDelegate,UITextFieldDelegate,GMSAutocompleteFetcherDelegate,UITableViewDelegate,UITableViewDataSource,GMSMapViewDelegate,UITextViewDelegate,UIPickerViewDelegate>
{
    AppDelegate * delegate;
    GMSMapView *mapView;
    CLLocationManager *locationManager;
    UIImageView * marker;
    UITextView * searchTF;
    UITextField * gstinTf;
    UILabel * selectedState;
    GMSAutocompleteFetcher * fetcher;
    NSMutableArray * locationArray;
    UITableView * searchTableView;
    UIView * autoCompleteView;
    UIButton * submitBtn;
    UIButton * cancelBtn;
    UIView * bottomView;
    CGFloat lat;
    CGFloat lng;
    NSString * select_from;
    UILabel * titleLabel;
    BOOL isInitial;
    BOOL isDropDown;
    BOOL isCurrentTap;
    int count;
    NSString *biling_Address;
    NSString *biling_GST;
    NSString *billing_address_city;
    NSString *billing_address_state;
    NSString *billing_address_country;
    UIView * PickerBGView;
    UIView *pickerview;
    UIPickerView *myPickerView;
    int pickerSelectedIndex;

    NSMutableArray * statelistArray;
    CLLocationCoordinate2D current_location;
    CLLocationCoordinate2D location_coordinate;
}

@property (nonatomic,assign) NSString * view_from;
@property (nonatomic, weak) id <locationDelegate> delegate;
@property (retain, nonatomic) IBOutlet BLMultiColorLoader *multiColorLoader;

@end

NS_ASSUME_NONNULL_END

