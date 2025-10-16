//
//  SideBarMenu.m
//  HSJoysale
//
//  Created by BTMani on 28/11/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//

#import "SideBarMenu.h"
#import "ExchangePage.h"
#import "MyPromotion.h"
#import "EditProfile.h"
#import "NotificationPage.h"
#import "HelpPage.h"
#import "welcomeScreen.h"
#import "OrderScrollPage.h"
#import "ShowAddress.h"
#import "ProfileDetailPage.h"
#import "welcomeScreen.h"
#import "UIImage+EZAdditions.h"
#import "TPFloatRatingView.h"
#import "WriteReviewPage.h"
#import "AdvertisePage.h"
#import "currentplan.h"
#import "BillingandInvoice.h"
#import "LikeProducts.h"
@interface SideBarMenu ()<GADFullScreenContentDelegate>

@end

@implementation SideBarMenu
@synthesize popup;
@synthesize bannerView1;

- (void)viewDidLoad {
    
    [super viewDidLoad];
    self.navigationController.navigationBar.barTintColor = AppThemeColor;

    delegate  = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    
    if (isAboveiOSVersion7)
    {
        self.edgesForExtendedLayout = UIRectEdgeNone;
    }
    
    [self.view setBackgroundColor:BackGroundColor];
    AdTapped = @"";
    if(delegate.addSenseFlag){
        if (is_iPhoneX) {
            [sideMenuTable setFrame:CGRectMake(0,0,delegate.windowWidth,delegate.windowHeight-230)];
        }else{
            [sideMenuTable setFrame:CGRectMake(0,0,delegate.windowWidth,delegate.windowHeight-170)];
        }
        [sideMenuTable setBackgroundColor:BackGroundColor];
        [self configureBannerView];
    }
    else{
        [sideMenuTable setFrame:CGRectMake(0,0,delegate.windowWidth,delegate.windowHeight-110)];
        [sideMenuTable setBackgroundColor:BackGroundColor];
    }
    [self loadingIndicator];
    [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];

    sideMenuArray = [[NSMutableArray alloc]initWithCapacity:0];
    userDetailArray = [[NSMutableArray alloc]initWithCapacity:0];
    
    delegate.bannerShortAddress = @"";

    //
    statusBarView = [UIView new];
    [statusBarView setFrame:CGRectMake(0, -64, delegate.windowWidth, 44)];
    if(is_iPhoneX)
    {
        [statusBarView setFrame:CGRectMake(0, -145, delegate.windowWidth, 44)];

    }
    [statusBarView setBackgroundColor:AppThemeColor];
    [self.view addSubview:statusBarView];
    

    //Properties
    
    moreViewPopup = [UIView new];
//    if(delegate.addSenseFlag){
//        [sideMenuTable setFrame:CGRectMake(0,0,delegate.windowWidth,delegate.windowHeight-170)];
//        [sideMenuTable setBackgroundColor:BackGroundColor];
//        [self configureBannerView];
//    }
//    else{
//        [sideMenuTable setFrame:CGRectMake(0,0,delegate.windowWidth,delegate.windowHeight-110)];
//        [sideMenuTable setBackgroundColor:BackGroundColor];
//    }
//    [self loadUserProfile];
    delegate.backact = YES;
    // Do any additional setup after loading the view from its nib.
}

#pragma mark - Data parsing
- (void) loadUserProfile
{
    [self performSelectorOnMainThread:@selector(startLoading) withObject:nil waitUntilDone:YES];

        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@profile",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
    NSLog(@"url",url);
        NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&user_name=",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]];
    NSLog(@"userUpdate",userUpdate);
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
                NSLog(@"responseDictionary",responseDictionary);
                if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                {
                    dispatch_async(dispatch_get_main_queue(), ^{
                            [delegate.UserDetailArray removeAllObjects];
                            [delegate.UserDetailArray addObjectsFromArray:[delegate.defensiveClassObj profileParsing:[responseDictionary objectForKey:@"result"]]];
                            [delegate.userDetailTempArray removeAllObjects];
                            [delegate.userDetailTempArray addObjectsFromArray:[delegate.defensiveClassObj profileParsing:[responseDictionary objectForKey:@"result"]]];
                      
                        
                        [[NSUserDefaults standardUserDefaults]setObject:[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"city"] forKey:@"profile_city"];
                        [[NSUserDefaults standardUserDefaults]setObject:[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"state"] forKey:@"profile_state"];
                        [[NSUserDefaults standardUserDefaults]setObject:[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"country"] forKey:@"profile_country"];
                        [[NSUserDefaults standardUserDefaults]setObject:[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"location"] forKey:@"profile_location"];
                        [[NSUserDefaults standardUserDefaults]setObject:[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"billing_address"] forKey:@"profile_billing_address"];

                        
                        [[NSUserDefaults standardUserDefaults] synchronize];
                        
                            [[NSUserDefaults standardUserDefaults]setObject:[[delegate.UserDetailArray objectAtIndex:0]objectForKey:@"mobile_no"] forKey:@"mobile_no"];
                            [[NSUserDefaults standardUserDefaults]setObject:[[delegate.UserDetailArray objectAtIndex:0]objectForKey:@"user_img"] forKey:@"photo"];
                        [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                    });
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                }
            }
        }];
        [dataTask resume];
}

-(void)configureBannerView{
    //Banner view
    [bannerMainView setHidden:NO];
    bannerMainView = [[[UIView alloc] init] autorelease];
    if (is_iPhoneX){
        [bannerMainView setFrame:CGRectMake(0, delegate.windowHeight - 225, delegate.windowWidth, 50)];
    }else{
        [bannerMainView setFrame:CGRectMake(0, delegate.windowHeight - 170, delegate.windowWidth, 50)];
    }
    [bannerMainView setBackgroundColor:whitecolor];
    [self.view addSubview:bannerMainView];
    CGFloat width = delegate.windowWidth;
    bannerView1 = [[GADBannerView alloc]initWithFrame:CGRectMake(0, 0, width, 50)];
    //NSString *admob = [[NSUserDefaults standardUserDefaults] objectForKey:@"admob_banner_id"];
    NSString *admob = [delegate.adminDict objectForKey:@"admob_banner_id"];
    NSLog(@"valuesssadmob:%@",admob);
    //    NSLog(@"valueAdd:%@",[[NSUserDefaults standardUserDefaults]objectForKey:@"admob_Banner_id"]);
    self.bannerView1.adUnitID = admob;//adsenseKey;
    bannerView1.rootViewController = self;
    self.bannerView1.delegate = self;
    [bannerMainView addSubview:bannerView1];
    [bannerView1 loadRequest:[GADRequest request]];
}

-(void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
    [sideMenuTable setUserInteractionEnabled:YES];
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }else{
    [self setNeedsStatusBarAppearanceUpdate];
    [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleLightContent;
    self.navigationController.navigationBar.barTintColor = AppThemeColor;
    //appearance
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }else{
        if(delegate.redirectViewListing){
            
            delegate.redirectViewListing = false;
            [self performSelector:@selector(redirectToProfile) withObject:nil afterDelay:1];
        }
        
        
    [self performSelectorOnMainThread:@selector(checkadmindatasapi) withObject:nil waitUntilDone:YES];
    [self allocData];
    [self performSelectorInBackground:@selector(getProfileInfo) withObject:nil];


    
    [sideMenuTable reloadData];

    [delegate.tabViewControllerObj.tabBarController.view setFrame:CGRectMake(0,0, delegate.windowWidth, delegate.windowHeight)];
    [self.tabBarController.tabBar setHidden:NO];
    [delegate.tabViewControllerObj.tabBarController showNewTabBar];
    [self.navigationController setNavigationBarHidden:NO];
    [self barButtonFunction];
    }
delegate.backact = YES;
    }
    delegate.searchtap = YES;
}

-(void)redirectToProfile{
    NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
          if ([defaultuser objectForKey:@"USERID"]!=NULL)
          {
              [delegate.userIDArray removeAllObjects];
              [delegate.userIDArray addObject:[defaultuser objectForKey:@"USERID"]];
              ProfileDetailPage * newProfilePageObj = [[ProfileDetailPage alloc]initWithNibName:@"ProfileDetailPage" bundle:nil];
              [newProfilePageObj loadingUserDetails:[defaultuser objectForKey:@"USERID"]];

          [self.navigationController pushViewController:newProfilePageObj animated:NO];
          [newProfilePageObj release];
          }

}

- (UIStatusBarStyle)preferredStatusBarStyle
{
    
    return UIStatusBarStyleLightContent;
}
-(void) allocData{
    
    [sideMenuArray removeAllObjects];
    [userDetailArray removeAllObjects];
    [sideMenuArray addObject:@""];
    if ((delegate.addbannerModuleFlag))
    {
        [sideMenuArray addObject:[delegate.languageDict objectForKey:@"advertise"]];
    }
    [sideMenuArray addObject:[delegate.languageDict objectForKey:@"notifications"]];//
    if ((delegate.buynowModuleFlag))
    {
        [sideMenuArray addObject:[delegate.languageDict objectForKey:@"myordersale"]];
    }
//    if ((delegate.promotionModuleFlag))
//    {
//        [sideMenuArray addObject:[delegate.languageDict objectForKey:@"my_promotions"]];
//    }
    [sideMenuArray addObject:[delegate.languageDict objectForKey:@"Allow user to call you"]];
    [sideMenuArray addObject:[delegate.languageDict objectForKey:@"Wishlist"]];
    
    if(delegate.exchangeModuleFlag)
    {
        [sideMenuArray addObject:[delegate.languageDict objectForKey:@"myexchange"]];
    }
    if ((delegate.buynowModuleFlag))
    {
        [sideMenuArray addObject:[delegate.languageDict objectForKey:@"addressbook"]];
    }
    [sideMenuArray addObject:[delegate.languageDict objectForKey:@"help"]];
    [sideMenuArray addObject:[delegate.languageDict objectForKey:@"BillingAndInvoice"]];
    [sideMenuArray addObject:[delegate.languageDict objectForKey:@"Invite friends"]];
//    [sideMenuArray addObject:[delegate.languageDict objectForKey:@"my_subscription"]];
    [sideMenuArray addObject:[delegate.languageDict objectForKey:@"logout"]];
    [sideMenuArray addObject:[delegate.languageDict objectForKey:@"Delete Account"]];
    
    
    
    
    NSLog(@"%@",delegate.UserDetailArray);
    
    //    [userDetailArray addObjectsFromArray:delegate.UserDetailArray];
    
    //    if ([[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]!=NULL)
    //    {
    [userDetailArray removeAllObjects];
    @try {
        if([delegate.UserDetailArray count]!=0)
        {
        [userDetailArray addObject:[[delegate.UserDetailArray objectAtIndex:0]objectForKey:@"user_id"]];
        [userDetailArray addObject:[[delegate.UserDetailArray objectAtIndex:0]objectForKey:@"full_name"]];
        [userDetailArray addObject:[[delegate.UserDetailArray objectAtIndex:0]objectForKey:@"user_img"]];
        [userDetailArray addObject:[[delegate.UserDetailArray objectAtIndex:0]objectForKey:@"rating"]];
        }
    } @catch (NSException *exception) {
        [self getProfileInfo];
        
        NSLog(@"Exception in UserDetails");
    } @finally {
        NSLog(@"It's from view will appear");
    }
    [sideMenuTable reloadData];
    
}

#pragma mark - barButtonFunctions
-(void) barButtonFunction
{
    UIView * leftNaviNaviButtonView = [[UIView alloc] initWithFrame:CGRectMake(0, 0,delegate.windowWidth, 44)];
    [leftNaviNaviButtonView setBackgroundColor:AppThemeColor];
    self.navigationController.view.backgroundColor = AppThemeColor;
    UIBarButtonItem * negativeSpacer = [[[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFixedSpace target:nil action:nil]autorelease];
    if (isAboveiOSVersion7)
    {
        negativeSpacer.width = -20;
    }
    else
    {
        negativeSpacer.width = -16;
    }
    
    UILabel * titleLabel = [[[UILabel alloc]init]autorelease];
    [titleLabel setText:[delegate.languageDict objectForKey:@"myprofile"]];
    [titleLabel setTextColor:whitecolor];
    [titleLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
    [titleLabel setFrame:CGRectMake(50+[HSUtility adjustablePadding],7,delegate.windowWidth-100,30)];
    [titleLabel setTextAlignment:NSTextAlignmentCenter];
    [leftNaviNaviButtonView addSubview:titleLabel];
    
    [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:leftNaviNaviButtonView]autorelease], nil]];
    [leftNaviNaviButtonView release];
}


- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

-(void)allowCallSwitch:(id) sender
{
    if([self isEmpty:[[delegate.UserDetailArray objectAtIndex:0]objectForKey:@"mobile_no"]]){
        if (!alertShow){
        allowCallsflag = NO;
        [sender setOn:FALSE];
        alertShow = true;

            UIAlertController * alert = [UIAlertController
                                         alertControllerWithTitle:[delegate.languageDict objectForKey:@"error"]
                                         message:[delegate.languageDict objectForKey:@"Enter your phone number"]
                                         preferredStyle:UIAlertControllerStyleAlert];
            UIAlertAction* yesButton = [UIAlertAction
                                        actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                        style:UIAlertActionStyleDefault
                                        handler:^(UIAlertAction * action) {
                                            alertShow = false;

                                        }];
            [alert addAction:yesButton];
            [self presentViewController:alert animated:YES completion:nil];
   
        }
    }else{
        
    BOOL state = [sender isOn];
    NSString *rez = state == YES ? @"YES" : @"NO";
    
    if ([rez isEqualToString:@"YES"])
    {
        allowCallsflag = YES;
    }
    else
    {
        allowCallsflag = NO;
    }
         [self uploadfunction];
    }
}

-(BOOL)isEmpty:(NSString *)str{
    if([str isKindOfClass:[NSNull class]] || [str isEqualToString:@""]||[str isEqualToString:@"NULL"]||[str isEqualToString:@"(null)"]||str==nil || [str isEqualToString:@"<null>"]||[str isEqualToString:@"Json Error"]||[str isEqualToString:@"0"]){
        return YES;
    }
    return NO;
}


#pragma mark - upload image


-(void)uploadfunction
{
    if (![[[delegate.UserDetailArray objectAtIndex:0]objectForKey:@"user_img"]isKindOfClass:[UIImage class]])
    {

        
        if ([[[[delegate.UserDetailArray objectAtIndex:0]objectForKey:@"user_img"]componentsSeparatedByString:@"/"]count]>1)
        {
            [self Editprofile:apiusername api_password:apipassword user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] fb_email:@"" fb_firstname:@"" fb_lastname:@"" fb_phone:@"" fb_profileurl:@"" full_name:@"" user_img:@"" facebook_id:@"" mobile_no:[[delegate.UserDetailArray objectAtIndex:0]objectForKey:@"mobile_no"] showMobile:@""];
            
        }else{
            [self Editprofile:apiusername api_password:apipassword user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] fb_email:@"" fb_firstname:@"" fb_lastname:@"" fb_phone:@"" fb_profileurl:@"" full_name:@"" user_img:@"" facebook_id:@"" mobile_no:[[delegate.UserDetailArray objectAtIndex:0]objectForKey:@"mobile_no"] showMobile:@""];

        }
        

    }else{
//        [self performSelectorInBackground:@selector(encodePhotoInBackground:) withObject:[self scaleAndRotateImage:[[delegate.userDetailTempArray objectAtIndex:0]objectForKey:@"user_img"]]];
    }
}



-(void)Editprofile:(NSString *)api_username api_password:(NSString *)api_password user_id:(NSString *)user_id fb_email:(NSString *)fb_email fb_firstname:(NSString *)fb_firstname fb_lastname:(NSString *)fb_lastname fb_phone:(NSString *)fb_phone fb_profileurl:(NSString *)fb_profileurl full_name:(NSString *)full_name user_img:(NSString *)user_img facebook_id:(NSString *)facebook_id mobile_no:(NSString *)mobile_no showMobile:(NSString *)showMobile{
    
    if (allowCallsflag)
    {
    showMobile = @"true";
    }
    else
    {
    showMobile = @"false";
    }
    
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@Editprofile",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate;
    
    if ([self isEmpty:fb_firstname]) {
         userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&full_name=%@&user_img=%@&facebook_id=%@&mobile_no=%@&show_mobile_no=%@&country_name=%@&city_name=%@&state_name=%@",restAuth,user_id,full_name,user_img,facebook_id,mobile_no,showMobile,[[NSUserDefaults standardUserDefaults]valueForKey:@"profile_country"],[[NSUserDefaults standardUserDefaults]valueForKey:@"profile_city"],[[NSUserDefaults standardUserDefaults]valueForKey:@"profile_state"]];
    }else{
            userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&fb_email=%@&fb_firstname=%@&fb_lastname=%@&fb_phone=%@&fb_profileurl=%@&full_name=%@&user_img=%@&facebook_id=%@&mobile_no=%@&show_mobile_no=%@&country_name=%@&city_name=%@&state_name=%@",restAuth,user_id,fb_email,fb_firstname,fb_lastname,fb_phone,fb_profileurl,full_name,user_img,facebook_id,mobile_no,showMobile,[[NSUserDefaults standardUserDefaults]valueForKey:@"profile_country"],[[NSUserDefaults standardUserDefaults]valueForKey:@"profile_city"],[[NSUserDefaults standardUserDefaults]valueForKey:@"profile_state"]];
    }
    
    NSLog(@"params %@",userUpdate);
        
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
                NSLog(@"response %@",responseDictionary);

                if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                {
                    dispatch_async(dispatch_get_main_queue(), ^{
                            [delegate.UserDetailArray removeAllObjects];
                            [delegate.UserDetailArray addObjectsFromArray:[delegate.defensiveClassObj profileParsing:[responseDictionary objectForKey:@"result"]]];
                        
                            
                            if (allowCallsflag)
                            {
                                [[delegate.UserDetailArray objectAtIndex:0] setObject:@"true" forKey:@"show_mobile_no"];
                                delegate.callTag = YES;
                            }
                            else
                            {
                                [[delegate.UserDetailArray objectAtIndex:0] setObject:@"false" forKey:@"show_mobile_no"];
                                delegate.callTag = NO;
                            }
                        
//                            if([[[delegate.userDetailTempArray objectAtIndex:0] objectForKey:@"show_mobile_no"]isEqualToString:@"true"]){
//                                delegate.callTag = YES;
//                            }
//                            else{
//                                delegate.callTag = NO;
//                            }
                                [delegate.UserDetailArray removeAllObjects];
                                [delegate.UserDetailArray addObjectsFromArray:[delegate.defensiveClassObj profileParsing:[responseDictionary objectForKey:@"result"]]];
                                
                                UIAlertController * alert = [UIAlertController
                                                             alertControllerWithTitle:[delegate.languageDict objectForKey:@"success"]
                                                             message:[delegate.languageDict objectForKey:@"Successfully Changed"]
                                                             preferredStyle:UIAlertControllerStyleAlert];
                                UIAlertAction* yesButton = [UIAlertAction
                                                            actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                            style:UIAlertActionStyleDefault
                                                            handler:^(UIAlertAction * action) {
                                                                [self.navigationController popViewControllerAnimated:NO];
                                                            }];
                                [alert addAction:yesButton];
                                [self presentViewController:alert animated:YES completion:nil];
                                
                             
                        [sideMenuTable reloadData];
                        [self getProfileInfo];
                    });
                    
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                }
            }
        }];
        [dataTask resume];

}




















#pragma mark - TableViewDatasource

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 1;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    if (indexPath.row==0)
    {
        return 80;
    }
    else if (indexPath.row==[sideMenuArray count]-1)
    {
        return 55;
    }
    else
    {
        return 55;

    }
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    if ([userDetailArray count]!=0)
    {
        return [sideMenuArray count];

    }
    return 0;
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
    
    
    UIView * contentview = [[[UIView alloc]init]autorelease];
    [contentview setBackgroundColor:whitecolor];
    
    UIImageView * arrowImage = [[[UIImageView alloc]init]autorelease];
    [arrowImage setImage:[UIImage imageNamed:@"InArrowImg.png"]];
    [arrowImage setContentMode:UIViewContentModeScaleAspectFit];
    [contentview addSubview:arrowImage];
    if([delegate.languageSelected isEqualToString:@"Arabic"]){
        
        [arrowImage setImage:[UIImage imageNamed:@"InArrowImg.png"]];
    }

    

    
    if (indexPath.row==0)
    {
        [contentview setFrame:CGRectMake(0,5,delegate.windowWidth,70)];
        UIImageView * userImageview = [[[UIImageView alloc]init]autorelease];
        [userImageview setFrame:CGRectMake(10,8,50,50)];
        [userImageview sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[NSUserDefaults standardUserDefaults]objectForKey:@"photo"]]]placeholderImage:[UIImage imageNamed:@"profilelogo.png"]];
        [userImageview setContentMode:UIViewContentModeScaleAspectFill];
        userImageview.layer.cornerRadius = 25;
        userImageview.layer.masksToBounds=YES;
        [userImageview setBackgroundColor:whitecolor];
        [contentview addSubview:userImageview];
        [arrowImage setFrame:CGRectMake(delegate.windowWidth-30,25,20,20)];

        UILabel * usernameLable = [[[UILabel alloc]init]autorelease];
        [usernameLable setText:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"]];
        [usernameLable setFont:[UIFont fontWithName:appFontBold size:20]];
        [usernameLable setTextAlignment:NSTextAlignmentLeft];
        [usernameLable setNumberOfLines:1];
        [usernameLable setTextColor:headercolor];
        [usernameLable setFrame:CGRectMake(70,7,delegate.windowWidth-110,30)];
        [usernameLable setBackgroundColor:clearcolor];
        [contentview addSubview:usernameLable];

        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [userImageview setFrame:CGRectMake(delegate.windowWidth-60,10,50,50)];
            [usernameLable setFrame:CGRectMake(10,10,delegate.windowWidth-80,30)];
            [usernameLable setTextAlignment:NSTextAlignmentRight];
            [arrowImage setFrame:CGRectMake(10,25,20,20)];
        }
        
        if (!delegate.buynowModuleFlag)
        {
            UILabel * heloTextLabel = [[[UILabel alloc]init]autorelease];
            [heloTextLabel setText:[delegate.languageDict objectForKey:@"View and Edit Profile"]];
            [heloTextLabel setFont:[UIFont fontWithName:appFontRegular size:18]];
            [heloTextLabel setTextAlignment:NSTextAlignmentLeft];
            [heloTextLabel setNumberOfLines:1];
            [heloTextLabel setTextColor:JoysaleColor];
            [heloTextLabel setFrame:CGRectMake(70,40,delegate.windowWidth-110,20)];
            [heloTextLabel setBackgroundColor:clearcolor];
            [contentview addSubview:heloTextLabel];
            if([delegate.languageSelected isEqualToString:@"Arabic"]){
                [heloTextLabel setFrame:CGRectMake(10,40,delegate.windowWidth-110,20)];
                [heloTextLabel setTextAlignment:NSTextAlignmentRight];
            }
        }
        else
        {
            TPFloatRatingView * ratingView = [[TPFloatRatingView alloc]init];
            ratingView.delegate = self;
            ratingView.emptySelectedImage = [[UIImage imageNamed:@"StarEmpty"] ez_tintedImageWithColor:graycolor];
            ratingView.fullSelectedImage = [[UIImage imageNamed:@"StarFull"] ez_tintedImageWithColor:Starcolor];
            ratingView.contentMode = UIViewContentModeScaleAspectFill;
            ratingView.maxRating = 5;
            ratingView.minRating = 0;
            ratingView.rating = [[[NSUserDefaults standardUserDefaults]objectForKey:@"rating"]floatValue];
            ratingView.editable = NO;
            ratingView.halfRatings = YES;
            ratingView.floatRatings = YES;
            [ratingView setFrame:CGRectMake(70,37,110,20)];
            
            UILabel * ratingCount = [[[UILabel alloc]init]autorelease];
            if ([[[NSUserDefaults standardUserDefaults]objectForKey:@"rating_user_count"] isEqualToString:@""] || [[[NSUserDefaults standardUserDefaults]objectForKey:@"rating_user_count"] isEqualToString:@"0.0"]){
                [ratingCount setText:[NSString stringWithFormat:@"(0)"]];
            }else{
                [ratingCount setText:[NSString stringWithFormat:@"(%@)",[[NSUserDefaults standardUserDefaults]objectForKey:@"rating_user_count"]]];
            }
            [ratingCount setFont:[UIFont fontWithName:appFontRegular size:16]];
            [ratingCount setTextAlignment:NSTextAlignmentLeft];
            [ratingCount setNumberOfLines:1];
            [ratingCount setTextColor:headercolor];
            [ratingCount setFrame:CGRectMake(185,37,50,20)];
            [ratingCount setBackgroundColor:clearcolor];

            [contentview addSubview:ratingView];
            [contentview addSubview:ratingCount];
            if([delegate.languageSelected isEqualToString:@"Arabic"]){
                [ratingView setFrame:CGRectMake(delegate.windowWidth-70-110,40,110,20)];
                [ratingCount setFrame:CGRectMake(ratingView.frame.origin.x-55,40,50,20)];
                [ratingCount setTextAlignment:NSTextAlignmentRight];
            }
        }
        

        
        //  need to check buynow flag



    }
    else
    {

        UILabel * textLabel = [[[UILabel alloc]init]autorelease];
        [textLabel setText:[sideMenuArray objectAtIndex:indexPath.row]];
        [textLabel setFont:[UIFont fontWithName:appFontRegular size:17]];
        [textLabel setTextAlignment:NSTextAlignmentLeft];
        [textLabel setNumberOfLines:1];
        [textLabel setTextColor:headercolor];
        [textLabel setFrame:CGRectMake(10,10,delegate.windowWidth-50,30)];
        [textLabel setBackgroundColor:clearcolor];
        [contentview addSubview:textLabel];
        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [textLabel setFrame:CGRectMake(40,10,delegate.windowWidth-50,30)];
            [textLabel setTextAlignment:NSTextAlignmentRight];
        }
        int indexed = 6;
        if(delegate.exchangeModuleFlag){
            indexed = 8;
        }

        if (indexPath.row==[sideMenuArray count]-indexed) {
            [contentview setFrame:CGRectMake(0,0,delegate.windowWidth,50)];
           UISwitch * switchObj = [UISwitch new];
          [switchObj addTarget: self action: @selector(allowCallSwitch:) forControlEvents: UIControlEventValueChanged];
          [switchObj setOnTintColor:switchColor];
          [arrowImage setHidden:YES];
          [switchObj setFrame:CGRectMake(delegate.windowWidth-68,10,40,25)];
          [contentview addSubview:switchObj];
            
            
            if([self isEmpty:[[delegate.UserDetailArray objectAtIndex:0]objectForKey:@"mobile_no"]]){
                [switchObj setOn:NO];
                allowCallsflag = NO;
            }else{
                if ([[[[delegate.UserDetailArray objectAtIndex:0] objectForKey:@"show_mobile_no"] uppercaseString] isEqualToString:@"TRUE"]){
                    [switchObj setOn:YES];
                    allowCallsflag = YES;
                    delegate.numberTag = YES;
                }else{
                    [switchObj setOn:NO];
                    allowCallsflag = NO;
                    delegate.numberTag = NO;
                }
            }
            if([delegate.languageSelected isEqualToString:@"Arabic"]){

//                [nameLable setTextAlignment:NSTextAlignmentRight];
//                [allowCalls setTextAlignment:NSTextAlignmentRight];
                [switchObj setFrame:CGRectMake(10, 20, 40, 25)];
            }
        }
     
        
        if (indexPath.row==[sideMenuArray count]-2)
        {
            [contentview setFrame:CGRectMake(0,0,delegate.windowWidth,50)];
            [arrowImage setFrame:CGRectMake(delegate.windowWidth-30,15,20,20)];
            [arrowImage setImage:[UIImage imageNamed:@"logout.png"]];
            if([delegate.languageSelected isEqualToString:@"Arabic"]){
                [arrowImage setFrame:CGRectMake(10,15,20,20)];
            }
        }
        else if (indexPath.row == [sideMenuArray count]-1){
            [contentview setFrame:CGRectMake(0,0,delegate.windowWidth,50)];
            [arrowImage setFrame:CGRectMake(delegate.windowWidth-30,15,20,20)];
            [arrowImage setImage:[UIImage imageNamed:@"account_deletion.png"]];
            if([delegate.languageSelected isEqualToString:@"Arabic"]){
                [arrowImage setFrame:CGRectMake(10,15,20,20)];
            }
           
        }
        else
        {
            [contentview setFrame:CGRectMake(0,0,delegate.windowWidth,50)];
            [arrowImage setFrame:CGRectMake(delegate.windowWidth-30,15,20,20)];
            
            if([delegate.languageSelected isEqualToString:@"Arabic"]){
                [arrowImage setFrame:CGRectMake(10,15,20,20)];
            }
            
            int countIndex ;
            if (delegate.addbannerModuleFlag){
                countIndex = 2;
            }else{
                countIndex = 1;
            }
            
            if (indexPath.row==countIndex)
            {
                //countDetailDict
                NSString *notificationCount = [NSString stringWithFormat:@"%@",[[delegate.countDetailDict objectForKey:@"result"]objectForKey:@"notificationCount"]];
                if ([notificationCount isEqualToString:@"0"])
                {
//                    labelProfile.backgroundColor = [UIColor clearColor];
//                    labelProfile.text =@"";
                }
                else
                {
                    UILabel * countLabel = [UILabel new];
                    [countLabel setText:@""];
                    [countLabel setFrame:CGRectMake(delegate.windowWidth-80,10,50,30)];
                    [countLabel.layer setCornerRadius:15];
                    [countLabel.layer setMasksToBounds:YES];

                    [countLabel setTextAlignment:NSTextAlignmentCenter];
                    [countLabel setTextColor:whitecolor];
                    countLabel.backgroundColor = AppThemeColor;
                    countLabel.text = notificationCount;
                    [countLabel setFont:[UIFont fontWithName:appFontBold size:12]];
                    [contentview addSubview:countLabel];
                    if([delegate.languageSelected isEqualToString:@"Arabic"]){
                        [arrowImage setFrame:CGRectMake(10,15,20,20)];
                        [countLabel setFrame:CGRectMake(40,10,50,30)];
                        [arrowImage setImage:[UIImage imageNamed:@"InArrowImg.png"]];
                    }
                }

            }

        }
        if (delegate.addbannerModuleFlag){

            if (indexPath.row==1) {
                [textLabel setTextColor:headercolor];
                UIImage *arrow = [[UIImage imageNamed:@"ad_annocement.png" ]imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
                [arrowImage setImage:arrow];
                [arrowImage setTintColor:AppThemeColor];
                //[arrowImage setImage:[UIImage imageNamed:@"ad_annocement.png"]];
                [arrowImage setContentMode:UIViewContentModeScaleAspectFit];
                [arrowImage setFrame:CGRectMake(delegate.windowWidth-35,15,20,20)];
                if([delegate.languageSelected isEqualToString:@"Arabic"]){
                    [arrowImage setFrame:CGRectMake(10,15,20,20)];
                }
            }
    }
    }
    [cell.contentView addSubview:contentview];
    [cell setBackgroundColor:[UIColor clearColor]];
    [cell.contentView setBackgroundColor:[UIColor clearColor]];
    [cell setBackgroundColor:[UIColor clearColor]];
    [cell.contentView setBackgroundColor:[UIColor clearColor]];
    
    return cell;
}


#pragma mark - Loading Progresswheel Initialize

-(void) loadingIndicator
{
    _multiColorLoader=[[BLMultiColorLoader alloc]init];
    _multiColorLoader.lineWidth = 4.0;
    _multiColorLoader.colorArray = [NSArray arrayWithObjects:JoysaleColor, nil];
    [_multiColorLoader setFrame:CGRectMake((delegate.windowWidth/2)-15, (delegate.windowHeight-150)/2, 30, 30)];
    [_multiColorLoader startAnimation];
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
    [self.view addSubview:_multiColorLoader];
}
-(void) startLoadig{
    [_multiColorLoader setHidden:NO];
    [_multiColorLoader startAnimation];
}
-(void) stopLoading
{
    
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
  
}
#pragma mark  TableViewDelegate

//Redirect to message Detail page

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    [sideMenuTable setUserInteractionEnabled:NO];
    
    if(indexPath.row==0)
    {
        NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
        if ([defaultuser objectForKey:@"USERID"]!=NULL)
        {
            [delegate.userIDArray removeAllObjects];
            [delegate.userIDArray addObject:[defaultuser objectForKey:@"USERID"]];
            ProfileDetailPage * newProfilePageObj = [[ProfileDetailPage alloc]initWithNibName:@"ProfileDetailPage" bundle:nil];
            [newProfilePageObj loadingUserDetails:[defaultuser objectForKey:@"USERID"]];
            [newProfilePageObj pageFrom:@"side"];
        [self.navigationController pushViewController:newProfilePageObj animated:NO];
        [newProfilePageObj release];
        }
    }
    else if(indexPath.row==[sideMenuArray count]-2)//Logout
    {
        [self SignOutDesigns];
    }
    else if (indexPath.row ==[ sideMenuArray count]-1){
      
            UIAlertController * alert = [UIAlertController
                                         alertControllerWithTitle:nil
                                         message:[delegate.languageDict objectForKey:@"Delete alert"]
                                         preferredStyle:UIAlertControllerStyleAlert];
            UIAlertAction* yesButton = [UIAlertAction
                                        actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                        style:UIAlertActionStyleDefault
                                        handler:^(UIAlertAction * action){
              //  [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
//                [self accountdeletion];
                [self DeleteAccount];
                NSLog(@"deleted successfully");
            }];
            UIAlertAction* noButton = [UIAlertAction
                                       actionWithTitle:[delegate.languageDict objectForKey:@"cancel"]
                                       style:UIAlertActionStyleDefault
                                       handler:^(UIAlertAction * action) {
                [sideMenuTable setUserInteractionEnabled:YES];
                                       }];
            
            [alert addAction:yesButton];
            [alert addAction:noButton];
            [self presentViewController:alert animated:YES completion:nil];
       
        
        NSLog(@"Delete account");
        
    }
    else if ([[sideMenuArray objectAtIndex:indexPath.row]isEqualToString:[delegate.languageDict objectForKey:@"notifications"]])
    {
        NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
        if ([defaultuser objectForKey:@"USERID"]!=NULL)
        {
            NotificationPage * NotificationPageObj = [[NotificationPage alloc]initWithNibName:@"NotificationPage" bundle:nil];
            [self.navigationController pushViewController:NotificationPageObj animated:YES];
            [NotificationPageObj release];
        }
    }
    else if ([[sideMenuArray objectAtIndex:indexPath.row]isEqualToString:[delegate.languageDict objectForKey:@"Wishlist"]])
    {
        NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
        if ([defaultuser objectForKey:@"USERID"]!=NULL)
        {
            
            
//            ProfileDetailPage * NotificationPageObj = [[ProfileDetailPage alloc]initWithNibName:@"ProfileDetailPage" bundle:nil];
//            [NotificationPageObj pageFrom:@"menu"];
//            [self.navigationController pushViewController:NotificationPageObj animated:NO];
//            [NotificationPageObj release];

//            LikeProducts * NotificationPageObj = [[LikeProducts alloc]initWithNibName:@"LikeProducts" bundle:nil];
//            [NotificationPageObj pageFrom:@"menu"];
//            [self.navigationController pushViewController:NotificationPageObj animated:YES];
//            [NotificationPageObj release];
            
            NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
            if ([defaultuser objectForKey:@"USERID"]!=NULL)
            {
                [delegate.userIDArray removeAllObjects];
                [delegate.userIDArray addObject:[defaultuser objectForKey:@"USERID"]];
                ProfileDetailPage * newProfilePageObj = [[ProfileDetailPage alloc]initWithNibName:@"ProfileDetailPage" bundle:nil];
                [newProfilePageObj loadingUserDetails:[defaultuser objectForKey:@"USERID"]];
                [newProfilePageObj pageFrom:@"side1"];
                [self.navigationController pushViewController:newProfilePageObj animated:NO];
                [newProfilePageObj release];
            }
            
        }
    }
    else if ([[sideMenuArray objectAtIndex:indexPath.row]isEqualToString:[delegate.languageDict objectForKey:@"myordersale"]])
    {
        NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
        if ([defaultuser objectForKey:@"USERID"]!=NULL)
        {
            OrderScrollPage * OrderScrollPageObj = [[OrderScrollPage alloc]init];
            [self.navigationController pushViewController:OrderScrollPageObj animated:YES];
            [OrderScrollPageObj release];
        }
    }
    else if ([[sideMenuArray objectAtIndex:indexPath.row]isEqualToString:[delegate.languageDict objectForKey:@"my_promotions"]])
    {
        NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
        if ([defaultuser objectForKey:@"USERID"]!=NULL)
        {
            MyPromotion * promotePageObj = [[MyPromotion alloc]init];
            [self.navigationController pushViewController:promotePageObj animated:YES];
            [promotePageObj release];
        }
    }
    else if ([[sideMenuArray objectAtIndex:indexPath.row]isEqualToString:[delegate.languageDict objectForKey:@"myexchange"]])
    {
        NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
        if ([defaultuser objectForKey:@"USERID"]!=NULL)
        {
            if(delegate.interstitialAdFlag){
            AdTapped = @"Exchange";
            [self loadAdMobIntersBanner];
            }else{
            ExchangePage * ExchangePageObj = [[ExchangePage alloc]initWithNibName:@"ExchangePage" bundle:nil];
            [self.navigationController pushViewController:ExchangePageObj animated:YES];
            [ExchangePageObj release];
            }
        }
    }
    else if ([[sideMenuArray objectAtIndex:indexPath.row]isEqualToString:[delegate.languageDict objectForKey:@"myexchange"]])
    {
        NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
        if ([defaultuser objectForKey:@"USERID"]!=NULL)
        {
            ExchangePage * ExchangePageObj = [[ExchangePage alloc]initWithNibName:@"ExchangePage" bundle:nil];
            [self.navigationController pushViewController:ExchangePageObj animated:YES];
            [ExchangePageObj release];
        }
    }

    else if ([[sideMenuArray objectAtIndex:indexPath.row]isEqualToString:[delegate.languageDict objectForKey:@"Invite friends"]])
    {
        NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
        if ([defaultuser objectForKey:@"USERID"]!=NULL)
        {
            [self inviteBtnPopup];
            [self ShowMorePopup];
        }

    }else if ([[sideMenuArray objectAtIndex:indexPath.row]isEqualToString:[delegate.languageDict objectForKey:@"advertise"]])
    {
        NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
        if ([defaultuser objectForKey:@"USERID"]!=NULL)
        {
            AdvertisePage * adObj = [[AdvertisePage alloc]init];
            [self.navigationController pushViewController:adObj animated:YES];
            [adObj release];
        }
        
    }
    else if ([[sideMenuArray objectAtIndex:indexPath.row]isEqualToString:[delegate.languageDict objectForKey:@"addressbook"]])
    {
        NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
        if ([defaultuser objectForKey:@"USERID"]!=NULL)
        {
            ShowAddress * ShowAddressObj = [[ShowAddress alloc]initWithNibName:@"ShowAddress" bundle:nil];
            [self.navigationController pushViewController:ShowAddressObj animated:YES];
            [ShowAddressObj release];
        }
        
    }

    
    else if ([[sideMenuArray objectAtIndex:indexPath.row]isEqualToString:[delegate.languageDict objectForKey:@"help"]])
    {
        NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
        if ([defaultuser objectForKey:@"USERID"]!=NULL)
        {
            HelpPage * HelpPageObj = [[HelpPage alloc]initWithNibName:@"HelpPage" bundle:nil];
            [self.navigationController pushViewController:HelpPageObj animated:YES];
            [HelpPageObj release];
        }

    }
    else if ([[sideMenuArray objectAtIndex:indexPath.row]isEqualToString:[delegate.languageDict objectForKey:@"BillingAndInvoice"]])
    {
        NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
        if ([defaultuser objectForKey:@"USERID"]!=NULL)
        {
            if(delegate.interstitialAdFlag){
            AdTapped = @"Billing";
            [self loadAdMobIntersBanner];
            }else{
                BillingandInvoice * BillingandInvoiceObj = [[BillingandInvoice alloc]initWithNibName:@"BillingandInvoice" bundle:nil];
                [self.navigationController pushViewController:BillingandInvoiceObj animated:YES];
                [BillingandInvoiceObj release];
            }
        }

    }
    else if ([[sideMenuArray objectAtIndex:indexPath.row]isEqualToString:[delegate.languageDict objectForKey:@"my_subscription"]])
    {
        NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
        if ([defaultuser objectForKey:@"USERID"]!=NULL)
        {
            currentplan * cp = [[currentplan alloc]initWithNibName:@"currentplan" bundle:nil];
            [self.navigationController pushViewController:cp animated:YES];
            [cp release];
        }

    }

    
}

- (void)loadAdMobIntersBanner
{
    //    admob1 = [[NSUserDefaults standardUserDefaults] objectForKey:@"interstitial_key"];
//    NSString *admob1 = @"ca-app-pub-3940256099942544/1033173712";
//    _interstitia = [[GADInterstitial alloc] initWithAdUnitID:admob1];
//    _interstitia.delegate = self;
//    GADRequest *request = [GADRequest request];
//    [_interstitia loadRequest:request];
//    GADRequest *request = [GADRequest request];
//     [GADInterstitialAd loadWithAdUnitID:@"ca-app-pub-3940256099942544/4411468910"
//                                 request:request
//                       completionHandler:^(GADInterstitialAd *ad, NSError *error) {
//       if (error) {
//         NSLog(@"Failed to load interstitial ad with error: %@", [error localizedDescription]);
//         return;
//       }
//       self.interstitial = ad;
//     }];//@"ca-app-pub-3940256099942544/4411468910"
    GADRequest *request = [GADRequest request];
    [GADInterstitialAd loadWithAdUnitID:[delegate.adminDict objectForKey:@"google_interstitial_ads"]
                                request:request
                      completionHandler:^(GADInterstitialAd *ad, NSError *error) {
      if (error) {
        NSLog(@"Failed to load interstitial ad with error: %@", [error localizedDescription]);
        return;
      }
      self.interstitial = ad;
      self.interstitial.fullScreenContentDelegate = self;
        [_interstitial presentFromRootViewController:self];

    }];

}
- (void)interstitialDidReceiveAd:(GADInterstitialAd *)ad
{
    [_interstitial presentFromRootViewController:self];
}
- (void)interstitialDidDismissScreen:(GADInterstitialAd *)interstitial {
    NSLog(@"interstitialWillDismissScreen");
}
/// Tells the delegate that the ad failed to present full screen content.
- (void)ad:(nonnull id<GADFullScreenPresentingAd>)ad
didFailToPresentFullScreenContentWithError:(nonnull NSError *)error {
    NSLog(@"Ad did fail to present full screen content.");
}

/// Tells the delegate that the ad presented full screen content.
- (void)adDidPresentFullScreenContent:(nonnull id<GADFullScreenPresentingAd>)ad {
    NSLog(@"Ad did present full screen content.");
}

/// Tells the delegate that the ad dismissed full screen content.
- (void)adDidDismissFullScreenContent:(nonnull id<GADFullScreenPresentingAd>)ad {
    //ad dismissed
    
   NSLog(@"Ad did dismiss full screen content.");
    if([AdTapped isEqualToString:@"Exchange"]){
                    ExchangePage * ExchangePageObj = [[ExchangePage alloc]initWithNibName:@"ExchangePage" bundle:nil];
                    [self.navigationController pushViewController:ExchangePageObj animated:YES];
                    [ExchangePageObj release];
    }else{
        BillingandInvoice * BillingandInvoiceObj = [[BillingandInvoice alloc]initWithNibName:@"BillingandInvoice" bundle:nil];
        [self.navigationController pushViewController:BillingandInvoiceObj animated:YES];
        [BillingandInvoiceObj release];
    }
    AdTapped = @"";

}
#pragma mark signout
-(void)SignOutDesigns
{
    [self.view endEditing:YES];
    
    UIAlertController * alert = [UIAlertController
                                 alertControllerWithTitle:nil
                                 message:[delegate.languageDict objectForKey:@"reallySignOut"]
                                 preferredStyle:UIAlertControllerStyleAlert];
    UIAlertAction* yesButton = [UIAlertAction
                                actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                style:UIAlertActionStyleDefault
                                handler:^(UIAlertAction * action) {
                                    NSUserDefaults*defaultuser=[NSUserDefaults standardUserDefaults];
                                    [defaultuser removeObjectForKey:@"USERID"];
                                    [defaultuser removeObjectForKey:@"user_name"];
                                    [defaultuser removeObjectForKey:@"photo"];
                                    [defaultuser removeObjectForKey:@"full_name"];
                                    [defaultuser synchronize ];
                                    [self deleteDeviceForDeviceToken];
                                    delegate.tabID = 0;
                                    delegate.tabViewControllerObj = [[TabViewController alloc]initWithNibName:@"TabViewController" bundle:nil];
                                    delegate.navi = [[AHKNavigationController alloc]initWithRootViewController:delegate.tabViewControllerObj];
                                    [delegate.navi setNavigationBarHidden:YES];
                                    delegate.window.rootViewController = delegate.navi;
                                    [delegate.userIDArray removeAllObjects];
                                    
                                    NSLog(@"%@", [[NSUserDefaults standardUserDefaults] dictionaryRepresentation]);
                                    
                                    [delegate.userIDArray removeAllObjects];
                                    
                                    welcomeScreen *firstpageObj=[[welcomeScreen alloc]initWithNibName:@"welcomeScreen" bundle:nil];
                                    [firstpageObj setModalPresentationStyle:UIModalPresentationOverFullScreen];
                                    
                                    [self.view.window.rootViewController presentViewController:firstpageObj animated:YES completion:nil];

                                }];
    
    UIAlertAction* noButton = [UIAlertAction
                               actionWithTitle:[delegate.languageDict objectForKey:@"cancel"]
                               style:UIAlertActionStyleDefault
                               handler:^(UIAlertAction * action) {
        NSLog(@"BASE URL123r");
        [sideMenuTable setUserInteractionEnabled:YES];
        
                                   //Handle no, thanks button
                               }];
    
    [alert addAction:yesButton];
    [alert addAction:noButton];
    [self presentViewController:alert animated:YES completion:nil];

    
}


#pragma mark DeleteAccount
    
-(void)DeleteAccount
{
//    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
//    NSString *urlString = [NSString stringWithFormat:@"%@profile",restSiteURL];
//    NSURL *url = [NSURL URLWithString:urlString];
//    NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&user_name=",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]];
//
//    //create the Method "GET" or "POST"
//    [urlRequest setHTTPMethod:@"POST"];
//    [urlRequest setURL:url];
//    //Convert the String to Data
//    NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
//
//    //Apply the data to the body
//    [urlRequest setHTTPBody:data1];
//
//    NSURLSession *session = [NSURLSession sharedSession];
//    NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
//        if(data!=nil){
//
//        NSError *parseError = nil;
//        NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
    
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@deleteaccount",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&user_name=",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]];
    
    //create the Method "GET" or "POST"
    [urlRequest setHTTPMethod:@"POST"];
    [urlRequest setURL:url];
    
    NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
    
    //Apply the data to the body
    [urlRequest setHTTPBody:data1];
    
    NSLog(@"BASE URL :%@",urlRequest);
    NSLog(@"Params :%@" ,userUpdate);
    NSURLSession *session = [NSURLSession sharedSession];
    NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
      NSError *parseError = nil;
       NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
        
        NSLog(@"responseDictionary :%@" ,responseDictionary);
        if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
      {
          NSLog(@"donedeleted");
          dispatch_async(dispatch_get_main_queue(), ^{
              UIAlertController * alert = [UIAlertController
                                           alertControllerWithTitle:nil
                                           message:[delegate.languageDict objectForKey:@"deleted_success"]
                                           preferredStyle:UIAlertControllerStyleAlert];
              UIAlertAction* yesButton = [UIAlertAction
                                          actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                          style:UIAlertActionStyleDefault
                                          handler:^(UIAlertAction * action){
                  NSLog(@"Yes");
                  NSUserDefaults*defaultuser=[NSUserDefaults standardUserDefaults];
                  [defaultuser removeObjectForKey:@"USERID"];
                  [defaultuser removeObjectForKey:@"user_name"];
                  [defaultuser removeObjectForKey:@"photo"];
                  [defaultuser removeObjectForKey:@"full_name"];
                  [defaultuser synchronize ];
                  [self deleteDeviceForDeviceToken];
              [delegate.tabViewControllerObj.tabBarController selectTab:0];
                  [delegate.userIDArray removeAllObjects];
                
              }];
              [alert addAction:yesButton];
              [self presentViewController:alert animated:YES completion:nil];
          });

    }
        else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"false"]){
            dispatch_async(dispatch_get_main_queue(), ^{
                UIAlertController * alert = [UIAlertController
                                             alertControllerWithTitle:nil
                                             message:[responseDictionary objectForKey:@"message"]
                                             preferredStyle:UIAlertControllerStyleAlert];
                UIAlertAction* yesButton = [UIAlertAction
                                            actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                            style:UIAlertActionStyleDefault
                                            handler:^(UIAlertAction * action){
                    NSLog(@"Yes");
                }];
                [alert addAction:yesButton];
                [self presentViewController:alert animated:YES completion:nil];
            });
        }
        else {
            //([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]);
          //  [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
            [HSUtility adminDisable];
        }
    }];
    [dataTask resume];

//    [self.view endEditing:YES];
//
//    UIAlertController * alert = [UIAlertController
//                                 alertControllerWithTitle:nil
//                                 message:[delegate.languageDict objectForKey:@"Delete alert"]
//                                 preferredStyle:UIAlertControllerStyleAlert];
//    UIAlertAction* yesButton = [UIAlertAction
//                                actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
//                                style:UIAlertActionStyleDefault
//                                handler:^(UIAlertAction * action) {
//                                    NSUserDefaults*defaultuser=[NSUserDefaults standardUserDefaults];
//                                    [defaultuser removeObjectForKey:@"USERID"];
//                                    [defaultuser removeObjectForKey:@"user_name"];
//                                    [defaultuser removeObjectForKey:@"photo"];
//                                    [defaultuser removeObjectForKey:@"full_name"];
//                                    [defaultuser synchronize ];
//                                    [self deleteDeviceForDeviceToken];
//                                    delegate.tabID = 0;
//                                    delegate.tabViewControllerObj = [[TabViewController alloc]initWithNibName:@"TabViewController" bundle:nil];
//                                    delegate.navi = [[AHKNavigationController alloc]initWithRootViewController:delegate.tabViewControllerObj];
//                                    [delegate.navi setNavigationBarHidden:YES];
//                                    delegate.window.rootViewController = delegate.navi;
//                                    [delegate.userIDArray removeAllObjects];
//
//                                    NSLog(@"%@", [[NSUserDefaults standardUserDefaults] dictionaryRepresentation]);
//
//                                    [delegate.userIDArray removeAllObjects];
//
//                                    welcomeScreen *firstpageObj=[[welcomeScreen alloc]initWithNibName:@"welcomeScreen" bundle:nil];
//                                    [firstpageObj setModalPresentationStyle:UIModalPresentationOverFullScreen];
//
//                                    [self.view.window.rootViewController presentViewController:firstpageObj animated:YES completion:nil];
//
//                                }];
//
//    UIAlertAction* noButton = [UIAlertAction
//                               actionWithTitle:[delegate.languageDict objectForKey:@"cancel"]
//                               style:UIAlertActionStyleDefault
//                               handler:^(UIAlertAction * action) {
//                                   //Handle no, thanks button
//                               }];
//
//    [alert addAction:yesButton];
//    [alert addAction:noButton];
//    [self presentViewController:alert animated:YES completion:nil];
    
    
}




//

-(void) getProfileInfo
{
    //[self performSelectorOnMainThread:@selector(startLoading) withObject:nil waitUntilDone:YES];

    if ([[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]!=NULL)
    {
            NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
            NSString *urlString = [NSString stringWithFormat:@"%@profile",restSiteURL];
            NSURL *url = [NSURL URLWithString:urlString];
            NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&user_name=",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]];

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
                            [delegate.UserDetailArray removeAllObjects];
                            [delegate.UserDetailArray addObjectsFromArray:[delegate.defensiveClassObj profileParsing:[responseDictionary objectForKey:@"result"]]];
                            [[NSUserDefaults standardUserDefaults]setObject:[[delegate.UserDetailArray objectAtIndex:0]objectForKey:@"full_name"] forKey:@"full_name"];
                            [[NSUserDefaults standardUserDefaults]setObject:[[delegate.UserDetailArray objectAtIndex:0]objectForKey:@"user_img"] forKey:@"photo"];
                            [self allocData];
                        [[NSUserDefaults standardUserDefaults]setObject:[responseDictionary valueForKeyPath:@"result.rating"] forKey:@"rating"];
                        [[NSUserDefaults standardUserDefaults]setObject:[responseDictionary valueForKeyPath:@"result.rating_user_count"] forKey:@"rating_user_count"];
                        
                        
                        [[NSUserDefaults standardUserDefaults] synchronize];
                        [sideMenuTable reloadData];


                    });
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                }
                }
                else
                {
                    [self getProfileInfo];
                }
                [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
            }];
            [dataTask resume];
        }
}

#pragma mark - Signout proxy
-(void) deleteDeviceForDeviceToken
{
    if ([delegate.devicetokenArray count]!=0)
    {
        if ([delegate.devicetokenArray count]!=0)
        {
            UIDevice *device = [UIDevice currentDevice];
            NSString  *currentDeviceId = [[device identifierForVendor]UUIDString];
            
                NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
                NSString *urlString = [NSString stringWithFormat:@"%@pushsignout",restSiteURL];
                NSURL *url = [NSURL URLWithString:urlString];
                NSString *userUpdate =[NSString stringWithFormat:@"%@&deviceId=%@",restAuth,currentDeviceId];
                
                //create the Method "GET" or "POST"
                [urlRequest setHTTPMethod:@"POST"];
                [urlRequest setURL:url];
                //Convert the String to Data
                NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
                
                //Apply the data to the body
                [urlRequest setHTTPBody:data1];
                
                NSURLSession *session = [NSURLSession sharedSession];
                NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
                    if (data!=nil)
                    {
                    NSError *parseError = nil;
                    NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                    if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                    {
                        dispatch_async(dispatch_get_main_queue(), ^{
                            
                        });
                        
                    }
                    }
                }];
                [dataTask resume];
            }
    }
}


#pragma mark - invite popup

-(void) inviteBtnPopup
{

    [moreViewPopup setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight)];
    [moreViewPopup setBackgroundColor:[UIColor colorWithRed:0/255.0f green:0/255.0f blue:0/255.0f alpha:0.2f]];
    
    self.popup = [KOPopupView popupView];
    [self.popup.handleView addSubview:moreViewPopup];
    moreViewPopup.center = CGPointMake(self.popup.handleView.frame.size.width/2.0,
                                       self.popup.handleView.frame.size.height/2.0);
    
    UIButton * closepopupBtn = [UIButton new];
    [closepopupBtn setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight)];
    [closepopupBtn addTarget:self action:@selector(closePopup) forControlEvents:UIControlEventTouchUpInside];
    [moreViewPopup addSubview:closepopupBtn];
    
    UIView * inviteview = [[[UIView alloc] init] autorelease];
    [inviteview setBackgroundColor:whitecolor];
    inviteview.layer.cornerRadius=15.0f;
    [moreViewPopup addSubview:inviteview];
    
    UIImageView *inviteImageview = [[[UIImageView alloc] init] autorelease];
//    [inviteImageview setBackgroundColor:AppThemeColor];
    [inviteImageview setImage:[UIImage imageNamed:@"fasak_new2.png"]];
    [inviteImageview setContentMode:UIViewContentModeScaleAspectFit];//UIViewContentModeScaleAspectFit
    inviteImageview.layer.cornerRadius=40.0f;
    [inviteImageview.layer setMasksToBounds:YES];
    
    [moreViewPopup addSubview:inviteImageview];
    
    UILabel * titlelable = [[[UILabel alloc]init]autorelease];
    
    [titlelable setText:[delegate.languageDict objectForKey:@"Invite friends"]];
//    [titlelable setText:@"Invite Friends"];

    
    [titlelable setTextColor:headercolor];
    [titlelable setFont:[UIFont fontWithName:appFontBold size:25]];
    [titlelable setTextAlignment:NSTextAlignmentCenter];
    [inviteview addSubview:titlelable];
    
    UILabel * messageLable = [[UILabel alloc] init];
    
    [messageLable setText:[delegate.languageDict objectForKey:@"Invite Message"]];
    [messageLable setAdjustsFontSizeToFitWidth:YES];
//    [messageLable setText:@"Invite your friends to use Joysale app. Via Whats app,Facebook and Email."];

    
    [messageLable setTextColor:headercolor];
    [messageLable setFont:[UIFont fontWithName:appFontRegular size:15]];
    [messageLable setTextAlignment:NSTextAlignmentCenter];
    [messageLable setNumberOfLines:5];
    [inviteview addSubview:messageLable];
    
    FBSDKShareLinkContent *content = [[FBSDKShareLinkContent alloc] init];
    content.contentURL =
    [NSURL URLWithString:InviteURL];
    
    FBSDKSendButton * messengerBtn = [[FBSDKSendButton alloc] init];
    
//    UIButton * messengerBtn = [UIButton new];

    [messengerBtn setTitleColor:headercolor forState:UIControlStateNormal];
    
//    [messengerBtn setTitle:[delegate.languageDict objectForKey:@"inviteviamessenger"] forState:UIControlStateNormal];
    
    [messengerBtn setTitle:[delegate.languageDict objectForKey:@"Invite via Messanger"] forState:UIControlStateNormal];

    messengerBtn.contentHorizontalAlignment = UIControlContentHorizontalAlignmentCenter;
    [messengerBtn.titleLabel setTextAlignment:NSTextAlignmentCenter];
    [messengerBtn.titleLabel setFont:[UIFont fontWithName:appFontBold size:14]];
    [messengerBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [messengerBtn.layer setCornerRadius:2];
    [messengerBtn.layer setCornerRadius:10];
    [messengerBtn.layer setMasksToBounds:YES];
    [messengerBtn setBackgroundColor:[UIColor clearColor]];
    [messengerBtn setBackgroundColor:[UIColor colorWithRed:59/255.0 green:89/255.0 blue:153/255.0 alpha:1]];
    messengerBtn.shareContent = content;
    [inviteview addSubview:messengerBtn];
    
    
    UIButton * invitewhatsappBtn = [UIButton new];
    [invitewhatsappBtn addTarget:self action:@selector(redirectWhatsapp) forControlEvents:UIControlEventTouchUpInside];
    [invitewhatsappBtn setTitleColor:headercolor forState:UIControlStateNormal];
    
    [invitewhatsappBtn setTitle:[delegate.languageDict objectForKey:@"Invite via Whatsapp"] forState:UIControlStateNormal];
    
    
    [invitewhatsappBtn.titleLabel setFont:[UIFont fontWithName:appFontBold size:14]];
//    [invitewhatsappBtn.titleLabel setBackgroundColor:graycolor];
    [invitewhatsappBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [invitewhatsappBtn.layer setCornerRadius:2];
    [invitewhatsappBtn.layer setCornerRadius:10];
    [invitewhatsappBtn.layer setMasksToBounds:YES];
    [invitewhatsappBtn setBackgroundColor:[UIColor colorWithRed:26/255.0 green:213/255.0 blue:65/255.0 alpha:1]];
    UIImageView *whatsappImagview = [[[UIImageView alloc] init] autorelease];
    [whatsappImagview setFrame:CGRectMake(12,12, 20,20)];
    
    [whatsappImagview setImage:[UIImage imageNamed:@"invite_whatsapp.png"]];
    [whatsappImagview setContentMode:UIViewContentModeScaleAspectFill];
    [invitewhatsappBtn.titleLabel setTextAlignment:NSTextAlignmentCenter];
    [invitewhatsappBtn addSubview:whatsappImagview];
    [inviteview addSubview:invitewhatsappBtn];
    
    UIButton * inviteemailbtn = [[[UIButton alloc] init] autorelease];
    [inviteemailbtn addTarget:self action:@selector(redirectemail) forControlEvents:UIControlEventTouchUpInside];
    [inviteemailbtn setBackgroundColor:AppThemeColor];
    
    [inviteemailbtn setTitle:[delegate.languageDict objectForKey:@"Invite via Email"] forState:UIControlStateNormal];
    
//    [inviteemailbtn setTitle:@"Invite via Email" forState:UIControlStateNormal];

    [inviteemailbtn.titleLabel setFont:[UIFont fontWithName:appFontBold size:14]];
    [inviteemailbtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [inviteemailbtn.layer setCornerRadius:10];
    [inviteemailbtn.layer setMasksToBounds:YES];
    [inviteemailbtn setBackgroundColor:[UIColor redColor]];//[UIColor colorWithRed:134/255.0 green:126/255.0 blue:129/255.0 alpha:1]];
    UIImageView *mailImageView = [[[UIImageView alloc] init] autorelease];
    [mailImageView setFrame:CGRectMake(12, 12, 20, 20)];
    
    [mailImageView setImage:[UIImage imageNamed:@"invite_mail.png"]];
    [mailImageView setContentMode:UIViewContentModeScaleAspectFill];
    
    
    [inviteemailbtn addSubview:mailImageView];

    
    
    [inviteview addSubview:inviteemailbtn];
    [inviteview setFrame:CGRectMake(40, (delegate.windowHeight/2)-170, delegate.windowWidth-80,320)];
    CGFloat invitewidth= inviteview.frame.size.width;
    [inviteImageview setFrame:CGRectMake((delegate.windowWidth/2)-40, (delegate.windowHeight/2)-210, 80, 80)];
    titlelable.frame = CGRectMake(20,50, inviteview.frame.size.width-40,25);
    messageLable.frame = CGRectMake(10,titlelable.frame.size.height+titlelable.frame.origin.y+5, inviteview.frame.size.width-20,70);
    [messengerBtn setFrame:CGRectMake(15,messageLable.frame.size.height+messageLable.frame.origin.y+5, invitewidth-30, 45)];
    [invitewhatsappBtn setFrame:CGRectMake(15,messengerBtn.frame.size.height+messengerBtn.frame.origin.y+5, invitewidth-30, 45)];
    [inviteemailbtn setFrame:CGRectMake(15,invitewhatsappBtn.frame.size.height+invitewhatsappBtn.frame.origin.y+5, invitewidth-30, 45)];

    if([delegate.languageSelected isEqualToString:@"Arabic"]){
        [mailImageView setFrame:CGRectMake(inviteemailbtn.frame.size.width-32, 12, 20, 20)];
        [whatsappImagview setFrame:CGRectMake(invitewhatsappBtn.frame.size.width-32,12, 20,20)];
        NSLog(@"Messengar Btn Imageview before frame : %f",messengerBtn.imageView.frame.origin.x
              );
        messengerBtn.transform = CGAffineTransformMakeScale(-1.0, 1.0);
        messengerBtn.titleLabel.transform = CGAffineTransformMakeScale(-1.0, 1.0);
        messengerBtn.imageView.transform = CGAffineTransformMakeScale(-1.0, 1.0);
        //[messengerBtn.imageView setFrame:CGRectMake(messengerBtn.frame.size.width-52,12, 20,20)];
        NSLog(@"Messengar Btn Imageview  after frame : %f",messengerBtn.imageView.frame.origin.x
              );
    }
//    [self.popup show];
    
}
-(void) redirectWhatsapp
{
    NSString * shareURL = InviteURL;

    NSString * msg = [NSString stringWithFormat:@"%@",shareURL];
    
    msg = [msg stringByReplacingOccurrencesOfString:@":" withString:@"%3A"];
    msg = [msg stringByReplacingOccurrencesOfString:@"/" withString:@"%2F"];
    msg = [msg stringByReplacingOccurrencesOfString:@"?" withString:@"%3F"];
    msg = [msg stringByReplacingOccurrencesOfString:@"," withString:@"%2C"];
    msg = [msg stringByReplacingOccurrencesOfString:@"=" withString:@"%3D"];
    msg = [msg stringByReplacingOccurrencesOfString:@"&" withString:@"%26"];
    
    NSString * urlWhats = [NSString stringWithFormat:@"whatsapp://send?text=%@",msg];
    NSURL * whatsappURL = [NSURL URLWithString:urlWhats];
    if ([[UIApplication sharedApplication] canOpenURL: whatsappURL])
    {
        [[UIApplication sharedApplication] openURL:whatsappURL options:@{} completionHandler:nil];

    }
    else
    {
        
        
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"WhatsApp not installed"]
                                     message:[delegate.languageDict objectForKey:@"WhatsappError"]
                                     preferredStyle:UIAlertControllerStyleAlert];
        
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
                                    }];
        [alert addAction:yesButton];
        [self presentViewController:alert animated:YES completion:nil];
       
    }
}
-(void) redirectemail
{
    NSString * shareURL = InviteURL;
    if ([MFMailComposeViewController canSendMail])
    {
        NSString *message = [NSString stringWithFormat:@"<h4>%@ %@: <a href='%@'>%@</a> </h4>",[delegate.languageDict objectForKey:@"InviteAlert"],AppName,shareURL,shareURL];
        MFMailComposeViewController *mail = [[MFMailComposeViewController alloc] init];
        mail.mailComposeDelegate = self;
        [mail setSubject:[NSString stringWithFormat:@"%@ %@",[delegate.languageDict objectForKey:@"Invite from"],AppName]];
        [mail setMessageBody: message isHTML: YES];
        NSString *toStr = @"";
        [mail setToRecipients:@[toStr]];
        [self presentViewController:mail animated:YES completion:NULL];
    }
    else
    {
        
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"failed"]
                                     message:[delegate.languageDict objectForKey:@"InviteAlert"]
                                     preferredStyle:UIAlertControllerStyleAlert];
        
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
                                    }];
        [alert addAction:yesButton];
        [self presentViewController:alert animated:YES completion:nil];
      
    }
}
- (void)mailComposeController:(MFMailComposeViewController*)controller didFinishWithResult:(MFMailComposeResult)result error:(NSError*)error
{
    switch (result)
    {
        case MFMailComposeResultCancelled:{
            UIAlertController * alertNew = [UIAlertController
                                         alertControllerWithTitle:[delegate.languageDict objectForKey:@"Message Cancelled"]
                                         message:nil
                                         preferredStyle:UIAlertControllerStyleAlert];
            UIAlertAction* yesNewButton = [UIAlertAction
                                        actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                        style:UIAlertActionStyleDefault
                                        handler:^(UIAlertAction * action) {
                
                
                
                
                                        }];
            [alertNew addAction:yesNewButton];
            [self presentViewController:alertNew animated:YES completion:nil];
            break;
        }
        case MFMailComposeResultSent:{
            UIAlertController * alert = [UIAlertController
                                         alertControllerWithTitle:@"Success!!"
                                         message:[delegate.languageDict objectForKey:@"App Invite send successfully"]
                                         preferredStyle:UIAlertControllerStyleAlert];
            UIAlertAction* yesButton = [UIAlertAction
                                        actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                        style:UIAlertActionStyleDefault
                                        handler:^(UIAlertAction * action) {
                                        }];
            [alert addAction:yesButton];
            [self presentViewController:alert animated:YES completion:nil];
            break;
        }
        default:
            break;
    }
    [self dismissViewControllerAnimated:NO completion:nil];
}




-(void)checkadmindatasapi
{
 
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@admindatas",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate =[NSString stringWithFormat:@"%@&lang_type=%@",restAuth,[delegate gettingLanguageCode]];
        
        //create the Method "GET" or "POST"
        [urlRequest setHTTPMethod:@"POST"];
        [urlRequest setURL:url];
        //Convert the String to Data
        NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
        
        //Apply the data to the body
        [urlRequest setHTTPBody:data1];
        
        NSURLSession *session = [NSURLSession sharedSession];
        NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error)
    {
        if (data!=nil)
        {

            NSError *parseError = nil;
            NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                dispatch_async(dispatch_get_main_queue(), ^{
                    
                        NSLog(@"result:%@",[responseDictionary objectForKey:@"result"]);
                        NSLog(@"promotion:%@",[[responseDictionary objectForKey:@"result"] objectForKey:@"promotion"]);
                        if([[[responseDictionary objectForKey:@"result"] objectForKey:@"buynow"] isEqualToString:@"disable"]){
                            delegate.buynowModuleFlag = NO;
                        }else{
                            delegate.buynowModuleFlag = YES;
                        }
                        if([[[responseDictionary objectForKey:@"result"] objectForKey:@"exchange"] isEqualToString:@"disable"]){
                            delegate.exchangeModuleFlag = NO;
                        }else{
                            delegate.exchangeModuleFlag = YES;
                        }

                    /*
                        if([[[responseDictionary objectForKey:@"result"] objectForKey:@"banner"] isEqualToString:@"disable"]){
                            delegate.bannerEnable = NO;
                        }else{
                            delegate.bannerEnable = YES;
                            @try {
                                [delegate.bannerDetailsArray removeAllObjects];
                                [delegate.bannerDetailsArray addObjectsFromArray:[[responseDictionary objectForKey:@"result"] objectForKey:@"bannerData"]];
                            } @catch (NSException *exception) {
                                
                            } @finally {
                                
                            }
                            
                        }
                        
                     */
                        if([[[responseDictionary objectForKey:@"result"] objectForKey:@"promotion"] isEqualToString:@"disable"]){
                            delegate.promotionModuleFlag = NO;
                        }else{
                            delegate.promotionModuleFlag = YES;
                        }
                    
                    if([[[responseDictionary objectForKey:@"result"] objectForKey:@"paid_banner"] isEqualToString:@"disable"]){
                        delegate.addbannerModuleFlag = NO;
                    }else{
                        delegate.addbannerModuleFlag = YES;
                    }
                    if([[[responseDictionary objectForKey:@"result"] objectForKey:@"adsenseEnable"] isEqualToNumber:[NSNumber numberWithInt:0]]){
                        delegate.addSenseFlag = NO;
                    }else{
                        delegate.addSenseFlag = YES;

                    }
                });
            }
        }
        else
        {
            [self checkadmindatasapi];
        }
        }];
        [dataTask resume];
}


-(void)closePopup
{

    [self.popup hideAnimated:TRUE];
    [sideMenuTable setUserInteractionEnabled:YES];
    
}

-(void) ShowMorePopup{
    [self.popup show];
}

@end

