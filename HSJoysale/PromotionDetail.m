//
//  PromotionDetail.m
//  HSJoysale
//
//  Created by HiatsoftMac1 on 27/06/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//
/*
 * Login user show promotion product information here,
 * This page will call when user click his own promoted product click promote detail
 * Then Profile page> my promotion> urgent,ad,expire tab click any promotion this page will call.
 */

#import "PromotionDetail.h"
#import "createPromotion.h"

@interface PromotionDetail ()

@end

@implementation PromotionDetail

- (void)viewDidLoad {
    
    //Initialization
    
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    
    //Appearance

    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [self.navigationController setNavigationBarHidden:NO];
    [footerView setHidden:YES];
    
    //Properties
    UILabel *viewlabel = [[UILabel alloc] init];
    [viewlabel setFrame:CGRectMake(0, 0,delegate.windowWidth, 1)];
    [viewlabel setBackgroundColor:lineviewColor];
    [footerView addSubview:viewlabel];
    
    [MainView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight)];

    [promoteDetailTableview reloadData];
    [promoteDetailTableview setBackgroundColor:BackGroundColor];
    [backBtn setEnabled:YES];
//    [repromoteBtn.titleLabel setFont:ButtonFont];
//    [repromoteBtn.layer setCornerRadius:3];
//    [repromoteBtn.layer setMasksToBounds:YES];
//    [repromoteBtn setTitle:[delegate.languageDict objectForKey:@"repromote_your_list"] forState:UIControlStateNormal];
//    [repromoteBtn setBackgroundColor:AppThemeColor];
    
    //Fuction call
    email = [[delegate.UserDetailArray objectAtIndex:0] objectForKey:@"email"];
    [self loadingIndicator];
    [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
    [self barButtonFunction];
    //    [self checkRepromoteCondition];
    [super viewDidLoad];
}
- (void)viewDidAppear:(BOOL)animated {
    
    NSLog(@"viewDidAppear home");

    [super viewDidAppear:animated];
    
    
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
    //Appearance
    [self setNeedsStatusBarAppearanceUpdate];

    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [self.navigationController setNavigationBarHidden:NO];
    
    if([productDetail count]>0){
        [promoteDetailTableview setHidden:NO];
        [self checkRepromoteCondition];
        [self performSelectorInBackground:@selector(stopLoading) withObject:nil];

    }else{
        [promoteDetailTableview setHidden:YES];
    }
        [backBtn setEnabled:YES];
        
    }
    
}
//ads

-(NSString *) changedate : (NSString *) date
{
    NSString * replacemnth=@"";
    replacemnth=[date stringByReplacingOccurrencesOfString:[date substringToIndex:3] withString:[delegate.languageDict objectForKey:[date substringToIndex:3]]];
    return replacemnth;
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
    
    UIImageView * userImg = [[[UIImageView alloc] init] autorelease];
    [userImg setBackgroundColor:clearcolor];
    [userImg sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[NSUserDefaults standardUserDefaults]objectForKey:@"photo"]]]placeholderImage:[UIImage imageNamed:@"profilelogo.png"]];
    [userImg setFrame:CGRectMake(45+[HSUtility adjustablePadding], 0, 40, 40)];
    [userImg setContentMode:UIViewContentModeScaleAspectFill];
    userImg.layer.masksToBounds=YES;
    userImg.layer.cornerRadius=20;
    [leftNaviNaviButtonView addSubview:userImg];
    
    UILabel * usernamelbl = [[[UILabel alloc]init]autorelease];
    [usernamelbl setText:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"]];
    [usernamelbl setTextColor:whitecolor];
    [usernamelbl setBackgroundColor:clearcolor];
    [usernamelbl setFont:[UIFont fontWithName:appFontRegular size:20]];
    [usernamelbl setFrame:CGRectMake(100+[HSUtility adjustablePadding],5,delegate.windowWidth-110,34)];
    [usernamelbl setTextAlignment:NSTextAlignmentLeft];
    [leftNaviNaviButtonView addSubview:usernamelbl];
    
   /* if([delegate.languageSelected isEqualToString:@"Arabic"]){
        [usernamelbl setTextAlignment:NSTextAlignmentRight];
        [userImg setFrame:CGRectMake(delegate.windowWidth-50+[HSUtility adjustablePadding], 0, 40, 40)];
        [usernamelbl setFrame:CGRectMake(55,5,delegate.windowWidth-110,34)];
    }*/
    [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:leftNaviNaviButtonView]autorelease], nil]];
    [leftNaviNaviButtonView release];
}
#pragma mark - for backNavigation
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldBeRequiredToFailByGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer
{
    return YES;
}
-(void) backBtnClicked
{
    [self.navigationController popViewControllerAnimated:YES];
}

#pragma mark - Loading Progresswheel Initialize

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
    [promoteDetailTableview setHidden:YES];
}
-(void) stopLoading
{
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
    [promoteDetailTableview setHidden:NO];
}
#pragma mark TableViewDataSource
-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 1;
}


-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    if(![[type uppercaseString] isEqualToString:@"URGENT"]){
        return 800+100;
    }
    else{
        return 750+100;
    }
    
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    if(productDetail.count!=0){
    return 1;
    }else{
        return 0;
    }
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
    [cell setSelectionStyle:UITableViewCellSelectionStyleNone];
    [[cell.contentView subviews] makeObjectsPerformSelector:@selector(removeFromSuperview)];
    
    UIView * contentView = [[[UIView alloc] init] autorelease];
    [contentView setBackgroundColor:whitecolor];
    [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, 800)];
    
    UIImageView * Itemimage = [[[UIImageView alloc]init]autorelease];
    [Itemimage setContentMode:UIViewContentModeScaleAspectFill];
    Itemimage.layer.masksToBounds=YES;
    [Itemimage setFrame:CGRectMake(0, 0, delegate.windowWidth, 200)];
    //[Itemimage sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@/%@/%@",appimageURL,[[productDetail objectAtIndex:0] objectForKey:@"item_id"],[[productDetail objectAtIndex:0] objectForKey:@"item_image"]]] placeholderImage:[UIImage imageNamed:@"applogo.png"]];
    
    NSDictionary *promotions = productDetail[0]; // Get the first dictionary from the array
    NSString *cat_imgstr = promotions[@"resized_image_url"];
    [Itemimage sd_setImageWithURL:[NSURL URLWithString:cat_imgstr] placeholderImage:[UIImage imageNamed:@"applogo.png"]];
    [contentView addSubview:Itemimage];
    
    UILabel * itemLabel = [[[UILabel alloc] init] autorelease];
    [itemLabel setText:[[productDetail objectAtIndex:0] objectForKey:@"item_name"]];
    [itemLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
    [itemLabel setTextColor:headercolor];
    [itemLabel setFrame:CGRectMake(14, 200, delegate.windowWidth-40, 50)];
    [contentView addSubview:itemLabel];
    
    UILabel * idLabel = [[[UILabel alloc] init] autorelease];
    [idLabel setText:@"Advertisement ID"];
    [idLabel setFont:[UIFont fontWithName:appFontRegular size:12]];
    [idLabel setTextColor:filterHeadercolor];
    [idLabel setFrame:CGRectMake(14, 250, 125, 20)];
    [contentView addSubview:idLabel];
    
    UILabel * idValLabel = [[[UILabel alloc] init] autorelease];
    [idValLabel setText:[NSString stringWithFormat:@"%@",[[productDetail objectAtIndex:0] objectForKey:@"item_id"]]];
    [idValLabel setFont:[UIFont fontWithName:appFontRegular size:18]];
    [idValLabel setTextColor:headercolor];
    [idValLabel setFrame:CGRectMake(14, 270, 125, 20)];
    [contentView addSubview:idValLabel];
    
    UILabel * PromotionTypeLbl = [[[UILabel alloc] init] autorelease];
    [PromotionTypeLbl setText:[NSString stringWithFormat:@"%@ :",[delegate.languageDict objectForKey:@"Promotion_type"]]];
    [PromotionTypeLbl setFont:[UIFont fontWithName:appFontRegular size:12]];
    [PromotionTypeLbl setTextColor:filterHeadercolor];
    [PromotionTypeLbl setFrame:CGRectMake(14, 300, 125, 20)];
    [contentView addSubview:PromotionTypeLbl];
    
    UILabel * typeLabel = [[[UILabel alloc] init] autorelease];
    [typeLabel setText:[[productDetail objectAtIndex:0] objectForKey:@"promotion_name"]];
    [typeLabel setFont:[UIFont fontWithName:appFontRegular size:18]];
    [typeLabel setTextColor:NameColor];
    [typeLabel setFrame:CGRectMake(14, 320, 125, 20)];
    [contentView addSubview:typeLabel];
    if([[[productDetail objectAtIndex:0] objectForKey:@"promotion_name"] isEqualToString:@"urgent"]){
        [typeLabel setText:[delegate.languageDict objectForKey:@"urgent"]];

    }
    else if([[[productDetail objectAtIndex:0] objectForKey:@"promotion_name"] isEqualToString:@"adds"]){
        [typeLabel setText:[delegate.languageDict objectForKey:@"adds"]];
    }

    
    
    UILabel * TransactionLbl = [[[UILabel alloc] init] autorelease];
    [TransactionLbl setText:[NSString stringWithFormat:@"%@ :",[delegate.languageDict objectForKey:@"Transaction_id"]]];
    [TransactionLbl setFont:[UIFont fontWithName:appFontRegular size:12]];
    [TransactionLbl setTextColor:filterHeadercolor];
    [TransactionLbl setFrame:CGRectMake(14, 350, delegate.windowWidth-40, 20)];
    [contentView addSubview:TransactionLbl];
    
    UILabel * TransactionIDLbl = [[[UILabel alloc] init] autorelease];
    [TransactionIDLbl setText:[[productDetail objectAtIndex:0] objectForKey:@"transaction_id"]];
    [TransactionIDLbl setFont:[UIFont fontWithName:appFontRegular size:18]];
    [TransactionIDLbl setTextColor:headercolor];
    [TransactionIDLbl setFrame:CGRectMake(15, 370, delegate.windowWidth-40, 20)];
    [contentView addSubview:TransactionIDLbl];
    
   

    UILabel * statusLbl = [[[UILabel alloc] init] autorelease];
    [statusLbl setText:[NSString stringWithFormat:@"%@ :",[delegate.languageDict objectForKey:@"Status"]]];
    [statusLbl setFont:[UIFont fontWithName:appFontRegular size:12]];
    [statusLbl setTextColor:filterHeadercolor];
    [statusLbl setFrame:CGRectMake(14, TransactionIDLbl.frame.origin.y+TransactionIDLbl.frame.size.height+10, delegate.windowWidth-40, 20)];
    [contentView addSubview:statusLbl];
    
    
    UILabel * StatusText = [[[UILabel alloc] init] autorelease];
    [StatusText setText:[[productDetail objectAtIndex:0] objectForKey:@"status"]];
    [StatusText setFont:[UIFont fontWithName:appFontRegular size:18]];
    [StatusText setTextColor:StatusBlueTextColor];
    [StatusText setFrame:CGRectMake(14, statusLbl.frame.origin.y+statusLbl.frame.size.height+5, delegate.windowWidth-40, 20)];
    [contentView addSubview:StatusText];
    if([[[productDetail objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"Live"]){
        [StatusText setText:[delegate.languageDict objectForKey:@"Live"]];
    }else if([[[productDetail objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"Expired"]){
        [StatusText setText:[delegate.languageDict objectForKey:@"expired"]];
    }else{
        
    }
    
    UILabel * ValidLabel = [[[UILabel alloc] init] autorelease];
    [ValidLabel setText:[NSString stringWithFormat:@"%@ :",@"Premium Ad Validity"]];
    
    if([[type uppercaseString] isEqualToString:@"URGENT"]){
        [ValidLabel setText:[NSString stringWithFormat:@"%@ :",@"VALIDITY PERIOD"]];

    }
    [ValidLabel setFont:[UIFont fontWithName:appFontRegular size:12]];
    [ValidLabel setTextColor:filterHeadercolor];
    [ValidLabel setFrame:CGRectMake(14, StatusText.frame.origin.y+StatusText.frame.size.height+5, delegate.windowWidth-40, 0)];
    [contentView addSubview:ValidLabel];
    
    

    UILabel * DateLabel = [[[UILabel alloc] init] autorelease];
    NSArray * datesplit = [[[productDetail objectAtIndex:0] objectForKey:@"upto"] componentsSeparatedByString:@"-"];
    NSString * dateconvert= [NSString stringWithFormat:@"%@ - %@",[self Changemonth:[datesplit objectAtIndex:0]],[self Changemonth:[datesplit objectAtIndex:1]]];
    [DateLabel setFrame:CGRectMake(14, ValidLabel.frame.origin.y+ValidLabel.frame.size.height+5, delegate.windowWidth-40, 0)];

    [DateLabel setText:dateconvert];
    [DateLabel setFont:[UIFont fontWithName:appFontRegular size:18]];
    [DateLabel setTextColor:headercolor];
    [contentView addSubview:DateLabel];

    //Ads
    
    UILabel * SubscriptionLabel = [[[UILabel alloc] init] autorelease];
    [SubscriptionLabel setText:[NSString stringWithFormat:@"%@ :",@"Subscription Validity"]];
    [SubscriptionLabel setFont:[UIFont fontWithName:appFontRegular size:12]];
    [SubscriptionLabel setTextColor:filterHeadercolor];
    [SubscriptionLabel setFrame:CGRectMake(14, DateLabel.frame.origin.y+DateLabel.frame.size.height+5, delegate.windowWidth-40, 0)];
    [contentView addSubview:SubscriptionLabel];

    UILabel * Date = [[[UILabel alloc] init] autorelease];
//    NSArray * dates = [NSString stringWithFormat:@"%@",[[productDetail objectAtIndex:0] objectForKey:@"product_expiry_upto"]];
    
    NSString * dateconverting = [NSString stringWithFormat:@"%@",[self Changemonth:[NSString stringWithFormat:@"%@",[[productDetail objectAtIndex:0] objectForKey:@"product_expiry_upto"]]]];
    
    
    [Date setFrame:CGRectMake(14, SubscriptionLabel.frame.origin.y+SubscriptionLabel.frame.size.height+5, delegate.windowWidth-40, 0)];

    [Date setText:dateconverting];
    [Date setFont:[UIFont fontWithName:appFontRegular size:18]];
    [Date setTextColor:headercolor];
    [contentView addSubview:Date];
    




    
    
    
    
    
    if(![[type uppercaseString] isEqualToString:@"URGENT"]){
        [ValidLabel setFrame:CGRectMake(14, StatusText.frame.origin.y+StatusText.frame.size.height+5, delegate.windowWidth-40, 20)];
        [contentView addSubview:ValidLabel];
        [DateLabel setFrame:CGRectMake(14, ValidLabel.frame.origin.y+ValidLabel.frame.size.height+5, delegate.windowWidth-40, 20)];
        [contentView addSubview:DateLabel];
        
        //Ads
        
        [SubscriptionLabel setFrame:CGRectMake(14, DateLabel.frame.origin.y+DateLabel.frame.size.height+5, delegate.windowWidth-40, 20)];
        [contentView addSubview:SubscriptionLabel];
        [Date setFrame:CGRectMake(14, SubscriptionLabel.frame.origin.y+SubscriptionLabel.frame.size.height+5, delegate.windowWidth-40, 20)];
        [contentView addSubview:Date];

        
        
        
        
        
    }else if([[type uppercaseString] isEqualToString:@"URGENT"]){
        [ValidLabel setFrame:CGRectMake(14, StatusText.frame.origin.y+StatusText.frame.size.height+5, delegate.windowWidth-40, 20)];
        [contentView addSubview:ValidLabel];

        [DateLabel setFrame:CGRectMake(14, ValidLabel.frame.origin.y+ValidLabel.frame.size.height+5, delegate.windowWidth-40, 20)];
        [contentView addSubview:DateLabel];

        [SubscriptionLabel setFrame:CGRectMake(14, DateLabel.frame.origin.y+DateLabel.frame.size.height+0, delegate.windowWidth-40, 0)];
        [Date setFrame:CGRectMake(14, SubscriptionLabel.frame.origin.y+SubscriptionLabel.frame.size.height+0, delegate.windowWidth-40, 0)];

        
    }
    
    UIView *lineview = [[[UIView alloc] init] autorelease];
    [lineview setBackgroundColor:lineviewColor];
    [lineview setFrame:CGRectMake(0, Date.frame.origin.y+Date.frame.size.height+10, delegate.windowWidth, 2)];
    [contentView addSubview:lineview];
    
    UILabel * AmountLabel = [[[UILabel alloc] init] autorelease];
    [AmountLabel setText:[NSString stringWithFormat:@"%@ :",[delegate.languageDict objectForKey:@"Paid_amount"]]];
    [AmountLabel setFont:[UIFont fontWithName:appFontRegular size:16]];
    [AmountLabel setTextColor:filterHeadercolor];
    [AmountLabel setFrame:CGRectMake(14, lineview.frame.origin.y+lineview.frame.size.height+10, 150, 20)];
    [contentView addSubview:AmountLabel];
    
    UILabel * paidAmtlbl = [[[UILabel alloc] init] autorelease];
//    [paidAmtlbl setText:[NSString stringWithFormat:@"%@ %@",[[productDetail objectAtIndex:0] objectForKey:@"currency_symbol"],[[productDetail objectAtIndex:0] objectForKey:@"paid_amount"]]];
    [paidAmtlbl setFont:[UIFont fontWithName:appFontRegular size:18]];
    [paidAmtlbl setTextColor:headercolor];
    [paidAmtlbl setFrame:CGRectMake(300, lineview.frame.origin.y+lineview.frame.size.height+10, 150, 20)];
    [contentView addSubview:paidAmtlbl];
    
    UIView *promotionlineview = [[[UIView alloc] init] autorelease];
    [promotionlineview setBackgroundColor:lineviewColor];
    [promotionlineview setFrame:CGRectMake(0, AmountLabel.frame.origin.y+AmountLabel.frame.size.height+10, delegate.windowWidth, 1)];
    [contentView addSubview:promotionlineview];
    
    if( [taxArray count] != 0)
    {
    
    UILabel * promtpriceLabel = [[[UILabel alloc] init] autorelease];
    [promtpriceLabel setText:[NSString stringWithFormat:@"%@ :",[delegate.languageDict objectForKey:@"promotion_price"]]];
    [promtpriceLabel setFont:[UIFont fontWithName:appFontRegular size:16]];
    [promtpriceLabel setTextColor:filterHeadercolor];
    [promtpriceLabel setFrame:CGRectMake(14, promotionlineview.frame.origin.y+promotionlineview.frame.size.height+10, 150, 20)];
    [contentView addSubview:promtpriceLabel];
//
    UILabel * promotAmtlbl = [[[UILabel alloc] init] autorelease];
    [promotAmtlbl setText:[NSString stringWithFormat:@"%@ %.2f",[[productDetail objectAtIndex:0] objectForKey:@"currency_symbol"], promotionPrice]];
    [promotAmtlbl setFont:[UIFont fontWithName:appFontRegular size:18]];
    [promotAmtlbl setTextColor:headercolor];
    [promotAmtlbl setFrame:CGRectMake(280, promotionlineview.frame.origin.y+promotionlineview.frame.size.height+10, 150, 20)];
    [contentView addSubview:promotAmtlbl];
    
    UIView *igstlineview = [[[UIView alloc] init] autorelease];
    [igstlineview setBackgroundColor:lineviewColor];
    [igstlineview setFrame:CGRectMake(0, promotAmtlbl.frame.origin.y+promotAmtlbl.frame.size.height+10, delegate.windowWidth, 1)];
    [contentView addSubview:igstlineview];
    
    
    

    int y = igstlineview.frame.origin.y+igstlineview.frame.size.height+10;
    UILabel * taxLabel;
    UILabel * taxTxt = nil;
    UIView *taxlineview = nil  ;
    
    for(NSString *obj in taxArray)
    {
        NSLog(@"i==> %@",obj);
    
        taxLabel = [[[UILabel alloc] init] autorelease];
       [taxLabel setText:[[obj valueForKey:@"name"] uppercaseString]];
       [taxLabel setFont:[UIFont fontWithName:appFontRegular size:16]];
       [taxLabel setTextColor:filterHeadercolor];
       [taxLabel setFrame:CGRectMake(14, y, 150, 20)];
       [contentView addSubview:taxLabel];
   

       taxTxt = [[[UILabel alloc] init] autorelease];
        
        _taxvalFloat =  [[obj valueForKey:@"percentage"]floatValue];
        
       [taxTxt setText:[NSString stringWithFormat:@"%@ %.2f",[[productDetail objectAtIndex:0] objectForKey:@"currency_symbol"],_taxvalFloat]];
        

       [taxTxt setFont:[UIFont fontWithName:appFontRegular size:18]];
       [taxTxt setTextColor:headercolor];
       [taxTxt setFrame:CGRectMake(280, y, 150, 20)];
       [contentView addSubview:taxTxt];
           
           taxlineview = [[[UIView alloc] init] autorelease]; ;
           [taxlineview setBackgroundColor:lineviewColor];
           [taxlineview setFrame:CGRectMake(0, taxTxt.frame.origin.y+30, delegate.windowWidth, 1)];
           [contentView addSubview:taxlineview];
        
        y= y+40;
    }
        overallLabel = [[[UILabel alloc] init] autorelease];
        [overallLabel setText:[NSString stringWithFormat:@"%@ :",[delegate.languageDict objectForKey:@"Overall_amount"]]];
        [overallLabel setFont:[UIFont fontWithName:appFontRegular size:16]];
        [overallLabel setTextColor:filterHeadercolor];
        [overallLabel setFrame:CGRectMake(14, taxlineview.frame.size.height+taxlineview.frame.origin.y+10, 170, 20)];
        [contentView addSubview:overallLabel];

        overallAmtlbl = [[[UILabel alloc] init] autorelease];
//            if([[type uppercaseString] isEqualToString:@"urgent"])
//            {
//                [overallAmtlbl setText:[NSString stringWithFormat:@"%@ %@",[[productDetail objectAtIndex:0] objectForKey:@"currency_symbol"],totPrice]];
//            }
//            else
//            {
//

            NSLog(@"float val%.1f",totpriceFloat);
        [overallAmtlbl setText:[NSString stringWithFormat:@"%@ %.2f",[[productDetail objectAtIndex:0] objectForKey:@"currency_symbol"],totpriceFloat]];

  
        [overallAmtlbl setFont:[UIFont fontWithName:appFontRegular size:18]];
        [overallAmtlbl setTextColor:headercolor];
        [overallAmtlbl setFrame:CGRectMake(280, taxlineview.frame.size.height+taxlineview.frame.origin.y+10, 150, 20)];
        [contentView addSubview:overallAmtlbl];

    }
    else{
       
        UILabel * promtpriceLabel = [[[UILabel alloc] init] autorelease];
        [promtpriceLabel setText:[NSString stringWithFormat:@"%@ :",[delegate.languageDict objectForKey:@"promotion_price"]]];
        [promtpriceLabel setFont:[UIFont fontWithName:appFontRegular size:16]];
        [promtpriceLabel setTextColor:filterHeadercolor];
        [promtpriceLabel setFrame:CGRectMake(14, 500, 150, 20)];
        [contentView addSubview:promtpriceLabel];
    //
        UILabel * promotAmtlbl = [[[UILabel alloc] init] autorelease];
        [promotAmtlbl setText:[NSString stringWithFormat:@"%@ %@",[[productDetail objectAtIndex:0] objectForKey:@"currency_symbol"],totPrice]];
     //   [promotAmtlbl setText:[NSString stringWithFormat:@"%@ %@",[[productDetail objectAtIndex:0] objectForKey:@"currency_symbol"], promotionPrice]];
        [promotAmtlbl setFont:[UIFont fontWithName:appFontRegular size:18]];
        [promotAmtlbl setTextColor:headercolor];
        [promotAmtlbl setFrame:CGRectMake(280, 500, 150, 20)];
        [contentView addSubview:promotAmtlbl];
    }
      
    //Send invoice btn
    
    bottomView = [[UIView alloc] init];
    if (is_iPhoneX) {
        bottomView.frame = CGRectMake(0,delegate.windowHeight-160,delegate.windowWidth,80);
    }else{
        bottomView.frame = CGRectMake(0,delegate.windowHeight-120,delegate.windowWidth,60);
    }
    bottomView.backgroundColor = whitecolor;
    
    UIButton * invoiceBtn = [UIButton buttonWithType:UIButtonTypeCustom];

    [invoiceBtn setFrame:CGRectMake(0,0,delegate.windowWidth-0,60)];
    
    [invoiceBtn setTitle:[delegate.languageDict objectForKey:@"send invoice"] forState:UIControlStateNormal];
    invoiceBtn.layer.borderWidth = 1;
    invoiceBtn.layer.borderColor = AppThemeColor.CGColor;
    [invoiceBtn setTitleColor:whitecolor forState:UIControlStateNormal];
    invoiceBtn.layer.cornerRadius=4;
    invoiceBtn.layer.masksToBounds=YES;
    [invoiceBtn.titleLabel setFont:ButtonFont];
    
    [invoiceBtn setTitleColor:whitecolor forState:UIControlStateNormal];
    [invoiceBtn setBackgroundColor:AppThemeColor];
    [bottomView addSubview:invoiceBtn];
    [invoiceBtn addTarget:self action:@selector(sendinvoice) forControlEvents:UIControlEventTouchUpInside];
    [invoiceBtn setUserInteractionEnabled:YES];

    
    [self.view addSubview:bottomView];

    
    
        
//    if(![[type uppercaseString] isEqualToString:@"URGENT"]){
//        [ValidLabel setFrame:CGRectMake(20, 400, delegate.windowWidth-40, 20)];
//        [contentView addSubview:ValidLabel];
//
//        [DateLabel setFrame:CGRectMake(20, 425, delegate.windowWidth-40, 20)];
//        [contentView addSubview:DateLabel];
//        [statusLbl setFrame:CGRectMake(20, 455, delegate.windowWidth-40, 20)];
//        [StatusText setFrame:CGRectMake(20, 475, delegate.windowWidth-40, 20)];
//        [lineview setFrame:CGRectMake(0, 500, delegate.windowWidth, 2)];
//        [AmountLabel setFrame:CGRectMake(20, 510, 150, 20)];
//        [paidAmtlbl setFrame:CGRectMake(300, 510, 150, 20)];
//        [promotionlineview setFrame:CGRectMake(0, 540, delegate.windowWidth, 1)];
//        [promtpriceLabel setFrame:CGRectMake(20, 550, 150, 20)];
//        [promotAmtlbl setFrame:CGRectMake(300, 550, 150, 20)];
////        [sgstlineview setFrame:CGRectMake(0, 580, delegate.windowWidth, 1)];
////        [sgstLabel setFrame:CGRectMake(20, 590, 150, 20)];
////        [sgstAmtlbl setFrame:CGRectMake(300, 590, 150, 20)];
//
//        [igstlineview setFrame:CGRectMake(0, 620, delegate.windowWidth, 1)];
//        [igstLabel setFrame:CGRectMake(20, 630, 150, 20)];
//        [igstAmtlbl setFrame:CGRectMake(300, 630, 150, 20)];
////        [exlineview setFrame:CGRectMake(0, 660, delegate.windowWidth, 1)];
////        [exLabel setFrame:CGRectMake(20, 670, 150, 20)];
////        [exAmt setFrame:CGRectMake(300, 670, 150, 20)];
//
//        [overalllineview setFrame:CGRectMake(0, 700, delegate.windowWidth, 1)];
//        [overallLabel setFrame:CGRectMake(20, 710, 150, 20)];
//        [overallAmtlbl setFrame:CGRectMake(300, 710, 150, 20)];
//        [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, 800)];
//
////        if ([[delegate.languageDict objectForKey:@"igst"]  isEqual: @""]){
////            [overalllineview setFrame:CGRectMake(0, 620, delegate.windowWidth, 1)];
////            [overallLabel setFrame:CGRectMake(20, 630, 150, 20)];
////            [overallAmtlbl setFrame:CGRectMake(300, 630, 150, 20)];
////            [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, 600)];
////        }
////        else{
////            [igstlineview setFrame:CGRectMake(0, 620, delegate.windowWidth, 1)];
////            [igstLabel setFrame:CGRectMake(20, 630, 150, 20)];
////            [igstAmtlbl setFrame:CGRectMake(300, 630, 150, 20)];
////            [overalllineview setFrame:CGRectMake(0, 660, delegate.windowWidth, 1)];
////            [overallLabel setFrame:CGRectMake(20, 670, 150, 20)];
////            [overallAmtlbl setFrame:CGRectMake(300, 670, 150, 20)];
////            [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, 600)];
////        }
//
//
//    }else{
//        [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, 450)];
//    }
    if([delegate.languageSelected isEqualToString:@"Arabic"]){
        [itemLabel setTextAlignment:NSTextAlignmentRight];
        [PromotionTypeLbl setTextAlignment:NSTextAlignmentRight];
        [typeLabel setTextAlignment:NSTextAlignmentRight];
        [AmountLabel setTextAlignment:NSTextAlignmentRight];
        [paidAmtlbl setTextAlignment:NSTextAlignmentRight];
        [TransactionLbl setTextAlignment:NSTextAlignmentRight];
        [TransactionIDLbl setTextAlignment:NSTextAlignmentRight];
        [statusLbl setTextAlignment:NSTextAlignmentRight];
        [StatusText setTextAlignment:NSTextAlignmentRight];
        [ValidLabel setTextAlignment:NSTextAlignmentRight];
        [DateLabel setTextAlignment:NSTextAlignmentRight];
        
        [PromotionTypeLbl setFrame:CGRectMake(delegate.windowWidth-145, 250, 125, 20)];
        [typeLabel setFrame:CGRectMake(delegate.windowWidth-145, 270, 125, 20)];
        [lineview setFrame:CGRectMake(delegate.windowWidth-145, 250, 1, 40)];
        [AmountLabel setFrame:CGRectMake(20, 250, delegate.windowWidth-185, 20)];
        [paidAmtlbl setFrame:CGRectMake(20, 270, delegate.windowWidth-185, 20)];
        
    }
    [cell.contentView setBackgroundColor:whitecolor];
    [cell.contentView addSubview:contentView];
    
    
    return cell;
}


#pragma mark TableViewDelegate
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
}
#pragma mark send invoice btn
-(void) sendinvoice {
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }
    else
    {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];

            NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
            NSString *urlString = [NSString stringWithFormat:@"%@sendinvoiceformat",restSiteURL];
            NSURL *url = [NSURL URLWithString:urlString];
            

            NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&email=%@&invoice_id=%@&subscription_id=%@&type=promotion",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],email,[[productDetail objectAtIndex:0] objectForKey:@"invoice_id"],[[productDetail objectAtIndex:0] objectForKey:@"id"]];
            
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
                    NSLog(@"RESPONSE %@ ",responseDictionary);
                    
                  
               
                    if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                    {
                        dispatch_async(dispatch_get_main_queue(), ^{
                            [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];

                            UIAlertController * alert = [UIAlertController
                                                         alertControllerWithTitle:[delegate.languageDict objectForKey:@"Message"]
                                                         message:[delegate.languageDict objectForKey:@"successfully send invoice format"]
                                                         preferredStyle:UIAlertControllerStyleAlert];
                            UIAlertAction* yesButton = [UIAlertAction
                                                        actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                        style:UIAlertActionStyleDefault
                                                        handler:^(UIAlertAction * action) {
//                                                            [self.navigationController popViewControllerAnimated:NO];

                                                        }];
                            [alert addAction:yesButton];
                            [self presentViewController:alert animated:YES completion:nil];

                            });
                        [bottomView setHidden:NO];

                    }
                    else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"false"]){
//                        [HSUtility adminDisable];
                        dispatch_async(dispatch_get_main_queue(), ^{
                            [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];

                            UIAlertController * alert = [UIAlertController
                                                         alertControllerWithTitle:@"Invoice already sent to your email"
                                                         message:nil
                                                         preferredStyle:UIAlertControllerStyleAlert];
                            UIAlertAction* yesButton = [UIAlertAction
                                                        actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                        style:UIAlertActionStyleDefault
                                                        handler:^(UIAlertAction * action) {
//                                                            [self.navigationController popViewControllerAnimated:NO];

                                                        }];
                            [alert addAction:yesButton];
                            [self presentViewController:alert animated:YES completion:nil];

                            });
                        [bottomView setHidden:YES];
                    }
//                    else{
//                        dispatch_async(dispatch_get_main_queue(), ^{
////                            [HSUtility adminDisable];
//
//                        });
                    else{
                        dispatch_async(dispatch_get_main_queue(), ^{
                            [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];

                            [loadingErrorViewBG setHidden:FALSE];
                        });

                    }
                }
                
            }];
            [dataTask resume];
        });
    }
}


#pragma  mark - Repromote product

- (IBAction)repromoteBtnTapped:(id)sender {
    NSMutableArray * productDetailArray = [[[NSMutableArray alloc] init] autorelease];
    [productDetailArray addObject:[[productDetail objectAtIndex:0] objectForKey:@"id"]];
    [productDetailArray addObject:[[productDetail objectAtIndex:0] objectForKey:@"item_name"]];
    [productDetailArray addObject:[NSString stringWithFormat:@"%@/%@/%@",appimageURL,[[productDetail objectAtIndex:0] objectForKey:@"item_id"],[[productDetail objectAtIndex:0] objectForKey:@"item_image"]]];
    createPromotion * pageObj = [[createPromotion alloc]initWithNibName:@"createPromotion" bundle:nil];
    [pageObj loadproductHeaderValues:productDetailArray];
    [self.navigationController pushViewController:pageObj animated:YES];
    [pageObj release];
}

-(void)loadPromoteDetailValues:(NSMutableArray*)promoteDetailArray :(NSString*)pro_type
{
    [footerView setHidden:YES];
    type=pro_type;
    productDetail = [[NSMutableArray alloc] init];
    [productDetail addObject:promoteDetailArray];
    [self loadPromoteValues:[productDetail[0] valueForKey:@"item_id"]];
    [self checkRepromoteCondition];
}

#pragma  mark - ParsingFunction

-(void)loadPromoteValues:(NSString*)itemid
{
    [footerView setHidden:YES];
    [backBtn setEnabled:NO];

        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@Checkpromotion",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate =[NSString stringWithFormat:@"%@&item_id=%@",restAuth,itemid];
    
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
              
                NSLog(@"Promotion response=>%@",responseDictionary);

                type = [[responseDictionary objectForKey:@"result"] objectForKey:@"promotion_name"];
                promotionPrice = [[responseDictionary objectForKey:@"promotion_price"]floatValue];
                totPrice = [responseDictionary objectForKey:@"tot_price"];
                totpriceFloat = [[responseDictionary objectForKey:@"tot_price"]floatValue];
               
                [[NSUserDefaults standardUserDefaults] setObject:[NSString stringWithFormat:@"%.2f", promotionPrice] forKey:@"promotion_price"];
                
                if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                {
                    dispatch_async(dispatch_get_main_queue(), ^{
                      
                        taxArray = [[NSMutableArray alloc] init];
                        [taxArray addObjectsFromArray:[responseDictionary objectForKey:@"percentage_details"]];
                        NSLog(@"Promotion Tax array=> %@", taxArray);
                        
                        
                        productDetail = [[NSMutableArray alloc] init];
                        [productDetail addObject:[responseDictionary objectForKey:@"result"]];
                        type=[[productDetail objectAtIndex:0] objectForKey:@"promotion_name"];
                        [promoteDetailTableview reloadData];
                        [self barButtonFunction];
                        [self checkRepromoteCondition];
                        [backBtn setEnabled:YES];
                        [self performSelectorInBackground:@selector(stopLoading) withObject:nil];

                    });
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                }
            }
        }];
        [dataTask resume];
}



#pragma mark - show/hide repromote button
-(void) checkRepromoteCondition{
    if([[[productDetail objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"Live"]){
        [footerView setHidden:YES];
    }else{
        [footerView setHidden:NO];
    }
}
-(NSString *)Changemonth : (NSString*)Timestamp{
    NSString * replacemnth =@"";
    
    NSDateFormatter *dateFormatter=[[NSDateFormatter alloc]init];;
    [dateFormatter setLocale:[NSLocale currentLocale]];
    [dateFormatter setDateFormat:@"MMM dd, YYYY"];
    NSTimeInterval epoch = [Timestamp doubleValue];
    NSDate * date = [NSDate dateWithTimeIntervalSince1970:epoch];
    NSString * date_locale=[dateFormatter stringFromDate:date];
    replacemnth=[date_locale stringByReplacingOccurrencesOfString:[date_locale substringToIndex:3] withString:[delegate.languageDict objectForKey:[date_locale substringToIndex:3]]];
    
    return replacemnth;
}


#pragma  mark - Dealloc and memory Warning

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
}

- (void)dealloc {
    [MainView release];
    [promoteDetailTableview release];
    [footerView release];
    [repromoteBtn release];
    [super dealloc];
}
@end
