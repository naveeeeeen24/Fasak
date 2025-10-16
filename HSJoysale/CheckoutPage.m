//
//  CheckoutPage.m
//  HSJoysale
//
//  Created by HiatsoftMac1 on 01/10/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//

#import "CheckoutPage.h"
#import "selectShipping.h"
#import "OrderScrollPage.h"

@interface CheckoutPage ()

@end

@implementation CheckoutPage

- (void)viewDidLoad
{
    //Initialization
    
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    //Appearance
    
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [self.navigationController setNavigationBarHidden:NO];

     [self loadingClientToken];
    //Properties
    UILabel *viewlabel = [[UILabel alloc] init];
    [viewlabel setFrame:CGRectMake(0, 0,delegate.windowWidth, 1)];
    [viewlabel setBackgroundColor:lineviewColor];
    [footerView addSubview:viewlabel];
    
    [MainView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-64)];
    [checkoutTableview reloadData];
    [checkoutTableview setBackgroundColor:BackGroundColor];
    [backBtn setEnabled:YES];
    [payButton.titleLabel setFont:ButtonFont];
    [payButton.layer setCornerRadius:3];
    [payButton.layer setMasksToBounds:YES];
    [payButton setTitle:[delegate.languageDict objectForKey:@"checkout"] forState:UIControlStateNormal];
    paymentFlag = NO;
    [payButton setBackgroundColor:AppThemeColor];
    [payButton setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
    //Fuction call
    [self barButtonFunction];
    [self loadingIndicator];
    [self startLoading];
//    statusBarView = [UIView new];
//    [statusBarView setFrame:CGRectMake(0, -64, delegate.windowWidth, 20)];
//    if(is_iPhoneX)
//    {
//        [statusBarView setFrame:CGRectMake(0, -145, delegate.windowWidth, 44)];
//
//    }
//    [statusBarView setBackgroundColor:AppThemeColor];
//    [self.view addSubview:statusBarView];
   
    [super viewDidLoad];
}
- (UIStatusBarStyle)preferredStatusBarStyle
{
    
    return UIStatusBarStyleLightContent;
}
-(void) viewWillAppear:(BOOL)animated
{
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }else{

    [self setNeedsStatusBarAppearanceUpdate];
    
    if (is_iPhoneX) {
        footerView.frame = CGRectMake(0, delegate.windowHeight-160, delegate.windowWidth, 80);
        payButton.frame = CGRectMake(10, 10, delegate.windowWidth-20, 40);        
        checkoutTableview.frame =  CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-160);
        [MainView addSubview:footerView];
        [MainView addSubview:checkoutTableview];
    }

    //Appearance
    [backBtn setEnabled:YES];
    if(paymentFlag){
        [self performSelectorOnMainThread:@selector(startLoading) withObject:nil waitUntilDone:YES];
        [backBtn setEnabled:NO];
    }
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [self.navigationController setNavigationBarHidden:NO];
    [checkoutTableview reloadData];
    }
}
#pragma mark - for backNavigation
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldBeRequiredToFailByGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer
{
    return YES;
}
#pragma mark - Navigation Items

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
        negativeSpacer.width = -10;
    }
    backBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [backBtn setBackgroundColor:clearcolor];
    [backBtn setTag:1000];
    [backBtn setFrame:CGRectMake(0+[HSUtility adjustablePadding],2,45,40)];
    backBtn.imageEdgeInsets = UIEdgeInsetsMake(8, 0, 8, 0);
    [backBtn setImage:[UIImage imageNamed:@"back_btnitem.png"] forState:UIControlStateNormal];
    [backBtn setImage:[UIImage imageNamed:@"back_btnitem.png"] forState:UIControlStateHighlighted];
    [backBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [backBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [backBtn addTarget:self action:@selector(backBtnClicked) forControlEvents:UIControlEventTouchUpInside];
    [leftNaviNaviButtonView addSubview:backBtn];
    
    UILabel * titlelabel = [[[UILabel alloc]init]autorelease];
    [titlelabel setText:[delegate.languageDict objectForKey:@"checkout"]];
    [titlelabel setTextColor:whitecolor];
    [titlelabel setBackgroundColor:clearcolor];
    [titlelabel setFont:[UIFont fontWithName:appFontRegular size:20]];
    [titlelabel setFrame:CGRectMake(55+[HSUtility adjustablePadding],5,delegate.windowWidth-110,34)];
    [titlelabel setTextAlignment:NSTextAlignmentLeft];
    [leftNaviNaviButtonView addSubview:titlelabel];
    
    
    [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:leftNaviNaviButtonView]autorelease], nil]];
    [leftNaviNaviButtonView release];
}

-(void) backBtnClicked
{
    delegate.offerPayment = NO;
    [self.navigationController popViewControllerAnimated:YES];
}


#pragma mark - Loading Progresswheel Initialize

-(void) loadingIndicator
{
    _multiColorLoader=[[BLMultiColorLoader alloc]init];
    _multiColorLoader.lineWidth = 4.0;
    _multiColorLoader.colorArray = [NSArray arrayWithObjects:JoysaleColor, nil];
    [_multiColorLoader setFrame:CGRectMake((delegate.windowWidth/2)-15, (delegate.windowHeight-150)/2, 30, 30)];
    [_multiColorLoader startAnimation];
    [self.view addSubview:_multiColorLoader];
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
}
-(void) startLoading
{
    [_multiColorLoader setHidden:NO];
    [_multiColorLoader startAnimation];
    [self.view setUserInteractionEnabled:NO];
}
-(void) stopLoading
{
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
    [self.view setUserInteractionEnabled:YES];
}

#pragma mark - client token Parsing

-(void)loadingClientToken
{
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@braintreeClientToken",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSArray * currency =[[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"item"] objectForKey:@"currency_code"] componentsSeparatedByString:@"-"];
        NSString *userUpdate =[NSString stringWithFormat:@"%@&currency_code=%@",restAuth,[currency objectAtIndex:1]];
        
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
                        [self stopLoading];
                        self.braintreeClient = [responseDictionary objectForKey:@"token"];
                    });
                    
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                }else
                {
                    [self stopLoading];
                }
            }
        }];
        [dataTask resume];
}

-(void) redirecttoSelectShipping
{
    NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
    if ([defaultuser objectForKey:@"USERID"]!=NULL)
    {
        selectShipping * ShowAddressPageObj = [[selectShipping alloc]init];
        [ShowAddressPageObj redirecttoCheckout:@"checkout"];
        [self.navigationController pushViewController:ShowAddressPageObj animated:YES];
        [ShowAddressPageObj release];
    }
}

#pragma mark - TableViewDataSource
-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 1;
}


-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    if(indexPath.row==0){
        return 277;
    }else if(indexPath.row==1){
        CGSize nicknameLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"address"] objectForKey:@"nickname"] font:[UIFont fontWithName:appFontBold size:delegate.titleSize] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
        CGSize fullnameLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"address"] objectForKey:@"name"] font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
        CGSize address1LblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"address"] objectForKey:@"address1"] font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
        CGSize address2LblSuggestedSize;
        if([[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"address"] objectForKey:@"address2"] length]!=0){
            address2LblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize: [[[delegate.buynowArray objectAtIndex:0] objectForKey:@"address"] objectForKey:@"address2"] font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
        }else{
            address2LblSuggestedSize = CGSizeMake(0, 0);
        }
        CGSize cityLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"address"] objectForKey:@"city"] font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
        CGSize stateLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"address"] objectForKey:@"state"] font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
        CGSize countryLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"address"] objectForKey:@"country"] font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
        CGSize phonenoLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"address"] objectForKey:@"phone"] font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
        
       
        
        CGFloat height =  nicknameLblSuggestedSize.height
        + fullnameLblSuggestedSize.height
        + address1LblSuggestedSize.height
        + address2LblSuggestedSize.height
        + cityLblSuggestedSize.height
        + stateLblSuggestedSize.height
        + countryLblSuggestedSize.height
        + phonenoLblSuggestedSize.height+70;
        if([[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"address"] objectForKey:@"address2"] length]!=0){
            return height+65;
        }else{
            return height+60;
        }
    }else if(indexPath.row==2){
        return 200;
    }
    return 5;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return 3;
}
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    static NSString *cellIdentifier = @"cellIdentifier";
    
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
    
    if (cell == nil)
    {
        cell = [[[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault
                                       reuseIdentifier:cellIdentifier] autorelease];
    }
    [cell setSelectionStyle:UITableViewCellSelectionStyleNone];
    [[cell.contentView subviews] makeObjectsPerformSelector:@selector(removeFromSuperview)];
    NSLog(@"delegate.buynowArray:%@",[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"item"] objectForKey:@"id"]);
    
    UIView * contentView = [[[UIView alloc] init] autorelease];
    [contentView setBackgroundColor:whitecolor];
    [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, 450)];
    
    if(indexPath.row==0){
        [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, 275)];
        
        UIImageView * Itemimage = [[[UIImageView alloc]init]autorelease];
        [Itemimage setContentMode:UIViewContentModeScaleAspectFill];
        Itemimage.layer.masksToBounds=YES;
        [Itemimage setFrame:CGRectMake(0, 0, delegate.windowWidth, 200)];
        [Itemimage sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"item"]objectForKey:@"photos"]objectAtIndex:0] objectForKey:@"item_url_main_350"]]] placeholderImage:[UIImage imageNamed:@"applogo.png"]];
        [contentView addSubview:Itemimage];
        
        UILabel * itemLabel = [[[UILabel alloc] init] autorelease];
        

        
        [itemLabel setText:[delegate attributestringtostring:[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"item"] objectForKey:@"item_title"]]];
        [itemLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
        [itemLabel setTextColor:headercolor];
        [itemLabel setFrame:CGRectMake(20, 205, delegate.windowWidth-40, 35)];
        [contentView addSubview:itemLabel];
        
        NSArray * currency =[[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"item"] objectForKey:@"currency_code"] componentsSeparatedByString:@"-"];
        NSString * currencyformat = [NSString stringWithFormat:@"%@ ",[currency objectAtIndex:0]];
        
        UILabel * pricelabel = [[[UILabel alloc] init] autorelease];
        if (delegate.offerPayment)
        {
            [pricelabel setText:[NSString stringWithFormat:@"%@ %.2f",currencyformat,[delegate.offer_price doubleValue]]];
        }
        else
        {
            [pricelabel setText:[NSString stringWithFormat:@"%@ %.2f",currencyformat,[[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"item"] objectForKey:@"price"] doubleValue]]];
        }
        
        [pricelabel setFont:[UIFont fontWithName:appFontBold size:22]];
        [pricelabel setTextColor:headercolor];
        [pricelabel setFrame:CGRectMake(20, 235, delegate.windowWidth-40, 30)];
        [contentView addSubview:pricelabel];
        
        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [itemLabel setTextAlignment:NSTextAlignmentRight];
            [pricelabel setTextAlignment:NSTextAlignmentRight];
        }
    }else if(indexPath.row==1){
        [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, 450)];
        UILabel * sellernameLbl = [[[UILabel alloc] init] autorelease];
        [sellernameLbl setText:[NSString stringWithFormat:@"%@ :",[delegate.languageDict objectForKey:@"sellername"]]];
        [sellernameLbl setFont:[UIFont fontWithName:appFontRegular size:12]];
        [sellernameLbl setTextColor:filterHeadercolor];
        [sellernameLbl setFrame:CGRectMake(20, 5, delegate.windowWidth-40, 20)];
        [contentView addSubview:sellernameLbl];
        
        UILabel * sellerLabel = [[[UILabel alloc] init] autorelease];
        [sellerLabel setText:[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"item"] objectForKey:@"seller_name"]];
        [sellerLabel setFont:[UIFont fontWithName:appFontRegular size:18]];
        [sellerLabel setTextColor:headercolor];
        [sellerLabel setFrame:CGRectMake(20, 25, delegate.windowWidth-40, 20)];
        [contentView addSubview:sellerLabel];
        
        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [sellernameLbl setTextAlignment:NSTextAlignmentRight];
            [sellerLabel setTextAlignment:NSTextAlignmentRight];
        }
        
        UIView *lineviewFour = [[[UIView alloc] init] autorelease];
        [lineviewFour setBackgroundColor:BackGroundColor];
        [lineviewFour setFrame:CGRectMake(20, 50, delegate.windowWidth-40, 0.5)];
        [contentView addSubview:lineviewFour];
        {
            UILabel * deliveradrsLbl = [[[UILabel alloc] init] autorelease];
            [deliveradrsLbl setText:[NSString stringWithFormat:@"%@ :",[delegate.languageDict objectForKey:@"deliveryaddress"]]];
            [deliveradrsLbl setFont:[UIFont fontWithName:appFontRegular size:12]];
            [deliveradrsLbl setTextColor:filterHeadercolor];
            [deliveradrsLbl setFrame:CGRectMake(20, 60, 175, 20)];
            [contentView addSubview:deliveradrsLbl];
            
            UIButton * changeaddBtn = [UIButton buttonWithType:UIButtonTypeCustom];
            [changeaddBtn setBackgroundColor:headercolor];
            [changeaddBtn setTag:1000];
            [changeaddBtn setTitleColor:whitecolor forState:UIControlStateNormal];
            [changeaddBtn.layer setCornerRadius:3];
            [changeaddBtn.layer setMasksToBounds:YES];
            [changeaddBtn setTitle:[delegate.languageDict objectForKey:@"change"] forState:UIControlStateNormal];
            [changeaddBtn.titleLabel setAdjustsFontSizeToFitWidth:YES];

            [changeaddBtn setFrame:CGRectMake(delegate.windowWidth-(changeaddBtn.intrinsicContentSize.width+40),60,changeaddBtn.intrinsicContentSize.width+30,30)];
            [changeaddBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:14]];
            [changeaddBtn addTarget:self action:@selector(redirecttoSelectShipping) forControlEvents:UIControlEventTouchUpInside];
            [contentView addSubview:changeaddBtn];
            
            if([delegate.languageSelected isEqualToString:@"Arabic"]){
                [deliveradrsLbl setTextAlignment:NSTextAlignmentRight];
                [deliveradrsLbl setFrame:CGRectMake(delegate.windowWidth-200, 60, 175, 20)];
                [changeaddBtn setFrame:CGRectMake(10,53,changeaddBtn.intrinsicContentSize.width+30,30)];
            }
            
            UILabel * nicknameLbl = [[[UILabel alloc]init]autorelease];
            nicknameLbl.backgroundColor = clearcolor;
            [nicknameLbl setFont:[UIFont fontWithName:appFontBold size:delegate.normalText]];
            nicknameLbl.lineBreakMode = NSLineBreakByWordWrapping;
            nicknameLbl.numberOfLines = 0;
            [nicknameLbl setTextColor:AppTextColor];
            [contentView addSubview:nicknameLbl];
            
            UILabel * fullnameLbl = [[[UILabel alloc]init]autorelease];
            fullnameLbl.backgroundColor = clearcolor;
            [fullnameLbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
            fullnameLbl.lineBreakMode = NSLineBreakByWordWrapping;
            fullnameLbl.numberOfLines = 0;
            [fullnameLbl setTextColor:filterHeadercolor];
            [contentView addSubview:fullnameLbl];
            
            UILabel * address1Lbl = [[[UILabel alloc]init]autorelease];
            address1Lbl.backgroundColor = clearcolor;
            [address1Lbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
            address1Lbl.lineBreakMode = NSLineBreakByWordWrapping;
            address1Lbl.numberOfLines = 0;
            [address1Lbl setTextColor:filterHeadercolor];
            [contentView addSubview:address1Lbl];
            
            UILabel * address2Lbl = [[[UILabel alloc]init]autorelease];
            address2Lbl.backgroundColor = clearcolor;
            [address2Lbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
            address2Lbl.lineBreakMode = NSLineBreakByWordWrapping;
            address2Lbl.numberOfLines = 0;
            [address2Lbl setTextColor:filterHeadercolor];
            [contentView addSubview:address2Lbl];
            
            UILabel * cityLbl = [[[UILabel alloc]init]autorelease];
            cityLbl.backgroundColor = clearcolor;
            [cityLbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
            cityLbl.lineBreakMode = NSLineBreakByWordWrapping;
            cityLbl.numberOfLines = 0;
            [cityLbl setTextColor:filterHeadercolor];
            [contentView addSubview:cityLbl];
            
            UILabel * stateLbl = [[[UILabel alloc]init]autorelease];
            stateLbl.backgroundColor = clearcolor;
            [stateLbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
            stateLbl.lineBreakMode = NSLineBreakByWordWrapping;
            stateLbl.numberOfLines = 0;
            [stateLbl setTextColor:filterHeadercolor];
            [contentView addSubview:stateLbl];
            
            UILabel * countryLbl = [[[UILabel alloc]init]autorelease];
            countryLbl.backgroundColor = clearcolor;
            [countryLbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
            countryLbl.lineBreakMode = NSLineBreakByWordWrapping;
            countryLbl.numberOfLines = 0;
            [countryLbl setTextColor:filterHeadercolor];
            [contentView addSubview:countryLbl];
            
            UILabel * phonenoLbl = [[[UILabel alloc]init]autorelease];
            phonenoLbl.backgroundColor = clearcolor;
            [phonenoLbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
            phonenoLbl.lineBreakMode = NSLineBreakByWordWrapping;
            phonenoLbl.numberOfLines = 0;
            [phonenoLbl setTextColor:filterHeadercolor];
            [contentView addSubview:phonenoLbl];
            
            
            
            [nicknameLbl setText:[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"address"] objectForKey:@"nickname"]];
            [fullnameLbl setText:[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"address"] objectForKey:@"name"]];
            [address1Lbl setText:[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"address"] objectForKey:@"address1"]];
            [address2Lbl setText:[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"address"] objectForKey:@"address2"]];
            [cityLbl setText:[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"address"] objectForKey:@"city"]];
            [stateLbl setText:[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"address"] objectForKey:@"state"]];
            [countryLbl setText:[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"address"] objectForKey:@"country"]];
            [phonenoLbl setText:[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"address"] objectForKey:@"phone"]];
            
            CGSize nicknameLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:nicknameLbl.text font:[UIFont fontWithName:appFontBold size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
            CGSize fullnameLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:fullnameLbl.text font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
            CGSize address1LblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:address1Lbl.text font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
            CGSize address2LblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize: address2Lbl.text font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
            CGSize cityLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:cityLbl.text font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
            CGSize stateLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:stateLbl.text font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
            CGSize countryLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:countryLbl.text font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
            CGSize phonenoLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:phonenoLbl.text font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
            
            [nicknameLbl setFrame:CGRectMake(20,80,delegate.windowWidth-40,nicknameLblSuggestedSize.height+5)];
            [fullnameLbl setFrame:CGRectMake(20,nicknameLbl.frame.origin.y+nicknameLbl.frame.size.height+2,delegate.windowWidth-40,fullnameLblSuggestedSize.height+5)];
            [address1Lbl setFrame:CGRectMake(20,fullnameLbl.frame.origin.y+fullnameLbl.frame.size.height+2,delegate.windowWidth-40,address1LblSuggestedSize.height+5)];
            if(address2Lbl.text.length!=0){
                [address2Lbl setFrame:CGRectMake(20,address1Lbl.frame.origin.y+address1Lbl.frame.size.height+2,delegate.windowWidth-40,address2LblSuggestedSize.height+5)];
            }else{
                [address2Lbl setFrame:CGRectMake(20,address1Lbl.frame.origin.y+address1Lbl.frame.size.height+2,delegate.windowWidth-40,0)];
            }
            [cityLbl setFrame:CGRectMake(20,address2Lbl.frame.origin.y+address2Lbl.frame.size.height+2,delegate.windowWidth-40,cityLblSuggestedSize.height+5)];
            [stateLbl setFrame:CGRectMake(20,cityLbl.frame.origin.y+cityLbl.frame.size.height+2,delegate.windowWidth-40,stateLblSuggestedSize.height+5)];
            [countryLbl setFrame:CGRectMake(20,stateLbl.frame.origin.y+stateLbl.frame.size.height+2,delegate.windowWidth-40,countryLblSuggestedSize.height+5)];
            [phonenoLbl setFrame:CGRectMake(20,countryLbl.frame.origin.y+countryLbl.frame.size.height+2,delegate.windowWidth-40,phonenoLblSuggestedSize.height+5)];
            if([delegate.languageSelected isEqualToString:@"Arabic"]){
                [nicknameLbl setTextAlignment:NSTextAlignmentRight];
                [fullnameLbl setTextAlignment:NSTextAlignmentRight];
                [address1Lbl setTextAlignment:NSTextAlignmentRight];
                [address2Lbl setTextAlignment:NSTextAlignmentRight];
                [cityLbl setTextAlignment:NSTextAlignmentRight];
                [stateLbl setTextAlignment:NSTextAlignmentRight];
                [countryLbl setTextAlignment:NSTextAlignmentRight];
                [phonenoLbl setTextAlignment:NSTextAlignmentRight];
            }
            [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, phonenoLbl.frame.origin.y+phonenoLbl.frame.size.height+3)];

        }
        
    }else{
        [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, 200)];
        UILabel * pricedetlabel = [[[UILabel alloc] init] autorelease];
        [pricedetlabel setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"pricedetails"]]];
        [pricedetlabel setFont:[UIFont fontWithName:appFontRegular size:12]];
        [pricedetlabel setTextColor:filterHeadercolor];
        [pricedetlabel setFrame:CGRectMake(20, 0, delegate.windowWidth-40, 50)];
        [contentView addSubview:pricedetlabel];
        
        UILabel * pricelabel = [[[UILabel alloc] init] autorelease];
        [pricelabel setText:[NSString stringWithFormat:@"%@",[[delegate.languageDict objectForKey:@"price"] uppercaseString]]];
        [pricelabel setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
        [pricelabel setTextColor:headercolor];
        [pricelabel setFrame:CGRectMake(20, 50, delegate.windowWidth-40, 50)];
        [contentView addSubview:pricelabel];
        NSArray * currency =[[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"item"] objectForKey:@"currency_code"] componentsSeparatedByString:@"-"];
        NSString * currencyformat = [NSString stringWithFormat:@"%@ ",[currency objectAtIndex:0]];
        
        UILabel * priceamtlabel = [[[UILabel alloc] init] autorelease];
        if (delegate.offerPayment)
        {
            [priceamtlabel setText:[NSString stringWithFormat:@"%@ %.2f",currencyformat,[delegate.offer_price doubleValue]]];
        }
        else
        {
        [priceamtlabel setText:[NSString stringWithFormat:@"%@ %.2f",currencyformat,[[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"item"] objectForKey:@"price"] doubleValue]]];
        }
        [priceamtlabel setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
        [priceamtlabel setTextAlignment:NSTextAlignmentRight];
        [priceamtlabel setTextColor:headercolor];
        [priceamtlabel setFrame:CGRectMake((delegate.windowWidth/2)-20, 50, delegate.windowWidth/2, 50)];
        [contentView addSubview:priceamtlabel];
        
        
        UIView *lineview = [[[UIView alloc] init] autorelease];
        [lineview setBackgroundColor:BackGroundColor];
        [lineview setFrame:CGRectMake(20, 50, delegate.windowWidth-40, 1)];
        [contentView addSubview:lineview];
        
        UILabel * shippinglabel = [[[UILabel alloc] init] autorelease];
        [shippinglabel setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"shippingfee"]]];
        [shippinglabel setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
        [shippinglabel setTextColor:headercolor];
        [shippinglabel setFrame:CGRectMake(20, 100, delegate.windowWidth-40, 50)];
        [contentView addSubview:shippinglabel];
        
        UILabel * shippingamtlabel = [[[UILabel alloc] init] autorelease];
        [shippingamtlabel setText:[NSString stringWithFormat:@"%@ %.2f",currencyformat,[[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"item"] objectForKey:@"shipping_cost"] doubleValue]]];
        [shippingamtlabel setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
        [shippingamtlabel setTextAlignment:NSTextAlignmentRight];
        [shippingamtlabel setTextColor:headercolor];
        [shippingamtlabel setFrame:CGRectMake((delegate.windowWidth/2)-20, 100, delegate.windowWidth/2, 50)];
        [contentView addSubview:shippingamtlabel];
        
        UIView *lineviewone = [[[UIView alloc] init] autorelease];
        [lineviewone setBackgroundColor:BackGroundColor];
        [lineviewone setFrame:CGRectMake(20, 100, delegate.windowWidth-40, 1)];
        [contentView addSubview:lineviewone];
        
        UILabel * ordertotlabel = [[[UILabel alloc] init] autorelease];
        [ordertotlabel setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"ordertotal"]]];
        [ordertotlabel setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
        [ordertotlabel setTextColor:headercolor];
        [ordertotlabel setFrame:CGRectMake(20, 150, delegate.windowWidth-40, 50)];
        [contentView addSubview:ordertotlabel];
        NSLog(@"%@ %@",[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"item"] objectForKey:@"shipping_cost"],[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"item"] objectForKey:@"price"]);
        
        UILabel * ordertotamtlabel = [[[UILabel alloc] init] autorelease];
        [ordertotamtlabel setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
        [ordertotamtlabel setTextAlignment:NSTextAlignmentRight];
        [ordertotamtlabel setTextColor:headercolor];
        [ordertotamtlabel setFrame:CGRectMake((delegate.windowWidth/2)-20, 150, delegate.windowWidth/2, 50)];
        [contentView addSubview:ordertotamtlabel];
        
        NSNumber *a = [[[delegate.buynowArray objectAtIndex:0] objectForKey:@"item"] objectForKey:@"shipping_cost"];
        NSString *a1 = [NSString stringWithFormat:@"%@",a];
        NSNumber *p = [[[delegate.buynowArray objectAtIndex:0] objectForKey:@"item"] objectForKey:@"price"];
        NSString *p1 ;
        if (delegate.offerPayment)
        {
            p1 = delegate.offer_price;
        }
        else
        {
           p1= [NSString stringWithFormat:@"%@",p];
        }
        NSString *p2 = [p1 stringByReplacingOccurrencesOfString:@
                        "," withString:@""];
        double c = [a1 doubleValue] + [p2 doubleValue];
        NSLog(@"%.02f",c);
        
        //float total =[[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"item"] objectForKey:@"shipping_cost"] floatValue]+[[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"item"] objectForKey:@"price"] floatValue];
        
        NSString * ordertotal = [NSString stringWithFormat:@"%.02f",c];
        [ordertotamtlabel setText:[NSString stringWithFormat:@"%@ %@",currencyformat,ordertotal]];

        
        
        UIView *lineviewtwo = [[[UIView alloc] init] autorelease];
        [lineviewtwo setBackgroundColor:BackGroundColor];
        [lineviewtwo setFrame:CGRectMake(20, 150, delegate.windowWidth-40, 1)];
        [contentView addSubview:lineviewtwo];
        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [pricedetlabel setTextAlignment:NSTextAlignmentRight];
            [pricelabel setTextAlignment:NSTextAlignmentRight];
            [priceamtlabel setTextAlignment:NSTextAlignmentLeft];
            [shippinglabel setTextAlignment:NSTextAlignmentRight];
            [shippingamtlabel setTextAlignment:NSTextAlignmentLeft];
            [ordertotlabel setTextAlignment:NSTextAlignmentRight];
            [ordertotamtlabel setTextAlignment:NSTextAlignmentLeft];
            [priceamtlabel setFrame:CGRectMake(20, 50, delegate.windowWidth/2, 50)];
            [shippinglabel setFrame:CGRectMake(20, 100, delegate.windowWidth-40, 50)];
            [shippingamtlabel setFrame:CGRectMake(20, 100, delegate.windowWidth/2, 50)];
            [ordertotlabel setFrame:CGRectMake(20, 150, delegate.windowWidth-40, 50)];
            [ordertotamtlabel setFrame:CGRectMake(20, 150, delegate.windowWidth/2, 50)];
        }
        
    }
    [cell.contentView setBackgroundColor:BackGroundColor];
    [cell.contentView addSubview:contentView];
    
    return cell;
    
}



#pragma mark TableViewDelegate
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
}
#pragma mark - Button Action
#pragma mark  Payment Action
- (IBAction)payBtnTapped:(id)sender {
    [self braintreePay];
}
-(void) braintreePay
{
    if(paymentFlag){
        
    }else{

        // Create a BTDropInViewController
//        BTDropInRequest *request = [[BTDropInRequest alloc] init];
//        BTDropInController *dropIn = [[BTDropInController alloc] initWithAuthorization:self.braintreeClient request:request handler:^(BTDropInController * _Nonnull controller, BTDropInResult * _Nullable result, NSError * _Nullable error)
//                                      {
//                                          
//                                          
//                                          if (error != nil) {
//
//                                          }
//                                          else if (result.canceled)
//                                          {
//                                              [self stopLoading];
//                                              [self dismissViewControllerAnimated:YES completion:nil];
//;
//                                          } else
//                                          {
//                                              [self stopLoading];
//                                              paymentFlag = YES;
//                                              [self dismissViewControllerAnimated:YES completion:nil];
//                                              [self postNonceToServer:result.paymentMethod.nonce];
//                                              // request.applePayDisabled = NO;
//                                              // Use the BTDropInResult properties to update your UI
//                                              // result.paymentOptionType
//                                              // result.paymentMethod
//                                              // result.paymentIcon
//                                              // result.paymentDescription
//                                          }
//                                      }];
//        [self presentViewController:dropIn animated:YES completion:nil];
    }
}

#pragma mark payment Cancel

- (void)userDidCancelPayment
{
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [self.navigationController setNavigationBarHidden:NO];
    [self.navigationController popViewControllerAnimated:YES];
}

//- (void)dropInViewControllerDidCancel:(__unused BTDropInViewController *)viewController {
//    [delegate.tabViewControllerObj.tabBarController dismissViewControllerAnimated:YES completion:nil];
//}
//
//#pragma mark payment Success
//
//- (void)dropInViewController:(BTDropInViewController *)viewController
//  didSucceedWithTokenization:(BTPaymentMethodNonce *)paymentMethodNonce {
//    // Send payment method nonce to your server for processing
////    [self dismissViewControllerAnimated:YES completion:nil];
//    paymentFlag = YES;
//    [self.navigationController popViewControllerAnimated:YES];
//    [self postNonceToServer:paymentMethodNonce.nonce];
//}

- (void)postNonceToServer:(NSString *)paymentMethodNonce
{
    [self performSelectorOnMainThread:@selector(startLoading) withObject:nil waitUntilDone:YES];

    [backBtn setEnabled:NO];
    NSArray * currencycode = [[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"item"] objectForKey:@"currency_code"] componentsSeparatedByString: @"-"];
    NSString* csymbol = [currencycode objectAtIndex: 1];
    NSNumber *a = [[[delegate.buynowArray objectAtIndex:0] objectForKey:@"item"] objectForKey:@"shipping_cost"];
    NSString *a1 = [NSString stringWithFormat:@"%@",a];
    NSNumber *p = [[[delegate.buynowArray objectAtIndex:0] objectForKey:@"item"] objectForKey:@"price"];
    NSString *p1 ;
    if (delegate.offerPayment)
    {
        p1 = delegate.offer_price;
    }
    else
    {
        p1= [NSString stringWithFormat:@"%@",p];
    }
    NSString *p2 = [p1 stringByReplacingOccurrencesOfString:@
                    "," withString:@""];
    double c = [a1 doubleValue] + [p2 doubleValue];
    NSLog(@"%.02f",c);
    
    //float total =[[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"item"] objectForKey:@"shipping_cost"] floatValue]+[[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"item"] objectForKey:@"price"] floatValue];
    
    NSString * ordertotal = [NSString stringWithFormat:@"%.02f",c];

    if (delegate.offerPayment)
    {
        [self buynowPayment:apiusername api_password:apipassword user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] item_id:[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"item"] objectForKey:@"id"] shipping_id:[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"address"] objectForKey:@"shippingid"] merchant_id:[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"item"] objectForKey:@"seller_id"] currency_code:csymbol nonce:paymentMethodNonce item_price:delegate.offer_price shipping_fee:[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"item"] objectForKey:@"shipping_cost"] order_total:ordertotal];
    }
    else
    {
        [self buynowPayment:apiusername api_password:apipassword user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] item_id:[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"item"] objectForKey:@"id"] shipping_id:[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"address"] objectForKey:@"shippingid"] merchant_id:[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"item"] objectForKey:@"seller_id"] currency_code:csymbol nonce:paymentMethodNonce item_price:[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"item"] objectForKey:@"price"] shipping_fee:[[[delegate.buynowArray objectAtIndex:0] objectForKey:@"item"] objectForKey:@"shipping_cost"] order_total:ordertotal];
    }
}

-(void)buynowPayment:(NSString *)api_username api_password:(NSString *)api_password user_id:(NSString *)user_id item_id:(NSString *)item_id shipping_id:(NSString *)shipping_id merchant_id:(NSString *)merchant_id currency_code:(NSString *)currency_code nonce:(NSString *)nonce item_price:(NSString *)item_price shipping_fee:(NSString *)shipping_fee order_total:(NSString *)order_total 
{
    NSLog(@"api_username:%@ api_password:%@ user_id:%@ item_id:%@ shipping_id:%@ merchant_id:%@ currency_code:%@ nonce:%@ item_price:%@ shipping_fee:%@ order_total:%@ offer_id:%@",api_username,api_password,user_id,item_id,shipping_id, merchant_id,currency_code,nonce,item_price,shipping_fee,order_total,delegate.offer_id);
    
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@buynowPayment",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&item_id=%@&shipping_id=%@&merchant_id=%@&currency_code=%@&nonce=%@&item_price=%@&shipping_fee=%@&order_total=%@&offer_id=%@",restAuth,user_id,item_id,shipping_id,merchant_id,currency_code,nonce,item_price,shipping_fee,order_total,delegate.offer_id];
        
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
                        
                        UIAlertController * alert = [UIAlertController
                                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"success"]
                                                     message:[delegate.languageDict objectForKey:@"ordered_successfully"]
                                                     preferredStyle:UIAlertControllerStyleAlert];
                        UIAlertAction* yesButton = [UIAlertAction
                                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                    style:UIAlertActionStyleDefault
                                                    handler:^(UIAlertAction * action) {
                                                        delegate.promoteProduct=@"YES";
                                                        delegate.offerPayment = NO;
                                                        OrderScrollPage * OrderScrollPageObj = [[OrderScrollPage alloc]init];
                                                        [self.navigationController pushViewController:OrderScrollPageObj animated:YES];
                                                        [OrderScrollPageObj release];
                                                    }];
                        [alert addAction:yesButton];
                        [self presentViewController:alert animated:YES completion:nil];
                
                    });
                    
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                }else
                {
                    [self stopLoading];
                    [backBtn setEnabled:YES];
                }
            }
        }];
        [dataTask resume];
}





#pragma mark - dealloc / memorywarning
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
