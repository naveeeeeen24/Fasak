//
//  BillingAddress.m
//  HSJoysale
//
//  Created by APPLE on 30/05/20.
//  Copyright © 2020 Hitasoft. All rights reserved.
//

#import "BillingAddress.h"

@interface BillingAddress ()

@end

@implementation BillingAddress

- (void)viewDidLoad {
    [super viewDidLoad];
    [self.view setBackgroundColor:[UIColor clearColor]];
    // Do any additional setup after loading the view from its nib.
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    [self loadingIndicator];
    [self.view setBackgroundColor:BackGroundColor];
    locationArray = [[NSMutableArray alloc] init];
    statelistArray = [[NSMutableArray alloc] init];
    isInitial = TRUE;
    isDropDown = FALSE;
    isCurrentTap = FALSE;
    count = 0;
    [self statelisting];
    [self configSearchField];
    [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
    [self performSelectorOnMainThread:@selector(userProfileBillingAddress) withObject:nil waitUntilDone:YES];

    //    [self userProfileBillingAddress];
//    [self configLocationManager];
//    [self configGoogleMap];
    [self configBottomButtons];
    [self.view setBackgroundColor:[UIColor whiteColor]];
//    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 0.6 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
//        [self.view setBackgroundColor:clearcolor];
//    });
    
    //set previous location
    if ([self.view_from isEqualToString:@"search"] || [self.view_from isEqualToString:@"search_home"]) {
        //appearance
        [[NSUserDefaults standardUserDefaults] setObject:delegate.search_address forKey:@"search_previous_address"];
        [[NSUserDefaults standardUserDefaults] setObject:[NSString stringWithFormat:@"%f",delegate.search_lat] forKey:@"search_previous_lat"];
        [[NSUserDefaults standardUserDefaults] setObject:[NSString stringWithFormat:@"%f",delegate.search_lng] forKey:@"search_previous_lng"];
        [[NSUserDefaults standardUserDefaults] synchronize];
        
    }
}

-(void) viewWillAppear:(BOOL)animated{
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }else{
        [self.tabBarController.tabBar setHidden:YES];
        [self viewAppearance];
        [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
        [self setNeedsStatusBarAppearanceUpdate];
        
        if ([self.navigationController respondsToSelector:@selector(interactivePopGestureRecognizer)]) {
            self.navigationController.interactivePopGestureRecognizer.enabled = NO;
        }
        [self.navigationController setNavigationBarHidden:NO];
        [self barButtonFunction];
        
        searchTF.hidden = false;
        bottomView.hidden = false;
        
        [super viewWillAppear:YES];
    }
}

- (void)viewWillDisappear:(BOOL)animated{
    [super viewWillDisappear:animated];
    searchTF.hidden = true;
    bottomView.hidden = true;
}
-(void) loadingIndicator
{
    _multiColorLoader=[[BLMultiColorLoader alloc]init];
    _multiColorLoader.lineWidth = 4.0;
    _multiColorLoader.colorArray = [NSArray arrayWithObjects:JoysaleColor, nil];
    [_multiColorLoader setFrame:CGRectMake((delegate.windowWidth-15)/2, (delegate.windowHeight-150)/2, 30, 30)];
    [_multiColorLoader startAnimation];
    [self.view addSubview:_multiColorLoader];
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
}
-(void) startLoadig
{
    [_multiColorLoader setHidden:NO];
    [_multiColorLoader startAnimation];
}
-(void) stopLoading
{
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
}

-(void) statelisting
{
    
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@statelist",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&lang_type=%@&userId=%@",restAuth,[delegate gettingLanguageCode],[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]];
    
    //create the Method "GET" or "POST"
    [urlRequest setHTTPMethod:@"POST"];
    [urlRequest setURL:url];
    //Convert the String to Data
    NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
    
    //Apply the data to the body
    [urlRequest setHTTPBody:data1];
    
    NSURLSession *session = [NSURLSession sharedSession];
    NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        NSError *parseError = nil;
        if (data!=nil)
        {
            NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                [statelistArray addObjectsFromArray:[responseDictionary objectForKey:@"result"]];
            }
        }
    }];
    [dataTask resume];
    
}
- (void) userProfileBillingAddress
{
    //    [self performSelectorOnMainThread:@selector(startLoading) withObject:nil waitUntilDone:YES];
    
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@profile",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]];
    
    //create the Method "GET" or "POST"
    [urlRequest setHTTPMethod:@"POST"];
    [urlRequest setURL:url];
    //Convert the String to Data
    NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
    
    //Apply the data to the body
    [urlRequest setHTTPBody:data1];
    
    NSURLSession *session = [NSURLSession sharedSession];
    NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        if(data!=nil){
            NSError *parseError = nil;
            NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                dispatch_async(dispatch_get_main_queue(), ^{
                    [self performSelectorInBackground:@selector(stopLoading) withObject:nil];

                    if(![[[responseDictionary objectForKey:@"result"] objectForKey:@"billing_address"] isEqual:[NSNull null]]){
                        biling_Address = [NSString stringWithFormat:@"%@",[[responseDictionary objectForKey:@"result"] objectForKey:@"billing_address"]];

                    }else{
                        biling_Address = @"";
                    }
                    NSLog(@"billig_address - %@",biling_Address);
                    
                    
                    
                    //modified-AR
                    if(!([biling_Address isEqualToString:@""])){
//                    if(!([biling_Address isEqualToString:@""]) && ([biling_GST isEqualToString:@""])){
                        
                        searchTF.text = [NSString stringWithFormat:@"%@",biling_Address];
                        searchTF.textColor = headercolor;
                        gstinTf.text = [NSString stringWithFormat:@"%@",[[responseDictionary objectForKey:@"result"] objectForKey:@"gstin_no"]];
                        selectedState.text = [NSString stringWithFormat:@"%@",[[responseDictionary objectForKey:@"result"] objectForKey:@"state_list"]];
                    }else{
                        //searchTF.text =@"https://arcasolutions.page.link/7Yoh/?ibi=com%2Earcasolutions%2Ebuilder1340346268&ius=com%2Earcasolutions%2Ebuilder1340346268&isi=1476414326&apn=com%2Eexample%2Eandroid&link=http%3A%2F%2Fservices%2Ehitasoft%2Ein%2Fdev%2Ffasak%5Fphase3%2F";
                        searchTF.text = [NSString stringWithFormat:@"User did not update address"];
                        searchTF.textColor = [UIColor redColor];
                        if(![[[responseDictionary objectForKey:@"result"] objectForKey:@"gstin_no"] isEqual:[NSNull null]]){
                            gstinTf.text = [NSString stringWithFormat:@"%@",[[responseDictionary objectForKey:@"result"] objectForKey:@"gstin_no"]];

                        }else{
//                            gstinTf.text = [NSString stringWithFormat:@"%@",[[responseDictionary objectForKey:@"result"] objectForKey:@"gstin_no"]];
                        }
                        NSLog(@"billig_address");
                        
                        if(![[[responseDictionary objectForKey:@"result"] objectForKey:@"state_list"] isEqual:[NSNull null]]){
                            if([[[responseDictionary objectForKey:@"result"] objectForKey:@"state_list"] isEqualToString:@""]){
                                selectedState.text = [NSString stringWithFormat:@"%@",delegate.default_state];
                            }else{
                                selectedState.text = [NSString stringWithFormat:@"%@",[[responseDictionary objectForKey:@"result"] objectForKey:@"state_list"]];
                            }
                        }else{
                            selectedState.text = [NSString stringWithFormat:@"%@",delegate.default_state];
                        }
                    }
                });
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                dispatch_async(dispatch_get_main_queue(), ^{
                    [self performSelectorInBackground:@selector(stopLoading) withObject:nil];
                });
//                [HSUtility adminDisable];
            }
        }
    }];
    [dataTask resume];
}

- (void) updateBillingAddress
{
        [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
    
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@updatebillingaddress",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    //        NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&city_name=%@&state_name=%@&country_name=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[NSUserDefaults standardUserDefaults]objectForKey:@"billing_address_city"],[[NSUserDefaults standardUserDefaults]objectForKey:@"billing_address_state"],[[NSUserDefaults standardUserDefaults]objectForKey:@"billing_address_country"]];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&address=%@&gstin_no=%@&state_list=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],biling_Address,gstinTf.text,selectedState.text];
    
    //create the Method "GET" or "POST"
    [urlRequest setHTTPMethod:@"POST"];
    [urlRequest setURL:url];
    //Convert the String to Data
    NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
    
    //Apply the data to the body
    [urlRequest setHTTPBody:data1];
    
    NSURLSession *session = [NSURLSession sharedSession];
    NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        if(data!=nil){
            NSError *parseError = nil;
            NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                dispatch_async(dispatch_get_main_queue(), ^{
                    //                        delegate.delegate_profile_billing_address = [NSString stringWithFormat:@"%@",biling_Address];
                    [self performSelectorInBackground:@selector(stopLoading) withObject:nil];

                    [searchTF resignFirstResponder];
                    [self.navigationController popViewControllerAnimated:NO];
                    
                });
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                dispatch_async(dispatch_get_main_queue(), ^{
                    [self performSelectorInBackground:@selector(stopLoading) withObject:nil];

                });
                
            }
        }
    }];
    [dataTask resume];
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
    UIBarButtonItem * negativeSpacer = [[[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFixedSpace target:nil action:nil]autorelease];
//    [leftNaviNaviButtonView setBackgroundColor:AppThemeColor];
//    self.navigationController.view.backgroundColor = AppThemeColor;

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
    [titleLabel setText:[delegate.languageDict objectForKey:@"billing_address"]];
    [titleLabel setTextColor:whitecolor];
    [titleLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
    [titleLabel setFrame:CGRectMake(50+[HSUtility adjustablePadding],7,delegate.windowWidth-100,30)];
    [leftNaviNaviButtonView addSubview:titleLabel];
    [titleLabel setTextAlignment:NSTextAlignmentCenter];
    
    [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:leftNaviNaviButtonView]autorelease], nil]];
    [leftNaviNaviButtonView release];
}

#pragma mark ButtonAction
-(void) backBtnClicked{
    [searchTF resignFirstResponder];
    
    if ([self.view_from isEqualToString:@"search"] || [self.view_from isEqualToString:@"search_home"]) {
        delegate.search_address = [[NSUserDefaults standardUserDefaults] valueForKey:@"search_previous_address"];
        delegate.search_lat = [[[NSUserDefaults standardUserDefaults] valueForKey:@"search_previous_lat"]floatValue];
        delegate.search_lng = [[[NSUserDefaults standardUserDefaults] valueForKey:@"search_previous_lng"]floatValue];
        
        [[NSUserDefaults standardUserDefaults] setObject:[[NSUserDefaults standardUserDefaults] valueForKey:@"search_previous_address"] forKey:@"search_temp_address"];
        [[NSUserDefaults standardUserDefaults] setObject:[[NSUserDefaults standardUserDefaults] valueForKey:@"search_previous_lat"] forKey:@"search_temp_lat"];
        [[NSUserDefaults standardUserDefaults] setObject:[[NSUserDefaults standardUserDefaults] valueForKey:@"search_previous_lng"] forKey:@"search_temp_lng"];
        [[NSUserDefaults standardUserDefaults] synchronize];
    }
    [self.navigationController popViewControllerAnimated:NO];
}

#pragma mark config google map

-(void)configGoogleMap{
    [GMSServices provideAPIKey:GOOGLE_API_KEY];
    [GMSPlacesClient provideAPIKey:GOOGLE_API_KEY];
    GMSCameraPosition *camera = [GMSCameraPosition cameraWithLatitude:-33.86
                                                            longitude:151.20
                                                                 zoom:16];
    mapView = [GMSMapView mapWithFrame:CGRectMake(0, 0, 0, 0) camera:camera];
    mapView.myLocationEnabled = YES;
    mapView.delegate = self;
    mapView.settings.myLocationButton = true;
    mapView.settings.allowScrollGesturesDuringRotateOrZoom = NO;
    mapView.padding = UIEdgeInsetsMake(0, 0, 55, 0);
    [self.view addSubview:mapView];
    
    
    //    if (is_iPhoneX) {
    //        marker = [[UIImageView alloc] initWithFrame:CGRectMake((delegate.windowWidth/2)-20, (delegate.windowHeight/2)-120, 40, 40)];
    //    }else{
    //        marker = [[UIImageView alloc] initWithFrame:CGRectMake((delegate.windowWidth/2)-20, (delegate.windowHeight/2)-90, 40, 40)];
    //    }
    //    marker.image = [UIImage imageNamed:@"locationGreen.png"];
    //    marker.contentMode = UIViewContentModeScaleAspectFit;
    //    [self.view addSubview:marker];
    //    [self.view bringSubviewToFront:marker];
    [self configSearchField];
}

//config bottom action buttons based on the needs
-(void)configBottomButtons{
    bottomView = [[UIView alloc] init];
    if (is_iPhoneX) {
        bottomView.frame = CGRectMake(0, delegate.windowHeight-170, delegate.windowWidth, 70);
    }else{
        bottomView.frame = CGRectMake(0, delegate.windowHeight-124, delegate.windowWidth, 60);
    }
    bottomView.backgroundColor = whitecolor;
    
    submitBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [submitBtn setFrame:CGRectMake((delegate.windowWidth/2)+2.5, 10, (delegate.windowWidth/2)-7.5, 40)];
    if (is_iPhoneX) {
        submitBtn.frame = CGRectMake(5, 5, delegate.windowWidth-10, 60);
    }else{
        submitBtn.frame = CGRectMake(5, 5, delegate.windowWidth-10, 50);
    }
    [submitBtn setTitle:[delegate.languageDict objectForKey:@"save"] forState:UIControlStateNormal];
    submitBtn.layer.borderWidth = 1;
    submitBtn.layer.borderColor = AppThemeColor.CGColor;
    [submitBtn setTitleColor:whitecolor forState:UIControlStateNormal];
    submitBtn.layer.cornerRadius=4;
    submitBtn.layer.masksToBounds=YES;
    [submitBtn.titleLabel setFont:ButtonFont];
    [submitBtn addTarget:self action:@selector(submitBtnTapped) forControlEvents:UIControlEventTouchUpInside];
    
    [submitBtn setTitleColor:whitecolor forState:UIControlStateNormal];
    [submitBtn setBackgroundColor:AppThemeColor];
    [bottomView addSubview:submitBtn];
    
    //    cancelBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    //    [cancelBtn setFrame:CGRectMake(5, 10, (delegate.windowWidth/2)-7.5, 40)];
    //    [cancelBtn setTitle:[delegate.languageDict objectForKey:@"remove_location"] forState:UIControlStateNormal];
    ////    cancelBtn.layer.borderWidth = 1;
    ////    cancelBtn.layer.borderColor = JoysaleColor.CGColor;
    //    cancelBtn.layer.cornerRadius=4;
    //    [cancelBtn.titleLabel setFont:ButtonFont];
    //    [cancelBtn setBackgroundColor:JoysaleColor];
    //    [cancelBtn setTitleColor:whitecolor forState:UIControlStateNormal];
    //    cancelBtn.layer.masksToBounds=YES;
    //    [cancelBtn addTarget:self action:@selector(cancelBtnTapped) forControlEvents:UIControlEventTouchUpInside];
    //
    //    [bottomView addSubview:cancelBtn];
    //
    //    if ([self.view_from isEqualToString:@"chat"]) {
    //        cancelBtn.hidden = true;
    //        [submitBtn setTitle:[delegate.languageDict objectForKey:@"share_your_location"] forState:UIControlStateNormal];
    //        titleLabel.text = [delegate.languageDict objectForKey:@"share_location"];
    //        [submitBtn setFrame:CGRectMake(10, 10, delegate.windowWidth-20, 40)];
    //    }else if ([self.view_from isEqualToString:@"addproduct"] || [self.view_from isEqualToString:@"profile"]){
    //        cancelBtn.hidden = true;
    //        [submitBtn setTitle:[delegate.languageDict objectForKey:@"set_location"] forState:UIControlStateNormal];
    //        titleLabel.text = [delegate.languageDict objectForKey:@"change_location"];
    //        [submitBtn setFrame:CGRectMake(10, 10, delegate.windowWidth-20, 40)];
    //    }
    //
    
    [self.view addSubview:bottomView];
    //    [UIApplication.sharedApplication.keyWindow.rootViewController.view addSubview:bottomView];
    //    [UIApplication.sharedApplication.keyWindow.rootViewController.view bringSubviewToFront:bottomView];
    [self pickerSetting];
    
}

//config search textfield
-(void)configSearchField{
    
    UIView * addressView = [[UIView alloc] init];
    [addressView setFrame:CGRectMake(0, 10, delegate.windowWidth, 230)];
    [addressView setBackgroundColor:whitecolor];
    [self.view addSubview:addressView];
    
    
    UILabel * addresslabel = [[UILabel alloc] init];
    [addresslabel setFrame:CGRectMake(15, 5, delegate.windowWidth-30, 30)];
    [addresslabel setText:@"Address"];
    [addresslabel setFont:[UIFont fontWithName:appFontRegular size:16]];
    [addresslabel setTextColor:AppTextColor];
    [addressView addSubview:addresslabel];
    
    
//    searchTF = [[UITextView alloc] initWithFrame:CGRectMake(10, 40, delegate.windowWidth-30, 100)];
    searchTF = [[UITextView alloc] initWithFrame:CGRectMake(10, 40, delegate.windowWidth-25, 200)];
    searchTF.backgroundColor = whitecolor;
    searchTF.layer.cornerRadius = 1.0f;
    searchTF.clipsToBounds = true;
    searchTF.tag = 111;
    searchTF.font = [UIFont fontWithName:appFontRegular size:16];
    searchTF.textAlignment = NSTextAlignmentLeft;
    searchTF.delegate = self;
    searchTF.layer.borderColor = mapgreycolor.CGColor;
    searchTF.layer.borderWidth = 2;
    searchTF.layer.cornerRadius=5.0f;
    searchTF.layer.masksToBounds=YES;
    
    if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
        searchTF.semanticContentAttribute = UISemanticContentAttributeForceRightToLeft;
        searchTF.textAlignment = NSTextAlignmentRight;
    }
    [addressView addSubview:searchTF];
    
    
    UIView * gstinView = [[UIView alloc] init];
    [gstinView setFrame:CGRectMake(0, addressView.frame.origin.y+addressView.frame.size.height+10, delegate.windowWidth, 100)];
    [gstinView setBackgroundColor:whitecolor];
    [self.view addSubview:gstinView];
    
    
    UILabel * gstinlabel = [[UILabel alloc] init];
    [gstinlabel setFrame:CGRectMake(15, 5, delegate.windowWidth-30, 40)];
    [gstinlabel setText:@"GSTIN"];
    [gstinlabel setFont:[UIFont fontWithName:appFontRegular size:16]];
    [gstinlabel setTextColor:AppTextColor];
    [gstinView addSubview:gstinlabel];
    
    gstinTf = [[UITextField alloc] init];
//    [gstinTf setFrame:CGRectMake(15, 35, delegate.windowWidth-30, 35)];
    [gstinTf setFrame:CGRectMake(10, 35, delegate.windowWidth-25, 46)];
    [gstinTf setPlaceholder:@"Enter GSTIN Number here"];
    [gstinTf setFont:[UIFont fontWithName:appFontRegular size:16]];
    gstinTf.layer.borderColor = mapgreycolor.CGColor;
    gstinTf.delegate = self;
    [gstinTf setTextColor:AppTextColor];
    gstinTf.borderStyle = UITextBorderStyleBezel;
    gstinTf.layer.cornerRadius=5.0f;
    gstinTf.layer.masksToBounds=YES;
    gstinTf.layer.borderWidth = 2;
    [gstinView addSubview:gstinTf];
    
    UIView * stateView = [[UIView alloc] init];
//    [stateView setFrame:CGRectMake(0, gstinView.frame.origin.y+gstinView.frame.size.height+10, delegate.windowWidth, 50)];
    [stateView setFrame:CGRectMake(10, gstinView.frame.origin.y+gstinView.frame.size.height+10, delegate.windowWidth-25, 50)];
    [stateView setBackgroundColor:whitecolor];
    [self.view addSubview:stateView];
    
    
    UILabel * stateLbl = [[UILabel alloc] init];
    [stateLbl setFrame:CGRectMake(15, 5, delegate.windowWidth-30, 40)];
    [stateLbl setText:@"STATE"];
    [stateLbl setFont:[UIFont fontWithName:appFontRegular size:16]];
    [stateLbl setTextColor:AppTextColor];
    [stateView addSubview:stateLbl];
    
    selectedState = [[UILabel alloc] init];
    [selectedState setFrame:CGRectMake((delegate.windowWidth/2)-30, 5, (delegate.windowWidth/2)-40, 40)];
    [selectedState setText:@""];
    [selectedState setTextAlignment:NSTextAlignmentRight];
    [selectedState setFont:[UIFont fontWithName:appFontRegular size:16]];
    [selectedState setTextColor:AppTextColor];
    stateView.layer.borderColor = mapgreycolor.CGColor;
    stateView.layer.cornerRadius=5.0f;
    stateView.layer.masksToBounds=YES;
    stateView.layer.borderWidth = 2;
    [stateView addSubview:selectedState];
    
    UIImageView *arrowImg = [[[UIImageView alloc] init] autorelease];
    [arrowImg setImage:[UIImage imageNamed:@"InArrowImg.png"]];
    [arrowImg setContentMode:UIViewContentModeScaleAspectFit];
//    [arrowImg setFrame:CGRectMake(delegate.windowWidth-30, 15, 18, 18)];
    [arrowImg setFrame:CGRectMake(delegate.windowWidth-50, 15, 18, 18)];
    [stateView addSubview:arrowImg];
    
    UIButton * countryBtn = [[UIButton alloc] init];
    [countryBtn setFrame:CGRectMake(0, 0, delegate.windowWidth, 50)];
    [countryBtn addTarget:self action:@selector(countryButtonTapped) forControlEvents:UIControlEventTouchUpInside];
    [stateView addSubview:countryBtn];
    
    //    [self pickerSetting];
    [self autoCompleteView];
    [self.view bringSubviewToFront:_multiColorLoader];

}
-(void)countryButtonTapped
{
    [self.view endEditing:YES];
    pickerSelectedIndex=0;
    [pickerview setFrame:CGRectMake(0,delegate.windowHeight-304,delegate.windowWidth, 260)];
    [myPickerView setFrame:CGRectMake(0, 44, delegate.windowWidth, 216)];
    [PickerBGView setHidden:NO];
    [myPickerView selectedRowInComponent:0];
    [myPickerView reloadAllComponents];
}
-(void) pickerSetting
{
    pickerSelectedIndex=0;
    
    PickerBGView =[[UIView alloc]init];
    [PickerBGView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-65)];
    [PickerBGView setBackgroundColor:clearcolor];
    [self.view addSubview:PickerBGView];
    
    UIButton * hidePickerBtn = [[[UIButton alloc] init] autorelease];
    [hidePickerBtn setBackgroundImage:[UIImage imageNamed:@"transparentBtn.png"] forState:UIControlStateNormal];
    [hidePickerBtn setFrame:CGRectMake(0, 0, delegate.windowWidth, PickerBGView.frame.size.height-200)];
    [hidePickerBtn addTarget:self action:@selector(cancel) forControlEvents:UIControlEventTouchUpInside];
    [PickerBGView addSubview:hidePickerBtn];
    
    pickerview=[[UIView alloc]init];
    [pickerview setFrame:CGRectMake(0,PickerBGView.frame.size.height-250,delegate.windowWidth, 250)];
    [pickerview setBackgroundColor:whitecolor];
    [PickerBGView addSubview:pickerview];
    
    CGRect pickerFrame=CGRectMake(0, 44, delegate.windowWidth, 206);
    myPickerView=[[UIPickerView alloc]initWithFrame:pickerFrame];
    [myPickerView setBackgroundColor:clearcolor];
    myPickerView.delegate=self;
    if (!isAboveiOSVersion7)
    {
        myPickerView.showsSelectionIndicator = YES;
    }
    [pickerview addSubview:myPickerView];
    
    
    UIToolbar *toolBar=[[[UIToolbar alloc]initWithFrame:CGRectMake(0, 0,delegate.windowWidth, 44)]autorelease];
    [toolBar sizeToFit];
    toolBar.translucent=NO;
    toolBar.barTintColor=AppThemeColor;
    
    UIBarButtonItem *cancelButton=[[UIBarButtonItem alloc]initWithTitle:[delegate.languageDict objectForKey:@"cancel"] style:UIBarButtonItemStylePlain target:self action:@selector(cancel)];
    UIBarButtonItem *spacer=[[[UIBarButtonItem alloc]initWithBarButtonSystemItem:UIBarButtonSystemItemFlexibleSpace target:nil action:nil]autorelease];
    UIBarButtonItem *doneButton=[[UIBarButtonItem alloc]initWithTitle:[delegate.languageDict objectForKey:@"Done"] style:UIBarButtonItemStylePlain target:self action:@selector(done)];
    [toolBar setItems:[NSArray arrayWithObjects:cancelButton,spacer,doneButton, nil]animated:NO];
    [cancelButton setTitleTextAttributes:[NSDictionary dictionaryWithObjectsAndKeys:
                                          [UIFont fontWithName:appFontRegular size:17.0], NSFontAttributeName,
                                          redcolor, NSForegroundColorAttributeName,
                                          nil] forState:UIControlStateNormal];
    [doneButton setTitleTextAttributes:[NSDictionary dictionaryWithObjectsAndKeys:
                                        [UIFont fontWithName:appFontRegular size:15.0], NSFontAttributeName,
                                        redcolor, NSForegroundColorAttributeName,
                                        nil] forState:UIControlStateNormal];
    [pickerview addSubview:toolBar];
    
    [bottomView bringSubviewToFront:PickerBGView];
    
    [PickerBGView setHidden:YES];
}

#pragma mark  Picker View Data source
-(NSInteger)numberOfComponentsInPickerView:(UIPickerView *)pickerView{
    return 1;
}

-(NSInteger)pickerView:(UIPickerView *)pickerView numberOfRowsInComponent:(NSInteger)component{
    return [statelistArray count];
    return 0;
}

#pragma mark  Picker View Delegate

-(void)pickerView:(UIPickerView *)pickerView didSelectRow: (NSInteger)row inComponent:(NSInteger)component{
    pickerSelectedIndex = (int)row;
}

- (UIView *)pickerView:(UIPickerView *)pickerView viewForRow:(NSInteger)row forComponent:(NSInteger)component reusingView:(UIView *)view{
    UILabel *label = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, pickerView.frame.size.width, 44)];
    label.backgroundColor = [UIColor whiteColor];
    label.textColor = headercolor;
    [label setTextAlignment:NSTextAlignmentCenter];
    label.font = [UIFont fontWithName:appFontRegular size:15];
    label.text = [NSString stringWithFormat:@" %@", [statelistArray objectAtIndex:row]];
    return label;
}

- (NSString *)pickerView:(UIPickerView *)pickerView titleForRow:
(NSInteger)row forComponent:(NSInteger)component
{
    return [statelistArray objectAtIndex:row];
}

-(void)cancel
{
    [PickerBGView setHidden:YES];
}

-(void)done
{
    [PickerBGView setHidden:YES];
    [selectedState setText:[statelistArray objectAtIndex:pickerSelectedIndex]];
}

//config autom complete tableview
-(void)autoCompleteView{
    autoCompleteView =  [[UIView alloc] initWithFrame:CGRectMake(20, 150, delegate.windowWidth-40, 150)];
    autoCompleteView.layer.cornerRadius = 5.0f;
    searchTableView= [[UITableView alloc] initWithFrame:CGRectMake(0, 0,delegate.windowWidth-40 , 150)];
    searchTableView.delegate = self;
    searchTableView.dataSource = self;
    searchTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    autoCompleteView.hidden = true;
    
    [autoCompleteView addSubview:searchTableView];
    //    [self.view addSubview:autoCompleteView];
    //    [self.view bringSubviewToFront:autoCompleteView];
}
//config default location manager
-(void)configLocationManager{
    locationManager = [[CLLocationManager alloc] init];
    locationManager.delegate = self;
    locationManager.distanceFilter = kCLDistanceFilterNone;
    locationManager.desiredAccuracy = kCLLocationAccuracyHundredMeters;
    [locationManager startUpdatingLocation];
    if ([[[UIDevice currentDevice] systemVersion] floatValue] >= 8.0)
        [locationManager requestWhenInUseAuthorization];
}

#pragma mark location manager delegate
- (void)locationManager:(CLLocationManager *)manager didUpdateLocations:(NSArray *)locations{
    CLLocation *location = [locations lastObject];
    current_location = location.coordinate;
    if ([self.view_from isEqualToString:@"search"] || [self.view_from isEqualToString:@"search_home"]) { //check and moved to previous selected location
        if ([delegate.search_address isEqualToString:@"WorldWide"] || [delegate.search_address isEqualToString:@"North Atlantic Ocean"]) {
            [mapView animateToLocation:location.coordinate]; // current location
            location_coordinate = location.coordinate;
        }else{ //previous location
            [mapView animateToLocation:CLLocationCoordinate2DMake(delegate.search_lat, delegate.search_lng)];
            location_coordinate = CLLocationCoordinate2DMake(delegate.search_lat, delegate.search_lng);
        }
    }else if ([self.view_from isEqualToString:@"addproduct"] ) {
        if ([delegate.location_address isEqualToString:@"WorldWide"] || [delegate.location_address isEqualToString:@"North Atlantic Ocean"]) {
            [mapView animateToLocation:location.coordinate]; // current location
            location_coordinate = location.coordinate;
        }else{ //previous location
            [mapView animateToLocation:CLLocationCoordinate2DMake(delegate.location_lat, delegate.location_lng)];
            location_coordinate = CLLocationCoordinate2DMake(delegate.location_lat, delegate.location_lng);
        }
    }else{//current location
        [mapView animateToLocation:location.coordinate];
        location_coordinate = location.coordinate;
    }
    [self configFetcher:location.coordinate];
    [locationManager stopUpdatingLocation];
}

//config auto complete fetcher and session tokens
-(void)configFetcher:(CLLocationCoordinate2D)coordinate{
    //autocomplete fetcher
    GMSAutocompleteSessionToken * token = [[GMSAutocompleteSessionToken alloc] init];
    GMSAutocompleteFilter * filter = [[GMSAutocompleteFilter alloc] init];
    GMSCoordinateBounds * bounds = [[GMSCoordinateBounds alloc] initWithCoordinate:coordinate coordinate:coordinate];
    filter.type = kGMSPlacesAutocompleteTypeFilterNoFilter;
    [fetcher provideSessionToken:token];
    fetcher = [[GMSAutocompleteFetcher alloc] initWithBounds:bounds filter:filter];
    fetcher.delegate = self;
}


#pragma autocomplete delegate
- (void)didAutocompleteWithPredictions:(NSArray<GMSAutocompletePrediction *> *)predictions{
    [locationArray removeAllObjects];
    [locationArray addObjectsFromArray:predictions];
    if ([locationArray count]!=0) {
        autoCompleteView.hidden = false;
        [searchTableView reloadData];
    }
}
- (void)didFailAutocompleteWithError:(NSError *)error{
    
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
    GMSAutocompletePrediction * location = [locationArray objectAtIndex:indexPath.row];
    [cell.textLabel setFont:[UIFont fontWithName:appFontRegular size:14]];
    [cell.textLabel setAttributedText:location.attributedFullText];
    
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
    isDropDown = true;
    isInitial = false;
    [searchTF resignFirstResponder];
    select_from = @"autocomplete";
    autoCompleteView.hidden = true;
    GMSAutocompletePrediction * location = [locationArray objectAtIndex:indexPath.row];
    searchTF.attributedText = location.attributedFullText;
    [self getLocationFromAddr:location.attributedFullText.string];
    
}

//
//#pragma mark mapview delegate
//- (void)mapView:(GMSMapView *)mapView idleAtCameraPosition:(GMSCameraPosition *)position{
//    if (isInitial) {
//        [self getAddress:location_coordinate];
//    }else{
//        if (!isDropDown) {
//            CGPoint point = mapView.center;
//            CLLocationCoordinate2D coor = [mapView.projection coordinateForPoint:CGPointMake(point.x, point.y)];
//            [self getAddress:coor];
//        }
//    }
//}
////my location button tapped
//- (BOOL)didTapMyLocationButtonForMapView:(GMSMapView *)mapView{
//    isInitial = true;
//    isCurrentTap = true;//set current location tap action
//    location_coordinate = current_location;
//    [mapView animateToLocation:current_location]; // current location
//    return true;
//}
//
////mapview will start move
//- (void)mapView:(GMSMapView *)mapView willMove:(BOOL)gesture{
//    if (!isCurrentTap) {
//        count ++;
//        if (count == 2) {
//            count = 0;
//            isInitial = false; // disable initial flag based on the result
//        }
//    }
//
//}

//submit and return the choosed result to the desire viewcontroller
-(void)submitBtnTapped{
    
    //    if([self.delegate respondsToSelector:@selector(dismissWithLocation:lat:lng:)]) {
    //        if ([self.view_from isEqualToString:@"search_home"]) {
    //            delegate.search_address = [[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_address"];
    //            delegate.search_lat = [[[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_lat"]floatValue];
    //            delegate.search_lng = [[[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_lng"]floatValue];
    //        }
    //        if ([self.view_from isEqualToString:@"addproduct"]){
    //            delegate.location_address = [[NSUserDefaults standardUserDefaults] valueForKey:@"selected_address"];
    //            delegate.location_lat = lat;
    //            delegate.location_lng = lng;
    //        }
    //
    //        [self.delegate dismissWithLocation:[[NSUserDefaults standardUserDefaults] valueForKey:@"selected_address"] lat:lat lng:lng];
    //        [self.navigationController popViewControllerAnimated:NO];
    //    }
    
    
//    if([searchTF.text isEqualToString:@"User did not update address"]){
//        UIAlertController * alert = [UIAlertController alertControllerWithTitle:@"Alert" message:@"Billing Address cant be empty" preferredStyle:UIAlertControllerStyleAlert];
//        UIAlertAction* yesButton = [UIAlertAction actionWithTitle:@"Okay" style:UIAlertActionStyleDefault handler:^(UIAlertAction * action) {
//        }];
//        [alert addAction:yesButton];
//        [self presentViewController:alert animated:YES completion:nil];
//    }else
        if([selectedState.text isEqualToString:@""])
    {
        UIAlertController * alert = [UIAlertController alertControllerWithTitle:@"Alert" message:@"Billing Address cant be empty" preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* yesButton = [UIAlertAction actionWithTitle:@"Okay" style:UIAlertActionStyleDefault handler:^(UIAlertAction * action) {
        }];
        [alert addAction:yesButton];
        [self presentViewController:alert animated:YES completion:nil];
    }else{
        biling_Address = [NSString stringWithFormat:@"%@",searchTF.text];

                if([searchTF.text isEqualToString:@"User did not update address"]){
                    biling_Address = @"";

                }
                [self updateBillingAddress];
        
    }
    
    
    /*  if(![searchTF.text isEqualToString:@"User did not update address"]){
     biling_Address = [NSString stringWithFormat:@"%@",searchTF.text];
     [self updateBillingAddress];
     }
     else
     {
     UIAlertController * alert = [UIAlertController alertControllerWithTitle:@"Alert" message:@"Billing Address cant be empty" preferredStyle:UIAlertControllerStyleAlert];
     UIAlertAction* yesButton = [UIAlertAction actionWithTitle:@"Okay" style:UIAlertActionStyleDefault handler:^(UIAlertAction * action) {
     }];
     [alert addAction:yesButton];
     [self presentViewController:alert animated:YES completion:nil];
     }*/
}
//remove location button
-(void)cancelBtnTapped{
    
    if ([self.view_from isEqualToString:@"search_home"]) {
        delegate.search_address =@"WorldWide";
        delegate.search_lng = 0;
        delegate.search_lat =0;
    }
    
    if ([self.view_from isEqualToString:@"search"] || [self.view_from isEqualToString:@"search_home"]) {
        [[NSUserDefaults standardUserDefaults] setObject:@"WorldWide" forKey:@"search_temp_address"];
        [[NSUserDefaults standardUserDefaults] setObject:@"0" forKey:@"search_temp_lat"];
        [[NSUserDefaults standardUserDefaults] setObject:@"0" forKey:@"search_temp_lng"];
        [[NSUserDefaults standardUserDefaults] synchronize];
    }
    
    if([self.delegate respondsToSelector:@selector(dismissWithLocation:lat:lng:)]) {
        [self.delegate dismissWithLocation:[[NSUserDefaults standardUserDefaults] valueForKey:@"selected_address"] lat:delegate.search_lat lng:delegate.search_lng];
        [self.navigationController popViewControllerAnimated:NO];
    }}


//get full location information from selected address
-(void)getLocationFromAddr:(NSString *)location{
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
                        
                        NSDictionary * locationDict = [resultArray objectAtIndex:0];
                        lat = [[locationDict valueForKeyPath:@"geometry.location.lat"]floatValue];
                        lng = [[locationDict valueForKeyPath:@"geometry.location.lng"]floatValue];
                        [mapView moveCamera:[GMSCameraUpdate setTarget:CLLocationCoordinate2DMake(lat, lng)]];
                        
                        [[NSUserDefaults standardUserDefaults] setObject:location forKey:@"selected_address"];
                        [[NSUserDefaults standardUserDefaults] synchronize];
                        self .view_from = @"billingAddress";
                        if ([self.view_from isEqualToString:@"search"] || [self.view_from isEqualToString:@"search_home"]) {
                            [[NSUserDefaults standardUserDefaults] setObject:location forKey:@"search_temp_address"];
                            [[NSUserDefaults standardUserDefaults] setObject:[NSString stringWithFormat:@"%f",lat] forKey:@"search_temp_lat"];
                            [[NSUserDefaults standardUserDefaults] setObject:[NSString stringWithFormat:@"%f",lng] forKey:@"search_temp_lng"];
                            [[NSUserDefaults standardUserDefaults] synchronize];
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
                            [[NSUserDefaults standardUserDefaults]setObject:[NSString stringWithFormat:@"%@,%@,%@",locality,administrativeArea,country] forKey:@"profile_location"];
                            [[NSUserDefaults standardUserDefaults] synchronize];
                        }
                        if ([self.view_from isEqualToString:@"billingAddress"]) {
                            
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
                            
                            [[NSUserDefaults standardUserDefaults]setObject:locality forKey:@"billing_address_city"];
                            [[NSUserDefaults standardUserDefaults]setObject:administrativeArea forKey:@"billing_address_state"];
                            [[NSUserDefaults standardUserDefaults]setObject:country forKey:@"billing_address_country"];
                            [[NSUserDefaults standardUserDefaults]setObject:[NSString stringWithFormat:@"%@,%@,%@",locality,administrativeArea,country] forKey:@"billing_address_location"];
                            [[NSUserDefaults standardUserDefaults] synchronize];
                            
                            billing_address_city = [NSString stringWithFormat:@"%@",locality];
                            billing_address_state = [NSString stringWithFormat:@"%@",administrativeArea];
                            billing_address_country = [NSString stringWithFormat:@"%@",country];
                            if([billing_address_city isEqualToString:@""]){
                                biling_Address = [NSString stringWithFormat:@"%@,%@",administrativeArea,country];
                                
                            }else if([billing_address_state isEqualToString:@""]){
                                biling_Address = [NSString stringWithFormat:@"%@",country];
                                
                            }else if([billing_address_state isEqualToString:@""] && [billing_address_state isEqualToString:@""]){
                                
                                biling_Address = [NSString stringWithFormat:@"%@",country];
                                
                            }else{
                                biling_Address = [NSString stringWithFormat:@"%@,%@,%@",locality,administrativeArea,country];
                            }
                            
                        }
                        isDropDown = false;
                    }
                }
            }];
            [dataTask resume];
        });
    }
}

#pragma get address from location
-(void)getAddress:(CLLocationCoordinate2D )coordinate {
    if (![select_from isEqualToString:@"autocomplete"]) {
        [[GMSGeocoder geocoder] reverseGeocodeCoordinate:coordinate completionHandler:^(GMSReverseGeocodeResponse* response, NSError* error) {
            NSLog(@"reverse geocoding results:");
            if ([[response results] count] != 0) {
                GMSAddress * addressObj = [[response results] firstObject];
                NSLog(@"coordinate.latitude=%f", addressObj.coordinate.latitude);
                NSLog(@"coordinate.longitude=%f", addressObj.coordinate.longitude);
                NSLog(@"thoroughfare=%@", addressObj.thoroughfare);
                NSLog(@"locality=%@", addressObj.locality);
                NSLog(@"subLocality=%@", addressObj.subLocality);
                NSLog(@"administrativeArea=%@", addressObj.administrativeArea);
                NSLog(@"postalCode=%@", addressObj.postalCode);
                NSLog(@"country=%@", addressObj.country);
                NSLog(@"lines=%@", addressObj.lines);
                //            searchTF.text = [addressObj.lines objectAtIndex:0];
                [[NSUserDefaults standardUserDefaults] setObject:[addressObj.lines objectAtIndex:0] forKey:@"selected_address"];
                [[NSUserDefaults standardUserDefaults] synchronize];
                lat = addressObj.coordinate.latitude;
                lng = addressObj.coordinate.longitude;
                
                //            [mapView animateToLocation:coordinate]; // current location
                
                if ([self.view_from isEqualToString:@"profile"]) {
                    [[NSUserDefaults standardUserDefaults]setObject:addressObj.locality forKey:@"profile_city"];
                    [[NSUserDefaults standardUserDefaults]setObject:addressObj.administrativeArea forKey:@"profile_state"];
                    [[NSUserDefaults standardUserDefaults]setObject:addressObj.country forKey:@"profile_country"];
                    [[NSUserDefaults standardUserDefaults]setObject:[NSString stringWithFormat:@"%@,%@,%@",addressObj.locality,addressObj.administrativeArea,addressObj.country] forKey:@"profile_location"];
                    [[NSUserDefaults standardUserDefaults] synchronize];
                }
                
                if ([self.view_from isEqualToString:@"search"] || [self.view_from isEqualToString:@"search_home"]) {
                    [[NSUserDefaults standardUserDefaults] setObject:[addressObj.lines objectAtIndex:0] forKey:@"search_temp_address"];
                    [[NSUserDefaults standardUserDefaults] setObject:[NSString stringWithFormat:@"%f",lat] forKey:@"search_temp_lat"];
                    [[NSUserDefaults standardUserDefaults] setObject:[NSString stringWithFormat:@"%f",lng] forKey:@"search_temp_lng"];
                    [[NSUserDefaults standardUserDefaults] synchronize];
                }
            }
            
            
        }];
    }
    select_from = @"normal";
    
    
}


- (BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string {
    NSUInteger newLength = [textField.text length] + [string length] - range.length;
    return (newLength > 30) ? NO : YES;
}

#pragma mark - textview delegate
- (void)textViewDidBeginEditing:(UITextView *)textView {
    if(textView.text.length <3) {
        autoCompleteView.hidden = true;
    }else{
        GMSAutocompleteSessionToken * token = [[GMSAutocompleteSessionToken alloc] init];
        [fetcher provideSessionToken:token];
    }
}




- (BOOL)textView:(UITextView *)textView shouldChangeTextInRange:(NSRange)range replacementText:(NSString *)text{
    if(textView.text.length <3) {
        autoCompleteView.hidden = true;
        return true;
    }
    NSString * searchStr = [NSString stringWithFormat:@"%@%@",textView.text,text];
    [fetcher sourceTextHasChanged:searchStr];
    return true;
}

- (BOOL)textViewShouldBeginEditing:(UITextView *)textView
{
    if (textView.tag==111)
    {
        if([textView.text isEqualToString:@"User did not update address"]){
            textView.text = @"";
            [textView setTextColor:headercolor];
        }
    }
    return YES;
}

- (void)textViewDidEndEditing:(UITextView *)textView{
    if (textView.tag==111) {
        if (textView.text.length == 0) {
            //  textView.text = @"https://arcasolutions.page.link/7Yoh/?ibi=com%2Earcasolutions%2Ebuilder1340346268&ius=fasakapp%3A%2F%2F&isi=1476414326&apn=com%2Eexample%2Eandroid&link=http%3A%2F%2Fservices%2Ehitasoft%2Ein%2Fdev%2Ffasak%5Fphase3%2F";
              textView.text = @"User did not update address";
            textView.textColor = [UIColor redColor];
        }
    }
    autoCompleteView.hidden = true;
}
@end
