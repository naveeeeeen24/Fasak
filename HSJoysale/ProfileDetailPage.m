//
//  ProfileDetailPage.m
//  HSJoysale
//
//  Created by HTS-Product on 12/08/19.
//  Copyright © 2019 Hitasoft. All rights reserved.
//

#import "ProfileDetailPage.h"
#import "MXSegmentedPager/MXSegmentedPager.h"
#import "EditProfile.h"
#import "welcomeScreen.h"

//@import SJSegmentedScrollView;
@interface ProfileDetailPage ()
@property (nonatomic, assign) int selectpage;
@property (nonatomic, assign) int page;

@end

@implementation ProfileDetailPage
NSString *viewtype = @"";
- (void)viewDidLoad {
    [super viewDidLoad];
    
    // Do any additional setup after loading the view from its nib.
    
    if ([pageFrom isEqualToString:@"menu"]) {
        _selectpage = 1;
        pageFrom = @"";
        
    }
    else{
        _selectpage = 0;
    }
    if ([pageFrom isEqualToString:@"side"]) {
        _selectpage = 1;
        pageFrom = @"";
        
    }
    else{
        _selectpage = 0;
    }
    if ([pageFrom isEqualToString:@"item"]){
        blockedProduct = TRUE;
    }
    else if([pageFrom isEqualToString:@"chat"]){
        blockedProduct = TRUE;
    }
    else{
        blockedProduct = FALSE;
    }
    if ([pageFrom isEqualToString:@"side1"]) {
        _page = 1;
        _selectpage = 1;
        pageFrom = @"";
        
    }
    else{
        _page = 0;
    }
    
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    settingBtn.hidden = true;
    [delegate.userIDArray removeAllObjects];
    [delegate.userIDArray addObject:[userIDValue objectAtIndex:0]];
    [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleLightContent;
    myListingPageObj = [[MyListingPage alloc]initWithNibName:@"MyListingPage" bundle:nil];
    myLikesPageObj = [[LikeProducts alloc]initWithNibName:@"LikeProducts" bundle:nil];
    followerPageObj = [[Followers alloc]initWithNibName:@"Followers" bundle:nil];
    followingPageObj = [[following alloc]initWithNibName:@"following" bundle:nil];
    reviewDetailPageObj =[[ReviewDetailPage alloc]initWithNibName:@"ReviewDetailPage" bundle:nil];
    
//    headerheight = 300;

    [self configSegmentHeader];
    delegate.backact = YES;
    //    [self loadingUserDetails:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]];
}

- (void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    tapTouch = YES;
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }else{
    [self getProfileInfo];
    [self.navigationController setNavigationBarHidden:YES];
    [self.tabBarController.tabBar setHidden:NO];
    [delegate.tabViewControllerObj.tabBarController showNewTabBar];
    [self loadUserProfile];
    }
    
}


-(void)pageFrom :(NSString*)fromPage{
    pageFrom = fromPage;
}
-(void)forPage :(NSString*)page{
    wish = page;
}

- (void)viewWillLayoutSubviews{
//    [self.segmentedPager.segmentedControl.selected = 2];
//    [self.segmentedPager.pager showPageAtIndex:3 animated:YES];
//    [self.segmentedPager reloadData];
    
//    if (_selectpage != nil){
//        [self.segmentedPager.segmentedControl selectWithIndex:_selectpage animated:YES];
//        [self.segmentedPager.pager showPageAtIndex:_selectpage animated:YES];
//
//        _selectpage = nil;
//    }

}

- (void)viewDidAppear:(BOOL)animated{
    //    if (_selectpage != nil){
    //        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 10 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
    //
    //        });
    //        [self.segmentedPager.segmentedControl selectWithIndex:_selectpage animated:YES];
    ////        [self.segmentedPager.segmentedControl show]
    //        [self.segmentedPager.pager showPageAtIndex:_selectpage animated:YES];
    ////        [self.segmentedPager setSelectedSegmentIndex:2];
    //        [self.segmentedPager.segmentedControl willMoveToWindow:myLikesPageObj];
    //        _selectpage = nil;
    if (_page ==1 ){
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 0 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
        [self navigateLikePage];
    });
    }
    
    
    
}

-(void)navigateLikePage{
    [self.segmentedPager.segmentedControl selectWithIndex:_selectpage animated:YES];
    [self.segmentedPager.pager showPageAtIndex:_selectpage animated:YES];
}


- (void) loadUserProfile
{

        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@profile",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
    NSLog(@"url:%@",url);
        NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&user_name=",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]];
    NSLog(@"userUpdate:%@",userUpdate);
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
            if(data!=nil){
                NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                NSLog(@"responseDictionary1:%@",responseDictionary);
                if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                {
                    
                    dispatch_async(dispatch_get_main_queue(), ^{
                        
                        delegate.delegate_profile_billing_address = [[responseDictionary objectForKey:@"result"]objectForKey:@"billing_address"];
                        delegate.payU_billing_address = [[responseDictionary objectForKey:@"result"]objectForKey:@"billing_address"];
                        if([delegate.payU_billing_address isEqual:[NSNull null]]){
                            delegate.payU_billing_address = @"";
                        }

                        NSLog(@"%@",delegate.delegate_profile_billing_address);
                        delegate.userMobileNumber = [[responseDictionary objectForKey:@"result"]objectForKey:@"mobile_no"];
                        /*  //Sathish
                    if (delegate.userMobileNumber.length >=12) {
                                           delegate.userMobileNumber = [delegate.userMobileNumber stringByReplacingCharactersInRange:NSMakeRange(0,3) withString:@""];
                                               }
                         */
                        if ([delegate.userMobileNumber containsString:@"+91+91"]){
                            delegate.userMobileNumber = [delegate.userMobileNumber stringByReplacingOccurrencesOfString:@"+91+91" withString:@"+91"];
                        }
                    });
                        
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    NSLog(@"Please login!!");
       //             [HSUtility adminDisable];
                }
            }
        }];
        [dataTask resume];
}

- (void)viewWillDisappear:(BOOL)animated{
    
    [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleLightContent;
}

//config top design
-(void)configSegmentHeader{
    headerView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, delegate.windowWidth, headerheight)];
    headerView.backgroundColor = whitecolor;
    topView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, delegate.windowWidth, 150)];
    topView.backgroundColor = AppThemeColor;
    [headerView addSubview:topView];
    
    //user image view
    userImg = [[UIImageView alloc] initWithFrame:CGRectMake((delegate.windowWidth-100)/2, 105, 90, 90)];
    userImg.layer.cornerRadius = userImg.frame.size.height/2;
    userImg.contentMode = UIViewContentModeScaleAspectFill;
    userImg.clipsToBounds = true;
    [headerView addSubview:userImg];
    //name label
    nameLbl = [[[UILabel alloc]init]autorelease];
    [nameLbl setTextColor:headercolor];
    [nameLbl setFont:[UIFont fontWithName:appFontBold size:18]];
    nameLbl.frame = CGRectMake(20,userImg.frame.size.height+userImg.frame.origin.y,delegate.windowWidth-40,30);
    [nameLbl setTextAlignment:NSTextAlignmentCenter];
    [headerView addSubview:nameLbl];
    
    //rating star view
    ratingView = [[TPFloatRatingView alloc] initWithFrame:CGRectMake((delegate.windowWidth-165)/2,nameLbl.frame.size.height+nameLbl.frame.origin.y, 130, 25)];
    ratingView.emptySelectedImage = [[UIImage imageNamed:@"StarEmpty"] ez_tintedImageWithColor:graycolor];
    ratingView.fullSelectedImage = [[UIImage imageNamed:@"StarFull"] ez_tintedImageWithColor:Starcolor];
    ratingView.maxRating = 5;
    ratingView.minRating = 0;
    ratingView.editable = NO;
    ratingView.floatRatings = YES;
    ratingView.contentMode = UIViewContentModeScaleAspectFill;
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self  action:@selector(goToReviewTab:)];
    tap.numberOfTapsRequired = 1;
    
    if (delegate.buynowModuleFlag) {
        [ratingView addGestureRecognizer:tap];
        [headerView addSubview:ratingView];
    }
    
    //rating count label
    ratingcountLbl = [[[UILabel alloc]init]autorelease];
    [ratingcountLbl setTextColor:headercolor];
    [ratingcountLbl setFont:[UIFont fontWithName:appFontRegular size:18]];
    ratingcountLbl.frame = CGRectMake(ratingView.frame.size.width+ratingView.frame.origin.x+5,nameLbl.frame.size.height+nameLbl.frame.origin.y,50,25);
    [ratingcountLbl setTextAlignment:NSTextAlignmentLeft];
    if (delegate.buynowModuleFlag) {
        [headerView addSubview:ratingcountLbl];
    }
    
    //social verfication view
    UIView * verificationView  = [[UIView alloc] init];
    if (delegate.buynowModuleFlag) {
        verificationView.frame=CGRectMake((delegate.windowWidth-105)/2, ratingView.frame.size.height+ratingView.frame.origin.y+5, 105, 30);
    }else{
        verificationView.frame=CGRectMake((delegate.windowWidth-105)/2, nameLbl.frame.size.height+nameLbl.frame.origin.y+5, 105, 30);
        
    }
    phoneIcon = [[UIImageView  alloc] initWithFrame:CGRectMake(5, 0, 30, 30)];
    phoneIcon.contentMode = UIViewContentModeScaleAspectFit;
    [verificationView addSubview:phoneIcon];
    
    facebookIcon = [[UIImageView  alloc] initWithFrame:CGRectMake(35, 0, 30, 30)];
    facebookIcon.contentMode = UIViewContentModeScaleAspectFit;
    [verificationView addSubview:facebookIcon];
    
    emailIcon = [[UIImageView  alloc] initWithFrame:CGRectMake(70, 0, 30, 30)];
    emailIcon.contentMode = UIViewContentModeScaleAspectFit;
    [verificationView addSubview:emailIcon];
    
    [headerView addSubview:verificationView];
    
    UIView * subscriptionCountView = [[UIView alloc] init];
    [subscriptionCountView setFrame: CGRectMake(20, verificationView.frame.origin.y+verificationView.frame.size.height+35, delegate.windowWidth-40, 50)];
    [subscriptionCountView setBackgroundColor:AppThemeColor];
    
    if(headerheight>300){
        [headerView addSubview:subscriptionCountView];
    }
    
    UILabel * remainFreeLbl = [[[UILabel alloc]init]autorelease];
    //  [remainFreeLbl setText:[delegate.languageDict objectForKey:@""]];
    [remainFreeLbl setText:[NSString stringWithFormat:@"Remaining Free Post"]];
    [remainFreeLbl setFont:[UIFont fontWithName:appFontRegular size:14]];
    [remainFreeLbl setTextColor:whitecolor];
    [remainFreeLbl setFrame:CGRectMake(10, 0, (subscriptionCountView.frame.size.width/2)-20, 25)];
    [subscriptionCountView addSubview:remainFreeLbl];
    [remainFreeLbl setTextAlignment:NSTextAlignmentRight];
    
    //Remain free post value
    remainFreetxt = [[[UILabel alloc] init] autorelease];
    [remainFreetxt setText:[NSString stringWithFormat:@"%@", @"0"]];
    [remainFreetxt setFont:[UIFont fontWithName:appFontRegular size:16]];
    [remainFreetxt setTextColor:whitecolor];
    [remainFreetxt setFrame:CGRectMake(10, 20, (subscriptionCountView.frame.size.width/2)-20, 30)];
    [subscriptionCountView addSubview:remainFreetxt];
    [remainFreetxt setTextAlignment:NSTextAlignmentCenter];

    
    // Remain paid post
    UILabel * remainPaidLbl = [[[UILabel alloc]init]autorelease];
    [remainPaidLbl setText:[NSString stringWithFormat:@"Remaining Paid Post"]];
    [remainPaidLbl setFont:[UIFont fontWithName:appFontRegular size:14]];
    [remainPaidLbl setTextColor:whitecolor];
    [remainPaidLbl setFrame:CGRectMake((subscriptionCountView.frame.size.width/2)+10, 0, (subscriptionCountView.frame.size.width/2)-20, 25)];
    [subscriptionCountView addSubview:remainPaidLbl];
    
    //Remain paid post value
    remainPaidtxt = [[[UILabel alloc] init] autorelease];
    [remainPaidtxt setText:[NSString stringWithFormat:@"%@",@"80"]];
    [remainPaidtxt setFont:[UIFont fontWithName:appFontRegular size:16]];
    [remainPaidtxt setTextColor:whitecolor];
    [remainPaidtxt setFrame:CGRectMake((subscriptionCountView.frame.size.width/2), 20, (subscriptionCountView.frame.size.width/2)-20, 30)];
    [subscriptionCountView addSubview:remainPaidtxt];
    [remainPaidtxt setTextAlignment:NSTextAlignmentCenter];

    
    self.segmentedPager.parallaxHeader.view = headerView;
    self.segmentedPager.parallaxHeader.height = headerheight;
    self.segmentedPager.parallaxHeader.mode = MXParallaxHeaderModeCenter;
    if (is_iPhoneX) {
        self.segmentedPager.parallaxHeader.minimumHeight = 90;
    }else{
        self.segmentedPager.parallaxHeader.minimumHeight = 80;
    }
    self.segmentedPager.segmentedControl.selectedTextColor = JoysaleColor;
    self.segmentedPager.segmentedControl.textColor = headercolor;
    self.segmentedPager.bounces = NO;
    self.segmentedPager.segmentedControl.font = [UIFont fontWithName:appFontBold size:16];
    self.segmentedPager.segmentedControl.borderColor = AppThemeColor;
    self.segmentedPager.segmentedControl.indicatorColor = JoysaleColor;
    self.segmentedPager.delegate = self;
    self.segmentedPager.segmentedControl.separatorWidth = 10;
    self.segmentedPager.segmentedControl.separatorColor = [UIColor clearColor];
    self.segmentedPager.parallaxHeader.delegate =  self;
    self.segmentedPager.segmentedControl.backgroundColor = whitecolor;
    [self.segmentedPager reloadData];
    [self barButtonItems];
    
    if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
        [self.segmentedPager.segmentedControl setTransform:CGAffineTransformMakeScale(-1, 1)];
        [self.segmentedPager.pager setTransform:CGAffineTransformMakeScale(-1, 1)];
    }
}
//Product disable popup
-(void) showchatPopup1:(BOOL) approveflag
{
    PopupView = [[[UIView alloc] init] autorelease];
    [PopupView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight)];
    [PopupView setBackgroundColor:[UIColor colorWithRed:0/255.0f green:0/255.0f blue:0/255.0f alpha:0.7f]];
    [self.navigationController setNavigationBarHidden:YES];
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [self.view addSubview:PopupView];
    UIView *callView = [[UIView alloc]init];
    [callView setBackgroundColor:[UIColor whiteColor]];
    [callView setFrame:CGRectMake(30, (delegate.windowHeight/2)-120, delegate.windowWidth-60, 250)];
    callView.layer.cornerRadius = 5.0;
    callView.clipsToBounds = YES;
    [PopupView addSubview:callView];
    
    UIView * hidechatView = [[[UIView alloc] init] autorelease];
    if(is_iPhoneX)
    {
        [hidechatView setFrame:CGRectMake(10,10, delegate.windowWidth-80,170)];
    }
    else if(is_iPhone6P)
    {
        [hidechatView setFrame:CGRectMake(10,10, delegate.windowWidth-80,170)];
    }
    else
    {
        [hidechatView setFrame:CGRectMake(10,10, delegate.windowWidth-80,170)];
    }
    
    hidechatView.backgroundColor = whitecolor;
    hidechatView.clipsToBounds = true;
    hidechatView.layer.borderWidth = 1.0f;
    hidechatView.layer.borderColor = JoysaleColor.CGColor;
    [callView addSubview:hidechatView];
    
    UIImageView *alertImg = [[UIImageView alloc] initWithFrame:CGRectMake(45, 20, 28, 30)];
    alertImg.image = [UIImage imageNamed:@"security_alert.png"];
    [hidechatView addSubview:alertImg];
    
    
    headerLbl = [[[UILabel alloc]init]autorelease];
    [headerLbl setText:@"Alert User might be suspicious"];
    [headerLbl setTextColor:redcolor];
    headerLbl.numberOfLines = 0;
    [headerLbl setFont:[UIFont fontWithName:appFontBold size:14]];
    [headerLbl setFrame:CGRectMake(80 ,5, 190, 30)];
    [hidechatView addSubview:headerLbl];
    
    //        headerLbl.frame = CGRectMake(((hidechatView.frame.size.width/2)-(headerLbl.intrinsicContentSize.width+10)/2)+10,20,(headerLbl.intrinsicContentSize.width+10), 30);
    
    if(is_iPhoneX)
    {
        headerLbl.frame = CGRectMake(((hidechatView.frame.size.width/2)-(headerLbl.intrinsicContentSize.width+10)/2)+22,5,(headerLbl.intrinsicContentSize.width+20), 30);
    }
    else
    {
        headerLbl.frame = CGRectMake(((hidechatView.frame.size.width/2)-(headerLbl.intrinsicContentSize.width+10)/2)+22,5,(headerLbl.intrinsicContentSize.width+10), 30);
    }
    
    alertImg.frame = CGRectMake(headerLbl.frame.origin.x-43, 5, 28, 30);
    
    msgLbl = [[[UILabel alloc]init]autorelease];
    [msgLbl setText:@"Alert Fasak support has disabled the user & advertisement products of this user."];
    [msgLbl setTextColor: headercolor];
    [msgLbl setNumberOfLines:2];
    [msgLbl setLineBreakMode:NSLineBreakByWordWrapping];
    [msgLbl setFont:[UIFont fontWithName:appFontBold size:14]];
    [msgLbl setFrame:CGRectMake(alertImg.frame.origin.x,40,255,40)];
    [msgLbl setTextAlignment:NSTextAlignmentLeft];
    [hidechatView addSubview:msgLbl];
    alertLbl = [[[UILabel alloc]init]autorelease];
    [alertLbl setText:@"Do not communicate with the user\nDo not exchange product\nDo not meet\nDo not pay"];
    [alertLbl setTextColor: headercolor];
    [alertLbl setLineBreakMode:NSLineBreakByWordWrapping];
    [alertLbl setFont:[UIFont fontWithName:appFontRegular size:12]];
    [alertLbl setFrame:CGRectMake(msgLbl.frame.origin.x,70,255,90)];
    [alertLbl setTextAlignment:NSTextAlignmentLeft];
    [alertLbl setNumberOfLines:4];
    [hidechatView addSubview:alertLbl];
    safetyLbl = [[[UILabel alloc]init]autorelease];
    [safetyLbl setText:@"Contact us or read Safety Tips"];
    [safetyLbl setTextColor: headercolor];
    [safetyLbl setLineBreakMode:NSLineBreakByWordWrapping];
    [safetyLbl setFont:[UIFont fontWithName:appFontRegular size:10]];
    [safetyLbl setFrame:CGRectMake(alertLbl.frame.origin.x,140,255,30)];
    [safetyLbl setTextAlignment:NSTextAlignmentLeft];
    [hidechatView addSubview:safetyLbl];
    //    UILabel * lineLbl = [[[UILabel alloc]init]autorelease];
    //    [lineLbl setBackgroundColor:graycolor];
    //    [lineLbl setFrame:CGRectMake(15 ,55, callView.frame.size.width-30, 1)];
    //    [callView addSubview:lineLbl];
    
    
    UIButton *close_Btn = [[UIButton alloc]init];
    [close_Btn setFrame:CGRectMake(0, 210, callView.frame.size.width, 40)];
    [close_Btn setBackgroundColor:JoysaleColor];
    //    close_Btn.layer.cornerRadius = 3.0f;
    close_Btn.clipsToBounds = true;
    [close_Btn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:16]];
    [close_Btn setTitleColor:whitecolor forState:UIControlStateNormal];
    [close_Btn setTitle:@"Ok continue to chat or call" forState:UIControlStateNormal];
    //    [close_Btn setImage:[UIImage imageNamed:@"close-gray.png"] forState:UIControlStateNormal];
    if ([backAlert isEqualToString:@"1"]){
        [close_Btn addTarget:self action:@selector(closechatPopup1) forControlEvents:UIControlEventTouchUpInside];
    }else{
        [close_Btn addTarget:self action:@selector(closechatPopup) forControlEvents:UIControlEventTouchUpInside];
    }
    [callView addSubview:close_Btn];
}
// Close the alert view
-(void)closechatPopup{
    PopupView.hidden = YES;
}
-(void)closechatPopup1{
    PopupView.hidden = YES;
    [self.navigationController popViewControllerAnimated:YES];
}

//navigation bar infor
-(void)barButtonItems{
    
    CGFloat topHeight;
    if (is_iPhoneX) {
        topHeight = 35;
    }else{
        topHeight = 25;
    }
    backBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [backBtn setBackgroundColor:clearcolor];
    [backBtn setTag:1000];
    [backBtn setFrame:CGRectMake(10,topHeight,25,40)];
    backBtn.imageEdgeInsets = UIEdgeInsetsMake(8, 0, 8, 0);
    [backBtn setImage:[[UIImage imageNamed:@"back_btnitem.png"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate] forState:UIControlStateNormal];
    [backBtn setTintColor:whitecolor];
    [backBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [backBtn addTarget:self action:@selector(backBtnClicked) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:backBtn];
    
    barUserImg = [[UIImageView alloc] initWithFrame:CGRectMake(40,topHeight,40, 40)];
    barUserImg.layer.cornerRadius = barUserImg.frame.size.height/2;
    barUserImg.contentMode = UIViewContentModeScaleAspectFill;
    barUserImg.clipsToBounds = true;
    [self.view addSubview:barUserImg];
    
    barFullnameLbl = [[[UILabel alloc]init]autorelease];
    [barFullnameLbl setTextColor:headercolor];
    [barFullnameLbl setFont:[UIFont fontWithName:appFontBold size:16]];
    barFullnameLbl.frame = CGRectMake(barUserImg.frame.origin.x+50,topHeight,delegate.windowWidth-100,25);
    [barFullnameLbl setTextAlignment:NSTextAlignmentLeft];
    [self.view addSubview:barFullnameLbl];
    
    barUsernameLbl = [[[UILabel alloc]init]autorelease];
    [barUsernameLbl setTextColor:CommentDaysTextColor];
    [barUsernameLbl setFont:[UIFont fontWithName:appFontBold size:12]];
    barUsernameLbl.frame = CGRectMake(barUserImg.frame.origin.x+50,topHeight+20,delegate.windowWidth-100,20);
    [barUsernameLbl setTextAlignment:NSTextAlignmentLeft];
    [self.view addSubview:barUsernameLbl];
    [self enableBarDetailsOrginalPostion:FALSE];
    [self hideBarDetails];
    
    phoneLbl = [[[UILabel alloc]init]autorelease];
    [phoneLbl setTextColor:JoysaleColor];
    [phoneLbl setFont:[UIFont fontWithName:appFontBold size:16]];
    phoneLbl.frame = CGRectMake((delegate.windowWidth-(phoneLbl.intrinsicContentSize.width+20))/2,265,phoneLbl.intrinsicContentSize.width+20,33);
    [phoneLbl setTextAlignment:NSTextAlignmentCenter];

//    [phoneLbl setTextAlignment:NSTextAlignmentLeft];
    [self.view addSubview:phoneLbl];
    
    
    settingBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [settingBtn setFrame:CGRectMake(delegate.windowWidth-45,topHeight,40,40)];
    [settingBtn addTarget:self action:@selector(settingBtnTapped) forControlEvents:UIControlEventTouchUpInside];
    [settingBtn setImage:[[UIImage imageNamed:@"profile_black_settingheader.png"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate] forState:UIControlStateNormal];
    [settingBtn setTintColor:whitecolor];
    [settingBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [self.view addSubview:settingBtn];
    settingBtn.hidden = true;
}
//hide and show navigation bar information
-(void)hideBarDetails{
    barUsernameLbl.hidden = TRUE;
    barFullnameLbl.hidden = TRUE;
    phoneLbl.hidden = FALSE;
    barUserImg.hidden = TRUE;
    if (!isOwnProfile) {
        if ([tapAns isEqual:@"yes"]){
            [phoneLbl setText:[userInfoDict objectForKey:@"mobile_no"]];
            [phoneLbl setUserInteractionEnabled:NO];
            [phoneLbl setTextColor:JoysaleColor];
//            [phoneLbl setTextAlignment:NSTextAlignmentLeft];
            if (phoneLbl.text.length >=12) {
                NSMutableString *data = [NSMutableString stringWithString:[userInfoDict objectForKey:@"mobile_no"]];
                /*[data deleteCharactersInRange:NSMakeRange(0, 3)]*/;
                [phoneLbl setText:data];
            }
            else{
                [phoneLbl setText:[userInfoDict objectForKey:@"mobile_no"]];
            }
        }
        else{
            if(delegate.numberTag){
                [phoneLbl setHidden:NO];
            }
            else{
                [phoneLbl setHidden:YES];
            }
            phoneLbl.layer.cornerRadius = 3.0f;
            phoneLbl.clipsToBounds = true;
            [phoneLbl setBackgroundColor:JoysaleColor];
            [phoneLbl setText:[delegate.languageDict valueForKey:@"View Mobile Number"]];
            [phoneLbl setTextColor:whitecolor];
            phoneLbl.frame = CGRectMake((delegate.windowWidth-(phoneLbl.intrinsicContentSize.width+20))/2,265,phoneLbl.intrinsicContentSize.width+20,33);
            [phoneLbl setTextAlignment:NSTextAlignmentCenter];
            phoneLbl.userInteractionEnabled = YES;
            UITapGestureRecognizer *tapGesture = \
            [[UITapGestureRecognizer alloc]
                  initWithTarget:self action:@selector(didTapLabelWithGesture:)];
            [phoneLbl addGestureRecognizer:tapGesture];
            [tapGesture release];
        }
      
    }
    else{
        [remainFreetxt setText:[NSString stringWithFormat:@"%@",[userInfoDict objectForKey:@"remaining_free_post"]]];
        [remainPaidtxt setText:[NSString stringWithFormat:@"%@",[userInfoDict objectForKey:@"remaining_paid_post"]]];
        [phoneLbl setText:[userInfoDict objectForKey:@"mobile_no"]];
        if (phoneLbl.text.length >=12) {
            NSMutableString *data = [NSMutableString stringWithString:[userInfoDict objectForKey:@"mobile_no"]];
            /*[data deleteCharactersInRange:NSMakeRange(0, 3)]*/;
            [phoneLbl setText:data];
        }
        else{
            [phoneLbl setText:[userInfoDict objectForKey:@"mobile_no"]];
        }
    }
   
}


-(void)showBarDetails{
    barUsernameLbl.hidden = FALSE;
    barFullnameLbl.hidden = FALSE;
    phoneLbl.hidden = TRUE;
    barUserImg.hidden = FALSE;
}
//for animation
-(void)enableBarDetailsOrginalPostion:(BOOL)status{
    CGFloat topHeight;
    if (is_iPhoneX) {
        topHeight = 35;
    }
    else{
        topHeight = 25;
    }
    if (status) {
        barUserImg.frame = CGRectMake(45,topHeight,40, 40);
        barFullnameLbl.frame = CGRectMake(barUserImg.frame.origin.x+50,topHeight,delegate.windowWidth-100,25);
        barUsernameLbl.frame = CGRectMake(barUserImg.frame.origin.x+50,topHeight+20,delegate.windowWidth-100,20);
        phoneLbl.frame = CGRectMake((delegate.windowWidth-(phoneLbl.intrinsicContentSize.width+20))/2,265,phoneLbl.intrinsicContentSize.width+20,33);
        [phoneLbl setTextAlignment:NSTextAlignmentCenter];

    }else{
        barUserImg.frame = CGRectMake(95,topHeight, 40, 40);
        barFullnameLbl.frame = CGRectMake(barUserImg.frame.origin.x+100,topHeight,delegate.windowWidth-100,25);
        barUsernameLbl.frame = CGRectMake(barUserImg.frame.origin.x+100,topHeight+20,delegate.windowWidth-100,20);
        phoneLbl.frame = CGRectMake((delegate.windowWidth-(phoneLbl.intrinsicContentSize.width+20))/2,265,phoneLbl.intrinsicContentSize.width+20,33);
        [phoneLbl setTextAlignment:NSTextAlignmentCenter];

    }
    
}
//go to back page
-(void) backBtnClicked{
    if([delegate.frompromotion isEqualToString:@"YES"]){
        [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleLightContent;
        delegate.backact = NO;
        delegate.frompromotion = @"NO";
        [self.navigationController popToRootViewControllerAnimated:YES];
    }
    else{
       
        [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleLightContent;
        delegate.backact = NO;
        [self.navigationController popViewControllerAnimated:YES];

    }
  
}
//go to edit profile
-(void) settingBtnTapped{
    NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
    if ([defaultuser objectForKey:@"USERID"]!=NULL)
    {
        if(tapTouch){
            tapTouch = NO;
        EditProfile * EditProfilePageObj = [[EditProfile alloc]initWithNibName:@"EditProfile" bundle:nil];
//        EditProfilePageObj.editdelegate = self;
        EditProfilePageObj.editdelegate = self;
        [self.navigationController pushViewController:EditProfilePageObj animated:YES];
        [EditProfilePageObj release];
        }
    }
}

- (void)didChangeMobileNumber{
      NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
      if ([defaultuser objectForKey:@"USERID"]!=NULL){
          [self loadingUserDetails:[defaultuser objectForKey:@"USERID"]];
          NSLog(@"Did change called...");
      }
}
#pragma mark  Show Sucessful popup

-(void) showSuccessPopup:(BOOL) approveflag
{
  PopupView = [[[UIView alloc] init] autorelease];
      [PopupView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight)];
      [PopupView setBackgroundColor:[UIColor colorWithRed:0/255.0f green:0/255.0f blue:0/255.0f alpha:0.7f]];
      [self.navigationController setNavigationBarHidden:YES];
      [self.tabBarController.tabBar setHidden:YES];
      [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
      [self.view addSubview:PopupView];
      
      UIView *callView = [[UIView alloc]init];
      [callView setBackgroundColor:[UIColor whiteColor]];
    [callView setFrame:CGRectMake(10, (delegate.windowHeight/2)-240, delegate.windowWidth-20, 480)];
      callView.layer.cornerRadius = 5.0;
      callView.clipsToBounds = YES;
      [PopupView addSubview:callView];
      
    UIImageView *alertImg = [[UIImageView alloc] initWithFrame:CGRectMake(15, 15, 25, 25)];
    alertImg.image = [UIImage imageNamed:@"security_alert.png"];
    [callView addSubview:alertImg];
    
    UILabel * headerLbl = [[[UILabel alloc]init]autorelease];
    [headerLbl setText:@"Safety Tips & by clicking ok you accept Terms and Condition"];
    [headerLbl setTextColor: JoysaleColor];
    headerLbl.numberOfLines = 0;
    [headerLbl setFont:[UIFont fontWithName:appFontRegular size:16]];
    [headerLbl setFrame:CGRectMake(55 ,0, callView.frame.size.width-65, 55)];
    [callView addSubview:headerLbl];
    
    UILabel * lineLbl = [[[UILabel alloc]init]autorelease];
    [lineLbl setBackgroundColor:graycolor];
    [lineLbl setFrame:CGRectMake(15 ,55, callView.frame.size.width-30, 1)];
    [callView addSubview:lineLbl];
    
    webView = [[[WKWebView alloc] init] autorelease];
    webView.navigationDelegate = self;
    [webView setFrame:CGRectMake(15, 60, callView.frame.size.width-30 , 370)];
    [webView.scrollView setBounces:NO];
    [webView.scrollView setBouncesZoom:NO];
    NSString * htmlStr = [NSString stringWithFormat:@"<div style=\"font-family: %@;text-align:justify;width:%f;word-wrap:break-word; font-size: %i\">%@</div>",
                          appFontRegular,delegate.windowWidth-30,
                          19,
                          [[delegate.privacyDetailsDict objectForKey:@"privacy_content"]objectForKey:@"content"]];
    
    NSString *size = @"<header><meta name='viewport' content='width=device-width, initial-scale=1.0, maximum-scale=0.87, minimum-scale=0.87, user-scalable=no'></header>";
    NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
    paragraphStyle.lineSpacing = 10;
    NSString *htmlString = [[delegate.privacyDetailsDict objectForKey:@"privacy_content"]objectForKey:@"content"];
    [webView loadHTMLString:[size stringByAppendingString:htmlStr] baseURL:nil];
    [callView addSubview:webView];
    
    UIButton *close_Btn = [[UIButton alloc]init];
    [close_Btn setFrame:CGRectMake(0, 440, callView.frame.size.width, 40)];
    [close_Btn setBackgroundColor:JoysaleColor];
//    close_Btn.layer.cornerRadius = 3.0f;
    close_Btn.clipsToBounds = true;
    [close_Btn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:16]];
      [close_Btn setTitleColor:whitecolor forState:UIControlStateNormal];
      [close_Btn setTitle:@"Ok continue to chat or call" forState:UIControlStateNormal];
    [close_Btn addTarget:self action:@selector(closePopup) forControlEvents:UIControlEventTouchUpInside];
    [callView addSubview:close_Btn];
    
    
}

#pragma mark - Measure the height of the Label with the string

-(CGFloat)getLabelHeight:(CGSize)labelSize string: (NSString*)string font: (UIFont*)font{
    
    CGSize size;
    
    NSStringDrawingContext *context = [[NSStringDrawingContext alloc] init];
    CGSize boundingBox = [string boundingRectWithSize:labelSize
                                              options:NSStringDrawingUsesLineFragmentOrigin
                                           attributes:@{NSFontAttributeName:font}
                                              context:context].size;
    
    size = CGSizeMake(ceil(boundingBox.width), ceil(boundingBox.height));
    
    return size.height;
}

-(void)closePopup{
    PopupView.hidden = YES;
    [phoneLbl setText:[userInfoDict objectForKey:@"mobile_no"]];
  //  [phoneLbl setText:delegate.userMobileNumber];
    if (phoneLbl.text.length >=12) {
        NSMutableString *data = [NSMutableString stringWithString:[userInfoDict objectForKey:@"mobile_no"]];
        /*[data deleteCharactersInRange:NSMakeRange(0, 3)]*/;
        [phoneLbl setText:data];
    }
    else{
        [phoneLbl setText:[userInfoDict objectForKey:@"mobile_no"]];
    }
    
    [phoneLbl setBackgroundColor:UIColor.clearColor];
    [phoneLbl setTextColor:JoysaleColor];
    [phoneLbl setTextAlignment:NSTextAlignmentCenter];
    [self.tabBarController.tabBar setHidden:NO];
    tapAns = @"yes";
    [delegate.tabViewControllerObj.tabBarController showNewTabBar];
    
}

- (void)didTapLabelWithGesture:(UITapGestureRecognizer *)tapGesture {
    if([[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]!=NULL)
    {
    [phoneLbl setUserInteractionEnabled:NO];
    delegate.numTap = YES;
    [self showSuccessPopup:YES];
    }else{
        welcomeScreen * pageObj = [[welcomeScreen alloc] initWithNibName:@"welcomeScreen" bundle:nil];
        [pageObj setModalPresentationStyle:UIModalPresentationOverFullScreen];
        
        [self.view.window.rootViewController presentViewController:pageObj animated:YES completion:nil];

    }
}
//set values for user
-(void)setDetailsToView{
    
    
    [nameLbl setText:[userInfoDict objectForKey:@"full_name"]];
    [barFullnameLbl setText:[userInfoDict objectForKey:@"full_name"]];
    [barUsernameLbl setText:[userInfoDict objectForKey:@"user_name"]];
    if (!isOwnProfile) {
      //  [phoneLbl setHidden:NO]
        phoneLbl.layer.cornerRadius = 3.0f;
        phoneLbl.clipsToBounds = true;
        [phoneLbl setBackgroundColor:JoysaleColor];
        [phoneLbl setText:[delegate.languageDict valueForKey:@"View Mobile Number"]];
        [phoneLbl setTextColor:whitecolor];
        phoneLbl.frame = CGRectMake((delegate.windowWidth-(phoneLbl.intrinsicContentSize.width+20))/2,265,phoneLbl.intrinsicContentSize.width+20,33);
//        [phoneLbl setFrame:CGRectMake(barUserImg.frame.origin.x+40,265,delegate.windowWidth-100,20)];
        [phoneLbl setTextAlignment:NSTextAlignmentCenter];
        phoneLbl.userInteractionEnabled = YES;
        UITapGestureRecognizer *tapGesture = \
        [[UITapGestureRecognizer alloc]
         initWithTarget:self action:@selector(didTapLabelWithGesture:)];
        [phoneLbl addGestureRecognizer:tapGesture];
        [tapGesture release];
    
    }
    else{
        [phoneLbl setText:[userInfoDict objectForKey:@"mobile_no"]];

        if (phoneLbl.text.length >=12) {
             NSMutableString *data = [NSMutableString stringWithString:[userInfoDict objectForKey:@"mobile_no"]];
             /*[data deleteCharactersInRange:NSMakeRange(0, 3)]*/;
             [phoneLbl setText:data];
        }
        phoneLbl.frame = CGRectMake((delegate.windowWidth-(phoneLbl.intrinsicContentSize.width+20))/2,265,phoneLbl.intrinsicContentSize.width+20,33);
        [phoneLbl setTextColor:JoysaleColor];
//        [phoneLbl setTextAlignment:NSTextAlignmentLeft];
    }
    [remainFreetxt setText:[NSString stringWithFormat:@"%@",[userInfoDict objectForKey:@"remaining_free_post"]]];
    [remainPaidtxt setText:[NSString stringWithFormat:@"%@",[userInfoDict objectForKey:@"remaining_paid_post"]]];

    [barUserImg sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[userInfoDict objectForKey:@"user_img"]]]placeholderImage:[UIImage imageNamed:@"profilelogo.png"]];
    
    [userImg sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[userInfoDict objectForKey:@"user_img"]]]placeholderImage:[UIImage imageNamed:@"profilelogo.png"]];
    
    if (delegate.buynowModuleFlag) {
        ratingView.emptySelectedImage = [[UIImage imageNamed:@"StarEmpty"] ez_tintedImageWithColor:graycolor];
        ratingView.fullSelectedImage = [[UIImage imageNamed:@"StarFull"] ez_tintedImageWithColor:Starcolor];
        ratingView.rating = [[userInfoDict objectForKey:@"rating"]floatValue];
        if ([[NSString stringWithFormat:@"%@",[userInfoDict objectForKey:@"rating_user_count"]] isEqualToString:@"0.0"]){
            [ratingcountLbl setText:[NSString stringWithFormat:@"(0)"]];
        }else{
            [ratingcountLbl setText:[NSString stringWithFormat:@"(%@)",[userInfoDict objectForKey:@"rating_user_count"]]];
        }
    }
    
    //verification view
    if ([[[[userInfoDict objectForKey:@"verification"] objectForKey:@"email"]uppercaseString]isEqualToString:@"TRUE"]){
        [emailIcon setImage:[UIImage imageNamed:@"mail-veri.png"]];
    }else{
        [emailIcon setImage:[UIImage imageNamed:@"mail-unveri.png"]];
    }
    if ([[[[userInfoDict objectForKey:@"verification"]objectForKey:@"facebook"]uppercaseString]isEqualToString:@"TRUE"]){
        [facebookIcon setImage:[UIImage imageNamed:@"fac-veri.png"]];
    }else{
        [facebookIcon setImage:[UIImage imageNamed:@"fac-unveri.png"]];
    }
    if ([[[[userInfoDict objectForKey:@"verification"]objectForKey:@"mob_no"]uppercaseString]isEqualToString:@"TRUE"]){
        [phoneIcon setImage:[UIImage imageNamed:@"mob-veri.png"]];
    }else{
        [phoneIcon setImage:[UIImage imageNamed:@"mob-unveri.png"]];
    }
    
}

- (void) goToReviewTab: (id)sender{
    [self.segmentedPager.segmentedControl selectWithIndex:4 animated:YES];
    [self.segmentedPager.pager showPageAtIndex:4 animated:YES];

}
//show follow btn page
-(void)updateFollowInformation{
    settingBtn.hidden = true;
    followBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    followBtn.layer.cornerRadius=2;
    followBtn.layer.masksToBounds=YES;
    [followBtn setBackgroundColor:[UIColor colorWithRed:224.0/255.0 green:234.0/255.0 blue:241.0/255.0 alpha:1.0]];
    followBtn.imageEdgeInsets = UIEdgeInsetsMake(5, 9, 5, 9);
    if (is_iPhoneX) {
        [followBtn setFrame:CGRectMake(delegate.windowWidth-50,40,40,31)];
    }else{
        [followBtn setFrame:CGRectMake(delegate.windowWidth-50,30,40,31)];
    }
    [followBtn setUserInteractionEnabled:YES];
    [followBtn addTarget:self action:@selector(followBtnAction) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:followBtn];
    
}
- (void)userImgViewZoomOut{
  // [phoneLbl setHidden:YES];
    [UIView animateWithDuration:0.2 delay:0 options:UIViewAnimationOptionCurveLinear animations:^{
        // your animation here
        [self enableBarDetailsOrginalPostion:TRUE];
        userImg.transform = CGAffineTransformScale(CGAffineTransformIdentity, 0.001, 0.001);
        nameLbl.transform = CGAffineTransformScale(CGAffineTransformIdentity, 0.001, 0.001);
    } completion:^(BOOL finished){
        if (finished) {
            userImg.hidden = true;
            nameLbl.hidden = true;
            [self showBarDetails];
        }
    }];
}

- (void)userImgViewZoomIn{
    phoneLbl.hidden = false;
    
    
    [UIView animateWithDuration:0.2 delay:0 options:UIViewAnimationOptionCurveLinear animations:^{
        // your animation here
        [self enableBarDetailsOrginalPostion:FALSE];
        userImg.transform = CGAffineTransformScale(CGAffineTransformIdentity, 1.0, 1.0);
        nameLbl.transform = CGAffineTransformScale(CGAffineTransformIdentity, 1.0, 1.0);
    } completion:^(BOOL finished){
        if (finished) {
            userImg.hidden = false;
            phoneLbl.hidden = false;
            nameLbl.hidden = false;
            [self hideBarDetails];
            
        }
    }];
}

#pragma segment page datasource
- (void)parallaxHeaderDidScroll:(MXParallaxHeader *)parallaxHeader {
    NSLog(@"test %f",parallaxHeader.contentView.frame.size.height);
    
    if (parallaxHeader.contentView.frame.size.height<headerheight) {
        [phoneLbl setHidden:YES];

        if (!userImg.isHidden) {
            [self userImgViewZoomOut];

        }
    }else{
        
        if (userImg.isHidden) {
            [self userImgViewZoomIn];
         }
    }

    
    if (parallaxHeader.contentView.frame.size.height<125) {
        [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleDefault;
        topView.backgroundColor = whitecolor;
        [barFullnameLbl setTextColor:headercolor];
        [barUsernameLbl setTextColor:CommentDaysTextColor];
        [phoneLbl setTextColor:JoysaleColor];
        [backBtn setTintColor:filterHeadercolor];
        [settingBtn setTintColor:filterHeadercolor];
    }else{
        [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleLightContent;
        topView.backgroundColor = AppThemeColor;
        [barFullnameLbl setTextColor:whitecolor];
        [barUsernameLbl setTextColor:whitecolor];
      //  [phoneLbl setTextColor:whitecolor];
        [backBtn setTintColor:whitecolor];
        [settingBtn setTintColor:whitecolor];
    }
    
}
- (NSInteger)numberOfPagesInSegmentedPager:(MXSegmentedPager *)segmentedPager {
    if (_selectpage == 1){
    if (delegate.buynowModuleFlag) {
        return 5;
    }else{
        return 4;
    }
    }else{
//        return 4;
        return 1;
    }
}
// Asks the data source for a title realted to a particular page of the segmented pager.
- (NSString *)segmentedPager:(MXSegmentedPager *)segmentedPager titleForSectionAtIndex:(NSInteger)index {
    if (_selectpage == 1){
    if (delegate.buynowModuleFlag) {
        return @[[delegate.languageDict valueForKey:@"my_listing"],[delegate.languageDict valueForKey:@"liked"],[delegate.languageDict valueForKey:@"followers"],[delegate.languageDict valueForKey:@"followings"],[delegate.languageDict valueForKey:@"review"]][index];
    }else{
        return @[[delegate.languageDict valueForKey:@"my_listing"],[delegate.languageDict valueForKey:@"liked"],[delegate.languageDict valueForKey:@"followers"],[delegate.languageDict valueForKey:@"followings"]][index];
    }
    }else{
        
//        return @[[delegate.languageDict valueForKey:@"my_listing"],[delegate.languageDict valueForKey:@"liked"],[delegate.languageDict valueForKey:@"followers"],[delegate.languageDict valueForKey:@"followings"]][index];
        return @[[delegate.languageDict valueForKey:@"listing"]][index];
    }
}


- (UIViewController *)segmentedPager:(MXSegmentedPager *)segmentedPager viewControllerForPageAtIndex:(NSInteger)index {
    if (_selectpage == 1){
        if (delegate.buynowModuleFlag) {
            return @[myListingPageObj,myLikesPageObj,followerPageObj,followingPageObj,reviewDetailPageObj][index];
        }else{
            return @[myListingPageObj,myLikesPageObj,followerPageObj,followingPageObj][index];
        }
    }
    else{
        //        return @[myListingPageObj,myLikesPageObj,followerPageObj,followingPageObj][index];
        return @[myListingPageObj][index];
    }
}

//- (UIViewController *)segmentedPager:(MXSegmentedPager *)segmentedPager viewControllerForPageAtIndex:(NSInteger)index {
//    if (_selectpage != nil) {
//        if (delegate.buynowModuleFlag) {
//            return @[myLikesPageObj,myListingPageObj,followerPageObj,followingPageObj,reviewDetailPageObj][index];
//        }else{
//            return @[myLikesPageObj,myListingPageObj,followerPageObj,followingPageObj][index];
//        }
//    }
//    else{
//        if (delegate.buynowModuleFlag) {
//            return @[myListingPageObj,myLikesPageObj,followerPageObj,followingPageObj,reviewDetailPageObj][index];
//        }else{
//            return @[myListingPageObj,myLikesPageObj,followerPageObj,followingPageObj][index];
//        }
//    }
//
//}

- (NSString *)segmentedPager:(MXSegmentedPager *)segmentedPager segueIdentifierForPageAtIndex:(NSInteger)index {
    return [NSString stringWithFormat:MXSeguePageIdentifierFormat, (long)index];
}


-(void) getProfileInfo
{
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
            NSError *parseError = nil;
            NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
            if(data!=nil){
                if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                {
                    NSLog(@"responseDictionary2:%@",responseDictionary);
                    dispatch_async(dispatch_get_main_queue(), ^{
                        [delegate.UserDetailArray removeAllObjects];
                        [delegate.UserDetailArray addObjectsFromArray:[delegate.defensiveClassObj profileParsing:[responseDictionary objectForKey:@"result"]]];
                        
                        [[NSUserDefaults standardUserDefaults]setObject:[[delegate.UserDetailArray objectAtIndex:0]objectForKey:@"full_name"] forKey:@"full_name"];
                        [[NSUserDefaults standardUserDefaults]setObject:[[delegate.UserDetailArray objectAtIndex:0]objectForKey:@"user_img"] forKey:@"photo"];
                        if(headerheight>300){
                            [remainFreetxt setText:[NSString stringWithFormat:@"%@",[[delegate.UserDetailArray objectAtIndex:0] objectForKey:@"remaining_free_post"]]];
                            [remainPaidtxt setText:[NSString stringWithFormat:@"%@",[[delegate.UserDetailArray objectAtIndex:0] objectForKey:@"remaining_paid_post"]]];
                        }
                        //                        if(delegate.numberTag){
                        //                            [phoneLbl setHidden:NO];
                        //                        }
                        //                        else{
                        //                            [phoneLbl setHidden:YES];
                        //                        }
                    });
                    
                }
            }
        }];
        [dataTask resume];
    }
}
-(void) loadingUserDetails:(NSString *)userId 
{
    NSLog(@"user id %@",userId);
    userIDValue =[[NSMutableArray alloc]initWithCapacity:0];
    [userIDValue addObject:[NSString stringWithFormat:@"%@",userId]];
    [delegate.userIDArray removeAllObjects];
    [delegate.userIDArray addObject:[userIDValue objectAtIndex:0]];
    [[NSUserDefaults standardUserDefaults] synchronize];
    [self getFollowedUserID];
    
    if ([[NSString stringWithFormat:@"%@",[userIDValue objectAtIndex:0]] isEqualToString:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]]) {
        isOwnProfile = true;
        headerheight = 350;
    }else{
        isOwnProfile = false;
        headerheight = 300;
    }
    
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@profile",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&user_name=",restAuth,[userIDValue objectAtIndex:0]];
    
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
                    
                    NSMutableArray * userDetailsArray = [[NSMutableArray alloc] init];
                    [userDetailsArray addObject:[responseDictionary objectForKey:@"result"]];
                    NSLog(@"responseDictionary3:%@",responseDictionary);
                    userInfoDict = [userDetailsArray objectAtIndex:0];
                    NSString *  allow_Call = [userInfoDict valueForKey:@"show_mobile_no"];
                    if ([allow_Call isEqualToString:@"true"]){
                        delegate.numberTag = YES;
                    }else{
                        delegate.numberTag = NO;
                    }
                    if (!isOwnProfile) {
                        if(delegate.numberTag){
                            [phoneLbl setHidden:NO];
                        }
                        else{
                            [phoneLbl setHidden:YES];
                        }
                    }
                    else{
                        
                    }
                    if(blockedProduct){
                        //                        dispatch_async(dispatch_get_main_queue(), ^{
                        [self showchatPopup1:TRUE];
                        //                        });
                    }
                    [self setDetailsToView];
                });
                
            }
            else if ([[[responseDictionary objectForKey:@"status"]uppercaseString]isEqualToString:@"ERROR"])
            {
                dispatch_async(dispatch_get_main_queue(), ^{
                    //                    [NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]
                    NSArray *temp = [[[[responseDictionary objectForKey:@"message"]uppercaseString]lowercaseString]componentsSeparatedByString:@" "];
                    if (![temp containsObject:@"your"]){
                        /*  //Sathish
                         UIAlertController * alert = [UIAlertController
                         alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                         message:[NSString stringWithFormat:@"%@",[responseDictionary objectForKey:@"message"]]
                         preferredStyle:UIAlertControllerStyleAlert];
                         
                         UIAlertAction* yesButton = [UIAlertAction
                         actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                         style:UIAlertActionStyleDefault
                         handler:^(UIAlertAction * action) {
                         [self.navigationController popViewControllerAnimated:NO];
                         }];
                         [alert addAction:yesButton];
                         [self presentViewController:alert animated:YES completion:nil];
                         */ //Sathish
                        backAlert = @"1";
                        if (!isOwnProfile){
                            [self showchatPopup1:TRUE];
                        }
                    }
                    else{
                        //                UIAlertController * alert = [UIAlertController
                        //                                             alertControllerWithTitle:[[responseDictionary objectForKey:@"status"]uppercaseString]
                        //                                             message:[NSString stringWithFormat:@"%@ Please press ok to signout",[responseDictionary objectForKey:@"message"]]
                        //                                             preferredStyle:UIAlertControllerStyleAlert];
                        
                        UIAlertController * alert = [UIAlertController
                                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                                     message:[NSString stringWithFormat:@"%@ Please press ok to signout",[responseDictionary objectForKey:@"message"]]
                                                     preferredStyle:UIAlertControllerStyleAlert];
                        
                        UIAlertAction* yesButton = [UIAlertAction
                                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                    style:UIAlertActionStyleDefault
                                                    handler:^(UIAlertAction * action) {
                            NSUserDefaults*defaultuser=[NSUserDefaults standardUserDefaults];
                            [defaultuser removeObjectForKey:@"USERID"];
                            [defaultuser removeObjectForKey:@"user_name"];
                            [defaultuser removeObjectForKey:@"mobile_no"];
                            [defaultuser removeObjectForKey:@"photo"];
                            [defaultuser removeObjectForKey:@"full_name"];
                            [defaultuser synchronize ];
                            //                                                [self deleteDeviceForDeviceToken];
                            delegate.tabID = 0;
                            delegate.tabViewControllerObj = [[TabViewController alloc]initWithNibName:@"TabViewController" bundle:nil];
                            delegate.navi = [[AHKNavigationController alloc]initWithRootViewController:delegate.tabViewControllerObj];
                            [delegate.navi setNavigationBarHidden:YES];
                            delegate.window.rootViewController = delegate.navi;
                            [delegate.userIDArray removeAllObjects];
                        }];
                        [alert addAction:yesButton];
                        //                UIAlertAction* noButton = [UIAlertAction
                        //                                           actionWithTitle:[delegate.languageDict objectForKey:@"cancel"]
                        //                                           style:UIAlertActionStyleDefault
                        //                                           handler:^(UIAlertAction * action) {
                        //                                               //Handle no, thanks button
                        //                                           }];
                        //                [alert addAction:noButton];
                        
                        [self presentViewController:alert animated:YES completion:nil];
                    }
                });
                
            }
        }
    }];
    [dataTask resume];
}

#pragma  mark - followerId's

-(void) getFollowedUserID
{
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@Getfollowerid",restSiteURL];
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
            NSLog(@"FOLLWER RESPONSE %@",responseDictionary);
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                dispatch_async(dispatch_get_main_queue(), ^{
                    if ([[[responseDictionary objectForKey:@"status"]uppercaseString]isEqualToString:@"TRUE"])
                    {
                        [delegate.followerIdArray removeAllObjects];
                        [delegate.followerIdArray addObjectsFromArray:[responseDictionary objectForKey:@"result"]];
                    }
                    if (!isOwnProfile) {
                        [self updateFollowInformation];
                        if ([delegate.followerIdArray containsObject:[NSString stringWithFormat:@"%@",[delegate.userIDArray objectAtIndex:0]]])
                        {
                            [followBtn setImage:[[UIImage imageNamed:@"following_red.png"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate] forState:UIControlStateNormal];
                            followBtn.tintColor = JoysaleColor;
                            
                        }else{
                            [followBtn setImage:[[UIImage imageNamed:@"unFollow.png"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate] forState:UIControlStateNormal];
                            followBtn.tintColor = headercolor;
                            
                        }
                        
                    }else{
                        settingBtn.hidden = false;
                    }
                });
                
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                [HSUtility adminDisable];
            }else if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"false"]){
                NSLog(@"show follow");
                dispatch_async(dispatch_get_main_queue(), ^{
                    if (!isOwnProfile) {
                        [self updateFollowInformation];
                        [followBtn setImage:[[UIImage imageNamed:@"unFollow.png"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate] forState:UIControlStateNormal];
                        followBtn.tintColor = headercolor;
                    }else{
                        settingBtn.hidden = false;
                    }
                });
            }
        }
    }];
    [dataTask resume];
}


#pragma  mark - Follow or unfollow Tapped

-(void) followBtnAction
{
    if([[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]!=NULL)
    {
        if ([delegate.followerIdArray containsObject:[NSString stringWithFormat:@"%@",[delegate.userIDArray objectAtIndex:0]]])
        {
            [delegate.followerIdArray removeObject:[NSString stringWithFormat:@"%@",[delegate.userIDArray objectAtIndex:0]]];
            [followBtn setImage:[[UIImage imageNamed:@"unFollow.png"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate] forState:UIControlStateNormal];
            [followBtn setTintColor:headercolor];
            NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
            NSString *urlString = [NSString stringWithFormat:@"%@Unfollowuser",restSiteURL];
            NSURL *url = [NSURL URLWithString:urlString];
            NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&follow_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[delegate.userIDArray objectAtIndex:0]];
            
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
                    NSLog(@"UNFOLLLOW REQUEST URL %@ PARAMS %@ RESPONSE:%@",urlString,userUpdate,responseDictionary);
                    
                    if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                    {
                        dispatch_async(dispatch_get_main_queue(), ^{
                            NSLog(@"Status true");
                        });
                        
                    }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                        [HSUtility adminDisable];
                    }
                }
            }];
            [dataTask resume];
            
        }
        else
        {
            [delegate.followerIdArray addObject:[NSString stringWithFormat:@"%@",[delegate.userIDArray objectAtIndex:0]]];
            [followBtn setImage:[[UIImage imageNamed:@"following_red.png"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate] forState:UIControlStateNormal];
            [followBtn setTintColor:JoysaleColor];
            
            NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
            NSString *urlString = [NSString stringWithFormat:@"%@Followuser",restSiteURL];
            NSURL *url = [NSURL URLWithString:urlString];
            NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&follow_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[delegate.userIDArray objectAtIndex:0]];
            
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
                    NSLog(@"FOLLLOW REQUEST URL %@ PARAMS %@ RESPONSE:%@",urlString,userUpdate,responseDictionary);
                    
                    if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                    {
                        dispatch_async(dispatch_get_main_queue(), ^{
                        });
                        
                    }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                        [HSUtility adminDisable];
                    }
                }
            }];
            [dataTask resume];
        }
    }else
    {
        welcomeScreen * pageObj = [[welcomeScreen alloc] initWithNibName:@"welcomeScreen" bundle:nil];
        [pageObj setModalPresentationStyle:UIModalPresentationOverFullScreen];
        
        [self.view.window.rootViewController presentViewController:pageObj animated:YES completion:nil];
        //        [self.navigationController pushViewController:pageObj animated:YES];
        //        [pageObj release];
    }
}

- (void)dealloc {
    [super dealloc];
}
@end
