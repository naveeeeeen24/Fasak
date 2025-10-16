#import "LocationPickerViewController.h"
#define kSearchHistoryKey @"SearchHistory"

@interface LocationPickerViewController () <GMSMapViewDelegate, UITextFieldDelegate, GMSAutocompleteFetcherDelegate,UITableViewDelegate, UITableViewDataSource,CLLocationManagerDelegate,GADBannerViewDelegate>

@end

@implementation LocationPickerViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    //Need to remove this code, Add device id for config google mobile ad
    GADMobileAds.sharedInstance.requestConfiguration.testDeviceIdentifiers =
    @[ @"da70b3599c806dc06861d61497647f3a"  ]; // Sample device ID
    
    // Initialize delegate
    delegate = (AppDelegate *)[[UIApplication sharedApplication] delegate];
    
    // Setup Navigationbar
    [self barButtonFunction];
    
    // Initialize the bottom view
    [self initializeBottomView];
    
    // Initialize the search text field
    [self initializeSearchTextField];
    
    //Setup Feature Load Mapview/ImageviewAd/Adsense
    [self setupFeature];
    
    //Initialize Properties
    self.searchHistory = [[NSMutableArray alloc] init];
    
    self.showingHistory = NO;
    
    //Load already Search and saved data
    [self loadSearchHistory];
    
    
    // Initialize the autocomplete fetcher
    GMSAutocompleteFilter *filter = [[GMSAutocompleteFilter alloc] init];
    filter.type = kGMSPlacesAutocompleteTypeFilterNoFilter;
    self.fetcher = [[GMSAutocompleteFetcher alloc] initWithBounds:nil filter:filter];
    self.fetcher.delegate = self;
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    
    // Set navigation bar appearance
    self.navigationController.view.backgroundColor = AppThemeColor;
    [self.navigationController.navigationBar setBarTintColor:AppThemeColor];
    [self.navigationController.navigationBar setTranslucent:NO];
    
    if (@available(iOS 13.0, *)) {
        self.navigationController.navigationBar.standardAppearance.backgroundColor = AppThemeColor;
    }
    
    // Additional UI configurations
    self.view.layer.masksToBounds = YES;
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [self setNeedsStatusBarAppearanceUpdate];
    
    // Disable interactive pop gesture
    if ([self.navigationController respondsToSelector:@selector(interactivePopGestureRecognizer)]) {
        self.navigationController.interactivePopGestureRecognizer.enabled = NO;
    }
    
    // Ensure the navigation bar is visible
    [self.navigationController setNavigationBarHidden:NO];
    
    
}

-(void)viewDidAppear:(BOOL)animated{
    [super viewDidAppear:false];
    if(featureType == FeatureTypeAd){
        // Load the ad request
        [self initializeAdviewandLoad];
    }else if(featureType == FeatureTypeImage){
        [self initializeAdImageView];
    }
    [self InitializeSuggestTableView];
}
#pragma mark - Navigationbar UI Setup
- (void)barButtonFunction {
    // Create the container view for the custom navigation bar items
    UIView *leftNaviButtonView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, delegate.windowWidth, 44)];
    leftNaviButtonView.backgroundColor = AppThemeColor;
    
    // Configure negative spacer to adjust the position of the custom view
    UIBarButtonItem *negativeSpacer = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFixedSpace target:nil action:nil];
    negativeSpacer.width = isAboveiOSVersion7 ? -20 : -10;
    
    // Create the back button
    UIButton *backBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    backBtn.frame = CGRectMake([HSUtility adjustablePadding]+10, 2, 45, 40);
    backBtn.imageEdgeInsets = UIEdgeInsetsMake(8, 0, 8, 0);
    [backBtn setImage:[UIImage imageNamed:@"back_btnitem.png"] forState:UIControlStateNormal];
    [backBtn setImage:[UIImage imageNamed:@"back_btnitem.png"] forState:UIControlStateHighlighted];
    backBtn.imageView.contentMode = UIViewContentModeScaleAspectFit;
    [backBtn addTarget:self action:@selector(backBtnClicked) forControlEvents:UIControlEventTouchUpInside];
    [leftNaviButtonView addSubview:backBtn];
    
    // Create the title label
    UILabel *titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(50 + [HSUtility adjustablePadding], 7, delegate.windowWidth - 100, 30)];
    titleLabel.text = [delegate.languageDict objectForKey:@"location"];
    titleLabel.textColor = whitecolor;
    titleLabel.font = [UIFont fontWithName:appFontBold size:20];
    titleLabel.textAlignment = NSTextAlignmentCenter;
    [leftNaviButtonView addSubview:titleLabel];
    
    // Set the custom navigation bar items
    UIBarButtonItem *customViewItem = [[UIBarButtonItem alloc] initWithCustomView:leftNaviButtonView];
    [self.navigationItem setLeftBarButtonItems:@[negativeSpacer, customViewItem]];
}

- (void)backBtnClicked {
    [self.navigationController popViewControllerAnimated:NO];
}
#pragma mark - setup Mode Initializing

- (FeatureType)determineFeatureType {
    return FeatureTypeImage;
    
    if (delegate.googlemapFlag) {
        return FeatureTypeMap;
    } else if (delegate.adsenseFlag) {
        return FeatureTypeAd;
    } else if (delegate.imageFlag) {
        return FeatureTypeImage;
    }
    return FeatureTypeMap; // Default case
}

- (void)setupFeature{
    featureType = [self determineFeatureType];
    [self initializeViewForFeature:featureType];
}

- (void)initializeViewForFeature:(FeatureType)feature {
    switch (feature) {
        case FeatureTypeMap:
            // Initialize the map view
            [self initializeMapView];
            break;
        case FeatureTypeAd:
        case FeatureTypeImage:
            [self initializeAdView];
            break;
        default:
            break;
    }
}


#pragma mark - Map, Search, bottom Page UI Setup

- (void)initializeBottomView {
    self.bottomView = [[UIView alloc] init];
    self.bottomView.translatesAutoresizingMaskIntoConstraints = NO;
    self.bottomView.backgroundColor = [UIColor whiteColor];
    [self.view addSubview:self.bottomView];
    
    // Add buttons to bottom view
    UIButton *removeLocationButton = [UIButton buttonWithType:UIButtonTypeSystem];
    removeLocationButton.layer.borderWidth = 1;
    removeLocationButton.layer.borderColor = AppThemeColor.CGColor;
    [removeLocationButton setTitle:[delegate.languageDict objectForKey:@"remove_location"] forState:UIControlStateNormal];
    [removeLocationButton addTarget:self action:@selector(removeLocationButtonTapped) forControlEvents:UIControlEventTouchUpInside];
    removeLocationButton.translatesAutoresizingMaskIntoConstraints = NO;
    removeLocationButton.layer.cornerRadius=4;
    removeLocationButton.layer.masksToBounds = true;
    [removeLocationButton.titleLabel setFont:[UIFont fontWithName:appFontRegular size:14]];
    [removeLocationButton setTitleColor:AppThemeColor forState:UIControlStateNormal];
    [self.bottomView addSubview:removeLocationButton];
    
    UIButton *setLocationButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [setLocationButton setBackgroundColor:AppThemeColor];
    [setLocationButton setTitleColor:whitecolor forState:UIControlStateNormal];
    [setLocationButton setTitle:[delegate.languageDict objectForKey:@"gps_location"] forState:UIControlStateNormal];
    [setLocationButton addTarget:self action:@selector(setLocationButtonTapped) forControlEvents:UIControlEventTouchUpInside];
    setLocationButton.translatesAutoresizingMaskIntoConstraints = NO;
    setLocationButton.layer.cornerRadius=4;
    setLocationButton.layer.masksToBounds = true;
    [setLocationButton.titleLabel setFont:[UIFont fontWithName:appFontRegular size:14]];
    [self.bottomView addSubview:setLocationButton];
    
    // Constraints for bottom view
    [NSLayoutConstraint activateConstraints:@[
        [self.bottomView.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [self.bottomView.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [self.bottomView.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
        [self.bottomView.heightAnchor constraintEqualToConstant:60]
    ]];
    
    // Constraints for buttons
    [NSLayoutConstraint activateConstraints:@[
        // Remove Location Button
        [removeLocationButton.leadingAnchor constraintEqualToAnchor:self.bottomView.leadingAnchor constant:10],
        [removeLocationButton.topAnchor constraintEqualToAnchor:self.bottomView.topAnchor constant:10],
        [removeLocationButton.widthAnchor constraintEqualToAnchor:self.bottomView.widthAnchor multiplier:0.5 constant:-15],
        [removeLocationButton.heightAnchor constraintEqualToConstant:40], // Set height to 40
        
        // Set Location Button
        [setLocationButton.trailingAnchor constraintEqualToAnchor:self.bottomView.trailingAnchor constant:-10],
        [setLocationButton.topAnchor constraintEqualToAnchor:self.bottomView.topAnchor constant:10],
        [setLocationButton.widthAnchor constraintEqualToAnchor:self.bottomView.widthAnchor multiplier:0.5 constant:-15], // Half width minus 15
        [setLocationButton.heightAnchor constraintEqualToConstant:40], // Set height to 40
    ]];
}

- (void)initializeMapView {
    // Set the initial coordinate (this should be passed from another page)
    self.initialCoordinate = CLLocationCoordinate2DMake(37.7749, -122.4194); // Example coordinates
    
    GMSCameraPosition *camera = [GMSCameraPosition cameraWithLatitude:self.initialCoordinate.latitude
                                                            longitude:self.initialCoordinate.longitude
                                                                 zoom:16];
    self.mapView = [GMSMapView mapWithFrame:CGRectZero camera:camera];
    self.mapView.myLocationEnabled = YES;
    self.mapView.delegate = self;
    self.mapView.translatesAutoresizingMaskIntoConstraints = NO;
    
    // Add the map view to the view hierarchy
    [self.view addSubview:self.mapView];
    
    // Constraints for map view
    [NSLayoutConstraint activateConstraints:@[
        [self.mapView.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor],
        [self.mapView.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [self.mapView.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [self.mapView.bottomAnchor constraintEqualToAnchor:self.bottomView.topAnchor]
    ]];
    
    // Add a static pinpoint icon to the map using UIImageView
    UIImage *pinImage = [UIImage imageNamed:@"locationGreens@2x"]; // Set your pin icon image name
    self.pinImageView = [[UIImageView alloc] initWithImage:pinImage];
    self.pinImageView.translatesAutoresizingMaskIntoConstraints = NO;
    [self.mapView addSubview:self.pinImageView];
    
    // Constraints for pin image view
    [NSLayoutConstraint activateConstraints:@[
        [self.pinImageView.centerXAnchor constraintEqualToAnchor:self.mapView.centerXAnchor],
        [self.pinImageView.centerYAnchor constraintEqualToAnchor:self.mapView.centerYAnchor]
    ]];
}

- (void)initializeAdView {
    if (!self.googleAd_ImgView) {
        // Initialize googleAdView and add it to the view hierarchy
        self.googleAd_ImgView = [[UIView alloc] init];
        self.googleAd_ImgView.translatesAutoresizingMaskIntoConstraints = NO;
        [self.view addSubview:self.googleAd_ImgView];
        [self.googleAd_ImgView bringSubviewToFront:self.suggestionsTableView];

        // Define the constraints for googleAdView
        [NSLayoutConstraint activateConstraints:@[
            [self.googleAd_ImgView.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
            [self.googleAd_ImgView.topAnchor constraintEqualToAnchor:self.searchTextField.bottomAnchor constant:10],
            [self.googleAd_ImgView.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
            [self.googleAd_ImgView.bottomAnchor constraintEqualToAnchor:self.bottomView.topAnchor constant:-10]
        ]];
        [self InitializeDefaultLocationManager];
    }
}

-(void)InitializeDefaultLocationManager {
    self.locationManager = [[CLLocationManager alloc] init];
    self.locationManager.desiredAccuracy = kCLLocationAccuracyBest;
}
- (void)initializeAdviewandLoad {
    GADAdSize adaptiveSize = GADAdSizeFullWidthPortraitWithHeight(self.googleAd_ImgView.frame.size.height);
    
    // Initialize the GADBannerView with a standard ad size
    self.adView = [[GADBannerView alloc] initWithAdSize:adaptiveSize];
    self.adView.adUnitID = @"ca-app-pub-3940256099942544/2435281174";
    self.adView.rootViewController = self;
    self.adView.delegate = self;
    self.adView.translatesAutoresizingMaskIntoConstraints = YES;
    // Add the adView to googleAdView
    [self.googleAd_ImgView addSubview:self.adView];
    
    //         Define the constraints for adView
    [NSLayoutConstraint activateConstraints:@[
        [self.adView.leadingAnchor constraintEqualToAnchor:self.googleAd_ImgView.leadingAnchor],
        [self.adView.topAnchor constraintEqualToAnchor:self.googleAd_ImgView.topAnchor],
        [self.adView.trailingAnchor constraintEqualToAnchor:self.googleAd_ImgView.trailingAnchor],
        [self.adView.bottomAnchor constraintEqualToAnchor:self.googleAd_ImgView.bottomAnchor]
    ]];
    [self.adView loadRequest:[GADRequest request]];
}

- (void)initializeAdImageView {
    if (!self.adImageView) {
        if (!self.adImageView) {
            self.adImageView = [[UIImageView alloc] initWithFrame:self.view.bounds];
            self.adImageView.contentMode = UIViewContentModeScaleAspectFit;
            [self.adImageView sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@", delegate.mapImageURL]] placeholderImage:[UIImage imageNamed:@"applogo.png"]];
            self.adImageView.translatesAutoresizingMaskIntoConstraints = NO;
            [self.googleAd_ImgView addSubview:self.adImageView];
            
            [NSLayoutConstraint activateConstraints:@[
                [self.adImageView.leadingAnchor constraintEqualToAnchor:self.googleAd_ImgView.leadingAnchor constant:10],
                [self.adImageView.topAnchor constraintEqualToAnchor:self.googleAd_ImgView.topAnchor constant:10],
                [self.adImageView.widthAnchor constraintEqualToAnchor:self.googleAd_ImgView.widthAnchor constant:-20],
                [self.adImageView.heightAnchor constraintEqualToAnchor:self.googleAd_ImgView.heightAnchor constant:-120]
            ]];
            
            UIImageView  * clickimage = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"clickhere.jpg"]];
            [clickimage setContentMode:UIViewContentModeScaleAspectFit];
            clickimage.translatesAutoresizingMaskIntoConstraints = NO;
            [self.googleAd_ImgView addSubview:clickimage];
            
            [NSLayoutConstraint activateConstraints:@[
                [clickimage.leadingAnchor constraintEqualToAnchor:self.adImageView.leadingAnchor],
                [clickimage.topAnchor constraintEqualToAnchor:self.adImageView.bottomAnchor constant:10],
                [clickimage.widthAnchor constraintEqualToAnchor:self.adImageView.widthAnchor],
                [clickimage.heightAnchor constraintEqualToConstant:40]
            ]];
            
            UILabel * contentLabel = [[UILabel alloc] init];
            contentLabel.translatesAutoresizingMaskIntoConstraints = NO;
            [contentLabel setTextColor:headercolor];
            [contentLabel setNumberOfLines:2];
            [contentLabel setText:@"To Advertise above contact Fasak Customer Care"];
            [contentLabel setTextAlignment:NSTextAlignmentCenter];
            [contentLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
            [self.googleAd_ImgView addSubview:contentLabel];
            
            [NSLayoutConstraint activateConstraints:@[
                [contentLabel.leadingAnchor constraintEqualToAnchor:clickimage.leadingAnchor],
                [contentLabel.topAnchor constraintEqualToAnchor:clickimage.bottomAnchor constant:-5],
                [contentLabel.widthAnchor constraintEqualToAnchor:clickimage.widthAnchor],
                [contentLabel.heightAnchor constraintEqualToConstant:70]
            ]];
            
            // Create a tap gesture recognizer
            UITapGestureRecognizer *tapRecognizer = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(imageAdTapped)];
            // Add the gesture recognizer to the view
            [self.googleAd_ImgView addGestureRecognizer:tapRecognizer];
            // Enable user interaction on the view
            self.googleAd_ImgView.userInteractionEnabled = YES;

        }
    }
}
- (void)initializeSearchTextField {
    
    UIView * searchIconView = [[UIView alloc] initWithFrame:CGRectMake(0, 0,40, 40)];
    UIImageView * searchIcon  = [[UIImageView alloc] initWithFrame:CGRectMake(10, 10, 20, 20)];
    UIImage *image = [UIImage imageNamed:@"search_btn.png"];
    searchIcon.image = [image imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
    [searchIcon setTintColor:headercolor];
    [searchIconView addSubview:searchIcon];
    
    self.searchTextField = [[UITextField alloc] init];
    self.searchTextField.translatesAutoresizingMaskIntoConstraints = NO;
    self.searchTextField.borderStyle = UITextBorderStyleRoundedRect;
    self.searchTextField.delegate = self;
    [self.searchTextField addTarget:self action:@selector(searchTextFieldChanged:) forControlEvents:UIControlEventEditingChanged];
    self.searchTextField.layer.shadowColor = appblackcolor.CGColor;
    self.searchTextField.layer.shadowOffset = CGSizeMake(0, 0);
    self.searchTextField.layer.shadowOpacity = 0.5;
    self.searchTextField.alpha = 0.9;
    self.searchTextField.backgroundColor = whitecolor;
    self.searchTextField.placeholder = [delegate.languageDict valueForKey:@"search_map"];
    self.searchTextField.layer.cornerRadius = 5.0f;
    self.searchTextField.clipsToBounds = false;
    self.searchTextField.font = [UIFont fontWithName:appFontRegular size:16];
    self.searchTextField.borderStyle = UITextBorderStyleNone;
    self.searchTextField.clearButtonMode = UITextFieldViewModeWhileEditing;
    self.searchTextField.leftView = searchIconView;
    self.searchTextField.leftViewMode = UITextFieldViewModeAlways;
    [self.view addSubview:self.searchTextField];
    
    self.currentLocationButton = [UIButton buttonWithType:UIButtonTypeCustom];
    self.currentLocationButton.translatesAutoresizingMaskIntoConstraints = NO;
    [self.currentLocationButton.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [self.currentLocationButton setImage:[UIImage imageNamed:@"locationGreen@2x.png"]forState:UIControlStateNormal];
    self.currentLocationButton.imageEdgeInsets = UIEdgeInsetsMake(5, 5, 5, 5);
    [self.currentLocationButton addTarget:self action:@selector(getCurrentLocationButtonTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.currentLocationButton setBackgroundColor:mapgreycolor];
    self.currentLocationButton.layer.masksToBounds = true;
    self.currentLocationButton.layer.cornerRadius = 5.0f;
    [self.view addSubview:self.currentLocationButton];
    
    // Constraints for search text field
    [NSLayoutConstraint activateConstraints:@[
        [self.searchTextField.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:10],
        [self.searchTextField.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-60],
        [self.searchTextField.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor constant:10],
        [self.searchTextField.heightAnchor constraintEqualToConstant:40]
    ]];
    
    [NSLayoutConstraint activateConstraints:@[
        [self.currentLocationButton.leadingAnchor constraintEqualToAnchor:self.searchTextField.trailingAnchor constant:10],
        [self.currentLocationButton.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor constant:10],
        [self.currentLocationButton.widthAnchor constraintEqualToConstant:40],
        [self.currentLocationButton.heightAnchor constraintEqualToConstant:40]
    ]];
}

-(void)InitializeSuggestTableView{
    // Initialize suggestions table view
    self.suggestionsTableView = [[UITableView alloc] init];
    self.suggestionsTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.suggestionsTableView.translatesAutoresizingMaskIntoConstraints = NO;
    self.suggestionsTableView.delegate = self;
    self.suggestionsTableView.dataSource = self;
    self.suggestionsTableView.hidden = YES;
    self.suggestionsTableView.layer.cornerRadius = 5.0f;
    [self.view addSubview:self.suggestionsTableView];
    
    // Constraints for suggestions table view
    [NSLayoutConstraint activateConstraints:@[
        [self.suggestionsTableView.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:10],
        [self.suggestionsTableView.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-10],
        [self.suggestionsTableView.topAnchor constraintEqualToAnchor:self.searchTextField.bottomAnchor constant:10],
        [self.suggestionsTableView.heightAnchor constraintEqualToConstant:150]
    ]];
}
#pragma mark - Searchfield Delegates methods
- (void)searchTextFieldChanged:(UITextField *)textField {
    if (textField.text.length > 3) {
        [self.fetcher sourceTextHasChanged:textField.text];
        self.showingHistory = NO;
    } else if (textField.text.length == 0) {
        [self showSearchHistory];
    } else {
        self.suggestionsTableView.hidden = YES;
    }
}

-(BOOL) textFieldShouldEndEditing:(UITextField *)textField{
    [textField resignFirstResponder];
    self.suggestionsTableView.hidden = YES;
    return YES;
}

#pragma mark - UITableViewDataSource methods
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.showingHistory ? self.searchHistory.count + 1 : self.placeSuggestions.count;
}
-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    return 41;
}
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"Cell"];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"Cell"];
    }
    
    if (self.showingHistory) {
        if (indexPath.row == self.searchHistory.count) {
            cell.textLabel.text = @"Clear History";
            cell.textLabel.textColor = [UIColor redColor];
            cell.textLabel.font = [UIFont boldSystemFontOfSize:14];
        } else {
            NSDictionary *searchItem = self.searchHistory[indexPath.row];
            cell.textLabel.text = searchItem[@"address"];
            cell.textLabel.textColor = [UIColor blackColor];
            cell.textLabel.font = [UIFont fontWithName:appFontRegular size:14];
        }
    } else {
        GMSAutocompletePrediction *prediction = self.placeSuggestions[indexPath.row];
        cell.textLabel.text = prediction.attributedFullText.string;
        cell.textLabel.textColor = [UIColor blackColor];
        cell.textLabel.font = [UIFont fontWithName:appFontRegular size:14];
    }
    return cell;
}

#pragma mark  UITableViewDelegate method
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    if (self.showingHistory) {
        if (indexPath.row == self.searchHistory.count) {
            [self.searchHistory removeAllObjects];
            [self removeSearchHistory];
            self.suggestionsTableView.hidden = YES;
            [self.view endEditing:YES];
        } else {
            NSDictionary *searchItem = self.searchHistory[indexPath.row];
            CLLocationDegrees latitude = [searchItem[@"latitude"] doubleValue];
            CLLocationDegrees longitude = [searchItem[@"longitude"] doubleValue];
            CLLocationCoordinate2D coordinate = CLLocationCoordinate2DMake(latitude, longitude);
            [self saveSearchHistoryWithAddress:searchItem[@"address"] coordinate:coordinate];
            [self moveMapToLatitude:latitude longitude:longitude];
        }
    } else {
        GMSAutocompletePrediction *prediction = self.placeSuggestions[indexPath.row];
        [self.searchTextField resignFirstResponder];
        self.suggestionsTableView.hidden = YES;
        [self fetchPlaceDetails:prediction.placeID];
    }
}

#pragma mark - Mapview Functions

- (void)getAddressForCoordinate:(CLLocationCoordinate2D)coordinate {
    GMSGeocoder *geocoder = [[GMSGeocoder alloc] init];
    [geocoder reverseGeocodeCoordinate:coordinate completionHandler:^(GMSReverseGeocodeResponse * _Nullable response, NSError * _Nullable error) {
        if (error) {
            NSLog(@"Error reverse geocoding: %@", error.localizedDescription);
            return;
        }
        GMSAddress *address = response.firstResult;
        if (address) {
            [self set_SearchTextField:[NSString stringWithFormat:@"%@%@%@%@%@%@%@%@",
                                         address.subLocality.length > 0 ? address.subLocality : @"",
                                         //address.subLocality.length > 0 ? @", " : @"",
                                         address.subLocality.length > 0 ? @"," : @"",
                                         address.locality.length > 0 ? address.locality : @"",
                                         //address.locality.length > 0 ? @", " : @"",
                                         address.locality.length > 0 ? @"," : @"",
                                         address.administrativeArea.length > 0 ? address.administrativeArea : @"",
                                         //address.administrativeArea.length > 0 ? @", " : @"",
                                         address.administrativeArea.length > 0 ? @"," : @"",
                                         address.country.length > 0 ? address.country : @"",
                                         address.country.length > 0 ? @"" : @""]];
        }
    }];
}

-(void)set_SearchTextField:(NSString *)address{
    self.searchTextField.text = address;
}

// Method to move the map to a specified location
- (void)moveMapToLatitude:(CLLocationDegrees)latitude longitude:(CLLocationDegrees)longitude {
    GMSCameraPosition *camera = [GMSCameraPosition cameraWithLatitude:latitude longitude:longitude zoom:16];
    [self.mapView animateToCameraPosition:camera];
    self.suggestionsTableView.hidden = YES;
}

//Fetch Current location
-(void)getCurrentLocationButtonTapped{
    if(featureType == FeatureTypeAd){
        CLLocation *myLocation = self.mapView.myLocation;
        if (myLocation) {
            CGFloat latitude = (CGFloat)myLocation.coordinate.latitude;
            CGFloat longitude = (CGFloat)myLocation.coordinate.longitude;
            [self moveMapToLatitude:latitude longitude:longitude];
            NSLog(@"Current location: %f, %f", latitude, longitude);
        } else {
            NSLog(@"User's current location not available");
        }
    }else{
        [self locationManagerCurrentLocation];
    }
}
// Handle remove location button tap
- (void)removeLocationButtonTapped {
    [self moveMapToLatitude:0 longitude:0];
    [self.searchTextField setText:@""];
}

// Handle set location button tap
- (void)setLocationButtonTapped {
    // Implement functionality to set the current map center as the desired location
    CLLocationCoordinate2D target = self.mapView.camera.target;
    self.marker.map = self.mapView;
    NSLog(@"Set location to: %f, %f", target.latitude, target.longitude);
}

#pragma mark  Handle the dragging of the map
- (void)mapView:(GMSMapView *)mapView idleAtCameraPosition:(GMSCameraPosition *)position {
    NSLog(@"New location: %f, %f", position.target.latitude, position.target.longitude);
    [self getAddressForCoordinate:position.target];
    
}

#pragma mark Fetchlocation withOut Mapview

-(void)locationManagerCurrentLocation{
    // Request location permissions
    self.locationManager.delegate = self;
    [self.locationManager requestWhenInUseAuthorization];
    // Start updating location
    [self checkLocationAuthorizationStatus];
}

#pragma mark - LocationManager Delegates

// CLLocationManagerDelegate method to receive location updates
- (void)locationManager:(CLLocationManager *)manager didUpdateLocations:(NSArray<CLLocation *> *)locations {
    CLLocation *location = [locations lastObject];
    NSLog(@"Latitude: %f, Longitude: %f", location.coordinate.latitude, location.coordinate.longitude);
    CLLocationCoordinate2D coordinate = location.coordinate;
    [self getAddressForCoordinate:coordinate];
}

// Handle authorization status changes
-(void)checkLocationAuthorizationStatus{
    CLAuthorizationStatus status = [CLLocationManager authorizationStatus];
    switch (status) {
        case kCLAuthorizationStatusNotDetermined:
        case kCLAuthorizationStatusDenied:
            [self showLocationPermissionAlert];
            break;
        case kCLAuthorizationStatusAuthorizedWhenInUse:
        case kCLAuthorizationStatusAuthorizedAlways:
            if ([CLLocationManager locationServicesEnabled]) {
                [self.locationManager requestLocation];
            }
            break;
        default:
            break;
    }
}

- (void)locationManager:(CLLocationManager *)manager didChangeAuthorizationStatus:(CLAuthorizationStatus)status {
}

-(void)showLocationPermissionAlert{
    NSString *title = [delegate.languageDict valueForKey:@"alert"];
    NSString *message = [delegate.languageDict valueForKey:@"location_permission"];

    UIAlertController *alert = [UIAlertController
                                alertControllerWithTitle:title
                                message:message
                                preferredStyle:UIAlertControllerStyleAlert];

    UIAlertAction *yesButton = [UIAlertAction
                                actionWithTitle:@"Settings"
                                style:UIAlertActionStyleDefault
                                handler:^(UIAlertAction *action) {
        [[UIApplication sharedApplication] openURL:[NSURL URLWithString:UIApplicationOpenSettingsURLString] options:@{} completionHandler:nil];
    }];

    UIAlertAction *noButton = [UIAlertAction
                               actionWithTitle:[delegate.languageDict valueForKey:@"cancel"]
                               style:UIAlertActionStyleDefault
                               handler:nil];

    [alert addAction:yesButton];
    [alert addAction:noButton];

    [self.navigationController presentViewController:alert animated:YES completion:nil];

}
// Handle location manager errors
- (void)locationManager:(CLLocationManager *)manager didFailWithError:(NSError *)error {
    NSLog(@"Failed to get location: %@", error.localizedDescription);
}


#pragma mark  - GMSAutocompleteFetcherDelegate method
// Fetch place details
- (void)fetchPlaceDetails:(NSString *)placeID {
    [[GMSPlacesClient sharedClient] fetchPlaceFromPlaceID:placeID placeFields:GMSPlaceFieldAll sessionToken:nil callback:^(GMSPlace * _Nullable place, NSError * _Nullable error) {
        if (error != nil) {
            NSLog(@"An error occurred: %@", [error localizedDescription]);
            return;
        }
        if (place != nil) {
            CLLocationCoordinate2D coordinate = place.coordinate;
            [self moveMapToLatitude:coordinate.latitude longitude:coordinate.longitude];
            
            NSString *subLocality = @"";
            NSString *locality = @"";
            NSString *administrativeArea = @"";
            NSString *country = @"";
            
            // Extract address components if available
            if (place.addressComponents) {
                for (GMSAddressComponent *component in place.addressComponents) {
                    NSArray *types = component.types;
                    if ([types containsObject:@"sublocality"]) {
                        subLocality = component.name ?: @"";
                    } else if ([types containsObject:@"locality"]) {
                        locality = component.name ?: @"";
                    } else if ([types containsObject:@"administrative_area_level_1"]) {
                        administrativeArea = component.name ?: @"";
                    } else if ([types containsObject:@"country"]) {
                        country = component.name ?: @"";
                    }
                }
            }
            
            // Format the address string
            NSString *formattedAddress = [NSString stringWithFormat:@"%@%@%@%@%@%@%@%@",
                                          subLocality,
                                          //subLocality.length > 0 ? @", " : @"",
                                          subLocality.length > 0 ? @"," : @"",
                                          locality,
                                          //locality.length > 0 ? @"," : @"",
                                          locality.length > 0 ? @"," : @"",
                                          administrativeArea,
                                          //administrativeArea.length > 0 ? @", " : @"",
                                          administrativeArea.length > 0 ? @"," : @"",
                                          country,
                                          country.length > 0 ? @"" : @""];
            
            [self set_SearchTextField:formattedAddress];
            // Save search history with the obtained formatted address and coordinates
            [self saveSearchHistoryWithAddress:formattedAddress coordinate:coordinate];
        }
    }];
}

- (void)didAutocompleteWithPredictions:(NSArray<GMSAutocompletePrediction *> *)predictions {
    self.placeSuggestions = predictions;
    [self.suggestionsTableView reloadData];
    self.suggestionsTableView.hidden = NO;
}

- (void)didFailAutocompleteWithError:(NSError *)error {
    NSLog(@"Error fetching autocomplete predictions: %@", error.localizedDescription);
}

#pragma mark - Feature setup

#pragma mark SaveLocation History upto 3


#pragma mark showSearchHistory in tableview Suggesstion
- (void)showSearchHistory {
    if(self.searchHistory.count>0){
        self.showingHistory = YES;
        [self.suggestionsTableView reloadData];
        self.suggestionsTableView.hidden = NO;
    }else{
        self.showingHistory = NO;
        self.suggestionsTableView.hidden = YES;
    }
}

- (void)saveSearchHistoryWithAddress:(NSString *)address coordinate:(CLLocationCoordinate2D)coordinate {
    // Create a dictionary to represent the search item
    NSDictionary *searchItem = @{
        @"address": address,
        @"latitude": @(coordinate.latitude),
        @"longitude": @(coordinate.longitude)
    };
    
    // Check if the same search data already exists and remove it
    NSPredicate *predicate = [NSPredicate predicateWithFormat:@"address != %@ OR latitude != %@ OR longitude != %@",
                              searchItem[@"address"], searchItem[@"latitude"], searchItem[@"longitude"]];
    NSArray *filteredArray = [self.searchHistory filteredArrayUsingPredicate:predicate];
    
    // Update the local array (searchHistory)
    NSMutableArray *updatedSearchHistory = [NSMutableArray arrayWithArray:filteredArray];
    [updatedSearchHistory insertObject:searchItem atIndex:0];
    
    // Limit the size of the search history to 3 items
    if (updatedSearchHistory.count > 3) {
        [updatedSearchHistory removeLastObject];
    }
    
    // Synchronize the updated search history with NSUserDefaults
    [[NSUserDefaults standardUserDefaults] setObject:updatedSearchHistory forKey:@"SearchHistory"];
    [[NSUserDefaults standardUserDefaults] synchronize];
    
    // Update the local array (searchHistory)
    self.searchHistory = updatedSearchHistory;
    // Optional: Reload UI or perform any other necessary actions based on the updated search history
    [self.suggestionsTableView reloadData];
}


- (void)removeSearchHistory {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults setObject:self.searchHistory forKey:kSearchHistoryKey];
    [defaults synchronize];
}

- (void)loadSearchHistory {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    NSArray *history = [defaults arrayForKey:kSearchHistoryKey];
    if (history) {
        self.searchHistory = [history mutableCopy];
    } else {
        self.searchHistory = [[NSMutableArray alloc] init];
    }
}

#pragma mark Fasak Ad Image

-(void)imageAdTapped
{
    [[UIApplication sharedApplication] openURL:[NSURL URLWithString: delegate.redirectURL] options:@{} completionHandler:nil];
}

@end

