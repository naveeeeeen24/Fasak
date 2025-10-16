//
//  AdvertiseDetails.m
//  HSJoysale
//
//  Created by HTS-Product on 23/07/19.
//  Copyright © 2019 Hitasoft. All rights reserved.
//

#import "AdvertiseDetails.h"

@interface AdvertiseDetails ()<UIScrollViewDelegate>

@end

@implementation AdvertiseDetails

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
    [self initialSetup];
}


-(void) viewWillAppear:(BOOL)animated{
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }else{
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [self setNeedsStatusBarAppearanceUpdate];
    
    if ([self.navigationController respondsToSelector:@selector(interactivePopGestureRecognizer)]) {
        self.navigationController.interactivePopGestureRecognizer.enabled = NO;
    }
    [self.navigationController setNavigationBarHidden:NO];
    [self barButtonFunction];
    [super viewWillAppear:YES];
    }
}

#pragma mark - config initia set up
-(void)initialSetup{
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    self.view.backgroundColor = lineviewColor;
 
    if([[[NSUserDefaults standardUserDefaults] valueForKey:@"BANNER_PRICE" ] isEqual:@0])
    {
        [self configureDesignNoGstPage];
    }
    else{
        [self configureDesignPage];
    }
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
    
    UIButton *backBtn = [UIButton buttonWithType:UIButtonTypeCustom];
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
    
    UILabel * titleName = [[[UILabel alloc]init]autorelease];
    [titleName setText:[self convertLocal:[self.adDict valueForKey:@"posted_date"] format:@"MMMM dd yyyy"]];
    [titleName setTextColor:whitecolor];
    [titleName setBackgroundColor:clearcolor];
    [titleName setFont:[UIFont fontWithName:appFontRegular size:20]];
    [titleName setFrame:CGRectMake(0,5,delegate.windowWidth,34)];
    [titleName setTextAlignment:NSTextAlignmentCenter];
    [leftNaviNaviButtonView addSubview:titleName];
    
    [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:leftNaviNaviButtonView]autorelease], nil]];
    [leftNaviNaviButtonView release];
}

#pragma mark ButtonAction
-(void) backBtnClicked{
    [self.navigationController popViewControllerAnimated:YES];
}

-(void) configureDesignNoGstPage

{
        
        dispatch_async(dispatch_get_main_queue(), ^{
            
            UIScrollView *scrlView = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight)];
            [scrlView setBackgroundColor:lineviewColor];
            scrlView.showsVerticalScrollIndicator=YES;
            scrlView.scrollEnabled=YES;
            scrlView.contentSize = CGSizeMake(0, 900);
            scrlView.userInteractionEnabled=YES;
            [self.view addSubview:scrlView];
            
            UIScrollView * imgScrollView = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 0, delegate.windowWidth, 200)];
            
                   [imgScrollView setContentSize:CGSizeMake(delegate.windowWidth*2, 200)];
                   [imgScrollView setPagingEnabled:true];
                   imgScrollView.showsVerticalScrollIndicator = NO;
                   imgScrollView.showsHorizontalScrollIndicator = NO;
                   [imgScrollView setBounces:NO];
           
                   UIImageView * webbannerImgView = [[[UIImageView alloc]init]autorelease];
                   [webbannerImgView setContentMode:UIViewContentModeScaleAspectFill];
                   webbannerImgView.layer.masksToBounds=YES;
                   [webbannerImgView setFrame:CGRectMake(0, 0, delegate.windowWidth, 200)];
                   [webbannerImgView sd_setImageWithURL:[NSURL URLWithString:[self.adDict objectForKey:@"web_banner_url"]] placeholderImage:[UIImage imageNamed:@"applogo.png"]];
                   [imgScrollView addSubview:webbannerImgView];
                   [webbannerImgView setUserInteractionEnabled:YES];
                   UITapGestureRecognizer *webimagegesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(webgesterAction:)];
           
                   [webbannerImgView addGestureRecognizer:webimagegesture];
           
                   UIImageView * appbannerImgView = [[[UIImageView alloc]init]autorelease];
                   [appbannerImgView setContentMode:UIViewContentModeScaleAspectFill];
                   appbannerImgView.layer.masksToBounds=YES;
                   [appbannerImgView setFrame:CGRectMake(delegate.windowWidth, 0, delegate.windowWidth, 200)];
                   [appbannerImgView sd_setImageWithURL:[NSURL URLWithString:[self.adDict objectForKey:@"app_banner_url"]] placeholderImage:[UIImage imageNamed:@"applogo.png"]];
                   [imgScrollView addSubview:appbannerImgView];
           
                   imgScrollView.delegate = self;
                   // [self.view addSubview:imgScrollView];
                   [scrlView addSubview:imgScrollView];
           
                   [appbannerImgView setUserInteractionEnabled:YES];
                   UITapGestureRecognizer *imagegesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(appgesterAction:)];
                   [appbannerImgView addGestureRecognizer:imagegesture];
           
           
                   UIView * countView = [[UIView alloc] init];
                   countView.frame = CGRectMake(12, 150, 70, 30);
                   countView.backgroundColor = LightBlackBGcolor;
                   countView.layer.cornerRadius = 15.0f;
                   countView.clipsToBounds = true;
           
                   UIImageView * countIcon = [[UIImageView alloc] initWithFrame:CGRectMake(10, 7.5, 15, 15)];
                   countIcon.image = [UIImage imageNamed:@"photo_count.png"];
                   countIcon.contentMode = UIViewContentModeScaleAspectFit;
                   [countView addSubview:countIcon];
           
                   galleryCountLbl = [[UILabel alloc] initWithFrame:CGRectMake(35, 0, 40, 30)];
                   galleryCountLbl.text = [NSString stringWithFormat:@"1/2"];
                   [galleryCountLbl setTextColor:[UIColor whiteColor]];
                   [galleryCountLbl setTextAlignment:NSTextAlignmentLeft];
                   [galleryCountLbl setFont:[UIFont fontWithName:appFontRegular size:18]];
                   [countView addSubview:galleryCountLbl];
                  // [self.view addSubview:countView];
                   [scrlView addSubview:countView];
            
            UIView * contentView = [[UIView alloc] initWithFrame:CGRectMake(0, countView.frame.origin.y+countView.frame.size.height, delegate.windowWidth, 800)];
            contentView.backgroundColor = whitecolor;
            [scrlView addSubview:contentView];
            
            UILabel * paidAmtLbl = [[[UILabel alloc] init] autorelease];
                    [paidAmtLbl setText:[delegate.languageDict objectForKey:@"Paid_amount"]];
                    [paidAmtLbl setFont:[UIFont fontWithName:appFontRegular size:12]];
                    [paidAmtLbl setTextColor:filterHeadercolor];
                    [paidAmtLbl setFrame:CGRectMake(10, 20, delegate.windowWidth-20, 20)];
                    [contentView addSubview:paidAmtLbl];
            
                    UILabel * priceLbl = [[[UILabel alloc] init] autorelease];
                    [priceLbl setText:[NSString stringWithFormat:@"%@%@",[self.adDict valueForKey:@"currency_symbol"],[self.adDict valueForKey:@"price"]]];
                    [priceLbl setFont:[UIFont fontWithName:appFontRegular size:18]];
                    [priceLbl setTextColor:headercolor];
                    [priceLbl setFrame:CGRectMake(10, 38, delegate.windowWidth-20, 30)];
                    [contentView addSubview:priceLbl];
            
           // transaction id
                   UILabel * transactionidLbl = [[[UILabel alloc] init] autorelease];
                   [transactionidLbl setText:[delegate.languageDict objectForKey:@"Transaction_id"]];
                   [transactionidLbl setFont:[UIFont fontWithName:appFontRegular size:12]];
                   [transactionidLbl setTextColor:filterHeadercolor];
                   [transactionidLbl setFrame:CGRectMake(10, 80, delegate.windowWidth-20, 20)];
                   [contentView addSubview:transactionidLbl];
           
                   UILabel * idLbl = [[[UILabel alloc] init] autorelease];
                   [idLbl setText:[self.adDict valueForKey:@"transaction_id"]];
                   [idLbl setFont:[UIFont fontWithName:appFontRegular size:18]];
                   [idLbl setTextColor:headercolor];
                   [idLbl setFrame:CGRectMake(10, 98, delegate.windowWidth-20, 30)];
                   [contentView addSubview:idLbl];
           
                   //validity
                   UILabel * validityLbl = [[[UILabel alloc] init] autorelease];
                   [validityLbl setText:[delegate.languageDict objectForKey:@"up_to"]];
                   [validityLbl setFont:[UIFont fontWithName:appFontRegular size:12]];
                   [validityLbl setTextColor:filterHeadercolor];
                   [validityLbl setFrame:CGRectMake(10, 140, delegate.windowWidth-20, 20)];
                   [contentView addSubview:validityLbl];
           
                   UILabel * valdity = [[[UILabel alloc] init] autorelease];
                   [valdity setText:[NSString stringWithFormat:@"%@ to %@",[self convertLocal:[self.adDict valueForKey:@"start_date"] format:@"MMMM dd yyyy"],[self convertLocal:[self.adDict valueForKey:@"end_date"] format:@"MMMM dd yyyy"]]];
                   [valdity setFont:[UIFont fontWithName:appFontRegular size:18]];
                   [valdity setTextColor:headercolor];
                   [valdity setFrame:CGRectMake(10, 158, delegate.windowWidth-20, 30)];
                   [contentView addSubview:valdity];
            
     
                // Banner id
                 UILabel * bannerID_TitleLbl = [[[UILabel alloc] init] autorelease];
                 [bannerID_TitleLbl setText:[delegate.languageDict objectForKey:@"banner_id"]]; // BANNER ID
                 [bannerID_TitleLbl setFont:[UIFont fontWithName:appFontRegular size:12]];
                 [bannerID_TitleLbl setTextColor:filterHeadercolor];
                 [bannerID_TitleLbl setFrame:CGRectMake(10, 200, delegate.windowWidth-20, 20)];
                 [contentView addSubview:bannerID_TitleLbl];
         
                 UILabel * bannerID_ValueLbl = [[[UILabel alloc] init] autorelease];
                 [bannerID_ValueLbl setText:[self.adDict valueForKey:@"banner_id"]];
                 [bannerID_ValueLbl setFont:[UIFont fontWithName:appFontRegular size:18]];
                 [bannerID_ValueLbl setTextColor:headercolor];
                 [bannerID_ValueLbl setFrame:CGRectMake(10, 218, delegate.windowWidth-20, 30)];
                 [contentView addSubview:bannerID_ValueLbl];
           
                   //status
                   UILabel * statusLbl = [[[UILabel alloc] init] autorelease];
                   [statusLbl setText:[delegate.languageDict objectForKey:@"Status"]];
                   [statusLbl setFont:[UIFont fontWithName:appFontRegular size:12]];
                   [statusLbl setTextColor:filterHeadercolor];
                   [statusLbl setFrame:CGRectMake(10, 260/*200*/, delegate.windowWidth-20, 20)];
                   [contentView addSubview:statusLbl];
           
                   UILabel * status = [[[UILabel alloc] init] autorelease];
                   [status setFont:[UIFont fontWithName:appFontRegular size:18]];
                   if ([[self.adDict valueForKey:@"approve_status"] isEqualToString:@"approved"]){
                       [status setTextColor:green_color];
                       [status setText:[delegate.languageDict valueForKey:@"approved"]];
                   }else if ([[self.adDict valueForKey:@"approve_status"] isEqualToString:@"Pending"]){
                       [status setTextColor:bluecolor];
                       [status setText:[delegate.languageDict valueForKey:@"pending"]];
                   }else{
                       [status setTextColor:redcolor];
                       [status setText:[[self.adDict valueForKey:@"approve_status"] capitalizedString]];
                   }
                   [status setFrame:CGRectMake(10, 268/*218*/, delegate.windowWidth-20, 30)];
                   [contentView addSubview:status];
                  // [self.view addSubview:contentView];
           
            //promotion price
            UILabel * promotionPriceLbl = [[[UILabel alloc] init] autorelease];
            [promotionPriceLbl setText:@"BANNER PRICE"];
            [promotionPriceLbl setFont:[UIFont fontWithName:appFontRegular size:12]];
            [promotionPriceLbl setTextColor:filterHeadercolor];
            [promotionPriceLbl setFrame:CGRectMake(10, 310/*266*/, delegate.windowWidth-20, 20)];
            [contentView addSubview:promotionPriceLbl];
    
            UILabel * promoteprice = [[[UILabel alloc] init] autorelease];
            [promoteprice setText:[NSString stringWithFormat:@"%@%@",[self.adDict valueForKey:@"currency_symbol"],[self.adDict valueForKey:@"tot_price"]]];
            [promoteprice setFont:[UIFont fontWithName:appFontRegular size:18]];
            [promoteprice setTextColor:headercolor];
            [promoteprice setFrame:CGRectMake(10, 328/*284*/, delegate.windowWidth-20, 30)];
            [contentView addSubview:promoteprice];
           
                   if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
                       [statusLbl setTextAlignment:NSTextAlignmentRight];
                       [status setTextAlignment:NSTextAlignmentRight];
                       [valdity setTextAlignment:NSTextAlignmentRight];
                        [validityLbl setTextAlignment:NSTextAlignmentRight];
                        [idLbl setTextAlignment:NSTextAlignmentRight];
                        [transactionidLbl setTextAlignment:NSTextAlignmentRight];
                       // [priceLbl setTextAlignment:NSTextAlignmentRight];
                        [paidAmtLbl setTextAlignment:NSTextAlignmentRight];

                   }
          
        });
   
}

-(void)configureDesignPage
{
    
    dispatch_async(dispatch_get_main_queue(), ^{
    
        
        UIScrollView *scrlView = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight)];
        [scrlView setBackgroundColor:lineviewColor];
        scrlView.showsVerticalScrollIndicator=YES;
        scrlView.scrollEnabled=YES;
        //scrollsize
        scrlView.contentSize = CGSizeMake(0, 900);
        scrlView.userInteractionEnabled=YES;
        [self.view addSubview:scrlView];
        
        UIScrollView * imgScrollView = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 0, delegate.windowWidth, 200)];
        
               [imgScrollView setContentSize:CGSizeMake(delegate.windowWidth*2, 200)];
               [imgScrollView setPagingEnabled:true];
               imgScrollView.showsVerticalScrollIndicator = NO;
               imgScrollView.showsHorizontalScrollIndicator = NO;
               [imgScrollView setBounces:NO];
       
               UIImageView * webbannerImgView = [[[UIImageView alloc]init]autorelease];
               [webbannerImgView setContentMode:UIViewContentModeScaleAspectFill];
               webbannerImgView.layer.masksToBounds=YES;
               [webbannerImgView setFrame:CGRectMake(0, 0, delegate.windowWidth, 200)];
               [webbannerImgView sd_setImageWithURL:[NSURL URLWithString:[self.adDict objectForKey:@"web_banner_url"]] placeholderImage:[UIImage imageNamed:@"applogo.png"]];
               [imgScrollView addSubview:webbannerImgView];
               [webbannerImgView setUserInteractionEnabled:YES];
               UITapGestureRecognizer *webimagegesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(webgesterAction:)];
       
               [webbannerImgView addGestureRecognizer:webimagegesture];
       
               UIImageView * appbannerImgView = [[[UIImageView alloc]init]autorelease];
               [appbannerImgView setContentMode:UIViewContentModeScaleAspectFill];
               appbannerImgView.layer.masksToBounds=YES;
               [appbannerImgView setFrame:CGRectMake(delegate.windowWidth, 0, delegate.windowWidth, 200)];
               [appbannerImgView sd_setImageWithURL:[NSURL URLWithString:[self.adDict objectForKey:@"app_banner_url"]] placeholderImage:[UIImage imageNamed:@"applogo.png"]];
               [imgScrollView addSubview:appbannerImgView];
       
               imgScrollView.delegate = self;
               // [self.view addSubview:imgScrollView];
               [scrlView addSubview:imgScrollView];
       
               [appbannerImgView setUserInteractionEnabled:YES];
               UITapGestureRecognizer *imagegesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(appgesterAction:)];
               [appbannerImgView addGestureRecognizer:imagegesture];
       
       
               UIView * countView = [[UIView alloc] init];
               countView.frame = CGRectMake(12, 150, 70, 30);
               countView.backgroundColor = LightBlackBGcolor;
               countView.layer.cornerRadius = 15.0f;
               countView.clipsToBounds = true;
       
               UIImageView * countIcon = [[UIImageView alloc] initWithFrame:CGRectMake(10, 7.5, 15, 15)];
               countIcon.image = [UIImage imageNamed:@"photo_count.png"];
               countIcon.contentMode = UIViewContentModeScaleAspectFit;
               [countView addSubview:countIcon];
       
               galleryCountLbl = [[UILabel alloc] initWithFrame:CGRectMake(35, 0, 40, 30)];
               galleryCountLbl.text = [NSString stringWithFormat:@"1/2"];
               [galleryCountLbl setTextColor:[UIColor whiteColor]];
               [galleryCountLbl setTextAlignment:NSTextAlignmentLeft];
               [galleryCountLbl setFont:[UIFont fontWithName:appFontRegular size:18]];
               [countView addSubview:galleryCountLbl];
              // [self.view addSubview:countView];
               [scrlView addSubview:countView];
        
         contentView = [[UIView alloc] initWithFrame:CGRectMake(0, countView.frame.origin.y+countView.frame.size.height, delegate.windowWidth, 800)];
        contentView.backgroundColor = whitecolor;
        [scrlView addSubview:contentView];
        
        UILabel * paidAmtLbl = [[[UILabel alloc] init] autorelease];
                [paidAmtLbl setText:[delegate.languageDict objectForKey:@"Paid_amount"]];
                [paidAmtLbl setFont:[UIFont fontWithName:appFontRegular size:12]];
                [paidAmtLbl setTextColor:filterHeadercolor];
                [paidAmtLbl setFrame:CGRectMake(10, 20, delegate.windowWidth-20, 20)];
                [contentView addSubview:paidAmtLbl];
        
                UILabel * priceLbl = [[[UILabel alloc] init] autorelease];
                [priceLbl setText:[NSString stringWithFormat:@"%@%@",[self.adDict valueForKey:@"currency_symbol"],[self.adDict valueForKey:@"price"]]];
                [priceLbl setFont:[UIFont fontWithName:appFontRegular size:18]];
                [priceLbl setTextColor:headercolor];
                [priceLbl setFrame:CGRectMake(10, 38, delegate.windowWidth-20, 30)];
                [contentView addSubview:priceLbl];
        
       // transaction id
               UILabel * transactionidLbl = [[[UILabel alloc] init] autorelease];
               [transactionidLbl setText:[delegate.languageDict objectForKey:@"Transaction_id"]];
               [transactionidLbl setFont:[UIFont fontWithName:appFontRegular size:12]];
               [transactionidLbl setTextColor:filterHeadercolor];
               [transactionidLbl setFrame:CGRectMake(10, 80, delegate.windowWidth-20, 20)];
               [contentView addSubview:transactionidLbl];
       
               UILabel * idLbl = [[[UILabel alloc] init] autorelease];
               [idLbl setText:[self.adDict valueForKey:@"transaction_id"]];
               [idLbl setFont:[UIFont fontWithName:appFontRegular size:18]];
               [idLbl setTextColor:headercolor];
               [idLbl setFrame:CGRectMake(10, 98, delegate.windowWidth-20, 30)];
               [contentView addSubview:idLbl];
       
               //validity
               UILabel * validityLbl = [[[UILabel alloc] init] autorelease];
               [validityLbl setText:[delegate.languageDict objectForKey:@"up_to"]];
               [validityLbl setFont:[UIFont fontWithName:appFontRegular size:12]];
               [validityLbl setTextColor:filterHeadercolor];
               [validityLbl setFrame:CGRectMake(10, 140, delegate.windowWidth-20, 20)];
               [contentView addSubview:validityLbl];
       
               UILabel * valdity = [[[UILabel alloc] init] autorelease];
               [valdity setText:[NSString stringWithFormat:@"%@ to %@",[self convertLocal:[self.adDict valueForKey:@"start_date"] format:@"MMMM dd yyyy"],[self convertLocal:[self.adDict valueForKey:@"end_date"] format:@"MMMM dd yyyy"]]];
               [valdity setFont:[UIFont fontWithName:appFontRegular size:18]];
               [valdity setTextColor:headercolor];
               [valdity setFrame:CGRectMake(10, 158, delegate.windowWidth-20, 30)];
               [contentView addSubview:valdity];
        
            
            // Banner id
             UILabel * bannerID_TitleLbl = [[[UILabel alloc] init] autorelease];
             [bannerID_TitleLbl setText:[delegate.languageDict objectForKey:@"banner_id"]]; // BANNER ID
             [bannerID_TitleLbl setFont:[UIFont fontWithName:appFontRegular size:12]];
             [bannerID_TitleLbl setTextColor:filterHeadercolor];
             [bannerID_TitleLbl setFrame:CGRectMake(10, 200, delegate.windowWidth-20, 20)];
             [contentView addSubview:bannerID_TitleLbl];
     
             UILabel * bannerID_ValueLbl = [[[UILabel alloc] init] autorelease];
             [bannerID_ValueLbl setText:[self.adDict valueForKey:@"banner_id"]];
             [bannerID_ValueLbl setFont:[UIFont fontWithName:appFontRegular size:18]];
             [bannerID_ValueLbl setTextColor:headercolor];
             [bannerID_ValueLbl setFrame:CGRectMake(10, 218, delegate.windowWidth-20, 30)];
             [contentView addSubview:bannerID_ValueLbl];
   
       
               //status
               UILabel * statusLbl = [[[UILabel alloc] init] autorelease];
               [statusLbl setText:[delegate.languageDict objectForKey:@"Status"]];
               [statusLbl setFont:[UIFont fontWithName:appFontRegular size:12]];
               [statusLbl setTextColor:filterHeadercolor];
               [statusLbl setFrame:CGRectMake(10, 260/*200*/, delegate.windowWidth-20, 20)];
               [contentView addSubview:statusLbl];
       
               UILabel * status = [[[UILabel alloc] init] autorelease];
               [status setFont:[UIFont fontWithName:appFontRegular size:18]];
               if ([[self.adDict valueForKey:@"approve_status"] isEqualToString:@"approved"]){
                   [status setTextColor:green_color];
                   [status setText:[delegate.languageDict valueForKey:@"approved"]];
               }else if ([[self.adDict valueForKey:@"approve_status"] isEqualToString:@"Pending"]){
                   [status setTextColor:bluecolor];
                   [status setText:[delegate.languageDict valueForKey:@"pending"]];
               }else{
                   [status setTextColor:redcolor];
                   [status setText:[[self.adDict valueForKey:@"approve_status"] capitalizedString]];
               }
               [status setFrame:CGRectMake(10, 278/*218*/, delegate.windowWidth-20, 30)];
               [contentView addSubview:status];
              // [self.view addSubview:contentView];
       
        
               //promotion price
               UILabel * promotionPriceLbl = [[[UILabel alloc] init] autorelease];
               [promotionPriceLbl setText:@"BANNER PRICE"];
               [promotionPriceLbl setFont:[UIFont fontWithName:appFontRegular size:12]];
               [promotionPriceLbl setTextColor:filterHeadercolor];
               [promotionPriceLbl setFrame:CGRectMake(10, 320/*266*/, delegate.windowWidth-20, 20)];
               [contentView addSubview:promotionPriceLbl];
       
               UILabel * promoteprice = [[[UILabel alloc] init] autorelease];
               [promoteprice setText:[NSString stringWithFormat:@"%@%@",[self.adDict valueForKey:@"currency_symbol"],[self.adDict valueForKey:@"promotion_price"]]];
               [promoteprice setFont:[UIFont fontWithName:appFontRegular size:18]];
               [promoteprice setTextColor:headercolor];
               [promoteprice setFrame:CGRectMake(10, 338/*284*/, delegate.windowWidth-20, 30)];
               [contentView addSubview:promoteprice];
       
        
        NSMutableArray *taxArray = [[NSMutableArray alloc] init];
        [taxArray addObjectsFromArray:[_adDict objectForKey:@"percentage_details"]];
        NSLog(@"Tax array=> %@", taxArray);
        
        int y = 384/*332*/;
        UILabel * taxLbl;
        UILabel * taxTxt = nil;
        
        for(NSString *obj in taxArray)
        {
            NSLog(@"i==> %@",obj);
            
               taxLbl = [[[UILabel alloc] init] autorelease];
               [taxLbl setText:[obj valueForKey:@"name"]];
               [taxLbl setFont:[UIFont fontWithName:appFontRegular size:14]];
               [taxLbl setTextColor:filterHeadercolor];
               [taxLbl setFrame:CGRectMake(10, y, delegate.windowWidth-20, 20)];
               [contentView addSubview:taxLbl];

               taxTxt = [[[UILabel alloc] init] autorelease];
               [taxTxt setText:[NSString stringWithFormat:@"%@%@",[self.adDict valueForKey:@"currency_symbol"],[obj valueForKey:@"percentage"]]];
               [taxTxt setFont:[UIFont fontWithName:appFontRegular size:18]];
               [taxTxt setTextColor:headercolor];
               [taxTxt setFrame:CGRectMake(10, taxLbl.frame.origin.y+18, delegate.windowWidth-20, 30)];
               [contentView addSubview:taxTxt];
           
               y= y+66;
            
        }
        
        if([taxArray count]!=0)
        {
               //overall paid amt
               UILabel * overallLbl = [[[UILabel alloc] init] autorelease];
               [overallLbl setText:@"Over all paid amount"];
               [overallLbl setFont:[UIFont fontWithName:appFontRegular size:14]];
               [overallLbl setTextColor:filterHeadercolor];
               [overallLbl setFrame:CGRectMake(10, taxTxt.frame.size.height+taxTxt.frame.origin.y+10, delegate.windowWidth-20, 20)];
       
              // [overallLbl setFrame:CGRectMake(10, 530, delegate.windowWidth-20, 20)];
               [contentView addSubview:overallLbl];
       
               UILabel * overallAmt = [[[UILabel alloc] init] autorelease];
               [overallAmt setText:[NSString stringWithFormat:@"%@%@",[self.adDict valueForKey:@"currency_symbol"],[self.adDict valueForKey:@"tot_price"]]];
               [overallAmt setFont:[UIFont fontWithName:appFontRegular size:18]];
               [overallAmt setTextColor:headercolor];
               [overallAmt setFrame:CGRectMake(10, overallLbl.frame.origin.y+18, delegate.windowWidth-20, 30)];
               [contentView addSubview:overallAmt];
        }
        

        
        
               if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
                   [statusLbl setTextAlignment:NSTextAlignmentRight];
                   [status setTextAlignment:NSTextAlignmentRight];
                   [valdity setTextAlignment:NSTextAlignmentRight];
                    [validityLbl setTextAlignment:NSTextAlignmentRight];
                    [idLbl setTextAlignment:NSTextAlignmentRight];
                    [transactionidLbl setTextAlignment:NSTextAlignmentRight];
                    [priceLbl setTextAlignment:NSTextAlignmentRight];
                    [paidAmtLbl setTextAlignment:NSTextAlignmentRight];

               }
            
    });
//
//        UIScrollView * imgScrollView = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 0, delegate.windowWidth, 200)];
//        [imgScrollView setContentSize:CGSizeMake(delegate.windowWidth*2, 200)];
//        [imgScrollView setPagingEnabled:true];
//        imgScrollView.showsVerticalScrollIndicator = NO;
//        imgScrollView.showsHorizontalScrollIndicator = NO;
//        [imgScrollView setBounces:NO];
//
//        UIImageView * webbannerImgView = [[[UIImageView alloc]init]autorelease];
//        [webbannerImgView setContentMode:UIViewContentModeScaleAspectFill];
//        webbannerImgView.layer.masksToBounds=YES;
//        [webbannerImgView setFrame:CGRectMake(0, 0, delegate.windowWidth, 200)];
//        [webbannerImgView sd_setImageWithURL:[NSURL URLWithString:[self.adDict objectForKey:@"web_banner_url"]] placeholderImage:[UIImage imageNamed:@"applogo.png"]];
//        [imgScrollView addSubview:webbannerImgView];
//        [webbannerImgView setUserInteractionEnabled:YES];
//        UITapGestureRecognizer *webimagegesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(webgesterAction:)];
//
//        [webbannerImgView addGestureRecognizer:webimagegesture];
//
//        UIImageView * appbannerImgView = [[[UIImageView alloc]init]autorelease];
//        [appbannerImgView setContentMode:UIViewContentModeScaleAspectFill];
//        appbannerImgView.layer.masksToBounds=YES;
//        [appbannerImgView setFrame:CGRectMake(delegate.windowWidth, 0, delegate.windowWidth, 200)];
//        [appbannerImgView sd_setImageWithURL:[NSURL URLWithString:[self.adDict objectForKey:@"app_banner_url"]] placeholderImage:[UIImage imageNamed:@"applogo.png"]];
//        [imgScrollView addSubview:appbannerImgView];
//
//        imgScrollView.delegate = self;
//        // [self.view addSubview:imgScrollView];
//        [scrlView addSubview:imgScrollView];
//
//        [appbannerImgView setUserInteractionEnabled:YES];
//        UITapGestureRecognizer *imagegesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(appgesterAction:)];
//        [appbannerImgView addGestureRecognizer:imagegesture];
//
//
//        UIView * countView = [[UIView alloc] init];
//        countView.frame = CGRectMake(12, 150, 70, 30);
//        countView.backgroundColor = LightBlackBGcolor;
//        countView.layer.cornerRadius = 15.0f;
//        countView.clipsToBounds = true;
//
//        UIImageView * countIcon = [[UIImageView alloc] initWithFrame:CGRectMake(10, 7.5, 15, 15)];
//        countIcon.image = [UIImage imageNamed:@"photo_count.png"];
//        countIcon.contentMode = UIViewContentModeScaleAspectFit;
//        [countView addSubview:countIcon];
//
//        galleryCountLbl = [[UILabel alloc] initWithFrame:CGRectMake(35, 0, 40, 30)];
//        galleryCountLbl.text = [NSString stringWithFormat:@"1/2"];
//        [galleryCountLbl setTextColor:[UIColor whiteColor]];
//        [galleryCountLbl setTextAlignment:NSTextAlignmentLeft];
//        [galleryCountLbl setFont:[UIFont fontWithName:appFontRegular size:18]];
//        [countView addSubview:galleryCountLbl];
//       // [self.view addSubview:countView];
//        [scrlView addSubview:countView];
//
//        UIView * contentView = [[UIView alloc] initWithFrame:CGRectMake(0, 200, delegate.windowWidth, 600)];
//        contentView.backgroundColor = whitecolor;

    
}

#pragma  mark - Scroll Delegate

-(void) scrollViewDidScroll:(UIScrollView *)scrollView
{
        int page;
        CGFloat pageWidth = scrollView.frame.size.width;
        page = floor((scrollView.contentOffset.x - pageWidth / 2) / pageWidth)+1;
    if (scrollView.contentOffset.x >= delegate.windowWidth) {
        galleryCountLbl.text = [NSString stringWithFormat:@"2/2"];
    }else{
        galleryCountLbl.text = [NSString stringWithFormat:@"1/2"];
    }
    
    
}
#pragma mark - View Item image
-(void)appgesterAction:(UITapGestureRecognizer *) sender
{
    NSMutableArray * array = [[NSMutableArray new] autorelease];
    [array addObject:[self.adDict objectForKey:@"app_banner_url"]];
    [array addObject:[self.adDict objectForKey:@"web_banner_url"]];

    NSMutableArray *photosarray = [[NSMutableArray new] autorelease];
    [photosarray addObjectsFromArray:[IDMPhoto photosWithURLs:array]];
    IDMPhotoBrowser *browser = [[[IDMPhotoBrowser alloc] initWithPhotos:photosarray] autorelease];
    browser.delegate = self;
    browser.displayCounterLabel = YES;
    browser.displayActionButton = YES;
//    [browser.doneButton setTitle:[delegate.languageDict objectForKey:@"Done"] forState:UIControlStateNormal];
//    [browser.doneButton setTitle:[delegate.languageDict objectForKey:@"Done"] forState:UIControlStateSelected];
    [self.view.window.rootViewController presentViewController:browser animated:YES completion:nil];
}

#pragma mark - View Item image
-(void)webgesterAction:(UITapGestureRecognizer *) sender
{
    NSMutableArray * array = [[NSMutableArray new] autorelease];
    [array addObject:[self.adDict objectForKey:@"web_banner_url"]];
    [array addObject:[self.adDict objectForKey:@"app_banner_url"]];
    
    NSMutableArray *photosarray = [[NSMutableArray new] autorelease];
    [photosarray addObjectsFromArray:[IDMPhoto photosWithURLs:array]];
    IDMPhotoBrowser *browser = [[[IDMPhotoBrowser alloc] initWithPhotos:photosarray] autorelease];
    browser.delegate = self;
    browser.displayCounterLabel = YES;
    browser.displayActionButton = YES;
//    [browser.doneButton setTitle:[delegate.languageDict objectForKey:@"Done"] forState:UIControlStateNormal];
//    [browser.doneButton setTitle:[delegate.languageDict objectForKey:@"Done"] forState:UIControlStateSelected];
    [self.view.window.rootViewController presentViewController:browser animated:YES completion:nil];
}
-(NSString *)convertLocal:(NSString *)strDate format:(NSString *)format
{
    NSDateFormatter *dtFormat = [[NSDateFormatter alloc] init];
    [dtFormat setDateFormat:@"yyyy-MM-dd"]; //'T'HH:mm:ss.SSSZ
    [dtFormat setTimeZone:[NSTimeZone timeZoneWithAbbreviation:@"UTC"]];
    NSDate *aDate = [dtFormat dateFromString:strDate];
    
    [dtFormat setDateFormat:format];
    [dtFormat setTimeZone:[NSTimeZone systemTimeZone]];
    
    return [dtFormat stringFromDate:aDate];
}

@end
