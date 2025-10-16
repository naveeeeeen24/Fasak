//
//  PickLocation.h
//  HSJoysale
//
//  Created by HTS-Product on 07/08/19.
//  Copyright © 2019 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <GoogleMaps/GoogleMaps.h>
#import <GooglePlaces/GooglePlaces.h>
#import <CoreLocation/CoreLocation.h>

NS_ASSUME_NONNULL_BEGIN
@protocol locationDelegate <NSObject>
- (void)dismissWithLocation:(NSString *)address lat:(CGFloat)lat lng:(CGFloat)lng;
-(void)configGoogleMap;
-(void)poptoHome;
@end
@interface PickLocation : UIViewController<CLLocationManagerDelegate,UITextFieldDelegate,UITableViewDelegate,UITableViewDataSource,UIGestureRecognizerDelegate,GMSMapViewDelegate,GADBannerViewDelegate,GMSAutocompleteFetcherDelegate>

{
    AppDelegate * delegate;
    GMSMapView *mapView;
    CLLocationManager *locationManager;
    GMSAutocompleteFetcher * fetcher;

    IBOutlet UIButton *backbtn;
    UIButton * submitBtn;
    UIButton * cancelBtn;
    UIButton * mapicon;

    IBOutlet UIView *title_view;
    IBOutlet UIView *view;
    UIView * autoCompleteView;
    UIView * adsenseBanner;
    UIView * mapiconView;
    UIView * bottomView;

    UIImageView * marker;
    UIImageView * mapImageView;
    UIImageView * mapIconImgView;

    UITextField * searchTF;
    UITableView * searchTableView;
  
    UILabel * titleLabel;
    UILabel * contentLabel;

    CLLocationCoordinate2D current_location;
    CLLocationCoordinate2D location_coordinate;
    NSMutableArray * locationArray;
    NSMutableArray * showLocationArray;
    NSMutableArray * displayLocationArray;

    CGFloat lat;
    CGFloat lng;
    
    NSString * select_from;
    NSString * searchText;
    NSString * modifiedAddress;
    NSString * newAddress;

    int count;

    BOOL isInitial;
    BOOL mapisInitial;
    BOOL isDropDown;
    BOOL isCurrentTap;
    BOOL mapiconTapped;
    BOOL searchDidTapped;
    BOOL locBool;
    BOOL isMapMoved;
    
    BOOL isFirstTime;
    BOOL isCurrentLocationTapped;
    
    BOOL isCurrentLocationPopTapped;
    
    NSString * checkFullLocation;
    
    NSMutableArray * currentLocationArray;
    


   
}
@property (nonatomic, weak) id <locationDelegate> delegate;
@property (nonatomic,weak) IBOutlet GADBannerView * adsenseBanner1;

@property (nonatomic,assign) NSString * view_from;
@property (nonatomic) BOOL imgadsenseFlag;
@property (nonatomic) BOOL homepageFlag;
@property (nonatomic) BOOL resetCurrentLocationFlag;
@end

NS_ASSUME_NONNULL_END
