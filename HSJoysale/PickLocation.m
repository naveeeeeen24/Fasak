//
//  PickLocation.m
//  HSJoysale
//
//  Created by HTS-Product on 07/08/19.
//  Copyright © 2019 Hitasoft. All rights reserved.
//

#import "PickLocation.h"
#import <MapKit/MapKit.h>

@interface PickLocation ()

@end

@implementation PickLocation

@synthesize adsenseBanner1, imgadsenseFlag,homepageFlag,resetCurrentLocationFlag;

- (void)viewDidLoad {
    
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    
    mapImageView = [[UIImageView alloc]init];
    [mapImageView setHidden:YES];
    
    currentLocationArray = [[NSMutableArray alloc]init];
    
    [self allocLocationManager];

    mapiconTapped = NO;
    resetCurrentLocationFlag = NO;
    locBool = NO;

    if ([[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_address"] != NULL) {
        delegate.search_address = [[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_address"];
        delegate.search_lat = [[[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_lat"]doubleValue];
        delegate.search_lng = [[[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_lng"]doubleValue];
    }else{
        delegate.search_address = @"WorldWide";
        delegate.search_lat = 0;
        delegate.search_lng = 0;
    }
    
    CLAuthorizationStatus status = [CLLocationManager authorizationStatus];
    // If the status is denied or only granted for when in use, display an alert
    if ( status == kCLAuthorizationStatusDenied) {
        delegate.currentlatitude = 0;
        delegate.currentlongitude = 0;
        delegate.currentaddress = @"WorldWide";
    }
    locationArray = [[NSMutableArray alloc] init];
    
    isInitial = TRUE;
    isDropDown = FALSE;
    isCurrentTap = FALSE;
    searchDidTapped = false;
    count = 0;
    displayLocationArray = [[NSMutableArray alloc] init];
    [displayLocationArray addObject:@""];//lat
    [displayLocationArray addObject:@""];//lng
    [displayLocationArray addObject:@""];//address

    showLocationArray = [[NSMutableArray alloc] init];
    [showLocationArray addObject:@""];
    [showLocationArray addObject:@""];
    
    if(delegate.googlemapFlag)
    {
        imgadsenseFlag = NO;
        [self configGoogleMap];
    }
    else{
        imgadsenseFlag = YES;
        [self imgAdsenseConfig];
    }
    [self configBottomButtons];
    //set previous location
    
    NSLog(@"%@",delegate.home_address);
    
    isFirstTime=YES;
    if([self.view_from isEqualToString:@"search_home"]){
        [[NSUserDefaults standardUserDefaults] setObject:delegate.home_address forKey:@"home_previous_address"];
        [[NSUserDefaults standardUserDefaults] setObject:[NSString stringWithFormat:@"%.8f",delegate.home_lat] forKey:@"home_previous_lat"];
        [[NSUserDefaults standardUserDefaults] setObject:[NSString stringWithFormat:@"%.8f",delegate.home_lng] forKey:@"home_previous_lng"];
        [[NSUserDefaults standardUserDefaults] synchronize];
        [displayLocationArray replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%f",delegate.home_lat]];
        [displayLocationArray replaceObjectAtIndex:1 withObject:[NSString stringWithFormat:@"%f",delegate.home_lng]];
        [displayLocationArray replaceObjectAtIndex:2 withObject:delegate.home_address];
        
        dispatch_async(dispatch_get_main_queue(), ^{
            if([delegate.home_address isEqualToString:@"WorldWide"]){
                searchText = @"";
            }else{
                searchText = delegate.home_address;
            }
            searchTF.text = searchText;
            CLLocationCoordinate2D coordinate ;
            coordinate.latitude = delegate.home_lat;
            coordinate.longitude = delegate.home_lng;
            [mapView animateToLocation:coordinate]; // current location

        });
        
    }else if([self.view_from isEqualToString:@"search"]){
        [displayLocationArray replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:0]]];
        [displayLocationArray replaceObjectAtIndex:1 withObject:[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:1]]];
        [displayLocationArray replaceObjectAtIndex:2 withObject:[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:2]]];
        if([[delegate.HomeSearchtempArray objectAtIndex:2] isEqualToString:@"WorldWide"]){
            searchText = @"";
        }else{
            searchText = [delegate.HomeSearchtempArray objectAtIndex:2];
        }
        searchTF.text = searchText;
    }else if ([self.view_from isEqualToString:@"addproduct"]|| [self.view_from isEqualToString:@"addbanner"]){
        
        
        CLLocation * location = [locationManager location];
        
        NSLog(@"%f",location.coordinate.latitude);
        NSLog(@"%f",location.coordinate.longitude);
        
        [self getAddressCurrentLocation:location.coordinate];
        
        
        if([delegate.location_address isEqualToString:@"WorldWide"]){
            searchText = @"";
        }else{
            searchText = [delegate.postProductArray objectAtIndex:([delegate.postProductArray count]-4)];
        }
        searchTF.text = searchText;
        CLLocationCoordinate2D coordinate ;
        coordinate.latitude = delegate.location_lat;
        coordinate.longitude = delegate.location_lng;
        [mapView animateToLocation:coordinate]; // current location

    }


    
    //    if ([self.view_from isEqualToString:@"search"] || [self.view_from isEqualToString:@"search_home"]) { //Sathish
    if ([self.view_from isEqualToString:@"search"]) {
        //appearance //Sathish
        //        [[NSUserDefaults standardUserDefaults] setObject:delegate.search_address forKey:@"search_previous_address"];
        //        [[NSUserDefaults standardUserDefaults] setObject:[NSString stringWithFormat:@"%.8f",delegate.search_lat] forKey:@"search_previous_lat"];
        //        [[NSUserDefaults standardUserDefaults] setObject:[NSString stringWithFormat:@"%.8f",delegate.search_lng] forKey:@"search_previous_lng"];
        //        [[NSUserDefaults standardUserDefaults] synchronize];
        
    }
    //add
    if ([searchTF.text isEqualToString:@""]){
        [self autoCompleteView];
        
    }
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(handleFunctionCompletion) name:@"getAddressCompleteNotification" object:nil];
    
    if([self.view_from isEqualToString:@"search_home"])
    {
        if([delegate.home_address isEqualToString:@"WorldWide"]){
            searchText = @"";
        }else{
            searchText = delegate.home_address;
        }
        searchTF.text = searchText;

    }

    [super viewDidLoad];
}
-(void)handleFunctionCompletion{
    [[NSNotificationCenter defaultCenter] removeObserver:self name:@"getAddressCompleteNotification" object:nil];
    NSLog(@"Mani test 5");

    [displayLocationArray replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%f",delegate.currentlatitude]];
    [displayLocationArray replaceObjectAtIndex:1 withObject:[NSString stringWithFormat:@"%f",delegate.currentlongitude]];
    [displayLocationArray replaceObjectAtIndex:2 withObject:[NSString stringWithFormat:@"%@",delegate.currentaddress]];
    delegate.home_address = [displayLocationArray objectAtIndex:2];
    delegate.home_lat = [[displayLocationArray objectAtIndex:0] doubleValue];
    delegate.home_lng = [[displayLocationArray objectAtIndex:1] doubleValue];
    [delegate.HomeSearchArray replaceObjectAtIndex:0 withObject:[displayLocationArray objectAtIndex:0]];
    [delegate.HomeSearchArray replaceObjectAtIndex:1 withObject:[displayLocationArray objectAtIndex:1]];
    [delegate.HomeSearchArray replaceObjectAtIndex:2 withObject:[displayLocationArray objectAtIndex:2]];
    [[NSUserDefaults standardUserDefaults]setObject:[displayLocationArray objectAtIndex:0] forKey:@"home_lat"];
    [[NSUserDefaults standardUserDefaults]setObject:[displayLocationArray objectAtIndex:1] forKey:@"home_lng"];
    [[NSUserDefaults standardUserDefaults]setObject:[displayLocationArray objectAtIndex:2] forKey:@"home_address"];
    [mapIconImgView setHidden:YES];
    [mapicon setHidden:YES];
    [mapImageView setHidden:YES];
    [contentLabel setHidden:YES];
    [adsenseBanner setHidden:YES];
    [mapiconView setHidden:YES];
    [self.navigationController popViewControllerAnimated:NO];
}

-(void)dealloc{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    [super dealloc];
}

-(void) viewWillAppear:(BOOL)animated{
    self.navigationController.view.backgroundColor = AppThemeColor;
    if (@available(iOS 13.0, *)) {
        self.navigationController.navigationBar.standardAppearance.backgroundColor = AppThemeColor;
    } else {
        // Fallback on earlier versions
    }
    [self.navigationController.navigationBar setBarTintColor:AppThemeColor];
    [self.navigationController.navigationBar setTranslucent:NO];
    [self.view.layer setMasksToBounds:YES];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(unhideView:)  name:@"hiddenuncomplete" object:nil];
    if ([self.view_from isEqualToString:@"addproduct"]){
//         [self configLocationManager];
    }
    else if(([self.view_from isEqualToString:@"search_home"] || [self.view_from isEqualToString:@"search"]) && [delegate.search_address isEqualToString:@"WorldWide"]){
        // [self configLocationManager];
    }
    
    [self.tabBarController.tabBar setHidden:YES];
    [self viewAppearance];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [self setNeedsStatusBarAppearanceUpdate];
    
    if ([self.navigationController respondsToSelector:@selector(interactivePopGestureRecognizer)]) {
        self.navigationController.interactivePopGestureRecognizer.enabled = NO;
    }
    [self.navigationController setNavigationBarHidden:NO];
    [self barButtonFunction];
    [super viewWillAppear:YES];
    
    
    CLAuthorizationStatus status = [CLLocationManager authorizationStatus];
    if(status == kCLAuthorizationStatusAuthorizedWhenInUse || status == kCLAuthorizationStatusAuthorizedAlways )
    {
        [self configFetcher:current_location];
    }
    else{
        [self configFetcher:current_location];
    }
}

- (void)viewWillDisappear:(BOOL)animated{
    searchTF.hidden = true;
    bottomView.hidden = true;
    
}
#pragma mark  appearance

- (void) viewAppearance{
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    //    self.tabBarController.tabBar.layer.zPosition = -1;
}

#pragma mark - Navigation View

-(void) barButtonFunction
{
    UIView * leftNaviNaviButtonView = [[UIView alloc] initWithFrame:CGRectMake(0, 0,delegate.windowWidth, 44)];
    [leftNaviNaviButtonView setBackgroundColor:AppThemeColor];
    UIBarButtonItem * negativeSpacer = [[[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFixedSpace target:nil action:nil]autorelease];
    self.navigationController.view.backgroundColor = AppThemeColor;
    
    if (isAboveiOSVersion7)
    {
        negativeSpacer.width = -20;
    }
    else
    {
        negativeSpacer.width = -10;
    }
    UIButton *backBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [backBtn setBackgroundColor:[UIColor clearColor]];
    [backBtn setTag:1000];
    [backBtn setFrame:CGRectMake(0+[HSUtility adjustablePadding],2,45,40)];
    backBtn.imageEdgeInsets = UIEdgeInsetsMake(8, 0, 8, 0);
    [backBtn setImage:[UIImage imageNamed:@"back_btnitem.png"] forState:UIControlStateNormal];
    [backBtn setImage:[UIImage imageNamed:@"back_btnitem.png"] forState:UIControlStateHighlighted];
    [backBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [backBtn addTarget:self action:@selector(backBtnClicked) forControlEvents:UIControlEventTouchUpInside];
    [leftNaviNaviButtonView addSubview:backBtn];
    
    titleLabel = [[[UILabel alloc]init]autorelease];
    [titleLabel setText:[delegate.languageDict objectForKey:@"location"]];
    [titleLabel setTextColor:whitecolor];
    // [titleLabel setFont:ButtonFont];
    [titleLabel setFont:[UIFont fontWithName:appFontBold size:20]];
    [titleLabel setFrame:CGRectMake(50+[HSUtility adjustablePadding],7,delegate.windowWidth-100,30)];
    [leftNaviNaviButtonView addSubview:titleLabel];
    [titleLabel setTextAlignment:NSTextAlignmentCenter];
    
    [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:leftNaviNaviButtonView]autorelease], nil]];
    [leftNaviNaviButtonView release];
}

#pragma mark ButtonAction
-(void) backBtnClicked{
    delegate.searchtap = YES;
    [mapicon setHidden:YES];
    [mapiconView setHidden:YES];
    [searchTF resignFirstResponder];
    [adsenseBanner setHidden:YES];
    [contentLabel setHidden:YES];
    [mapImageView setHidden:YES];
    [mapIconImgView setHidden:YES];
    [autoCompleteView setHidden:YES];
    if ([self.view_from isEqualToString:@"search"] || [self.view_from isEqualToString:@"search_home"] || [self.view_from isEqualToString:@"addproduct"] || [self.view_from isEqualToString:@"addbanner"]) {  //Sathish
        //    if ([self.view_from isEqualToString:@"addbanner"]){
        CLAuthorizationStatus status = [CLLocationManager authorizationStatus];
        // If the status is denied or only granted for when in use, display an alert
        if ( status == kCLAuthorizationStatusDenied) {
            
            delegate.currentlatitude = 0;
            delegate.currentlongitude = 0;
            delegate.currentaddress = @"WorldWide";
            
            delegate.search_address = @"WorldWide";
            delegate.search_lat = 0;
            delegate.search_lng = 0;
            [[NSUserDefaults standardUserDefaults] setObject:@"WorldWide" forKey:@"search_temp_address"];
            [[NSUserDefaults standardUserDefaults] setObject:[NSString stringWithFormat:@"0"] forKey:@"search_temp_lat"];
            [[NSUserDefaults standardUserDefaults] setObject:[NSString stringWithFormat:@"0"] forKey:@"search_temp_lng"];
            [[NSUserDefaults standardUserDefaults] synchronize];
            
            
        }
        
        else
        {
            
            if([self.view_from isEqualToString:@"search_home"]){ //I think it's no need
                NSLog(@"Mani test 1");
                delegate.home_address = [[NSUserDefaults standardUserDefaults] valueForKey:@"home_previous_address"];
                delegate.home_lat = [[[NSUserDefaults standardUserDefaults] valueForKey:@"home_previous_lat"]doubleValue];
                delegate.home_lng = [[[NSUserDefaults standardUserDefaults] valueForKey:@"home_previous_lng"]doubleValue];
            }
            delegate.search_address = [[NSUserDefaults standardUserDefaults] valueForKey:@"search_previous_address"];
            delegate.search_lat = [[[NSUserDefaults standardUserDefaults] valueForKey:@"search_previous_lat"]doubleValue];
            delegate.search_lng = [[[NSUserDefaults standardUserDefaults] valueForKey:@"search_previous_lng"]doubleValue];
            if(![self.view_from isEqualToString:@"search_home"] && ![self.view_from isEqualToString:@"search"]){
                [[NSUserDefaults standardUserDefaults] setObject:[[NSUserDefaults standardUserDefaults] valueForKey:@"search_previous_address"] forKey:@"search_temp_address"];
                [[NSUserDefaults standardUserDefaults] setObject:[[NSUserDefaults standardUserDefaults] valueForKey:@"search_previous_lat"] forKey:@"search_temp_lat"];
                [[NSUserDefaults standardUserDefaults] setObject:[[NSUserDefaults standardUserDefaults] valueForKey:@"search_previous_lng"] forKey:@"search_temp_lng"];
                [[NSUserDefaults standardUserDefaults] synchronize];
            }
            
        }
        
        
    }
    if ([self.view_from isEqualToString:@"signup"]) {
        [self dismissViewControllerAnimated:YES completion:nil];
    }
    
    else {
        [self.navigationController popViewControllerAnimated:NO];
    }}

#pragma mark config google map

-(void)configGoogleMap{
    
    [GMSServices provideAPIKey:GOOGLE_API_KEY];
    [GMSPlacesClient provideAPIKey:GOOGLE_API_KEY];
    if ([self.view_from isEqualToString:@"addproduct"] || [self.view_from isEqualToString:@"search_home"] || [self.view_from isEqualToString:@"search"] || [self.view_from isEqualToString:@"addbanner"]){ //Sathish
        GMSCameraPosition *camera = [GMSCameraPosition cameraWithLatitude:0.0000
                                                                longitude:0.0000
                                                                     zoom:18];
        mapView = [GMSMapView mapWithFrame:CGRectZero camera:camera];
        delegate.search_address = [[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_address"];
        NSLog(@"valuesssadmob123:%@",delegate.search_address);

    }
    
    else{
        
        GMSCameraPosition *camera = [GMSCameraPosition cameraWithLatitude:0.0000
                                                                longitude:0.0000
                                                                     zoom:18];
        mapView = [GMSMapView mapWithFrame:CGRectZero camera:camera];
    }
    
    
    //mapView.myLocationEnabled = YES;
    mapView.delegate = self;
    //    mapView.settings.myLocationButton = true;
    mapView.settings.allowScrollGesturesDuringRotateOrZoom = NO;
    mapView.padding = UIEdgeInsetsMake(0, 0, 55, 0);
    self.view = mapView;
    
    if (is_iPhoneX) {
        marker = [[UIImageView alloc] initWithFrame:CGRectMake((delegate.windowWidth/2)-20, (delegate.windowHeight/2)-120, 40, 40)];
    }else{
        marker = [[UIImageView alloc] initWithFrame:CGRectMake((delegate.windowWidth/2)-20, (delegate.windowHeight/2)-90, 40, 40)];
    }
    // marker.image = [UIImage imageNamed:@"locationGreen.png"];
    marker.image = [UIImage imageNamed:@"locationGreen@2x.png"];
    marker.contentMode = UIViewContentModeScaleAspectFit;
    
    [mapView setHidden:NO];
    [contentLabel setHidden:YES];
    [mapImageView setHidden:NO];
    [self.view addSubview:marker];
    [self.view bringSubviewToFront:marker];
    [self configSearchField];
}


-(void)imgAdsenseConfig
{
    if (delegate.adsenseFlag)
    {
        [mapView setHidden:YES];
        [contentLabel setHidden:YES];
        [mapImageView setHidden:YES];
        [mapicon setHidden:NO];
        [mapIconImgView setHidden:YES];
        
        adsenseBanner = [[UIView alloc] init];
        [adsenseBanner setBackgroundColor:[UIColor clearColor]];
        adsenseBanner.frame = CGRectMake(10,50,delegate.windowWidth-20,delegate.windowHeight);
        
        adsenseBanner1 = [[GADBannerView alloc]initWithFrame:CGRectMake(0,100, delegate.windowWidth-20, 250)];
        
        NSString *admob = delegate.adsenseURL;
        NSLog(@"valuesssadmob:%@",admob);
        self.adsenseBanner1.adUnitID = admob;//adsenseKey;
        adsenseBanner1.rootViewController = self;
        self.adsenseBanner1.delegate = self;
        [adsenseBanner addSubview:adsenseBanner1];
        [adsenseBanner1 loadRequest:[GADRequest request]];
        [self.view addSubview:adsenseBanner];
    }
    else if(delegate.imageFlag)
    {
        [mapView setHidden:YES];
        [contentLabel setHidden:NO];
        [mapImageView setHidden:NO];
        [mapIconImgView setHidden:NO];
        
        
        //        mapImageView.frame = CGRectMake(15, contentLabel.frame.origin.y+5+contentLabel.frame.size.height, delegate.windowWidth-30, 400);
        mapImageView.frame = CGRectMake(10, 70, delegate.windowWidth-20, delegate.windowHeight-200-70);
        if(is_iPhoneX){
            mapImageView.frame = CGRectMake(10, 70, delegate.windowWidth-20, delegate.windowHeight-200-90-10);
            
        }
        [mapImageView setBackgroundColor:[UIColor whiteColor]];
        [mapImageView setContentMode:UIViewContentModeScaleAspectFit];
        //        [mapImageView sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",delegate.mapImageURL]] placeholderImage:[UIImage imageNamed:@"applogo.png"]];
        NSLog(@"configured ::::::::::::");
        /*dispatch_async(dispatch_get_main_queue(), ^{ // crash if the mapImageURL is nil
            [mapImageView sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",delegate.mapImageURL]] placeholderImage:[UIImage imageNamed:@"applogo.png"]];
            
        });*/
        NSString *mapImageURLString = @"";//delegate.mapImageURL ? [NSString stringWithFormat:@"%@", delegate.mapImageURL] : @"";
        if ([delegate.mapImageURL isKindOfClass:[NSURL class]]) {
            mapImageURLString = [delegate.mapImageURL absoluteString];
        } else if ([delegate.mapImageURL isKindOfClass:[NSString class]]) {
            mapImageURLString = delegate.mapImageURL;
        } else {
            NSLog(@"Unexpected type: %@", [delegate.mapImageURL class]);
        }

        if ([delegate.mapImageURL isKindOfClass:[NSString class]]) {
            mapImageURLString = [NSString stringWithFormat:@"%@", delegate.mapImageURL];
        } else {
            NSLog(@"Error: mapImageURL is not an NSString, it is %@", [delegate.mapImageURL class]);
        }

        

        if (mapImageURLString) {
            dispatch_async(dispatch_get_main_queue(), ^{
                [mapImageView sd_setImageWithURL:[NSURL URLWithString:mapImageURLString] placeholderImage:[UIImage imageNamed:@"applogo.png"]];
            });
        } else {
            NSLog(@"mapImageURL is nil");
            mapImageView.image = [UIImage imageNamed:@"applogo.png"];
        }

        
        [mapImageView setUserInteractionEnabled:YES];
        [contentLabel setUserInteractionEnabled:YES];
        
        [self.view  addSubview:mapImageView];
        UIImageView  * clickimage = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"clickhere.jpg"]];
        [clickimage setFrame:CGRectMake(0, mapImageView.frame.origin.y+mapImageView.frame.size.height+10, delegate.windowWidth, 30)];
        [clickimage setContentMode:UIViewContentModeScaleAspectFit];
        [self.view addSubview:clickimage];
        //Image config
        contentLabel = [[[UILabel alloc] init] autorelease];
        //  [contentLabel setFrame:CGRectMake(35, 100 , 300, 55)];
        contentLabel.frame = CGRectMake(10, 180, delegate.windowWidth-20, delegate.windowHeight-55);
        
        //        [contentLabel setFrame:CGRectMake(10, mapImageView.frame.origin.y+mapImageView.frame.size.height+10, delegate.windowWidth-20, 55)];
        [contentLabel setTextColor:headercolor];
        [contentLabel setNumberOfLines:2];
        [contentLabel setText:@"To Advertise above contact Fasak Customer Care"];
        [contentLabel setTextAlignment:NSTextAlignmentCenter];
        [contentLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
        [self.view addSubview:contentLabel];
        UITapGestureRecognizer *singleFingerTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleSingleTap:)];
        UITapGestureRecognizer *singleFingerTap1 = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleSingleTap:)];
        [contentLabel addGestureRecognizer:singleFingerTap1];
        //newly added
        if(is_iPhoneX){
            [mapImageView setFrame:CGRectMake(10, 70, delegate.windowWidth-20, self.view.frame.size.height-140)];
        }else{
            [mapImageView setFrame:CGRectMake(10, 90, delegate.windowWidth-20, self.view.frame.size.height-160-100)];
        }
        [clickimage setFrame:CGRectMake(0, mapImageView.frame.origin.y+mapImageView.frame.size.height+20, delegate.windowWidth, 40)];
        contentLabel.frame = CGRectMake(10, clickimage.frame.origin.y+clickimage.frame.size.height, delegate.windowWidth-20, 50);
        UIImageView  * click_image = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"iok.png"]];
        [click_image setFrame:CGRectMake(0, 70, delegate.windowWidth, contentLabel.frame.origin.y+contentLabel.frame.size.height+10)];
        [click_image setUserInteractionEnabled:YES];
        [click_image setContentMode:UIViewContentModeScaleAspectFit];
        [self.view addSubview:click_image];
        [click_image addGestureRecognizer:singleFingerTap];

       
    }
    [self configSearchField];
}

-(void)imgAdsenseSetLocTapped
{
    CLAuthorizationStatus status = [CLLocationManager authorizationStatus];
    // If the status is denied or only granted for when in use, display an alert
    NSLog(@"POP Tapped");
    isCurrentLocationTapped = YES;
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
        
        [self.navigationController presentViewController:alert animated:true completion:nil];
        
    }
    
    else{
        [self imgAdsenseIconTapped];
    }
}

- (void)unhideView:(NSNotification *)note {
    [mapIconImgView setHidden:NO];
    [mapicon setHidden:NO];
    [mapImageView setHidden:NO];
    [contentLabel setHidden:NO];
    [adsenseBanner setHidden:NO];
    [mapiconView setHidden:NO];
}
-(void)imgAdsenseIconTapped
{
    homepageFlag = NO;
    mapiconTapped = YES;
    //        locBool = NO;
    [self configLocationManager];
    
}

//config bottom action buttons based on the needs
-(void)configBottomButtons{
    bottomView = [[UIView alloc] init];
    if (is_iPhoneX) {
        bottomView.frame = CGRectMake(0, delegate.windowHeight-70, delegate.windowWidth, 70);
    }else{
        bottomView.frame = CGRectMake(0, delegate.windowHeight-60, delegate.windowWidth, 60);
    }
    bottomView.backgroundColor = whitecolor;
    
    submitBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    //adds
    // if (is_iPhoneX) {
    
    [submitBtn setFrame:CGRectMake((delegate.windowWidth/2)+2.5, 10, (delegate.windowWidth/2)-7.5, 40)];
    // }
    [submitBtn setTitle:[delegate.languageDict objectForKey:@"gps_location"] forState:UIControlStateNormal];
    submitBtn.layer.borderWidth = 1;
    submitBtn.layer.borderColor = AppThemeColor.CGColor;
    submitBtn.layer.cornerRadius=4;
    submitBtn.layer.masksToBounds=YES;
    
    // [submitBtn.titleLabel setFont:ButtonFont];
    
    [submitBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:14]];
    
    [submitBtn setUserInteractionEnabled:YES];
    
    //    //set mapicon in all map pages
    //    submitBtn.imageView.contentMode = UIViewContentModeScaleAspectFit;
    //    [submitBtn setImage:[UIImage imageNamed:@"mapviewicon.png"] forState:UIControlStateNormal];
    //    //top left bottom right
    //    submitBtn.imageEdgeInsets = UIEdgeInsetsMake(0, 5, 0, 145);
    //    submitBtn.titleEdgeInsets = UIEdgeInsetsMake(5, -4, 5, 10);
    
    if(imgadsenseFlag)
    {
        [submitBtn addTarget:self action:@selector(submitBtnTapped) forControlEvents:UIControlEventTouchUpInside];
        
    }
    else
    {
        [submitBtn addTarget:self action:@selector(submitBtnTapped) forControlEvents:UIControlEventTouchUpInside];
    }
    submitBtn.adjustsImageWhenHighlighted = NO;
    //        if ([self.view_from isEqualToString:@"addbanner"]){
    //            if (!delegate.googlemapFlag){
    //                [submitBtn addTarget:self action:@selector(submitBtnTapped) forControlEvents:UIControlEventTouchUpInside];
    //            }
    //            else{
    //                [submitBtn addTarget:self action:@selector(submitBtnTapped) forControlEvents:UIControlEventTouchUpInside];
    //            }
    //
    //        }
    //        else{
    //          //map or adsense or image if not addbanner
    //            submitBtn.imageView.contentMode = UIViewContentModeScaleAspectFit;
    //            [submitBtn setImage:[UIImage imageNamed:@"mapviewicon.png"] forState:UIControlStateNormal];
    //            submitBtn.imageEdgeInsets = UIEdgeInsetsMake(5, 10, 5, 140);
    //            submitBtn.titleEdgeInsets = UIEdgeInsetsMake(5, 0, 5, 10);
    //            [submitBtn addTarget:self action:@selector(submitBtnTapped) forControlEvents:UIControlEventTouchUpInside];
    //        }
    
    // #6d3ec1
    //    [submitBtn setTitleColor:[UIColor colorWithRed:((float) 109 / 255.0f)
    //                                             green:((float) 62 / 255.0f)
    //                                              blue:((float) 193 / 255.0f)
    //                                             alpha:1.0f] forState:UIControlStateNormal];
    [submitBtn setTitleColor:whitecolor forState:UIControlStateNormal];
    [submitBtn setBackgroundColor:AppThemeColor];
    [bottomView addSubview:submitBtn];
    
    // [bottomView bringSubviewToFront:mapIconImgView];
    
    cancelBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [cancelBtn setFrame:CGRectMake(5, 10, (delegate.windowWidth/2)-7.5, 40)];
    [cancelBtn setTitle:[delegate.languageDict objectForKey:@"remove_location"] forState:UIControlStateNormal];
    cancelBtn.layer.borderWidth = 1;
    [cancelBtn.layer setBorderColor:AppThemeColor.CGColor];
    cancelBtn.layer.cornerRadius=4;
    // [cancelBtn.titleLabel setFont:ButtonFont];
    [cancelBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:14]];
    [cancelBtn setBackgroundColor:whitecolor];
    [cancelBtn setTitleColor:AppThemeColor forState:UIControlStateNormal];
    cancelBtn.layer.masksToBounds=YES;
    if ([self.view_from isEqualToString:@"addbanner"]){
        if (!delegate.googlemapFlag){
            [cancelBtn addTarget:self action:@selector(cancelBtnTapped) forControlEvents:UIControlEventTouchUpInside];
        }
    }
    else{
        [cancelBtn addTarget:self action:@selector(cancelBtnTapped) forControlEvents:UIControlEventTouchUpInside];
    }
    
    [bottomView addSubview:cancelBtn];
    //[mapIconImgView addSubview:mapIconImgView];
    if ([self.view_from isEqualToString:@"chat"]) {
        cancelBtn.hidden = true;
        [submitBtn setTitle:[delegate.languageDict objectForKey:@"share_your_location"] forState:UIControlStateNormal];
        titleLabel.text = [delegate.languageDict objectForKey:@"share_location"];
        [submitBtn setFrame:CGRectMake(10, 10, delegate.windowWidth-20, 40)];
        submitBtn.imageEdgeInsets = UIEdgeInsetsZero;
        submitBtn.imageEdgeInsets = UIEdgeInsetsZero;
    }  else if ([self.view_from isEqualToString:@"addproduct"] || [self.view_from isEqualToString:@"profile"]){
        cancelBtn.hidden = true;
        [submitBtn setTitle:[delegate.languageDict objectForKey:@"gps_location"] forState:UIControlStateNormal];
        [submitBtn setTitleEdgeInsets:UIEdgeInsetsMake(0,0,0,0)];
        titleLabel.text = [delegate.languageDict objectForKey:@"change_location"];
        [submitBtn setFrame:CGRectMake(10, 10, delegate.windowWidth-20, 40)];
        
        submitBtn.imageEdgeInsets = UIEdgeInsetsZero;
        submitBtn.imageEdgeInsets = UIEdgeInsetsZero;
        //        [submitBtn setImageEdgeInsets:UIEdgeInsetsMake(0, -10, 0, 0)];
        //        [submitBtn setTitleEdgeInsets:UIEdgeInsetsMake(0, -50, 0, 0)];
        
        
        
    }
    
    
    else if ([self.view_from isEqualToString:@"addbanner"]){
        cancelBtn.hidden = true;
        //        submitBtn.hidden = true;
        [submitBtn setFrame:CGRectMake(10, 10, delegate.windowWidth-20, 40)];
        submitBtn.imageEdgeInsets = UIEdgeInsetsZero;
        submitBtn.imageEdgeInsets = UIEdgeInsetsZero;
        titleLabel.text =[delegate.languageDict objectForKey:@"location"];
        [submitBtn setTitle:[delegate.languageDict objectForKey:@"gps_location"] forState:UIControlStateNormal];
    }
    
    [self.navigationController.view  addSubview:bottomView];
    [self.navigationController.view  bringSubviewToFront:bottomView];
    
}

-(void)handleSingleTap:(UITapGestureRecognizer*) sender
{
        NSLog(@"This Image is tapped");
        [[UIApplication sharedApplication] openURL:[NSURL URLWithString: delegate.redirectURL] options:@{} completionHandler:nil];
}


//config search textfield
-(void)configSearchField{
    
    
    UIView * searchIconView = [[UIView alloc] initWithFrame:CGRectMake(0, 0,45, 45)];
    UIImageView * searchIcon  = [[UIImageView alloc] initWithFrame:CGRectMake(10, 10, 20, 20)];
    UIImage *image = [UIImage imageNamed:@"search_btn.png"];
    searchIcon.image = [image imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
    [searchIcon setTintColor:headercolor];
    [searchIconView addSubview:searchIcon];
    
    if (is_iPhoneX) {
        mapiconView = [[UIView alloc] initWithFrame:CGRectMake(315,100,45, 45)];
    }
    else if(is_iPhone6) {
        
        mapiconView = [[UIView alloc] initWithFrame:CGRectMake(320,100,45,45)];
        
    }
    else if(isAboveiOSVersion7){
        mapiconView = [[UIView alloc] initWithFrame:CGRectMake(350,100,45,45)];
    }
    
    else{
        mapiconView = [[UIView alloc] initWithFrame:CGRectMake(315,80,45, 45)];
    }
    [mapiconView setBackgroundColor:mapgreycolor];
    mapiconView.layer.masksToBounds = true;
    mapiconView.layer.cornerRadius = 5.0f;
    //.roundCorners(corners: [.topLeft,.topRight], radius: 5)
    
    
    if (is_iPhoneX) {
        searchTF = [[UITextField alloc] initWithFrame:CGRectMake(20, 100, delegate.windowWidth-90, 45)];
        
        mapicon = [UIButton buttonWithType:UIButtonTypeCustom];
        //   mapicon.frame = CGRectMake(5, 5, 28, 28);
        mapicon.frame = CGRectMake(mapiconView.frame.size.width/2-28/2, mapiconView.frame.size.height/2 - 28/2, 28, 28);
        
        
    }
    else if(isAboveiOSVersion7)
    {
        searchTF = [[UITextField alloc] initWithFrame:CGRectMake(20, 100, delegate.windowWidth-90, 45)];
        
        mapicon = [UIButton buttonWithType:UIButtonTypeCustom];
        //   mapicon.frame = CGRectMake(5, 5, 28, 28);
        mapicon.frame = CGRectMake(mapiconView.frame.size.width/2-28/2, mapiconView.frame.size.height/2 - 28/2, 28, 28);
    }
    
    else{
        searchTF = [[UITextField alloc] initWithFrame:CGRectMake(20, 80, delegate.windowWidth-90, 45)];
        mapicon = [UIButton buttonWithType:UIButtonTypeCustom];
        // mapicon.frame = CGRectMake(5, 5, 28, 28);
        
        mapicon.frame = CGRectMake(mapiconView.frame.size.width/2-28/2, mapiconView.frame.size.height/2 - 28/2, 28, 28);
    }
    
    [searchTF setDelegate:self];
    //    [mapicon setBackgroundColor: [UIColor lightGrayColor]];
    [mapicon setContentMode:UIViewContentModeScaleAspectFit];
    [mapicon setImage:[UIImage imageNamed:@"locationGreen@2x.png"]forState:UIControlStateNormal];
    
    
    if(imgadsenseFlag)
    {
        // [mapicon addTarget:self action:@selector(imgAdsenseIconTapped) forControlEvents:UIControlEventTouchUpInside];
        [mapicon addTarget:self action:@selector(imgAdsenseSetLocTapped) forControlEvents:UIControlEventTouchUpInside];
    }
    else{
        [mapicon addTarget:self action:@selector(imgAdsenseSetLocTapped) forControlEvents:UIControlEventTouchUpInside];
        //[mapicon addTarget:self action:@selector(mapiconTapped) forControlEvents:UIControlEventTouchUpInside];
    }
    
    [self.navigationController.view addSubview:mapiconView];
    [mapiconView addSubview:mapicon];
    
    searchTF.layer.shadowColor = appblackcolor.CGColor;
    searchTF.layer.shadowOffset = CGSizeMake(0, 0);
    searchTF.layer.shadowOpacity = 0.5;
    searchTF.alpha = 0.9;
    searchTF.backgroundColor = whitecolor;
    searchTF.placeholder = [delegate.languageDict valueForKey:@"search_map"];
    searchTF.layer.cornerRadius = 5.0f;
    searchTF.clipsToBounds = false;
    
    searchTF.font = [UIFont fontWithName:appFontRegular size:16];
    searchTF.borderStyle = UITextBorderStyleNone;
    searchTF.clearButtonMode = UITextFieldViewModeAlways;
    searchTF.leftView = searchIconView;
    searchTF.leftViewMode = UITextFieldViewModeAlways;
    searchTF.delegate = self;
    
    if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
        searchTF.semanticContentAttribute = UISemanticContentAttributeForceRightToLeft;
        searchTF.textAlignment = NSTextAlignmentRight;
    }
    
    [self.navigationController.view addSubview:searchTF];
    [self.navigationController.view bringSubviewToFront:searchTF];
    
    [self autoCompleteView];
    
    if(imgadsenseFlag && [delegate.search_address isEqualToString:@"WorldWide" ] && ([self.view_from isEqualToString:@"search"] || [self.view_from isEqualToString:@"search_home"]))
    {
        searchTF.text = delegate.search_address;
        if([searchTF.text isEqualToString:@"WorldWide"]){
            searchTF.text = @"";
        }
        
        // delegate.search_address = delegate.currentaddress ;
        [[NSUserDefaults standardUserDefaults] setObject:delegate.currentaddress forKey:@"search_temp_address"];
        
        [[NSUserDefaults standardUserDefaults] setObject:[NSString stringWithFormat:@"%.8f", delegate.currentlatitude] forKey:@"search_temp_lat"];
        
        [[NSUserDefaults standardUserDefaults] setObject:[NSString stringWithFormat:@"%.8f", delegate.currentlongitude] forKey:@"search_temp_lng"];
        
        
    }
    else if(delegate.googlemapFlag && [delegate.search_address isEqualToString:@"WorldWide" ] && ([self.view_from isEqualToString:@"search"] || [self.view_from isEqualToString:@"search_home"]))
    {
        searchTF.text = delegate.search_address;
        if([searchTF.text isEqualToString:@"WorldWide"]){
            searchTF.text = @"";
        }
        // delegate.search_address = delegate.currentaddress ;
        [[NSUserDefaults standardUserDefaults] setObject:delegate.currentaddress forKey:@"search_temp_address"];
        
        [[NSUserDefaults standardUserDefaults] setObject:[NSString stringWithFormat:@"%.8f", delegate.currentlatitude] forKey:@"search_temp_lat"];
        
        [[NSUserDefaults standardUserDefaults] setObject:[NSString stringWithFormat:@"%.8f", delegate.currentlongitude] forKey:@"search_temp_lng"];
    }
    
    
    
    if([self.view_from isEqualToString:@"addbanner"]){
        
        
        if([delegate.location_address isEqualToString:@"WorldWide"]){
            searchTF.text = @"";
        }
        else {
            searchTF.text = delegate.location_address;
        }
    }
    
    else if( [self.view_from isEqualToString:@"addproduct"]){
        if([delegate.location_address isEqualToString:@"WorldWide"]){
            //modified-AR
            searchTF.text = @"";
            //                searchTF.text = delegate.currentaddress;
        }else{
            //modified-AR
            //                searchTF.text = delegate.location_address;
            
            searchTF.text = [[NSUserDefaults standardUserDefaults] valueForKey:@"get_last_location"];
            
        }
        
    } else if( [self.view_from isEqualToString:@"profile"]){
        //   searchTF.text = [[NSUserDefaults standardUserDefaults] valueForKey:@"dismiss_loc_profile"];
    }
    
    else{
        
        NSLog(@"search addrs =%@", searchText);
        if([delegate.search_address isEqualToString:@"WorldWide"])
        {
            searchTF.text = @"";
        }
        else{
//            searchTF.text = delegate.search_address ;
            searchTF.text = searchText ;
            //  delegate.search_address = searchTF.text;
        }
        if([self.view_from isEqualToString:@"search_home"]){
            searchTF.text = searchText;
        }
        
    }
    
    
}

//config autom complete tableview
-(void)autoCompleteView{
    autoCompleteView =  [[UIView alloc] initWithFrame:CGRectMake(20, 70, delegate.windowWidth-40, 150)];
    autoCompleteView.layer.cornerRadius = 5.0f;
    [autoCompleteView setBackgroundColor:BackGroundColor];
    
    
    if ([self.view_from isEqualToString:@"addbanner"]){
        if(delegate.googlemapFlag){
            
            autoCompleteView = [[UIView alloc] initWithFrame:CGRectMake(20, 70, delegate.windowWidth-40, 150)];
            searchTableView= [[UITableView alloc] initWithFrame:CGRectMake(0, 0,delegate.windowWidth-40 , 150)];
            
            //            autoCompleteView =  [[UIView alloc] initWithFrame:CGRectMake(20, 70, delegate.windowWidth-40, 150)];
            //            if(is_iPhoneX){
            //                [autoCompleteView setFrame:CGRectMake(20, 147, delegate.windowWidth-40, 150)];
            //            }
            //            searchTableViewsearchTableView= [[UITableView alloc] initWithFrame:CGRectMake(0, 0,delegate.windowWidth-40 , 150)];
        }
        else{
            autoCompleteView =  [[UIView alloc] initWithFrame:CGRectMake(20, 70, delegate.windowWidth-40, 150)];
            if(is_iPhoneX){
                [autoCompleteView setFrame:CGRectMake(20, 87, delegate.windowWidth-40, 150)];
            }
            searchTableView= [[UITableView alloc] initWithFrame:CGRectMake(0, 0,delegate.windowWidth-40 , 150)];
        }
    }
    else{
        if(delegate.googlemapFlag)
        {
            autoCompleteView = [[UIView alloc] initWithFrame:CGRectMake(20, 70, delegate.windowWidth-40, 150)];
            searchTableView= [[UITableView alloc] initWithFrame:CGRectMake(0, 0,delegate.windowWidth-40 , 150)];
        }
        else{
            autoCompleteView = [[UIView alloc] initWithFrame:CGRectMake(20, 70, delegate.windowWidth-40, 150)];
            searchTableView= [[UITableView alloc] initWithFrame:CGRectMake(0, 0,delegate.windowWidth-40 , 150)];
        }
    }
    
    searchTableView.delegate = self;
    searchTableView.dataSource = self;
    searchTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    autoCompleteView.hidden = true;
    
    [autoCompleteView addSubview:searchTableView];
    [self.view addSubview:autoCompleteView];
    [self.view bringSubviewToFront:autoCompleteView];
}


-(void) allocLocationManager
{
    locationManager = [[CLLocationManager alloc] init];
    
    
    locationManager.delegate = self;
    locationManager.desiredAccuracy = kCLLocationAccuracyBest;
    locationManager.distanceFilter = kCLDistanceFilterNone;
    //getting location
//    [locationManager startUpdatingLocation];
    
    //    locationManager.delegate = self;
    //    locationManager.distanceFilter = kCLDistanceFilterNone;
    //    locationManager.desiredAccuracy = kCLLocationAccuracyHundredMeters;
    if ([[[UIDevice currentDevice] systemVersion] floatValue] >= 8.0)
        [locationManager requestWhenInUseAuthorization];
}


//config default location manager
-(void)configLocationManager{
    
//    if(!locationManager)
//    {
//    }
//    else
//    {
//
//    }
    [locationManager startUpdatingLocation];


    
}

#pragma mark location manager delegate

- (void)locationManager:(CLLocationManager *)manager didUpdateLocations:(NSArray *)locations{
    
    
    NSLog(@"didUpdateLocations");
    CLLocation *location = [manager location];
    current_location = location.coordinate;
    NSLog(@"current_location : %f %f",current_location.latitude,current_location.longitude);
    if (!homepageFlag)
    {
        NSLog(@"Mani Location 1");
        if ([self.view_from isEqualToString:@"search"] || [self.view_from isEqualToString:@"search_home"] ||  [self.view_from isEqualToString:@"profile"]) {
            //check and moved to previous selected location
            if ([delegate.search_address isEqualToString:@"WorldWide"] || [delegate.search_address isEqualToString:@"North Atlantic Ocean"]) {
                [mapView animateToLocation:location.coordinate]; // current location
                location_coordinate = location.coordinate;
//                if(imgadsenseFlag)
//                {
                    [self getAddress:location.coordinate];
//                }
            }
            else{//current location
                [mapView animateToLocation:location.coordinate];
                location_coordinate = location.coordinate;
                if(imgadsenseFlag)
                {
                    [self getAddress:location.coordinate];
                }else{
                    [self getAddress:location.coordinate];
                }
                
            }
        }
        else if ([self.view_from isEqualToString:@"addproduct"] || [self.view_from isEqualToString:@"addbanner"]) {
            if ([delegate.location_address isEqualToString:@"WorldWide"] || [delegate.location_address isEqualToString:@"North Atlantic Ocean"]) {
                
                if ([self.view_from isEqualToString:@"addproduct"]){
                    if ([searchTF.text isEqualToString:@""] || mapisInitial || mapiconTapped){
                        mapisInitial = NO;
                        mapiconTapped = NO;
                        [mapView animateToLocation:location.coordinate]; // current location
                    }
                }
                else{
                    [mapView animateToLocation:location.coordinate]; // current location
                    
                }
                
                location_coordinate = location.coordinate;
//                if(imgadsenseFlag)
//                {
                    [self getAddress:location.coordinate];
//                }
            }
            else{//current location
                if ([self.view_from isEqualToString:@"addproduct"] || [self.view_from isEqualToString:@"addbanner"]){
                    if ([searchTF.text isEqualToString:@""] || mapisInitial || mapiconTapped){
                        mapiconTapped = NO;
                        mapisInitial = NO;
                        [mapView animateToLocation:location.coordinate]; // current location
                    }
                }
                else{
                    if ([self.view_from isEqualToString:@"addproduct"]){
                        if ([searchTF.text isEqualToString:@""] || mapisInitial || mapiconTapped){
                            mapisInitial = NO;
                            mapiconTapped = NO;
                            [mapView animateToLocation:location.coordinate]; // current location
                        }
                    }
                }
                [self getAddress:location.coordinate];
            }
            //                [mapView animateToLocation:location.coordinate];
            location_coordinate = location.coordinate;
            if(imgadsenseFlag){
                [self getAddress:location.coordinate];
            }
        }
        
    }else{//current location
        [mapView animateToLocation:location.coordinate];
        location_coordinate = location.coordinate;
//        if(imgadsenseFlag)
//        {
            [self getAddress:location.coordinate];
//        }
    }
   
//    [self configFetcher:location.coordinate];
    [locationManager stopUpdatingLocation];
    homepageFlag = NO;
}



- (void)locationManager:(CLLocationManager *)manager didChangeAuthorizationStatus:(CLAuthorizationStatus)status

{
    NSLog(@"didChangeAuthorizationStatus");

    switch (status) {
        case kCLAuthorizationStatusNotDetermined:
        case kCLAuthorizationStatusRestricted:
        case kCLAuthorizationStatusDenied:
        {
        }
            break;
        default:{
        }
            break;
    }
}

//config auto complete fetcher and session tokens
-(void)configFetcher:(CLLocationCoordinate2D)coordinate{
    //autocomplete fetcher
    NSLog(@"configFetcher");

    GMSAutocompleteSessionToken * token = [[GMSAutocompleteSessionToken alloc] init];
    GMSAutocompleteFilter * filter = [[GMSAutocompleteFilter alloc] init];
    GMSCoordinateBounds * bounds = [[GMSCoordinateBounds alloc] initWithCoordinate:coordinate coordinate:coordinate];
    if(resetCurrentLocationFlag){
        select_from = @"Normal";
//        [self getAddress:coordinate]; // mani
    }
    filter.type = kGMSPlacesAutocompleteTypeFilterNoFilter;
    [fetcher provideSessionToken:token];
    fetcher = [[GMSAutocompleteFetcher alloc] initWithBounds:bounds filter:filter];
    //    fetcher = [[GMSAutocompleteFetcher alloc]  filter:filter];
    fetcher.delegate = self;
}


#pragma autocomplete delegate
- (void)didAutocompleteWithPredictions:(NSArray<GMSAutocompletePrediction *> *)predictions{
    [locationArray removeAllObjects];
    NSLog(@"didAutocompleteWithPredictions");

    for (GMSAutocompletePrediction * location in predictions)
    {
        NSLog(@"%@plzgegeitee", location);
        
        //        NSLog(@"%@", location.placeID);
        //        NSLog(@"%@", location.attributedPrimaryText);
        //        NSLog(@"%@", location.attributedSecondaryText);
    }
    [locationArray addObjectsFromArray:predictions];
    NSLog(@"Prediction : %@",predictions);
    if ([locationArray count]!=0) {
        //        if ([self.view_from isEqualToString:@"addbanner"]){
        //            if(delegate.googlemapFlag){
        //                [self.navigationController.view  addSubview:autoCompleteView];
        //            }
        //
        //        }
        
        autoCompleteView.hidden = false;
        [self setTableFrame];
        [searchTableView reloadData];
    }
}
- (void)didFailAutocompleteWithError:(NSError *)error{
    
}

#pragma mark - change Frame for autocompleview & searchtableview as per location array count
-(void)setTableFrame{
    if([locationArray count]==0){
        [autoCompleteView setHidden:YES];
    } else if([locationArray count]==1){
        //                    autoCompleteView =  [[UIView alloc] initWithFrame:CGRectMake(20, 130, delegate.windowWidth-40, 80)];
        [autoCompleteView setFrame:CGRectMake(autoCompleteView.frame.origin.x, autoCompleteView.frame.origin.y, autoCompleteView.frame.size.width, 40)];
        [searchTableView setFrame:CGRectMake(searchTableView.frame.origin.x, searchTableView.frame.origin.y, searchTableView.frame.size.width, 40)];
        searchTableView.scrollEnabled = NO;
    } else if([locationArray count]==2){
        [autoCompleteView setFrame:CGRectMake(autoCompleteView.frame.origin.x, autoCompleteView.frame.origin.y, autoCompleteView.frame.size.width, 80)];
        [searchTableView setFrame:CGRectMake(searchTableView.frame.origin.x, searchTableView.frame.origin.y, searchTableView.frame.size.width, 80)];
        searchTableView.scrollEnabled = NO;
    } else if([locationArray count]==3){
        [autoCompleteView setFrame:CGRectMake(autoCompleteView.frame.origin.x, autoCompleteView.frame.origin.y, autoCompleteView.frame.size.width, 120)];
        [searchTableView setFrame:CGRectMake(searchTableView.frame.origin.x, searchTableView.frame.origin.y, searchTableView.frame.size.width, 120)];
        searchTableView.scrollEnabled = NO;
    } else{
        [autoCompleteView setFrame:CGRectMake(autoCompleteView.frame.origin.x, autoCompleteView.frame.origin.y, autoCompleteView.frame.size.width, 150)];
        [searchTableView setFrame:CGRectMake(searchTableView.frame.origin.x, searchTableView.frame.origin.y, searchTableView.frame.size.width, 150)];
        searchTableView.scrollEnabled = YES;
    }
}

#pragma mark - TableViewDataSource
-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 1;
}


-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    return 41;
}


- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    
    
    return [locationArray count];
    
    
    
    
}


- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString *cellIdentifier = @"cellIdentifier";
    
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
    if (cell == nil)
    {
        cell = [[[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault
                                       reuseIdentifier:cellIdentifier] autorelease];
    }
    
    [[cell.contentView subviews] makeObjectsPerformSelector:@selector(removeFromSuperview)];
    [cell setSelectionStyle:UITableViewCellSelectionStyleNone];
    cell.accessoryType = UITableViewCellAccessoryNone;
    /**** it is show the auto complete location ****/
    if([[locationArray objectAtIndex:indexPath.row] isKindOfClass:[GMSAutocompletePrediction class]]){
        GMSAutocompletePrediction * location = [locationArray objectAtIndex:indexPath.row];
        if (delegate.googlemapFlag){
            //modified-AE
            //[cell.textLabel setAttributedText:location.attributedFullText];
            
            // Create a mutable copy of the NSAttributedString
            NSMutableAttributedString *mutableAttributedText = [[NSMutableAttributedString alloc] initWithAttributedString:location.attributedFullText];

            // Define the range for the entire string
            NSRange range = NSMakeRange(0, mutableAttributedText.length);

            // Use a regular expression to find and replace all spaces
            [mutableAttributedText.mutableString replaceOccurrencesOfString:@" "
                                                                 withString:@""
                                                                    options:NSLiteralSearch
                                                                      range:range];

            // Set the modified attributed text to the label
            [cell.textLabel setAttributedText:mutableAttributedText];

            //                [cell.textLabel setAttributedText:location.attributedSecondaryText];
        }
        else{
            
            //[cell.textLabel setAttributedText:location.attributedFullText];
            
            // Create a mutable copy of the NSAttributedString
            NSMutableAttributedString *mutableAttributedText = [[NSMutableAttributedString alloc] initWithAttributedString:location.attributedFullText];

            // Define the range for the entire string
            NSRange range = NSMakeRange(0, mutableAttributedText.length);

            // Use a regular expression to find and replace all spaces
            [mutableAttributedText.mutableString replaceOccurrencesOfString:@" "
                                                                 withString:@""
                                                                    options:NSLiteralSearch
                                                                      range:range];

            // Set the modified attributed text to the label
            [cell.textLabel setAttributedText:mutableAttributedText];

            //                [cell.textLabel setAttributedText:location.attributedSecondaryText];
            //searchTF.placeholder = [delegate.languageDict valueForKey:@"search_map"];
        }
    }else{
        [cell.textLabel setText:@""];
        
        [cell.textLabel setFrame:CGRectMake(80, 0, cell.textLabel.frame.size.width-90, cell.textLabel.frame.size.height)];
        
        UILabel * locationLbl = [[[UILabel alloc]init]autorelease];
        [locationLbl setFrame:CGRectMake(40,0,cell.contentView.frame.size.width-50,40)];
        [locationLbl setText:[locationArray objectAtIndex:indexPath.row]];
        [locationLbl setTextColor:AppTextColor];
        locationLbl.font = [UIFont fontWithName:appFontRegular size:14];
        [cell.contentView addSubview:locationLbl];
        
        UIImageView *checkiconimg = [[[UIImageView alloc] init] autorelease];
        [checkiconimg setFrame:CGRectMake(10, 10, 20, 20)];
        [checkiconimg setImage:[UIImage imageNamed:@"maphistory.png"]];
        [checkiconimg setContentMode:UIViewContentModeScaleAspectFit];
        [cell.contentView addSubview:checkiconimg];
        if(locationArray.count == indexPath.row+1){
            [checkiconimg setImage:[UIImage imageNamed:@"mapclose.png"]];
        }
    }
    [cell.textLabel setFont:[UIFont fontWithName:appFontRegular size:14]];
    
    
    
    //Ads
    
    //         else{
    //        [cell setImage:[UIImage imageNamed:@"close-gray.png"]];
    //        [cell setText:[delegate.languageDict valueForKey:@"Clear History"]];
    //    }
    //
    
    
    
    //    if ([self.view_from isEqualToString:@"addbanner"]){
    //        if (delegate.googlemapFlag){
    //            [cell.textLabel setAttributedText:location.attributedFullText];
    //        }
    //        else{
    //            searchTF.placeholder = [delegate.languageDict valueForKey:@"search_map"];
    //        }
    //    }
    //    else{
    //        [cell.textLabel setAttributedText:location.attributedFullText];
    //    }
    // [cell.textLabel setAttributedText:location.attributedFullText];
    if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
        [cell.textLabel setTextAlignment:NSTextAlignmentRight];
    }else{
        [cell.textLabel setTextAlignment:NSTextAlignmentLeft];
    }
    return cell;
}


#pragma mark TableViewDelegate
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    delegate.sliderChange = NO;
    //modified-AR
    if([[locationArray objectAtIndex:indexPath.row] isKindOfClass:[GMSAutocompletePrediction class]]){
        searchDidTapped = true;
        isDropDown = true;
        isInitial = false;
        [searchTF resignFirstResponder];
        select_from = @"autocomplete";
        autoCompleteView.hidden = true;
        GMSAutocompletePrediction * location = [locationArray objectAtIndex:indexPath.row];
        
        
        NSLog(@"location : %@",location);
        //modified-AR
        NSMutableAttributedString *mutableAttributedText = [[NSMutableAttributedString alloc] initWithAttributedString:location.attributedFullText];

        // Define the range for the entire string
        NSRange range = NSMakeRange(0, mutableAttributedText.length);

        // Use a regular expression to find and replace all spaces
        [mutableAttributedText.mutableString replaceOccurrencesOfString:@" "
                                                             withString:@""
                                                                options:NSLiteralSearch
                                                                  range:range];
        //searchTF.attributedText = location.attributedFullText;
        searchTF.attributedText = mutableAttributedText;
        //    searchTF.attributedText = location.attributedSecondaryText;
        
        NSLog(@"%@",location.attributedFullText);

//        if([self.view_from isEqualToString:@"addproduct"]){
            //modified-AR
            //        NSArray * seperateArray = [location.attributedSecondaryText.string componentsSeparatedByString:@","];
            NSArray * seperateArray = [location.attributedFullText.string componentsSeparatedByString:@","];
            if([seperateArray count]!=0){
                if(seperateArray.count>=4){
                    NSMutableArray * tempLocation = [[NSMutableArray alloc] init];
                    int countt = (int)seperateArray.count;
                    [tempLocation addObject:[NSString stringWithFormat:@"%@",[seperateArray objectAtIndex:countt-4]]];
                    [tempLocation addObject:[NSString stringWithFormat:@"%@",[seperateArray objectAtIndex:countt-3]]];
                    [tempLocation addObject:[NSString stringWithFormat:@"%@",[seperateArray objectAtIndex:countt-2]]];
                    [tempLocation addObject:[NSString stringWithFormat:@"%@",[seperateArray objectAtIndex:countt-1]]];
                    [showLocationArray replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%@,%@,%@,%@",[tempLocation objectAtIndex:0] ,[tempLocation objectAtIndex:1],[tempLocation objectAtIndex:2],[tempLocation objectAtIndex:3]]];
                }else{
                    [showLocationArray replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%@",location.attributedFullText.string]];

                }
            }
//        }
        if(([self.view_from isEqualToString:@"addproduct"] || [self.view_from isEqualToString:@"addbanner"])){
                 [showLocationArray replaceObjectAtIndex:1 withObject:[showLocationArray objectAtIndex:0]];
                 [showLocationArray replaceObjectAtIndex:0 withObject:location.attributedFullText.string];
             }

        [self getLocationFromAddr:location.attributedFullText.string];
//        [self getLocationFromAddr:[showLocationArray objectAtIndex:0]];
        //    [self getLocationFromAddr:location.attributedSecondaryText.string];
    }else if([[locationArray objectAtIndex:indexPath.row] isEqualToString:@"Clear History"]){
        [locationArray removeAllObjects];
        [delegate.savedArray removeAllObjects];
        [[NSUserDefaults standardUserDefaults] setObject:@"" forKey:@"savedLocation"];
        [self setTableFrame];
        [searchTableView reloadData];
        [autoCompleteView setHidden:YES];
    }else{
       
        searchDidTapped = true;
        isDropDown = true;
        isInitial = false;
        [searchTF resignFirstResponder];
        select_from = @"autocomplete";
        autoCompleteView.hidden = true;
        searchTF.text = [NSString stringWithFormat:@"%@",[locationArray objectAtIndex:indexPath.row]];
        //modified-AR
        //        searchTF.attributedText = location.attributedFullText;
        //    searchTF.attributedText = location.attributedSecondaryText;
        if([self.view_from isEqualToString:@"addproduct"] || [self.view_from isEqualToString:@"search_home"]){
            //modified-AR
            //                    GMSAutocompletePrediction * location = [locationArray objectAtIndex:indexPath.row];
            
            //        NSArray * seperateArray = [location.attributedSecondaryText.string componentsSeparatedByString:@","];
            NSArray * seperateArray = [[NSString stringWithFormat:@"%@",[locationArray objectAtIndex:indexPath.row]] componentsSeparatedByString:@","];
            if([seperateArray count]!=0){
                if(seperateArray.count>=4){
                    NSMutableArray * tempLocation = [[NSMutableArray alloc] init];
                    int countt = (int)seperateArray.count;
                    [tempLocation addObject:[NSString stringWithFormat:@"%@",[seperateArray objectAtIndex:countt-4]]];
                    [tempLocation addObject:[NSString stringWithFormat:@"%@",[seperateArray objectAtIndex:countt-3]]];
                    [tempLocation addObject:[NSString stringWithFormat:@"%@",[seperateArray objectAtIndex:countt-2]]];
                    [tempLocation addObject:[NSString stringWithFormat:@"%@",[seperateArray objectAtIndex:countt-1]]];
                    [showLocationArray replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%@,%@,%@,%@",[tempLocation objectAtIndex:0] ,[tempLocation objectAtIndex:1],[tempLocation objectAtIndex:2],[tempLocation objectAtIndex:3]]];
                    NSLog(@"%@Msdchkinfsolai12",[tempLocation objectAtIndex:1] );
                    [showLocationArray replaceObjectAtIndex:1 withObject:[locationArray objectAtIndex:indexPath.row]];

                }else{
                    [showLocationArray replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%@",[locationArray objectAtIndex:indexPath.row]]];

                }
                
//                [showLocationArray replaceObjectAtIndex:1 withObject:[locationArray objectAtIndex:indexPath.row]];
            }
        }
        NSLog(@"showLocationArray123 %@",showLocationArray);
        NSLog(@"%@Msdchkinfosolai", [NSString stringWithFormat:@"%@", [locationArray objectAtIndex:indexPath.row]]);

//        [self getLocationFromAddr:[NSString stringWithFormat:@"%@",[locationArray objectAtIndex:indexPath.row]]];
//        [self getLocationFromAddr:[showLocationArray objectAtIndex:0]];
        [self getLocationFromAddr:[locationArray objectAtIndex:indexPath.row]];

    }
}

#pragma mark mapview delegate
- (void)mapView:(GMSMapView *)mapView idleAtCameraPosition:(GMSCameraPosition *)position{
    if(isCurrentLocationTapped)
    {
        isCurrentLocationTapped = NO;
        return;
    }
    NSLog(@"idleAtCameraPosition");
    if ((isInitial) && (mapiconTapped)) {
//
        NSLog(@"idleAtCameraPosition1");
    }
   
    else{
        if (!isDropDown) {
            NSLog(@"Mani Location 2");

            CGPoint point = mapView.center;
            CLLocationCoordinate2D coor = [mapView.projection coordinateForPoint:CGPointMake(point.x, point.y)];
            [self getAddress:coor];

            if(isInitial){
                NSLog(@"idleAtCameraPosition3");
                locBool = YES;
                coor = CLLocationCoordinate2DMake(delegate.search_lat, delegate.search_lng);
                [self getAddress:coor];

            }
            else
            {
                                NSLog(@"coor_location : %f %f",coor.latitude,coor.longitude);
                                [self getAddress:coor];

            }
            
            
//            else if(!mapiconTapped)
//            {
//                NSLog(@"coor_location : %f %f",coor.latitude,coor.longitude);
//                [self getAddress:coor];
//            }
//            else
//            {
//                NSLog(@"location_coordinate_location : %f %f",location_coordinate.latitude,location_coordinate.longitude);
//
//                [self getAddress:location_coordinate];
//            }
            NSLog(@"idleAtCameraPosition4");
        }
    }

}
//my location button tapped
- (BOOL)didTapMyLocationButtonForMapView:(GMSMapView *)mapView{
    NSLog(@"didTapMyLocationButtonForMapView");

    isInitial = true;
    isCurrentTap = true;//set current location tap action
    location_coordinate = current_location;
    NSLog(@"Address: %@", locationArray);
    [mapView animateToLocation:current_location]; // current location
    return true;
}

//mapview will start movef
- (void)mapView:(GMSMapView *)mapView willMove:(BOOL)gesture{
    NSLog(@"willMove");
    [autoCompleteView setHidden:YES];
    if (!isCurrentTap) {
        count ++;
        if (count == 2 || count == 1) {
            count = 0;
            isInitial = false; // disable initial flag based on the result
        }
    }
    
}

- (void)mapView:(GMSMapView *)mapView didBeginDraggingMarker:(GMSMarker *)marker{
    NSLog(@"didbegin drag");
}
- (void)mapView:(GMSMapView *)mapView didChangeCameraPosition:(GMSCameraPosition *)position{
    NSLog(@"didbegin camera");
}

//submit and return the choosed result to the desire viewcontroller
-(void)submitBtnTapped{
    NSLog(@"submitBtnTapped");
    delegate.sliderChange = NO;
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
        
        [self.navigationController presentViewController:alert animated:true completion:nil];
        
    }else if([self.view_from isEqualToString:@"search_home"] && delegate.googlemapFlag && [delegate.home_address isEqualToString:@"WorldWide"] && (status == kCLAuthorizationStatusAuthorizedWhenInUse || status == kCLAuthorizationStatusAuthorizedAlways) && [searchTF.text isEqualToString:@""]){
        select_from = @"Normal";
        resetCurrentLocationFlag = YES;
        [self configLocationManager];
        
    }
//    else if([self.view_from isEqualToString:@"addproduct"] && [delegate.location_address isEqualToString:@"WorldWide"] && (status == kCLAuthorizationStatusAuthorizedWhenInUse || status == kCLAuthorizationStatusAuthorizedAlways) && [searchTF.text isEqualToString:@""]){
//        select_from = @"Normal";
//        resetCurrentLocationFlag = YES;
//        [self configLocationManager];
//        
//    }
    else if(status == kCLAuthorizationStatusAuthorizedWhenInUse || status == kCLAuthorizationStatusAuthorizedAlways)
    {

        [delegate.HomeSearchArray replaceObjectAtIndex:3 withObject:[NSString stringWithFormat:@"%@",[delegate.addcategoryFilterDict objectForKey:@"distance"]]];
        
        if([self.delegate respondsToSelector:@selector(dismissWithLocation:lat:lng:)]) {
            
            
            NSMutableArray * tempeAddress = [[NSMutableArray alloc] init];
            //                [tempeAddress addObject:[NSString stringWithFormat:@"%.8f",delegate.search_lat]];
            //                [tempeAddress addObject:[NSString stringWithFormat:@"%.8f",delegate.search_lng]];
            //                [tempeAddress addObject:[NSString stringWithFormat:@"%@",delegate.search_address]];
            [tempeAddress addObject:[NSString stringWithFormat:@"%.8f",[[[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_lat"]doubleValue]]];
            [tempeAddress addObject:[NSString stringWithFormat:@"%.8f",[[[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_lng"]doubleValue]]];
            if ([[[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_address"] isEqualToString:@"(null)"]){
                [[NSUserDefaults standardUserDefaults] setValue:@"WorldWide" forKey:@"search_temp_address"];
            }
            [tempeAddress addObject:[NSString stringWithFormat:@"%@",[[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_address"]]];
            BOOL containData = NO;
            int index = 10;
            for(int i=0;i<[delegate.savedArray count];i++){
//                if([[[delegate.savedArray objectAtIndex:i] objectAtIndex:2] isEqualToString:delegate.search_address]){
                if([[[delegate.savedArray objectAtIndex:i] objectAtIndex:2] isEqualToString:[[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_address"]]){
                    containData = YES;
                    index=i;
                    break;
                }
            }
            if(![delegate.savedArray containsObject:tempeAddress] && !containData){
                if([delegate.savedArray count]<3){
                    //                    [delegate.savedArray addObject:tempeAddress];
                    [delegate.savedArray insertObject:tempeAddress atIndex:0];
                }else{
                    [delegate.savedArray removeLastObject];
                    //                    [delegate.savedArray removeObjectAtIndex:0];
                    [delegate.savedArray insertObject:tempeAddress atIndex:0];
                    //                    [delegate.savedArray addObject:tempeAddress];
                }
                
                NSLog(@"delegate.savedArray3:%@",delegate.savedArray);
                if ([searchTF.text isEqualToString:@""]) {
                    [self configLocationManager];//MARK: Current Location updatation
                }else{
                    [[NSUserDefaults standardUserDefaults] setObject:delegate.savedArray forKey:@"savedLocation"];
                }

            }
            else{
                if(delegate.savedArray.count>index){
                    [delegate.savedArray removeObjectAtIndex:index];
                    [delegate.savedArray insertObject:tempeAddress atIndex:0];
                    [[NSUserDefaults standardUserDefaults] setObject:delegate.savedArray forKey:@"savedLocation"];
                    NSLog(@"delegate.savedArray4:%@",delegate.savedArray);
                }
            }
            
            
 
            if ([self.view_from isEqualToString:@"search_home"]  ) {//[self.view_from isEqualToString:@"addbanner"] || [self.view_from isEqualToString:@"search"]
                
                if([delegate.savedArray count]==0 || [[[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_address"] isEqualToString:@"WorldWide"]){
                    [[NSUserDefaults standardUserDefaults] setObject:delegate.currentaddress forKey:@"search_temp_address"];
                    
                    [[NSUserDefaults standardUserDefaults] setObject:[NSString stringWithFormat:@"%.8f", delegate.currentlatitude] forKey:@"search_temp_lat"];
                    
                    [[NSUserDefaults standardUserDefaults] setObject:[NSString stringWithFormat:@"%.8f", delegate.currentlongitude] forKey:@"search_temp_lng"];
                }
                if([self.view_from isEqualToString:@"search"] || [self.view_from isEqualToString:@"addbanner"]){
                    [delegate.HomeSearchtempArray replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%f",[[[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_lat"]doubleValue]]];//0.latitude
                    [delegate.HomeSearchtempArray replaceObjectAtIndex:1 withObject:[NSString stringWithFormat:@"%f",[[[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_lng"]doubleValue]]];//1.longitude
                    [delegate.HomeSearchtempArray replaceObjectAtIndex:2 withObject:[[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_address"]];//2.Current Placemark
                    
                }else if([self.view_from isEqualToString:@"search_home"]){
                    delegate.search_address = [[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_address"];
                    delegate.search_lat = [[[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_lat"]doubleValue];
                    delegate.search_lng = [[[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_lng"]doubleValue];
                    
//                    delegate.home_address = [[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_address"];
//                    delegate.home_lat = [[[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_lat"]doubleValue];
//                    delegate.home_lng = [[[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_lng"]doubleValue];
                    
                }
                
                
            }
            NSLog(@"Count -- > %@ %lu %@",showLocationArray,(unsigned long)[delegate.postProductArray count],delegate.currentaddress);
            
            
            if([self.view_from isEqualToString:@"addproduct"] && [delegate.location_address isEqualToString:@"WorldWide"] && (status == kCLAuthorizationStatusAuthorizedWhenInUse || status == kCLAuthorizationStatusAuthorizedAlways) && [searchTF.text isEqualToString:@""]){
                    select_from = @"Normal";
                    resetCurrentLocationFlag = YES;
                    [self configLocationManager];
            
                }
            
            if ([self.view_from isEqualToString:@"addproduct"] || [self.view_from isEqualToString:@"addbanner"]){
                
                [delegate.postProductArray replaceObjectAtIndex:20 withObject:[showLocationArray objectAtIndex:1]];
                if (![searchTF.text isEqualToString:@""]){
                    delegate.location_address = [[NSUserDefaults standardUserDefaults] valueForKey:@"selected_address"];
                }
                else{
//                    delegate.location_address = nil;
                    delegate.location_address = @"WorldWide";
                }
                if ((lat != 0) && ([self.view_from isEqualToString:@"addproduct"] || [self.view_from isEqualToString:@"addbanner"])) {
                    delegate.location_lat = lat;
                    delegate.location_lng = lng;
                }
                
                NSLog(@"Dismiss location Addprod and Addbanner =%@", delegate.location_address);
                
                if (delegate.location_address == nil  ||[delegate.location_address isEqualToString:@"WorldWide"]) {
                    [mapIconImgView setHidden:NO];
                    [mapicon setHidden:NO];
                    [mapiconView setHidden:NO];
                }else {
                    [mapIconImgView setHidden:YES];
                    [mapicon setHidden:YES];
                    [mapiconView setHidden:YES];
                }
                
            }
            if(imgadsenseFlag && [delegate.search_address isEqualToString:@"WorldWide" ] && ([self.view_from isEqualToString:@"search_home"] || [self.view_from isEqualToString:@"search"]))
            {
                [self.delegate dismissWithLocation:delegate.currentaddress lat:delegate.currentlatitude lng:delegate.currentlongitude];
                delegate.dismissAdsense = YES;
            }
            else{
//                [self.delegate dismissWithLocation:[[NSUserDefaults standardUserDefaults] valueForKey:@"selected_address"] lat:lat lng:lng]; //Sathish
                
                if ([self.view_from isEqualToString:@"addproduct"])
                {
//                    NSLog(@"C----->%@",currentLocationArray);
//                    NSLog(@"C----->%@",delegate.location_address);

                }
                if ([delegate.location_address isEqualToString:@"WorldWide"]) 
                {
                    if (currentLocationArray!=0)
                    {
                        delegate.location_address = [currentLocationArray objectAtIndex:2];
                        delegate.location_lat = [[currentLocationArray objectAtIndex:0]doubleValue];
                        delegate.location_lng = [[currentLocationArray objectAtIndex:1]doubleValue];
                        lat = delegate.location_lat;
                        lng = delegate.location_lng;
                        [delegate.postProductArray replaceObjectAtIndex:([delegate.postProductArray count]-4) withObject:[currentLocationArray objectAtIndex:3]];
                    }

                    
                }
                NSLog(@"<><><>%@",delegate.bannerShortAddress);
                
                if (currentLocationArray.count != 0)
                {
                    delegate.bannerShortAddress = [currentLocationArray objectAtIndex:3];
                }
                NSLog(@"<><><>%@",delegate.bannerShortAddress);

                [self.delegate dismissWithLocation:delegate.location_address lat:lat lng:lng];

            }
            if ([self.view_from isEqualToString:@"signup"]) {
                //   [self dismissViewControllerAnimated:YES completion:nil];
                if (![searchTF.text isEqualToString:@""]){
                    delegate.location_address = [[NSUserDefaults standardUserDefaults] valueForKey:@"selected_address"];
                }
                else{
                    delegate.location_address = nil;
                }
                
                //modified-AR
                if ((lat != 0) && ([self.view_from isEqualToString:@"addproduct"] || [self.view_from isEqualToString:@"addbanner"])) {
                    delegate.location_lat = lat;
                    delegate.location_lng = lng;
                }
            }
            else {
                if(imgadsenseFlag && [delegate.search_address isEqualToString:@"WorldWide" ]){
                    
                    searchTF.text = delegate.currentaddress;
                }
                else{
                    if(![self.view_from isEqualToString:@"addproduct"]){
                        searchTF.text = [[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_address"];
                    }
                }
                
               
                
                if ([self.view_from isEqualToString:@"search_home"]) {
                    if(!delegate.googlemapFlag ){
                        [displayLocationArray replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%f",delegate.currentlatitude]];
                        [displayLocationArray replaceObjectAtIndex:1 withObject:[NSString stringWithFormat:@"%f",delegate.currentlongitude]];
                          [displayLocationArray replaceObjectAtIndex:2 withObject:[NSString stringWithFormat:@"%@",delegate.currentaddress]];
                    }else{
                        if([delegate.home_address isEqualToString:@"WorldWide"]){
                        }
                    }
                    
                    NSLog(@"Mani test 2");

                    delegate.home_address = [displayLocationArray objectAtIndex:2];
                    delegate.home_lat = [[displayLocationArray objectAtIndex:0] doubleValue];
                    delegate.home_lng = [[displayLocationArray objectAtIndex:1] doubleValue];
                    [delegate.HomeSearchArray replaceObjectAtIndex:0 withObject:[displayLocationArray objectAtIndex:0]];
                    [delegate.HomeSearchArray replaceObjectAtIndex:1 withObject:[displayLocationArray objectAtIndex:1]];
                    [delegate.HomeSearchArray replaceObjectAtIndex:2 withObject:[displayLocationArray objectAtIndex:2]];
                    [[NSUserDefaults standardUserDefaults]setObject:[displayLocationArray objectAtIndex:0] forKey:@"home_lat"];
                    [[NSUserDefaults standardUserDefaults]setObject:[displayLocationArray objectAtIndex:1] forKey:@"home_lng"];
                    [[NSUserDefaults standardUserDefaults]setObject:[displayLocationArray objectAtIndex:2] forKey:@"home_address"];
                }else if ([self.view_from isEqualToString:@"search"]){
                    [delegate.HomeSearchtempArray replaceObjectAtIndex:0 withObject:[displayLocationArray objectAtIndex:0]];//0.latitude
                    [delegate.HomeSearchtempArray replaceObjectAtIndex:1 withObject:[displayLocationArray objectAtIndex:1]];//1.longitude
                    [delegate.HomeSearchtempArray replaceObjectAtIndex:2 withObject:[displayLocationArray objectAtIndex:2]];//2.Current Placemark
                }
                [mapIconImgView setHidden:YES];
                [mapicon setHidden:YES];
                [mapImageView setHidden:YES];
                [contentLabel setHidden:YES];
                [adsenseBanner setHidden:YES];
                [mapiconView setHidden:YES];
                [self.navigationController popViewControllerAnimated:NO];
            }
        }
    }
    
    else{
        [self allocLocationManager];
        [self configLocationManager];
    }
    
    
}

-(void)poptoHome{
    NSLog(@"poptoHome");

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
    //            [[UIApplication sharedApplication] openURL:[NSURL  URLWithString:UIApplicationOpenSettingsURLString] options:@{} completionHandler:nil];
    //
    //        }];
    //        [alert addAction:yesButton];
    //
    //        UIAlertAction* noButton = [UIAlertAction
    //                                   actionWithTitle:[delegate.languageDict objectForKey:@"cancel"]
    //                                   style:UIAlertActionStyleDefault
    //                                   handler:^(UIAlertAction * action) {
    //            //Handle no, thanks button
    //        }];
    //        [alert addAction:noButton];
    //
    //        [self.navigationController presentViewController:alert animated:true completion:nil];
    //
    //    }
    //    else if(status == kCLAuthorizationStatusAuthorizedWhenInUse || status == kCLAuthorizationStatusAuthorizedAlways)
    //    {
    [mapIconImgView setHidden:YES];
    [mapicon setHidden:YES];
    [mapImageView setHidden:YES];
    [contentLabel setHidden:YES];
    [adsenseBanner setHidden:YES];
    [mapiconView setHidden:YES];
    //100
    [delegate.HomeSearchArray replaceObjectAtIndex:3 withObject:[NSString stringWithFormat:@"%@",[delegate.addcategoryFilterDict objectForKey:@"distance"]]];
    
    if([self.delegate respondsToSelector:@selector(dismissWithLocation:lat:lng:)]) {
        if ([self.view_from isEqualToString:@"search_home"]  ) {//|| [self.view_from isEqualToString:@"search"]
            NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
            delegate.search_address = [defaults valueForKey:@"search_temp_address"];
            delegate.search_lat = [[defaults valueForKey:@"search_temp_lat"]doubleValue];
            delegate.search_lng = [[defaults valueForKey:@"search_temp_lng"]doubleValue];
            NSLog(@"Mani test 3");

            delegate.home_address = [defaults valueForKey:@"search_temp_address"];
            delegate.home_lat = [[defaults valueForKey:@"search_temp_lat"]doubleValue];
            delegate.home_lng = [[defaults valueForKey:@"search_temp_lng"]doubleValue];
            
            [delegate.HomeSearchArray replaceObjectAtIndex:0 withObject:[displayLocationArray objectAtIndex:0]];
            [delegate.HomeSearchArray replaceObjectAtIndex:1 withObject:[displayLocationArray objectAtIndex:1]];
            [delegate.HomeSearchArray replaceObjectAtIndex:2 withObject:[displayLocationArray objectAtIndex:2]];
            
            [[NSUserDefaults standardUserDefaults]setObject:[displayLocationArray objectAtIndex:0] forKey:@"home_lat"];
            [[NSUserDefaults standardUserDefaults]setObject:[displayLocationArray objectAtIndex:1] forKey:@"home_lng"];
            [[NSUserDefaults standardUserDefaults]setObject:[displayLocationArray objectAtIndex:2] forKey:@"home_address"];

        }else if([self.view_from isEqualToString:@"search"]){
            [delegate.HomeSearchtempArray replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%f",[[[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_lat"]doubleValue]]];//0.latitude
            [delegate.HomeSearchtempArray replaceObjectAtIndex:1 withObject:[NSString stringWithFormat:@"%f",[[[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_lng"]doubleValue]]];//1.longitude
            [delegate.HomeSearchtempArray replaceObjectAtIndex:2 withObject:[[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_address"]];//2.Current Placemark
            
        }
        if ([self.view_from isEqualToString:@"addproduct"] || [self.view_from isEqualToString:@"addbanner"]){
            
            [delegate.postProductArray replaceObjectAtIndex:20 withObject:[showLocationArray objectAtIndex:1]];
            if (![searchTF.text isEqualToString:@""]){
                delegate.location_address = [[NSUserDefaults standardUserDefaults] valueForKey:@"selected_address"];
            }
            else{
                delegate.location_address = nil;
            }
            if ((lat != 0) && ([self.view_from isEqualToString:@"addproduct"] || [self.view_from isEqualToString:@"addbanner"])) {
                delegate.location_lat = lat;
                delegate.location_lng = lng;
            }
            
            NSLog(@"Dismiss location Addprod and Addbanner =%@", delegate.location_address);
            
            if (delegate.location_address == nil  ||[delegate.location_address isEqualToString:@"WorldWide"]) {
                [mapIconImgView setHidden:NO];
                [mapicon setHidden:NO];
                [mapiconView setHidden:NO];
            }else {
                [mapIconImgView setHidden:YES];
                [mapicon setHidden:YES];
                [mapiconView setHidden:YES];
            }
            
        }
//        if(imgadsenseFlag && [delegate.search_address isEqualToString:@"WorldWide" ] && ([self.view_from isEqualToString:@"search_home"] || [self.view_from isEqualToString:@"search"]))

        if(imgadsenseFlag && ([self.view_from isEqualToString:@"search_home"] || [self.view_from isEqualToString:@"search"]))
        {
            [self.delegate dismissWithLocation:delegate.currentaddress lat:delegate.currentlatitude lng:delegate.currentlongitude];
            delegate.dismissAdsense = YES;
        }
        else{
            [self.delegate dismissWithLocation:[[NSUserDefaults standardUserDefaults] valueForKey:@"selected_address"] lat:lat lng:lng];
        }
        if ([self.view_from isEqualToString:@"signup"]) {
            //   [self dismissViewControllerAnimated:YES completion:nil];
            if (![searchTF.text isEqualToString:@""]){
                delegate.location_address = [[NSUserDefaults standardUserDefaults] valueForKey:@"selected_address"];
            }
            else{
                delegate.location_address = nil;
            }
            
            //modified-AR
            if ((lat != 0) && ([self.view_from isEqualToString:@"addproduct"] || [self.view_from isEqualToString:@"addbanner"])) {
                delegate.location_lat = lat;
                delegate.location_lng = lng;
            }
        }
        else {
            if(imgadsenseFlag && [delegate.search_address isEqualToString:@"WorldWide" ]){
                searchTF.text = delegate.currentaddress;
            }
            else{
                searchTF.text = [[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_address"];
            }
            [self.navigationController popViewControllerAnimated:NO];
        }
    }
    // }
    
    else{
        [self configLocationManager];
    }
    
    
}

-(void)mapiconTapped
{
    NSLog(@"mapiconTapped");
    [mapIconImgView setHidden:YES];
    [mapicon setHidden:YES];
    [mapImageView setHidden:YES];
    [contentLabel setHidden:YES];
    [adsenseBanner setHidden:YES];
    [mapiconView setHidden:YES];
    //100
    [delegate.HomeSearchArray replaceObjectAtIndex:3 withObject:[NSString stringWithFormat:@"%@",[delegate.addcategoryFilterDict objectForKey:@"distance"]]];
    
    if([self.delegate respondsToSelector:@selector(dismissWithLocation:lat:lng:)]) {
        if ([self.view_from isEqualToString:@"search_home"] || [self.view_from isEqualToString:@"search"]) {
            //            delegate.search_address = [[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_address"];
            //            delegate.search_lat = [[[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_lat"]doubleValue];
            //            delegate.search_lng = [[[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_lng"]doubleValue];
            [searchTF setText:delegate.search_address];
            
        }
        if ([self.view_from isEqualToString:@"addproduct"] || [self.view_from isEqualToString:@"addbanner"] || [self.view_from isEqualToString:@"profile"]){
            delegate.location_address = [[NSUserDefaults standardUserDefaults] valueForKey:@"selected_address"];
            //modified-AR
            if ((lat != 0) && ([self.view_from isEqualToString:@"addproduct"] || [self.view_from isEqualToString:@"addbanner"])) {
                delegate.location_lat = lat;
                delegate.location_lng = lng;
            }
            [searchTF setText:delegate.location_address];
            
        }
        
    }
    [self.delegate dismissWithLocation:[[NSUserDefaults standardUserDefaults] valueForKey:@"selected_address"] lat:lat lng:lng];
    
    if ([self.view_from isEqualToString:@"signup"]) {
        [self dismissViewControllerAnimated:YES completion:nil];
    }
    else {
        [self.navigationController popViewControllerAnimated:NO];
    }
    
}


//remove location button
-(void)cancelBtnTapped{
    NSLog(@"cancelBtnTapped");

    [mapImageView setHidden:YES];
    [mapicon setHidden:YES];
    [mapIconImgView setHidden:YES];
    [mapiconView setHidden:YES];
    [adsenseBanner setHidden:YES];
    [contentLabel setHidden:YES];
    if ([self.view_from isEqualToString:@"search_home"] || [self.view_from isEqualToString:@"search"]) {
        delegate.search_address =@"WorldWide";
        delegate.search_lng = 0;
        delegate.search_lat =0;
    }
    
    if ([self.view_from isEqualToString:@"search"] || [self.view_from isEqualToString:@"search_home"] || [self.view_from isEqualToString:@"signup"]  ) {
        if([self.view_from isEqualToString:@"search"]){
            [delegate.HomeSearchtempArray replaceObjectAtIndex:0 withObject:@"0"];
            [delegate.HomeSearchtempArray replaceObjectAtIndex:1 withObject:@"0"];
            [delegate.HomeSearchtempArray replaceObjectAtIndex:2 withObject:@"WorldWide"];
            [delegate.HomeSearchtempArray replaceObjectAtIndex:3 withObject:@""];

        }else{
//            dispatch_async(dispatch_get_main_po queue(), ^{
                
                NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
            if (defaults) {
                [defaults setObject:@"WorldWide" forKey:@"search_temp_address"];
                [defaults setObject:@"0" forKey:@"search_temp_lat"];
                [defaults setObject:@"0" forKey:@"search_temp_lng"];
                [defaults synchronize];
            } else {
                NSLog(@"NSUserDefaults is nil");
            }
//            });
            [delegate.HomeSearchtempArray replaceObjectAtIndex:3 withObject:@""];

//                [[NSUserDefaults standardUserDefaults] setObject:@"WorldWide" forKey:@"search_temp_address"];
//                [[NSUserDefaults standardUserDefaults] setObject:@"0" forKey:@"search_temp_lat"];
//                [[NSUserDefaults standardUserDefaults] setObject:@"0" forKey:@"search_temp_lng"];
//                [[NSUserDefaults standardUserDefaults] synchronize];
        }
        
    }
    if([self.view_from isEqualToString:@"search_home"]){
        delegate.home_lat = 0;
        delegate.home_lng = 0;
        delegate.home_address = @"WorldWide";
        [delegate.HomeSearchArray replaceObjectAtIndex:0 withObject:@"0"];
        [delegate.HomeSearchArray replaceObjectAtIndex:1 withObject:@"0"];
        [delegate.HomeSearchArray replaceObjectAtIndex:2 withObject:@"WorldWide"];
        [delegate.HomeSearchArray replaceObjectAtIndex:3 withObject:@""];
        dispatch_async(dispatch_get_main_queue(), ^{
            [[NSUserDefaults standardUserDefaults] setObject:@"WorldWide" forKey:@"home_address"];
            [[NSUserDefaults standardUserDefaults] setObject:@"0" forKey:@"home_lat"];
            [[NSUserDefaults standardUserDefaults] setObject:@"0" forKey:@"home_lng"];
            [[NSUserDefaults standardUserDefaults] synchronize];
        });
    }
    if ([self.view_from isEqualToString:@"signup"]) {
        [self dismissViewControllerAnimated:YES completion:nil];
    }
    else {
        [self.navigationController popViewControllerAnimated:NO];
    }
    
    //    if([self.delegate respondsToSelector:@selector(dismissWithLocation:lat:lng:)]) {
    //        [self.delegate dismissWithLocation:[[NSUserDefaults standardUserDefaults] valueForKey:@"selected_address"] lat:delegate.search_lat lng:delegate.search_lng];
    //        if ([self.view_from isEqualToString:@"signup"]) {
    //            [self dismissViewControllerAnimated:YES completion:nil];
    //        }
    //        else {
    //            [self.navigationController popViewControllerAnimated:NO];
    //        }
    //
    //    }
    
}


//get full location information from selected address
-(void)getLocationFromAddr:(NSString *)location{
    NSLog(@"getLocationFromAddr:%@",location);
    
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }
    else
    {
        dispatch_async(dispatch_get_main_queue(), ^{
            NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
            NSString *esc_addr =  [location stringByAddingPercentEscapesUsingEncoding:NSUTF8StringEncoding];
            NSString *urlString = [NSString stringWithFormat:@"https://maps.google.com/maps/api/geocode/json?sensor=false&address=%@&key=%@", esc_addr,GOOGLE_API_KEY];
            NSURL *url = [NSURL URLWithString:urlString];
            
            //create the Method "GET" or "POST"
            [urlRequest setHTTPMethod:@"GET"];
            [urlRequest setURL:url];
            
            NSURLSession *session = [NSURLSession sharedSession];
            NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
                if(data!=nil){
                    NSError *parseError = nil;
                    
                    NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                    
                    if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"OK"])
                    {
                        NSMutableArray * resultArray = [[NSMutableArray alloc] init];
                        [resultArray addObjectsFromArray:[responseDictionary valueForKey:@"results"]];
                        
                        dispatch_async(dispatch_get_main_queue(), ^{
                            NSDictionary * locationDict = [resultArray objectAtIndex:0];
                            
                            
                            NSLog(@"getLocationFromAddr locationDict:%@",locationDict
                                  );
                            
                            NSString *subLocality = @"";
                            NSString *locality = @"";
                            NSString *administrativeArea = @"";
                            NSString *country = @"";
                            
                            // Extract address components if available
                            //        if ([[resultArray objectAtIndex:0]objectForKey:@"addressComponents"]) {
                            //            for (GMSAddressComponent *component in [[resultArray objectAtIndex:0]objectForKey:@"addressComponents"]) {
                            //                NSArray *types = component.types;
                            //                if ([types containsObject:@"sublocality"]) {
                            //                    subLocality = component.name ?: @"";
                            //                } else if ([types containsObject:@"locality"]) {
                            //                    locality = component.name ?: @"";
                            //                } else if ([types containsObject:@"administrative_area_level_1"]) {
                            //                    administrativeArea = component.name ?: @"";
                            //                } else if ([types containsObject:@"country"]) {
                            //                    country = component.name ?: @"";
                            //                }
                            //            }
                            //        }
                            
                            for (NSDictionary * addrcomponent in [locationDict valueForKey:@"address_components"]) {
                                NSArray * addressType = [addrcomponent objectForKey:@"types"];
                                
                                if ([addressType containsObject:@"sublocality_level_1"]){
                                    subLocality = [addrcomponent objectForKey:@"long_name"];
                                }
                                if ([addressType containsObject:@"locality"]){
                                    locality = [addrcomponent objectForKey:@"long_name"];
                                }
                                if ([addressType containsObject:@"administrative_area_level_1"]){
                                    administrativeArea = [addrcomponent objectForKey:@"long_name"];
                                }
                                if ([addressType containsObject:@"country"]){
                                    country = [addrcomponent objectForKey:@"long_name"];
                                }
                                if ([administrativeArea isEqualToString:locality]) {
                                    administrativeArea = @"";
                                    if ([addressType containsObject:@"route"]){
                                        administrativeArea = [addrcomponent objectForKey:@"long_name"];
                                    }
                                    
                                }
                                
                            }
                            
                            
                            // Format the address string
//                            NSString *formattedAddress = @"";
//                            formattedAddress = location; //Show Full Address
//                            formattedAddress = [NSString stringWithFormat:@"%@%@%@%@%@%@%@%@",
//                                                subLocality,
//                                                //subLocality.length > 0 ? @", " : @"",
//                                                subLocality.length > 0 ? @"," : @"",
//                                                locality,
//                                                //locality.length > 0 ? @", " : @"",
//                                                locality.length > 0 ? @"," : @"",
//                                                administrativeArea,
//                                                //administrativeArea.length > 0 ? @", " : @"",
//                                                administrativeArea.length > 0 ? @"," : @"",
//                                                country,
//                                                country.length > 0 ? @"" : @""]; //Show formatted Address
//                            
//                            
//                            NSLog(@"%@",formattedAddress);
                            NSString *formattedAddress = @"";

                            // Ensure values are not nil
                            NSString *safeSubLocality = subLocality ? subLocality : @"";
                            NSString *safeLocality = locality ? locality : @"";
                            NSString *safeAdministrativeArea = administrativeArea ? administrativeArea : @"";
                            NSString *safeCountry = country ? country : @"";

                            // If `subLocality` and `locality` are empty, use `location`
                            NSMutableArray *addressComponents = [NSMutableArray array];

                            if (safeSubLocality.length > 0 && ![location containsString:safeSubLocality]) {
                                [addressComponents addObject:safeSubLocality];
                            } else if (location.length > 0) {  // Fallback to location
                                [addressComponents addObject:location];
                            }

                            if (safeLocality.length > 0 && ![location containsString:safeLocality]) {
                                [addressComponents addObject:safeLocality];
                            }

                            if (safeAdministrativeArea.length > 0 &&
                                ![location containsString:safeAdministrativeArea] &&
                                ![addressComponents containsObject:safeAdministrativeArea]) {
                                [addressComponents addObject:safeAdministrativeArea];
                            }

                            if (safeCountry.length > 0 &&
                                ![location containsString:safeCountry] &&
                                ![addressComponents containsObject:safeCountry]) {
                                [addressComponents addObject:safeCountry];
                            }

                            // Format as a comma-separated string
                            NSOrderedSet *uniqueComponents = [NSOrderedSet orderedSetWithArray:addressComponents];
                            formattedAddress = [[uniqueComponents array] componentsJoinedByString:@","];

                            NSLog(@"Formatted Address: %@", formattedAddress);

                            delegate.bannerShortAddress = formattedAddress;
                            
                            
                            lat = [[locationDict valueForKeyPath:@"geometry.location.lat"]doubleValue];
                            lng = [[locationDict valueForKeyPath:@"geometry.location.lng"]doubleValue];
                            [mapView moveCamera:[GMSCameraUpdate setTarget:CLLocationCoordinate2DMake(lat, lng)]];
                            [displayLocationArray replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%.8f",[[locationDict valueForKeyPath:@"geometry.location.lat"]doubleValue]]];
                            [displayLocationArray replaceObjectAtIndex:1 withObject:[NSString stringWithFormat:@"%.8f",[[locationDict valueForKeyPath:@"geometry.location.lng"]doubleValue]]];
                            [displayLocationArray replaceObjectAtIndex:2 withObject:formattedAddress];
                            
                            if([self.view_from isEqualToString:@"search_home"]){
                                NSLog(@"Mani test 4");
                                
                                delegate.home_address = [displayLocationArray objectAtIndex:2];
                                delegate.home_lat = [[displayLocationArray objectAtIndex:0] doubleValue];
                                delegate.home_lng = [[displayLocationArray objectAtIndex:1] doubleValue];
                                
                                [delegate.HomeSearchArray replaceObjectAtIndex:0 withObject:[displayLocationArray objectAtIndex:0]];
                                [delegate.HomeSearchArray replaceObjectAtIndex:1 withObject:[displayLocationArray objectAtIndex:1]];
                                [delegate.HomeSearchArray replaceObjectAtIndex:2 withObject:[displayLocationArray objectAtIndex:2]];
                                
                                [[NSUserDefaults standardUserDefaults]setObject:[displayLocationArray objectAtIndex:0] forKey:@"home_lat"];
                                [[NSUserDefaults standardUserDefaults]setObject:[displayLocationArray objectAtIndex:1] forKey:@"home_lng"];
                                [[NSUserDefaults standardUserDefaults]setObject:[displayLocationArray objectAtIndex:2] forKey:@"home_address"];
                                [[NSUserDefaults standardUserDefaults] synchronize];

                            }
                            
                            [[NSUserDefaults standardUserDefaults] setObject:location forKey:@"selected_address"];
                            
                            //modified-AR
                            [[NSUserDefaults standardUserDefaults]setObject: formattedAddress forKey:@"get_last_location"] ;
                            [[NSUserDefaults standardUserDefaults] synchronize];
                            
                            if ([self.view_from isEqualToString:@"search"] || [self.view_from isEqualToString:@"search_home"]) {
                                [[NSUserDefaults standardUserDefaults] setObject:formattedAddress forKey:@"search_temp_address"];
                                [[NSUserDefaults standardUserDefaults] setObject:[NSString stringWithFormat:@"%.8f",lat] forKey:@"search_temp_lat"];
                                [[NSUserDefaults standardUserDefaults] setObject:[NSString stringWithFormat:@"%.8f",lng] forKey:@"search_temp_lng"];
                                [[NSUserDefaults standardUserDefaults] synchronize];
                                //                                                       [self.navigationController popViewControllerAnimated:NO];
                                
                            }
                            
                            if ([self.view_from isEqualToString:@"profile"]) {
                                
                                NSString * locality = @"" ;
                                NSString * administrativeArea= @"";
                                NSString * country= @""  ;
                                for (NSDictionary * addrcomponent in [locationDict valueForKey:@"address_components"]) {
                                    NSArray * addressType = [addrcomponent objectForKey:@"types"];
                                    if ([addressType containsObject:@"locality"]){
                                        locality = [addrcomponent objectForKey:@"long_name"];
                                    }
                                    if ([addressType containsObject:@"administrative_area_level_1"]){
                                        administrativeArea = [addrcomponent objectForKey:@"long_name"];
                                    }
                                    if ([addressType containsObject:@"country"]){
                                        country = [addrcomponent objectForKey:@"long_name"];
                                    }
                                }
                                
                                [[NSUserDefaults standardUserDefaults]setObject:locality forKey:@"profile_city"];
                                [[NSUserDefaults standardUserDefaults]setObject:administrativeArea forKey:@"profile_state"];
                                [[NSUserDefaults standardUserDefaults]setObject:country forKey:@"profile_country"];
                                //                                [[NSUserDefaults standardUserDefaults]setObject:[NSString stringWithFormat:@"%@,%@,%@",locality,administrativeArea,country] forKey:@"profile_location"];
                                [[NSUserDefaults standardUserDefaults]setObject:[NSString stringWithFormat:@"%@,%@,%@",locality,administrativeArea,country] forKey:@"profile_location"];
                                [[NSUserDefaults standardUserDefaults] synchronize];
                            }
                            if(([self.view_from isEqualToString:@"search_home"] || [self.view_from isEqualToString:@"search"] || [self.view_from isEqualToString:@"addproduct"] || [self.view_from isEqualToString:@"addbanner"] ) && (isDropDown)){
                                
                                if ([self.view_from isEqualToString:@"search_home"] || [self.view_from isEqualToString:@"search"])
                                {
                                    [showLocationArray replaceObjectAtIndex:0 withObject:formattedAddress];
                                    [delegate.HomeSearchArray replaceObjectAtIndex:5 withObject:@""];
                                    [delegate.HomeSearchtempArray replaceObjectAtIndex:5 withObject:@""];
                                    [delegate.HomeSearchArray replaceObjectAtIndex:3 withObject:@""];
                                    [delegate.HomeSearchtempArray replaceObjectAtIndex:3 withObject:@""];

                                }
                                [showLocationArray replaceObjectAtIndex:1 withObject:formattedAddress];
                                
                                isDropDown = false;
                                
                                NSMutableArray * tempeAddress = [[NSMutableArray alloc] init];
                                [tempeAddress addObject:[NSString stringWithFormat:@"%.8f",lat]];
                                [tempeAddress addObject:[NSString stringWithFormat:@"%.8f",lng]];
                                [tempeAddress addObject:[NSString stringWithFormat:@"%@",formattedAddress]];
                                BOOL containData = NO;
                                int index = 10;
                                for(int i=0;i<[delegate.savedArray count];i++){
                                    if([[[delegate.savedArray objectAtIndex:i] objectAtIndex:2] isEqualToString:formattedAddress]){
                                        containData = YES;
                                        index=i;
                                        break;
                                    }
                                }
                                if(![delegate.savedArray containsObject:tempeAddress] && !containData){
                                    if([delegate.savedArray count]<3){
                                        //                    [delegate.savedArray addObject:tempeAddress];
                                        [delegate.savedArray insertObject:tempeAddress atIndex:0];
                                    }else{
                                        [delegate.savedArray removeLastObject];
                                        //                    [delegate.savedArray removeObjectAtIndex:0];
                                        [delegate.savedArray insertObject:tempeAddress atIndex:0];
                                        //                    [delegate.savedArray addObject:tempeAddress];
                                    }
                                    [[NSUserDefaults standardUserDefaults] setObject:delegate.savedArray forKey:@"savedLocation"];
                                    NSLog(@"delegate.savedArray1:%@",delegate.savedArray);
                                }else{
                                    [delegate.savedArray removeObjectAtIndex:index];
                                    [delegate.savedArray insertObject:tempeAddress atIndex:0];
                                    [[NSUserDefaults standardUserDefaults] setObject:delegate.savedArray forKey:@"savedLocation"];
                                    NSLog(@"delegate.savedArray2:%@",delegate.savedArray);
                                }
                                [self poptoHome];
                            }
                            if(imgadsenseFlag)
                            {
                                //                                    [self submitBtnTapped];
                            }
                        });
                        
                        
                    }
                }
            }];
            [dataTask resume];
        });
    }
}

#pragma get address from location


-(void)getAddress:(CLLocationCoordinate2D )coordinate {

    if(isFirstTime&&[self.view_from isEqualToString:@"search_home"]){
        isFirstTime = NO;
        return;
    }
    NSLog(@"getAddress:%2f %2f",coordinate.latitude,coordinate.longitude);

    if (![select_from isEqualToString:@"autocomplete"]) {
        [[GMSGeocoder geocoder] reverseGeocodeCoordinate:coordinate completionHandler:^(GMSReverseGeocodeResponse* response, NSError* error) {
            NSLog(@"reverse geocoding results:%@",[response results]);
            if ([[response results] count] != 0) {
                GMSAddress * addressObj = [[response results] firstObject];
                
                NSLog(@"addressObj:%@",addressObj);

                
                NSLog(@"coordinate.latitude=%.8f", addressObj.coordinate.latitude);
                NSLog(@"coordinate.longitude=%.8f", addressObj.coordinate.longitude);
                NSLog(@"thoroughfare=%@", addressObj.thoroughfare);
                NSLog(@"c%@", addressObj.locality);
                NSLog(@"subLocality=%@", addressObj.subLocality);
                NSLog(@"administrativeArea=%@", addressObj.administrativeArea);
                NSLog(@"postalCode=%@", addressObj.postalCode);
                NSLog(@"country=%@", addressObj.country);
                NSLog(@"lines=%@", addressObj.lines);
                NSArray *lines = addressObj.lines;
                
                NSString * tempLocation = @"";
//                if (addressObj.thoroughfare!=NULL)
//                {
//                    tempLocation = addressObj.thoroughfare;
//                }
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

                delegate.bannerShortAddress = tempLocation;
                NSLog(@"%@modifiedAddresschkin",tempLocation);
//                if ([lines count] > 0) {
//                    NSString *firstLine = [lines objectAtIndex:0];
//                    NSArray *separatedParts = [firstLine componentsSeparatedByString:@","];
//                    if ([separatedParts count] >= 1) {
//                        NSArray *modifiedParts = [separatedParts subarrayWithRange:NSMakeRange(1, [separatedParts count] - 1)];
////                        modifiedAddress = [modifiedParts componentsJoinedByString:@","];
//                        NSLog(@"%@Msdckingggg", [modifiedParts componentsJoinedByString:@","]);
//                    }
//                }
                
                if ([lines count] > 0) {
                    
                    if(([self.view_from isEqualToString:@"addproduct"] || [self.view_from isEqualToString:@"addbanner"]))
                    {
                        modifiedAddress = [lines objectAtIndex:0];

                    }
                    else
                    {
                        modifiedAddress = [NSString stringWithFormat:@"%@",tempLocation];

                    }


                }
                else
                {
                    if(([self.view_from isEqualToString:@"addproduct"] || [self.view_from isEqualToString:@"addbanner"]))
                    {
                        modifiedAddress = [lines objectAtIndex:0];
                    }
                    else
                    {
                        modifiedAddress = [NSString stringWithFormat:@"%@",tempLocation];
                    }
                    

                }

                
                NSLog(@"showLocationArray %@",showLocationArray);
                
//                [showLocationArray replaceObjectAtIndex:0 withObject:modifiedAddress];
                [showLocationArray replaceObjectAtIndex:0 withObject:modifiedAddress];
                
                
                
                NSArray * seperateArray = [[showLocationArray objectAtIndex:0] componentsSeparatedByString:@","];
                if([seperateArray count]!=0){
                    if(seperateArray.count>=4){
                        NSMutableArray * tempLocation = [[NSMutableArray alloc] init];
                        int countt = (int)seperateArray.count;
                        [tempLocation addObject:[NSString stringWithFormat:@"%@",[seperateArray objectAtIndex:countt-4]]];
                        [tempLocation addObject:[NSString stringWithFormat:@"%@",[seperateArray objectAtIndex:countt-3]]];
                        [tempLocation addObject:[NSString stringWithFormat:@"%@",[seperateArray objectAtIndex:countt-2]]];
                        [tempLocation addObject:[NSString stringWithFormat:@"%@",[seperateArray objectAtIndex:countt-1]]];
//                        [showLocationArray replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%@,%@,%@,%@",[tempLocation objectAtIndex:0] ,[tempLocation objectAtIndex:1],[tempLocation objectAtIndex:2],[tempLocation objectAtIndex:3]]];
                    }
//                    else{
//                        [showLocationArray replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%@",location.attributedFullText.string]];
//
//                    }
                }
//                [showLocationArray replaceObjectAtIndex:1 withObject:[NSString stringWithFormat:@"%@,%@,%@",addressObj.locality,addressObj.administrativeArea,addressObj.country]];
                
                [showLocationArray replaceObjectAtIndex:1 withObject:[NSString stringWithFormat:@"%@",tempLocation]];
                delegate.bannerShortAddress = tempLocation;

                if(([self.view_from isEqualToString:@"addproduct"] || [self.view_from isEqualToString:@"addbanner"])){
                    modifiedAddress = [showLocationArray objectAtIndex:0]; //Show Full address for Addproduct & banner page, Admin have this data user's exact location
                }
//                else
//                {
//                    modifiedAddress = tempLocation;
//                }
                //fetching current lat lng
                delegate.currentlatitude = addressObj.coordinate.latitude;
                delegate.currentlongitude = addressObj.coordinate.longitude;
                delegate.currentaddress =  modifiedAddress;
                if ((addressObj.locality)){
                    delegate.currentSubAddress = [NSString stringWithFormat: @"%@,%@,%@", addressObj.locality, addressObj.administrativeArea, addressObj.country];
                }
                else if((addressObj.subLocality)){
                    delegate.currentSubAddress = [NSString stringWithFormat: @"%@,%@,%@", addressObj.subLocality, addressObj.administrativeArea, addressObj.country];
                    
                }else if((addressObj.administrativeArea)){
                    delegate.currentSubAddress = modifiedAddress;
                }
                NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];

                [defaults setObject:[NSString stringWithFormat:@"%.8f", addressObj.coordinate.latitude] forKey:@"current_latitude"] ;
                [defaults setObject:[NSString stringWithFormat:@"%.8f", addressObj.coordinate.longitude] forKey:@"current_longitude"] ;
                [defaults setObject: modifiedAddress forKey:@"current_address"] ;
                [defaults synchronize];
                if(delegate.googlemapFlag)
                {
                    if (([self.view_from isEqualToString:@"search_home"] || [self.view_from isEqualToString:@"search"]) && mapiconTapped) {
                        mapiconTapped = NO;
                        searchTF.text = modifiedAddress;
                    }
                    
                }
                else{
                    if(imgadsenseFlag)
                    {
                        //marksolai
                        //modified-AR
                        searchTF.text = modifiedAddress;
                        [[NSUserDefaults standardUserDefaults] setObject:searchTF.text forKey:@"GET_LOC"];
                        NSLog(@"GET_LOC=>%@", [[NSUserDefaults standardUserDefaults]  objectForKey:@"GET_LOC"]);
                        dispatch_async(dispatch_get_main_queue(), ^{
                            [self submitBtnTapped];
                        });
                    }
                    else{
                        searchTF.placeholder = [delegate.languageDict valueForKey:@"search_map"];
                    }
                }
                
                [[NSUserDefaults standardUserDefaults] setObject:modifiedAddress forKey:@"selected_address"];
                [[NSUserDefaults standardUserDefaults] synchronize];
                [[NSUserDefaults standardUserDefaults]setObject: tempLocation forKey:@"get_last_location"] ;
                lat = addressObj.coordinate.latitude;
                lng = addressObj.coordinate.longitude;
                if ([self.view_from isEqualToString:@"profile"]) {
                    [[NSUserDefaults standardUserDefaults]setObject:addressObj.locality forKey:@"profile_city"];
                    [[NSUserDefaults standardUserDefaults]setObject:addressObj.administrativeArea forKey:@"profile_state"];
                    [[NSUserDefaults standardUserDefaults]setObject:addressObj.country forKey:@"profile_country"];
                    [[NSUserDefaults standardUserDefaults]setObject:modifiedAddress forKey:@"profile_location"];
                    [[NSUserDefaults standardUserDefaults] synchronize];
                }
                
                if ([self.view_from isEqualToString:@"search"] || [self.view_from isEqualToString:@"search_home"] || [self.view_from isEqualToString:@"addproduct"] || [self.view_from isEqualToString:@"addbanner"]) {
                    if(locBool){
                        locBool = NO;
                    }else{
                        if(![self.view_from isEqualToString:@"addproduct"] || ![self.view_from isEqualToString:@"addbanner"]){
                            
                            [[NSUserDefaults standardUserDefaults] setObject:modifiedAddress forKey:@"search_temp_address"];
                            [[NSUserDefaults standardUserDefaults] setObject:[NSString stringWithFormat:@"%.8f",lat] forKey:@"search_temp_lat"];
                            [[NSUserDefaults standardUserDefaults] setObject:[NSString stringWithFormat:@"%.8f",lng] forKey:@"search_temp_lng"];
//                            searchTF.text = [[NSUserDefaults standardUserDefaults] objectForKey:@"search_temp_address"];
                            
                            searchTF.text = tempLocation;
                            
                        }else{
                            searchTF.text = modifiedAddress;

                        }
                    }
                    
                    NSLog(@"showLocationArray New %@ -- %@",showLocationArray,modifiedAddress);

                    [[NSUserDefaults standardUserDefaults] synchronize];
                    
                }
                
                [displayLocationArray replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%.8f",addressObj.coordinate.latitude]];
                [displayLocationArray replaceObjectAtIndex:1 withObject:[NSString stringWithFormat:@"%.8f",addressObj.coordinate.longitude]];

                if ((addressObj.locality)){
                    [displayLocationArray replaceObjectAtIndex:2 withObject:[NSString stringWithFormat: @"%@,%@,%@", addressObj.locality, addressObj.administrativeArea, addressObj.country]];
                }
                else if((addressObj.subLocality)){
                    [displayLocationArray replaceObjectAtIndex:2 withObject:[NSString stringWithFormat: @"%@,%@,%@", addressObj.subLocality, addressObj.administrativeArea, addressObj.country]];
                }else if((addressObj.administrativeArea)){
                    [displayLocationArray replaceObjectAtIndex:2 withObject:modifiedAddress];
                }
                [displayLocationArray replaceObjectAtIndex:2 withObject:modifiedAddress];

            }
            if(resetCurrentLocationFlag){
                resetCurrentLocationFlag=NO;
                [[NSNotificationCenter defaultCenter] postNotificationName:@"getAddressCompleteNotification" object:nil];
            }
        }];
        
    }
        
    select_from = @"normal";
   
}

-(void)getAddressCurrentLocation:(CLLocationCoordinate2D )coordinate {

    if(isFirstTime&&[self.view_from isEqualToString:@"search_home"]){
        isFirstTime = NO;
        return;
    }
    NSLog(@"getAddress:%2f %2f",coordinate.latitude,coordinate.longitude);
    

    
        [[GMSGeocoder geocoder] reverseGeocodeCoordinate:coordinate completionHandler:^(GMSReverseGeocodeResponse* response, NSError* error) {
            NSLog(@"reverse geocoding results:%@",[response results]);
            if ([[response results] count] != 0) {
                GMSAddress * addressObj = [[response results] firstObject];
                
                NSLog(@"addressObj:%@",addressObj);

                
                NSLog(@"coordinate.latitude=%.8f", addressObj.coordinate.latitude);
                NSLog(@"coordinate.longitude=%.8f", addressObj.coordinate.longitude);
                NSLog(@"thoroughfare=%@", addressObj.thoroughfare);
                NSLog(@"c%@", addressObj.locality);
                NSLog(@"subLocality=%@", addressObj.subLocality);
                NSLog(@"administrativeArea=%@", addressObj.administrativeArea);
                NSLog(@"postalCode=%@", addressObj.postalCode);
                NSLog(@"country=%@", addressObj.country);
                NSLog(@"lines=%@", addressObj.lines);
                NSArray *lines = addressObj.lines;
                
                NSString * tempLocation = @"";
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

                NSLog(@"%@modifiedAddresschkin",tempLocation);
                [currentLocationArray removeAllObjects];
                [currentLocationArray addObject:[NSString stringWithFormat:@"%.8f", addressObj.coordinate.latitude]];
                [currentLocationArray addObject:[NSString stringWithFormat:@"%.8f", addressObj.coordinate.longitude]];
                [currentLocationArray addObject:[lines objectAtIndex:0]];
                [currentLocationArray addObject:tempLocation];
                delegate.bannerShortAddress = tempLocation;


                
            }
        }];
        
}



#pragma mark - textfield delegate
-(void)textFieldDidEndEditing:(UITextField *)textField{
    if ([self.view_from isEqualToString:@"addproduct"]){
        if (@available( iOS 11.0, * )) {
            if ([[[UIApplication sharedApplication] keyWindow] safeAreaInsets].bottom > 0) {
                // iPhone with notch
                [self.view setFrame:CGRectMake(0, 88, delegate.windowWidth, delegate.windowHeight)];
            }else{
                [self.view setFrame:CGRectMake(0, 64, delegate.windowWidth, delegate.windowHeight)];
            }
        }
    }
    if([textField.text isEqualToString:@"WorldWide"]){
        searchTF.text = @"";
    }
    [autoCompleteView setHidden:YES];
    //Ads
    [self setTableFrame];
    [searchTableView reloadData];
    
    
}
- (void)textFieldDidBeginEditing:(UITextField *)textField{
    
    //  [self autoSearchviewLoc ];
    
    GMSAutocompleteSessionToken * token = [[GMSAutocompleteSessionToken alloc] init];
    [fetcher provideSessionToken:token];
    //Ads
    
    
    if(textField.text.length<3){
        if([delegate.savedArray count]!=0){
            [autoCompleteView setHidden:false];
            [locationArray removeAllObjects];
            for(int i=0;i<[delegate.savedArray count];i++){
                [locationArray addObject:[[delegate.savedArray objectAtIndex:i]objectAtIndex:2]];
            }
            [locationArray addObject:@"Clear History"];
            
        }else{
            [autoCompleteView setHidden:true];
        }
    }
    [self setTableFrame];
    [searchTableView reloadData];
    
}
- (BOOL)textFieldShouldReturn:(UITextField *)textField{
    if([textField.text isEqualToString:@"WorldWide"]){
        searchTF.text = @"";
    }
    [textField resignFirstResponder];
    return YES;
}

- (BOOL)textFieldShouldClear:(UITextField *)textField{
    if ([self.view_from isEqualToString:@"addbanner"]){
        searchTF.placeholder = [delegate.languageDict valueForKey:@"search_map"];
    }
    else{
        searchTF.placeholder = [delegate.languageDict valueForKey:@"search_map"];
    }
    //Ads
    if ([locationArray count] == 0) {
        
        [searchTableView setHidden:NO];
        if([delegate.savedArray count]!=0){
            [locationArray removeAllObjects];
            for(int i=0;i<[delegate.savedArray count];i++){
                [locationArray addObject:[[delegate.savedArray objectAtIndex:i]objectAtIndex:2]];
            }
            [locationArray addObject:@"Clear History"];
            autoCompleteView.hidden = false;
            
        }else{
            autoCompleteView.hidden = true;
        }
        [self setTableFrame];
        [searchTableView reloadData];
        [locationArray count];
    }
    //[searchTableView reloadData];
    return true;
}

- (BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string{
    
    int count = 0;
    if(![string isEqualToString:@""]){
        count = 1;
    }else{
        count = -1;
    }
    if(textField.text.length+count > 2){
        autoCompleteView.hidden = true;
        
        NSString * searchStr = [NSString  stringWithFormat:@"%@%@",textField.text,string];
        NSLog(@"%@",searchStr);
        [fetcher sourceTextHasChanged:searchStr];
    }else if(textField.text.length+count < 4){//==0
        
        if([delegate.savedArray count]!=0){
            [locationArray removeAllObjects];
            for(int i=0;i<[delegate.savedArray count];i++){
                [locationArray addObject:[[delegate.savedArray objectAtIndex:i]objectAtIndex:2]];
            }
            [locationArray addObject:@"Clear History"];
            autoCompleteView.hidden = false;
            
        }else{
            autoCompleteView.hidden = true;
        }
        [self setTableFrame];
        [searchTableView reloadData];
    }
    else if(textField.text.length+count < 4){
        autoCompleteView.hidden = true;
    }
    
    return true;
    
}

@end

