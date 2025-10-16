//
//  LocationPickerViewController.h
//  HSJoysale
//
//  Created by HTS-Manager on 21/05/24.
//  Copyright © 2024 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <GoogleMaps/GoogleMaps.h>
#import <GooglePlaces/GooglePlaces.h>
#import <CoreLocation/CoreLocation.h>

typedef NS_ENUM(NSInteger, FeatureType) {
    FeatureTypeMap,
    FeatureTypeAd,
    FeatureTypeImage
};

NS_ASSUME_NONNULL_BEGIN

@interface LocationPickerViewController : UIViewController
{
    AppDelegate * delegate;
    FeatureType featureType;
}
@property (strong, nonatomic) CLLocationManager *locationManager;
@property (nonatomic, assign) CLLocationCoordinate2D initialCoordinate;
@property (nonatomic, strong) GMSMapView *mapView;
@property (nonatomic, strong) GMSMarker *marker;
@property (nonatomic, strong) GMSAutocompleteFetcher *fetcher;
@property (nonatomic, strong) UIView *bottomView;
@property (nonatomic, strong) UIImageView *pinImageView; 
@property (nonatomic, strong) UITextField *searchTextField;
@property (nonatomic, strong) UIButton *currentLocationButton;
@property (nonatomic, strong) UITableView *suggestionsTableView;
@property (nonatomic, strong) NSArray *placeSuggestions;
@property (nonatomic, strong) NSMutableArray<NSDictionary *> *searchHistory;
@property (nonatomic, assign) BOOL showingHistory;
@property (nonatomic, strong) UIView *googleAd_ImgView;
@property (nonatomic, strong) GADBannerView *adView;
@property (nonatomic, strong) UIImageView *adImageView;

@end

NS_ASSUME_NONNULL_END
