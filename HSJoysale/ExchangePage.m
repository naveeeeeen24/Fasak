//
//  ExchangePage.m
//  HSJoysale
//
//  Created by BTMANI on 16/07/15.
//  Copyright (c) 2015 BTMANI. All rights reserved.
//

/*
 * Login user exchange Details
 */

#import "ExchangePage.h"
#import "ExchangeDetailPage.h"
#import "ItemDetailPage.h"
#import "AppDelegate.h"
#import "SBJson.h"

@interface ExchangePage ()

@end

@implementation ExchangePage

#pragma mark -ViewLoad

- (void)viewDidLoad {
    
    [super viewDidLoad];
    
    //Object Initialization
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    myExchangeArray = [[NSMutableArray alloc]initWithCapacity:0];
    
    //Appearance
    itemDetailArray = [NSMutableArray new];
    
    [self.view setBackgroundColor:BackGroundColor];
    if (isAboveiOSVersion7)
    {
        self.edgesForExtendedLayout = UIRectEdgeNone;
    }
    [self.navigationController setNavigationBarHidden:NO];
    
    //Properties
    
    [MainView setFrame:CGRectMake(0, 5, delegate.windowWidth, delegate.windowHeight/*-115*/)];
    
    [incommingExchangeBtn setFrame:CGRectMake(0,0,delegate.windowWidth/3, 50)];
    [outgoingExchangeBtn setFrame:CGRectMake(incommingExchangeBtn.frame.size.width+incommingExchangeBtn.frame.origin.x,0,delegate.windowWidth/3, 50)];
    [successExchangeBtn setFrame:CGRectMake(outgoingExchangeBtn.frame.size.width+outgoingExchangeBtn.frame.origin.x,0,0, 50)];
    [failedExchangeBtn setFrame:CGRectMake(successExchangeBtn.frame.size.width+successExchangeBtn.frame.origin.x,0,delegate.windowWidth/3, 50)];
    
    if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
        [failedExchangeBtn setFrame:CGRectMake(0,0,delegate.windowWidth/3, 50)];
        [successExchangeBtn setFrame:CGRectMake(incommingExchangeBtn.frame.size.width+incommingExchangeBtn.frame.origin.x,0,0, 50)];
        [outgoingExchangeBtn setFrame:CGRectMake(outgoingExchangeBtn.frame.size.width+outgoingExchangeBtn.frame.origin.x,0,delegate.windowWidth/3, 50)];
        [incommingExchangeBtn setFrame:CGRectMake(outgoingExchangeBtn.frame.size.width+outgoingExchangeBtn.frame.origin.x,0,delegate.windowWidth/3, 50)];
    }
    BOOL isredirection = ([self.view_from  isEqual: @"notification"] || [self.view_from  isEqual: @"appdelegate"]);
    if (is_iPhoneX) {
        [exchangeTableView setFrame:CGRectMake(0,50,delegate.windowWidth,delegate.windowHeight-220 + (isredirection ? 45 : 0))];
    }else{
        [exchangeTableView setFrame:CGRectMake(0,50,delegate.windowWidth,delegate.windowHeight-165 + (isredirection ? 45 : 0))];
    }
    
    [incommingExchangeBtn setTitle:[delegate.languageDict objectForKey:@"incoming"] forState:UIControlStateNormal];
    [outgoingExchangeBtn setTitle:[delegate.languageDict objectForKey:@"outgoing"] forState:UIControlStateNormal];
    [successExchangeBtn setTitle:[delegate.languageDict objectForKey:@"success"] forState:UIControlStateNormal];
    [failedExchangeBtn setTitle:[delegate.languageDict objectForKey:@"fail"] forState:UIControlStateNormal];
    [incommingExchangeBtn setTitleColor:AppThemeColor forState:UIControlStateNormal];
    [outgoingExchangeBtn setTitleColor:AppThemeColor forState:UIControlStateNormal];
    [successExchangeBtn setTitleColor:AppThemeColor forState:UIControlStateNormal];
    [failedExchangeBtn setTitleColor:AppThemeColor forState:UIControlStateNormal];
    
    [incommingExchangeBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:15]];
    [outgoingExchangeBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:15]];
    [successExchangeBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:15]];
    [failedExchangeBtn.titleLabel  setFont:[UIFont fontWithName:appFontRegular size:15]];
    
    refreshControl = [[UIRefreshControl alloc] init];
    refreshControl.tintColor = [UIColor grayColor];
    [refreshControl addTarget:self action:@selector(refreshTable) forControlEvents:UIControlEventValueChanged];
    [exchangeTableView setBounces:YES];
    exchangeTableView.alwaysBounceVertical = YES;
    [exchangeTableView addSubview:refreshControl];
    [exchangeTableView setBackgroundColor:BackGroundColor];
    
    //Functionalities
    
    [delegate.exchangeDetaiArray removeAllObjects];
    exchangeType = delegate.exchangeTypeIndex;
    
    
    //Function Call
    [self noItemFindFunction];
    [self loadingIndicator];
    [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
//    [self performSelectorOnMainThread:@selector(myExchangePageParsingFunction) withObject:nil waitUntilDone:YES];
    [self addSubViewtoMainView];
    [self barButtonFunction];
    if ([self.view_from  isEqual: @"notification"] || [self.view_from  isEqual: @"appdelegate"]){
        if (exchangeType==1)
        {
            [incommingExchangeBtn setTitleColor:filterHeadercolor forState:UIControlStateNormal];
            [outgoingExchangeBtn setTitleColor:JoysaleColor forState:UIControlStateNormal];
            [successExchangeBtn setTitleColor:filterHeadercolor forState:UIControlStateNormal];
            [failedExchangeBtn setTitleColor:filterHeadercolor forState:UIControlStateNormal];
        }else if (exchangeType==2){
            [incommingExchangeBtn setTitleColor:filterHeadercolor forState:UIControlStateNormal];
            [outgoingExchangeBtn setTitleColor:filterHeadercolor forState:UIControlStateNormal];
            [successExchangeBtn setTitleColor:JoysaleColor forState:UIControlStateNormal];
            [failedExchangeBtn setTitleColor:filterHeadercolor forState:UIControlStateNormal];
        }else if (exchangeType==3){
            [incommingExchangeBtn setTitleColor:filterHeadercolor forState:UIControlStateNormal];
            [outgoingExchangeBtn setTitleColor:filterHeadercolor forState:UIControlStateNormal];
            [successExchangeBtn setTitleColor:filterHeadercolor forState:UIControlStateNormal];
            [failedExchangeBtn setTitleColor:JoysaleColor forState:UIControlStateNormal];
        }else{
            [incommingExchangeBtn setTitleColor:JoysaleColor forState:UIControlStateNormal];
            [outgoingExchangeBtn setTitleColor:filterHeadercolor forState:UIControlStateNormal];
            [successExchangeBtn setTitleColor:filterHeadercolor forState:UIControlStateNormal];
            [failedExchangeBtn setTitleColor:filterHeadercolor forState:UIControlStateNormal];
        }
        [exchangeTableView setHidden:YES];
        [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
        [self myExchangePageParsingFunction];
    }else{
        [self myExchangePageParsingFunction];
    }
}


#pragma mark - for backNavigation
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldBeRequiredToFailByGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer
{
    return YES;
}

- (UIStatusBarStyle)preferredStatusBarStyle
{
    
    return UIStatusBarStyleLightContent;
}
-(void)viewWillAppear:(BOOL)animated
{
    BOOL isredirection = ([self.view_from  isEqual: @"notification"] || [self.view_from  isEqual: @"appdelegate"]);
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }else{
        [self setNeedsStatusBarAppearanceUpdate];

        
        
        //Appearance
//        [self.tabBarController.tabBar setHidden:NO];
        [self.tabBarController.tabBar setHidden:isredirection];
//        [delegate.tabViewControllerObj.tabBarController showNewTabBar];
        if (isredirection){
            [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
        }else{
            [delegate.tabViewControllerObj.tabBarController showNewTabBar];
        }
        [self.navigationController setNavigationBarHidden:NO];
        
        if ([delegate.exchangeDetaiArray count]==3||[delegate.exchangeDetaiArray count]==4)
        {
            if ([[delegate.exchangeDetaiArray objectAtIndex:2]integerValue]>=0)
            {
                if ([[delegate.exchangeDetaiArray objectAtIndex:2]integerValue]==3)
                {
                    NSLog(@"%@",[delegate.exchangeDetaiArray objectAtIndex:1]);
                    NSMutableDictionary *tempDict = [[NSMutableDictionary alloc]init];
                    [tempDict addEntriesFromDictionary:[myExchangeArray objectAtIndex:[[delegate.exchangeDetaiArray objectAtIndex:3]integerValue]]];
                    [tempDict setObject:@"Accepted" forKey:@"status"];
                    [myExchangeArray replaceObjectAtIndex:[[delegate.exchangeDetaiArray objectAtIndex:3]integerValue] withObject:tempDict];
                    // [[myExchangeArray objectAtIndex:[[delegate.exchangeDetaiArray objectAtIndex:1]integerValue]] setObject:@"Accepted" forKey:@"status"];
                    [exchangeTableView reloadData];
                }
                else if ([[delegate.exchangeDetaiArray objectAtIndex:2]integerValue]==1)
                {
                    exchangeType = 3;
                    [incommingExchangeBtn setTitleColor:filterHeadercolor forState:UIControlStateNormal];
                    [outgoingExchangeBtn setTitleColor:filterHeadercolor forState:UIControlStateNormal];
                    [successExchangeBtn setTitleColor:filterHeadercolor forState:UIControlStateNormal];
                    [failedExchangeBtn setTitleColor:AppThemeColor forState:UIControlStateNormal];
                    [exchangeTableView setHidden:YES];
                    [self myExchangePageParsingFunction];
                }
                else if ([[delegate.exchangeDetaiArray objectAtIndex:2]integerValue]==2)
                {
                    exchangeType = 2;
                    [incommingExchangeBtn setTitleColor:filterHeadercolor forState:UIControlStateNormal];
                    [outgoingExchangeBtn setTitleColor:filterHeadercolor forState:UIControlStateNormal];
                    [successExchangeBtn setTitleColor:AppThemeColor forState:UIControlStateNormal];
                    [failedExchangeBtn setTitleColor:filterHeadercolor forState:UIControlStateNormal];
                    [exchangeTableView setHidden:YES];
                    [self myExchangePageParsingFunction];
                }
            }
        }
    }
    [super viewWillAppear:YES];
}

#pragma mark - ViewFrame

-(void) addSubViewtoMainView
{
    exchangeType = delegate.exchangeTypeIndex;
    [self changeBtnImage];
}

#pragma mark change button color when click

-(void) changeBtnImage
{
    if (exchangeType==0)
    {
        [incommingExchangeBtn setTitleColor:redcolor forState:UIControlStateNormal];
        [outgoingExchangeBtn setTitleColor:filterHeadercolor forState:UIControlStateNormal];
        [successExchangeBtn setTitleColor:filterHeadercolor forState:UIControlStateNormal];
        [failedExchangeBtn setTitleColor:filterHeadercolor forState:UIControlStateNormal];
    }
    else
    {
        [incommingExchangeBtn setTitleColor:filterHeadercolor forState:UIControlStateNormal];
        [outgoingExchangeBtn setTitleColor:AppThemeColor forState:UIControlStateNormal];
        [successExchangeBtn setTitleColor:filterHeadercolor forState:UIControlStateNormal];
        [failedExchangeBtn setTitleColor:filterHeadercolor forState:UIControlStateNormal];
    }
}

#pragma mark - If no data in parsing it show alert

-(void) noItemFindFunction
{
    loadingErrorViewBG = [[UIView alloc]init];
    loadingErrorViewBG.frame = CGRectMake(0, 53, 320, 515);
    [loadingErrorViewBG setBackgroundColor:[UIColor clearColor]];
    [loadingErrorViewBG setHidden:YES];
    
    UIImageView *loadingErrorImageView = [[UIImageView alloc]init];
    loadingErrorImageView.frame = CGRectMake(delegate.windowWidth/2-100, delegate.windowHeight/2-150, 200, 150);
    [loadingErrorImageView setBackgroundColor:[UIColor clearColor]];
    [loadingErrorImageView setContentMode:UIViewContentModeScaleAspectFit];
    [loadingErrorImageView setImage:[UIImage imageNamed:@"noItemImg.png"]];
    [loadingErrorViewBG addSubview:loadingErrorImageView];
    
    UILabel * sorryTextLabel = [[[UILabel alloc]init]autorelease];
    [sorryTextLabel setText:[delegate.languageDict objectForKey:@"sorry"]];
    [sorryTextLabel setTextColor:NoItemFindColor];
    [sorryTextLabel setFont:[UIFont fontWithName:appFontBold size:16]];
    [loadingErrorViewBG addSubview:sorryTextLabel];
    sorryTextLabel.frame = CGRectMake(delegate.windowWidth/2-100,loadingErrorImageView.frame.size.height+loadingErrorImageView.frame.origin.y, 200,30);
    [sorryTextLabel setTextAlignment:NSTextAlignmentCenter];
    
    UILabel * noItemFindLabel = [[[UILabel alloc]init]autorelease];
    [noItemFindLabel setText:[delegate.languageDict objectForKey:@"noExhanges"]];
    [noItemFindLabel setTextColor:NoItemFindColor];
    [noItemFindLabel setFont:[UIFont fontWithName:appFontBold size:16]];
    [loadingErrorViewBG addSubview:noItemFindLabel];
    noItemFindLabel.frame = CGRectMake(delegate.windowWidth/2-125,sorryTextLabel.frame.size.height+sorryTextLabel.frame.origin.y,250,30);
    [noItemFindLabel setTextAlignment:NSTextAlignmentCenter];
    [self.view addSubview:loadingErrorViewBG];
}

#pragma mark  show no data
-(void)checkifhaveData
{
    if ([myExchangeArray count]==0)
    {
        [loadingErrorViewBG setHidden:NO];
    }
    else
    {
        [loadingErrorViewBG setHidden:YES];
    }
    [exchangeTableView setHidden:NO];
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
-(void) startLoadig
{
    [_multiColorLoader setHidden:NO];
    [_multiColorLoader startAnimation];
    [loadingErrorViewBG setHidden:YES];
}
-(void) stopLoading
{
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
    [self.view setUserInteractionEnabled:YES];
    [loadingErrorViewBG setHidden:NO];
    [refreshControl endRefreshing];
    
    
}

#pragma mark - navigation items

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
    [backBtn setBackgroundColor:[UIColor clearColor]];
    [backBtn setTag:1000];
    [backBtn setFrame:CGRectMake(0+[HSUtility adjustablePadding],2,45,40)];
    backBtn.imageEdgeInsets = UIEdgeInsetsMake(8, 0, 8, 0);
    [backBtn setImage:[UIImage imageNamed:@"back_btnitem.png"] forState:UIControlStateNormal];
    [backBtn setImage:[UIImage imageNamed:@"back_btnitem.png"] forState:UIControlStateHighlighted];
    [backBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [backBtn addTarget:self action:@selector(backBtnClicked) forControlEvents:UIControlEventTouchUpInside];
    [leftNaviNaviButtonView addSubview:backBtn];
    
    UILabel * titleLabel = [[[UILabel alloc]init]autorelease];
    [titleLabel setText:[delegate.languageDict objectForKey:@"myexchange"]];
    [titleLabel setTextColor:whitecolor];
    [titleLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
    [titleLabel setFrame:CGRectMake(50+[HSUtility adjustablePadding],7,delegate.windowWidth-100,30)];
    [leftNaviNaviButtonView addSubview:titleLabel];
    [titleLabel setTextAlignment:NSTextAlignmentCenter];
    
    [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:leftNaviNaviButtonView]autorelease], nil]];
    [leftNaviNaviButtonView release];
}

#pragma  mark  Back Button Action

-(void)backBtnClicked
{
    if ([self.view_from isEqualToString:@"appdelegate"]){
        [delegate goToHomePage];
    }else{
        if (delegate.exchangeTypeIndex==0)
        {
            [self.navigationController popViewControllerAnimated:YES];
        }
        else
        {
            [self.navigationController popToRootViewControllerAnimated:YES];
        }
    }
}


#pragma mark - TableViewDatasource

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 1;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    if(indexPath.row==0)
        return 248;
    else
        return 235;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return [myExchangeArray count];
    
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
    cell.accessoryType = UITableViewCellAccessoryNone;
    [cell setSelectionStyle:UITableViewCellSelectionStyleNone];
    [[cell.contentView subviews] makeObjectsPerformSelector:@selector(removeFromSuperview)];
    
    UIView * contentview = [[[UIView alloc]init]autorelease];
    [contentview setBackgroundColor:whitecolor];
    if(indexPath.row==0)
        [contentview setFrame:CGRectMake(0,5,delegate.windowWidth,230)];
    else
        [contentview setFrame:CGRectMake(0,0,delegate.windowWidth,230)];
    
    UIImageView * userImageview = [[[UIImageView alloc]init]autorelease];
    [userImageview setBackgroundColor:[UIColor clearColor]];
    [userImageview setContentMode:UIViewContentModeScaleAspectFill];
    [userImageview sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[myExchangeArray objectAtIndex:indexPath.row]objectForKey:@"exchanger_image"]]]placeholderImage:[UIImage imageNamed:@"profilelogo.png"]];//exchanger_image
    userImageview.layer.cornerRadius=20;
    userImageview.layer.masksToBounds=YES;
    [userImageview setFrame:CGRectMake(20,10,40,40)];
    [contentview addSubview:userImageview];
    
    UILabel * usernameLabel = [[[UILabel alloc]init]autorelease];
    [usernameLabel setFont:[UIFont fontWithName:appFontRegular size:17]];
    [usernameLabel setTextColor:filterHeadercolor];
    [usernameLabel setNumberOfLines:0];
    [usernameLabel setBackgroundColor:[UIColor clearColor]];
    [usernameLabel setText:[NSString stringWithFormat:@"%@",[[myExchangeArray objectAtIndex:indexPath.row]objectForKey:@"exchanger_name"]]];
    [usernameLabel setFrame:CGRectMake(70,10,delegate.windowWidth-90,20)];
    [contentview addSubview:usernameLabel];
    
    UILabel * dateLabel = [[[UILabel alloc]init]autorelease];
    [dateLabel setFont:[UIFont fontWithName:appFontRegular size:10]];
    [dateLabel setTextColor:AppTextColor];
    [dateLabel setNumberOfLines:0];
    [dateLabel setBackgroundColor:[UIColor clearColor]];
    [dateLabel setText:[[myExchangeArray objectAtIndex:indexPath.row]objectForKey:@"exchange_time"]];
    [dateLabel setFrame:CGRectMake(70,30,delegate.windowWidth-90,20)];
    [contentview addSubview:dateLabel];
    
    UIView * lineview = [[[UIView alloc] init] autorelease];
    [lineview setBackgroundColor:BackGroundColor];
    [lineview setFrame:CGRectMake(0, 60, delegate.windowWidth, 1)];
    [contentview addSubview:lineview];
    
    UIImageView * exchangeItemImageview = [[[UIImageView alloc]init]autorelease];
    [exchangeItemImageview setBackgroundColor:[UIColor clearColor]];
    [exchangeItemImageview setContentMode:UIViewContentModeScaleAspectFill];
    [exchangeItemImageview sd_setImageWithURL:[NSURL URLWithString:[[[myExchangeArray objectAtIndex:indexPath.row]objectForKey:@"exchange_product"]objectForKey:@"item_image"]]placeholderImage:[UIImage imageNamed:@"applogo.png"]];
    [exchangeItemImageview  setFrame:CGRectMake((delegate.windowWidth/2)-127.5,80,80,80)];
    exchangeItemImageview.layer.cornerRadius=40;
    exchangeItemImageview.layer.masksToBounds=YES;
    [contentview addSubview:exchangeItemImageview];
    
    
    
    
    UIImageView * youItemImageview = [[[UIImageView alloc]init]autorelease];
    [youItemImageview setBackgroundColor:[UIColor clearColor]];
    [youItemImageview setContentMode:UIViewContentModeScaleAspectFill];
    [youItemImageview sd_setImageWithURL:[NSURL URLWithString:[[[myExchangeArray objectAtIndex:indexPath.row]objectForKey:@"my_product"]objectForKey:@"item_image"]]placeholderImage:[UIImage imageNamed:@"applogo.png"]];
    [youItemImageview  setFrame:CGRectMake((delegate.windowWidth/2)+47.5,80,80,80)];
    youItemImageview.layer.cornerRadius=40;
    youItemImageview.layer.masksToBounds=YES;
    [contentview addSubview:youItemImageview];
    
    
    UIImageView * exchangeImgView = [[[UIImageView alloc]init]autorelease];
    [exchangeImgView setBackgroundColor:[UIColor clearColor]];
    [exchangeImgView setContentMode:UIViewContentModeScaleAspectFit];
    [exchangeImgView setImage:[UIImage imageNamed:@"exchangeImg.png"]];
    [exchangeImgView  setFrame:CGRectMake((delegate.windowWidth/2)-7.5,108,15,25)];
    exchangeImgView.layer.masksToBounds=YES;
    [contentview addSubview:exchangeImgView];
    
    UILabel * statusLabel = [[[UILabel alloc]init]autorelease];
    [statusLabel setFont:[UIFont fontWithName:appFontRegular size:12]];
    [statusLabel setTextColor:headercolor];
    [statusLabel setNumberOfLines:0];
    [statusLabel setTextAlignment:NSTextAlignmentCenter];
    [statusLabel setText:[[myExchangeArray objectAtIndex:indexPath.row]objectForKey:@"status"]];
    statusLabel.layer.cornerRadius=3;
    statusLabel.layer.masksToBounds=YES;
    [statusLabel setFrame:CGRectMake((delegate.windowWidth/2)-60,180,120,30)];
    if([[[myExchangeArray objectAtIndex:indexPath.row]objectForKey:@"status"] isEqualToString:@"Accepted"] || [[[myExchangeArray objectAtIndex:indexPath.row]objectForKey:@"status"] isEqualToString:@"Success"] || [[[myExchangeArray objectAtIndex:indexPath.row]objectForKey:@"status"] isEqualToString:@"Declined"] ){
        [statusLabel setBackgroundColor:AppThemeColor];
    }
    else{
        [statusLabel setBackgroundColor:AppThemeColor];
    }
    NSString * status =@"";
    
    if([[[myExchangeArray objectAtIndex:indexPath.row]objectForKey:@"status"] isEqualToString:@"Declined"]){
        status = [delegate.languageDict objectForKey:@"declined"];
    }else if([[[myExchangeArray objectAtIndex:indexPath.row]objectForKey:@"status"] isEqualToString:@"Cancelled"]){
        status = [delegate.languageDict objectForKey:@"cancelled"];
    }else if([[[myExchangeArray objectAtIndex:indexPath.row]objectForKey:@"status"] isEqualToString:@"Failed"]){
        status = [delegate.languageDict objectForKey:@"failed"];
    }else if([[[myExchangeArray objectAtIndex:indexPath.row]objectForKey:@"status"] isEqualToString:@"Sold Out"]){
        status = [delegate.languageDict objectForKey:@"soldout"];
    }
    else if([[[myExchangeArray objectAtIndex:indexPath.row]objectForKey:@"status"] isEqualToString:@"Sold"]){
        status = [delegate.languageDict objectForKey:@"soldout"];
    }
    else if([[[myExchangeArray objectAtIndex:indexPath.row]objectForKey:@"status"] isEqualToString:@"Success"]){
        status = [delegate.languageDict objectForKey:@"accepted"];
    }else if([[[myExchangeArray objectAtIndex:indexPath.row]objectForKey:@"status"] isEqualToString:@"Pending"]){
        status = [delegate.languageDict objectForKey:@"pending"];
    }else if([[[myExchangeArray objectAtIndex:indexPath.row]objectForKey:@"status"] isEqualToString:@"Accepted"]){
        status = [delegate.languageDict objectForKey:@"accepted"];
    }
    [contentview addSubview:statusLabel];
    [statusLabel setText:status];
    
    
    UIButton * acceptBtn = [[UIButton alloc] init];
    [acceptBtn setFrame:CGRectMake((delegate.windowWidth/2)-105, 180, 100, 30)];
    [acceptBtn setBackgroundColor:green_color];
    [acceptBtn setTitle:[delegate.languageDict objectForKey:@"success"] forState:UIControlStateNormal];
    [acceptBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:13]];
    [acceptBtn.titleLabel setTextColor:whitecolor];
    [acceptBtn.layer setCornerRadius:5];
    [acceptBtn.layer setMasksToBounds:YES];
    [acceptBtn setTag:indexPath.row];
    
    UIButton * declineBtn = [[UIButton alloc] init];
    [declineBtn setFrame:CGRectMake((delegate.windowWidth/2)+5, 180, 100, 30)];
    [declineBtn setBackgroundColor:JoysaleColor];
    [declineBtn setTitle:[delegate.languageDict objectForKey:@"failed"] forState:UIControlStateNormal];
    [declineBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:13]];
    [declineBtn.titleLabel setTextColor:whitecolor];
    [declineBtn.layer setCornerRadius:5];
    [declineBtn.layer setMasksToBounds:YES];
    [declineBtn setTag:indexPath.row];
    [acceptBtn addTarget:self action:@selector(successBtnTapped:) forControlEvents:UIControlEventTouchUpInside];
    [declineBtn addTarget:self action:@selector(failedBtnTapped:) forControlEvents:UIControlEventTouchUpInside];
    
    if (exchangeType==0){
        [statusLabel setHidden:YES];
        
        if ([[[myExchangeArray objectAtIndex:indexPath.row]objectForKey:@"status"]isEqualToString:@"Pending"])
        {
            if ([[[myExchangeArray objectAtIndex:indexPath.row]objectForKey:@"product_enabled"]isEqualToString:@"false"]){
                [declineBtn setTitle:[delegate.languageDict objectForKey:@"admin_blocked"] forState:UIControlStateNormal];
                [declineBtn setFrame:CGRectMake((delegate.windowWidth/2)-80, 180, 160, 30)];
                [contentview addSubview:declineBtn];
                [declineBtn setEnabled:NO];
                
            } else{
                [declineBtn setTitle:[delegate.languageDict objectForKey:@"decline"] forState:UIControlStateNormal];
                [acceptBtn setTitle:[delegate.languageDict objectForKey:@"accept"] forState:UIControlStateNormal];
                [acceptBtn setBackgroundColor:whitecolor];
                [acceptBtn setTitleColor:green_color forState:UIControlStateNormal];
                [acceptBtn.layer setBorderColor:green_color.CGColor];
                [acceptBtn.layer setBorderWidth:1];
                
                [declineBtn setBackgroundColor:whitecolor];
                [declineBtn setTitleColor:JoysaleColor forState:UIControlStateNormal];
                [declineBtn.layer setBorderColor:JoysaleColor.CGColor];
                [declineBtn.layer setBorderWidth:1];
                [contentview addSubview:acceptBtn];
                [contentview addSubview:declineBtn];
            }
        } else if ([[[myExchangeArray objectAtIndex:indexPath.row]objectForKey:@"status"]isEqualToString:@"Success"])
        {
            [acceptBtn setTitle:[delegate.languageDict objectForKey:@"success"] forState:UIControlStateNormal];
            [acceptBtn setFrame:CGRectMake((delegate.windowWidth/2)-50, 180, 100, 30)];
            [contentview addSubview:acceptBtn];
            [acceptBtn setEnabled:NO];
            
        }
        else
        {
            [declineBtn setTitle:[delegate.languageDict objectForKey:@"failed"] forState:UIControlStateNormal];
            [acceptBtn setTitle:[delegate.languageDict objectForKey:@"success"] forState:UIControlStateNormal];
            [contentview addSubview:acceptBtn];
            [contentview addSubview:declineBtn];
        }
        
    }else if(exchangeType==1){
        [declineBtn setTitle:[delegate.languageDict objectForKey:@"failed"] forState:UIControlStateNormal];
        [declineBtn addTarget:self action:@selector(failedBtnTapped:) forControlEvents:UIControlEventTouchUpInside];
        [statusLabel setHidden:YES];
        [contentview addSubview:declineBtn];
        if ([[[myExchangeArray objectAtIndex:indexPath.row]objectForKey:@"status"]isEqualToString:@"Pending"])
        {
            if ([[[myExchangeArray objectAtIndex:indexPath.row]objectForKey:@"product_enabled"]isEqualToString:@"false"]){
                [declineBtn setTitle:[delegate.languageDict objectForKey:@"admin_blocked"] forState:UIControlStateNormal];
                [declineBtn setFrame:CGRectMake((delegate.windowWidth/2)-   80, 180, 160, 30)];
                [contentview addSubview:declineBtn];
                [declineBtn setEnabled:NO];
                
            } else{
                [declineBtn setFrame:CGRectMake((delegate.windowWidth/2)-50, 180, 100, 30)];
                [declineBtn setTitle:[delegate.languageDict objectForKey:@"cancel"] forState:UIControlStateNormal];
                [declineBtn setBackgroundColor:whitecolor];
                [declineBtn setTitleColor:JoysaleColor forState:UIControlStateNormal];
                [declineBtn.layer setBorderColor:JoysaleColor.CGColor];
                [declineBtn.layer setBorderWidth:1];
            }
            
        }
        else  if ([[[myExchangeArray objectAtIndex:indexPath.row]objectForKey:@"status"]isEqualToString:@"Success"])
            
        {
            [declineBtn setTitle:[delegate.languageDict objectForKey:@"success"] forState:UIControlStateNormal];
            [declineBtn setEnabled:NO];
            [declineBtn setBackgroundColor:green_color];
            [declineBtn setTitleColor:whitecolor forState:UIControlStateNormal];
            [declineBtn.layer setBorderColor:whitecolor.CGColor];
            [declineBtn.layer setBorderWidth:1];
            
            [declineBtn setFrame:CGRectMake((delegate.windowWidth/2)-50, 180, 100, 30)];
        }else{
            [declineBtn setTitle:[delegate.languageDict objectForKey:@"failed"] forState:UIControlStateNormal];
            [declineBtn setEnabled:NO];
            [declineBtn setFrame:CGRectMake((delegate.windowWidth/2)-50, 180, 100, 30)];
        }
    }
    else{
        [statusLabel setHidden:YES];
        [acceptBtn setEnabled:NO];
        [declineBtn setEnabled:NO];
        
        if(exchangeType==2){
            [acceptBtn setTitle:[delegate.languageDict objectForKey:@"accepted"] forState:UIControlStateNormal];
            [acceptBtn setFrame:CGRectMake((delegate.windowWidth/2)-50, 180, 100, 30)];
            [contentview addSubview:acceptBtn];
            
        }else{
            [acceptBtn setHidden:YES];
            if ([[[myExchangeArray objectAtIndex:indexPath.row]objectForKey:@"status"]  isEqual: @"Cancelled"]){
                [declineBtn setTitle:[delegate.languageDict objectForKey:@"failed"] forState:UIControlStateNormal];
            }
            else if ([[[myExchangeArray objectAtIndex:indexPath.row]objectForKey:@"status"]  isEqual: @"Sold"]){
                [declineBtn setTitle:[delegate.languageDict objectForKey:@"soldout"] forState:UIControlStateNormal];
            }
            else if ([[[myExchangeArray objectAtIndex:indexPath.row]objectForKey:@"status"]  isEqual: @"expired"]){
                [declineBtn setTitle:[delegate.languageDict objectForKey:@"expired"] forState:UIControlStateNormal];
            }
            else if ([[[myExchangeArray objectAtIndex:indexPath.row]objectForKey:@"status"]  isEqual: @"Expired"]){
                [declineBtn setTitle:[delegate.languageDict objectForKey:@"expired"] forState:UIControlStateNormal];
            }
            else{
                [declineBtn setTitle:[delegate.languageDict objectForKey:@"declined"] forState:UIControlStateNormal];
            }
            
            [declineBtn setFrame:CGRectMake((delegate.windowWidth/2)-50, 180, 100, 30)];
            [contentview addSubview:declineBtn];
            
            
        }
    }
    
    UIButton * viewOrderBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [viewOrderBtn setBackgroundColor:clearcolor];
    [viewOrderBtn setTag:indexPath.row];
    btnClickTag = indexPath.row;
    //  [viewOrderBtn addTarget:self action:@selector(viewOrderBtnTapped:) forControlEvents:UIControlEventTouchUpInside];
    if (exchangeType==0||exchangeType==1)
    {
        [viewOrderBtn setHidden:NO];
    }
    else
    {
        [viewOrderBtn setHidden:YES];
    }
    [viewOrderBtn setFrame:CGRectMake(0,0,delegate.windowWidth,230)];
    //    [contentview addSubview:viewOrderBtn];
    
    
    UIButton * clickBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [clickBtn setBackgroundColor:clearcolor];
    [clickBtn setTag:indexPath.row];
    [clickBtn addTarget:self action:@selector(arrowClicked:) forControlEvents:UIControlEventTouchUpInside];
    [clickBtn setFrame:CGRectMake((delegate.windowWidth/2)-7.5,108,15,25)];
    //    [contentview addSubview:clickBtn];
    
    UIButton *exchangeImgBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [exchangeImgBtn setFrame:CGRectMake((delegate.windowWidth/2)-127.5,80,80,80)];
    exchangeImgBtn.layer.cornerRadius=40;
    exchangeImgBtn.layer.masksToBounds=YES;
    [exchangeImgBtn setTag:indexPath.row];
    
    [exchangeImgBtn addTarget:self action:@selector(exchangePicBtnClicked:) forControlEvents:UIControlEventTouchUpInside];
    [contentview addSubview:exchangeImgBtn];
    
    
    UIButton * youImgBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [youImgBtn setFrame:CGRectMake((delegate.windowWidth/2)+47.5,80,80,80)];
    [youImgBtn addTarget:self action:@selector(yourPicBtnClicked:) forControlEvents:UIControlEventTouchUpInside];
    youImgBtn.layer.cornerRadius=40;
    [youImgBtn setTag:indexPath.row];
    youImgBtn.layer.masksToBounds=YES;
    [contentview addSubview:youImgBtn];
    
    
    if (exchangeType==0||exchangeType==1)
    {
        [exchangeImgBtn setHidden:NO];
        [youImgBtn setHidden:NO];
        
    }
    else
    {
        [exchangeImgBtn setHidden:YES];
        [youImgBtn setHidden:YES];
        
    }
    
    
    if([delegate.languageSelected isEqualToString:@"Arabic"]){
        [usernameLabel setTextAlignment:NSTextAlignmentRight];
        [dateLabel setTextAlignment:NSTextAlignmentRight];
        [userImageview setFrame:CGRectMake(delegate.windowWidth-60,10,40,40)];
        [usernameLabel setFrame:CGRectMake(20,10,delegate.windowWidth-90,20)];
        [dateLabel setFrame:CGRectMake(20,30,delegate.windowWidth-90,20)];
        [exchangeItemImageview  setFrame:CGRectMake((delegate.windowWidth/2)+47.5,80,80,80)];
        [youItemImageview  setFrame:CGRectMake((delegate.windowWidth/2)-127.5,80,80,80)];
    }
    
    [cell.contentView addSubview:contentview];
    [cell.contentView setBackgroundColor:[UIColor clearColor]];
    [cell setBackgroundColor:[UIColor clearColor]];
    return cell;
}

#pragma mark ButtonAction
-(void) arrowClicked:(id) sender{
    [self showchatPopup:YES];
    //    [self.navigationController popViewControllerAnimated:YES];
}

#pragma mark - Accept and Cancel Exchange
-(void) successBtnTapped:(id) sender
{
    dispatch_async(dispatch_get_main_queue(), ^{
        
        [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
        int index = (int)[sender tag];
        
        if ([delegate connectedToNetwork] == NO)
        {
            [delegate networkError];
        }else{
            
            NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
            NSString *urlString = [NSString stringWithFormat:@"%@exchangestatus",restSiteURL];
            NSURL *url = [NSURL URLWithString:urlString];
            NSString *userUpdate = nil ;
            if ([[[myExchangeArray objectAtIndex:index]objectForKey:@"status"]isEqualToString:@"Pending"])
            {
                //                userUpdate = [NSString stringWithFormat:@"%@&user_id=%@&exchange_id=%@&status=accept",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[myExchangeArray objectAtIndex:index]objectForKey:@"exchange_id"]];
                userUpdate = [NSString stringWithFormat:@"%@&user_id=%@&exchange_id=%@&status=success",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[myExchangeArray objectAtIndex:index]objectForKey:@"exchange_id"]];
            }
            else
            {
                userUpdate = [NSString stringWithFormat:@"%@&user_id=%@&exchange_id=%@&status=success",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[myExchangeArray objectAtIndex:index]objectForKey:@"exchange_id"]];
                
            }
            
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
                    dispatch_async(dispatch_get_main_queue(), ^{
                        NSError *parseError = nil;
                        NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                        if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                        {
                            
                            [self showAlertconroll:[delegate.languageDict objectForKey:@"Exchange_updated_successfully"] tag:0 subject:[delegate.languageDict objectForKey:@"success"]];
                        }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                            [HSUtility adminDisable];
                        }
                        else
                        {
                            //Status Already Updated
                            if([[responseDictionary objectForKey:@"message"] isEqualToString:@"Status Already Updated"]){
                                [self showAlertconroll:[delegate.languageDict objectForKey:@"Status Already Updated"] tag:5 subject:[delegate.languageDict objectForKey:@"success"]];
                            }else{
                                [self showAlertconroll:[responseDictionary objectForKey:@"message"] tag:1 subject:[delegate.languageDict objectForKey:@"success"]];
                                
                            }
                        }
                    });
                }
            }];
            [dataTask resume];
        }
    });
}

-(void) failedBtnTapped:(id) sender
{
    dispatch_async(dispatch_get_main_queue(), ^{
        int index = (int)[sender tag];
        
        [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
        
        
        if ([delegate connectedToNetwork] == NO)
        {
            [delegate networkError];
        }else{
            
            NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
            NSString *urlString = [NSString stringWithFormat:@"%@exchangestatus",restSiteURL];
            NSURL *url = [NSURL URLWithString:urlString];
            NSString *userUpdate ;
            if ([[[myExchangeArray objectAtIndex:index]objectForKey:@"status"]isEqualToString:@"Pending"])
            {
                if (exchangeType==0)
                {
                    userUpdate = [NSString stringWithFormat:@"%@&user_id=%@&exchange_id=%@&status=decline",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[myExchangeArray objectAtIndex:index]objectForKey:@"exchange_id"]];
                }
                else
                {
                    userUpdate = [NSString stringWithFormat:@"%@&user_id=%@&exchange_id=%@&status=cancel",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[myExchangeArray objectAtIndex:index]objectForKey:@"exchange_id"]];
                }
            }
            else
            {
                userUpdate = [NSString stringWithFormat:@"%@&user_id=%@&exchange_id=%@&status=failed",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[myExchangeArray objectAtIndex:index]objectForKey:@"exchange_id"]];
                
            }
            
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
                    dispatch_async(dispatch_get_main_queue(), ^{
                        NSError *parseError = nil;
                        NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                        if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                        {
                            exchangeType = 3;
                            [incommingExchangeBtn setTitleColor:filterHeadercolor forState:UIControlStateNormal];
                            [outgoingExchangeBtn setTitleColor:filterHeadercolor forState:UIControlStateNormal];
                            [successExchangeBtn setTitleColor:filterHeadercolor forState:UIControlStateNormal];
                            [failedExchangeBtn setTitleColor:JoysaleColor forState:UIControlStateNormal];
                            [self showAlertconroll:[delegate.languageDict objectForKey:@"Exchange_updated_successfully"] tag:0 subject:[delegate.languageDict objectForKey:@"success"]];
                        }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                            [HSUtility adminDisable];
                        }
                        else
                        {
                            //                            exchangeType = 3;
                            //                            [incommingExchangeBtn setTitleColor:filterHeadercolor forState:UIControlStateNormal];
                            //                            [outgoingExchangeBtn setTitleColor:filterHeadercolor forState:UIControlStateNormal];
                            //                            [successExchangeBtn setTitleColor:filterHeadercolor forState:UIControlStateNormal];
                            //                            [failedExchangeBtn setTitleColor:JoysaleColor forState:UIControlStateNormal];
                            [self myExchangePageParsingFunction];
                            
                            //Status Already Updated
                            if([[responseDictionary objectForKey:@"message"] isEqualToString:@"Status Already Updated"]){
                                [self showAlertconroll:[delegate.languageDict objectForKey:@"Status Already Updated"] tag:5 subject:[delegate.languageDict objectForKey:@"success"]];
                            }else{
                                [self showAlertconroll:[responseDictionary objectForKey:@"message"] tag:1 subject:[delegate.languageDict objectForKey:@"success"]];
                                
                            }
                        }
                    });
                }
            }];
            [dataTask resume];
            
        }
    });
}

#pragma mark - Alert Customization

-(void) showAlertconroll:(NSString*)message tag:(int)tag subject:(NSString*)subject
{
    
    
    //    [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
    
    
    UIAlertController *controller = [UIAlertController alertControllerWithTitle: subject message: message
                                                                 preferredStyle: UIAlertControllerStyleAlert];
    UIAlertAction *alertAction = [UIAlertAction actionWithTitle: @"Ok"
                                                          style: UIAlertActionStyleDestructive
                                                        handler: ^(UIAlertAction *action) {
        if (tag==0)
        {
            if([[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]!=NULL)    {
                [self performSelectorOnMainThread:@selector(myExchangePageParsingFunction) withObject:nil waitUntilDone:YES];
            }//                                                                if (exchangeBtnType==3)
            //                                                                {
            //                                                                    [failedBtn setTitle:[delegate.languageDict objectForKey:@"failed"] forState:UIControlStateNormal];
            //                                                                    [successBtn setTitle:[delegate.languageDict objectForKey:@"success"] forState:UIControlStateNormal];
            //
            //                                                                    NSMutableDictionary *tempDict = [[NSMutableDictionary alloc]init];
            //                                                                    [tempDict addEntriesFromDictionary:[delegate.exchangeDetaiArray objectAtIndex:0]];
            //
            //                                                                    [tempDict setObject:@"Accepted" forKey:@"status"];
            //                                                                    [delegate.exchangeDetaiArray replaceObjectAtIndex:0 withObject:tempDict];
            //                                                                }
            //                                                                else
            //                                                                {
            //
            //                                                                    delegate.currentChater = @"";
            //                                                                    [self.navigationController popViewControllerAnimated:NO];
            //                                                                }
            //                                                            }else if(tag == 5){
            //                                                                delegate.currentChater = @"";
            //                                                                [self.navigationController popViewControllerAnimated:NO];
            //                                                            }
            ////                                                            if ([statusBar respondsToSelector:@selector(setBackgroundColor:)]) {
            ////                                                                statusBar.backgroundColor = AppThemeColor;
            ////                                                            }
        }
    }];
    [controller addAction: alertAction];
    [self.view.window.rootViewController presentViewController: controller animated: YES completion: nil];
}

#pragma mark  Show Sucessful popup

-(void)showchatPopup:(BOOL) approveflag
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

    NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
    paragraphStyle.lineSpacing = 50;
    NSString *size = @"<header><meta name='viewport' content='width=device-width, initial-scale=1.0, maximum-scale=1.0, minimum-scale=1.0, user-scalable=no'></header>";
    NSString * htmlStr = [NSString stringWithFormat:@"<div style=\"font-family: %@;text-align:justify;width:%f;word-wrap:break-word; font-size: %i\">%@</div>",
                          appFontRegular,delegate.windowWidth-30,
                          17,
                          [[delegate.privacyDetailsDict objectForKey:@"privacy_content"]objectForKey:@"content"]];
 NSString *htmlString = [[delegate.privacyDetailsDict objectForKey:@"privacy_content"]objectForKey:@"content"];
    [webView loadHTMLString:[size stringByAppendingString:htmlStr] baseURL:nil];
    [callView addSubview:webView];
    
    
    UIButton *close_Btn = [[UIButton alloc]init];
    [close_Btn setFrame:CGRectMake(0, 440, callView.frame.size.width, 40)];
    [close_Btn setBackgroundColor:redcolor];
//    close_Btn.layer.cornerRadius = 3.0f;
    close_Btn.clipsToBounds = true;
    [close_Btn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:16]];
    [close_Btn setTitleColor:whitecolor forState:UIControlStateNormal];
    [close_Btn setTitle:@"Ok continue to chat or call" forState:UIControlStateNormal];
    [close_Btn setTag:btnClickTag];
    //    [close_Btn setImage:[UIImage imageNamed:@"close-gray.png"] forState:UIControlStateNormal];
    //    [viewOrderBtn addTarget:self action:@selector(viewOrderBtnTapped:) forControlEvents:UIControlEventTouchUpInside];
    [close_Btn addTarget:self action:@selector(viewOrderBtnTapped:) forControlEvents:UIControlEventTouchUpInside];
    [callView addSubview:close_Btn];
}

-(void)closechatPopup:(id) sender
{
    [delegate.exchangeDetaiArray removeAllObjects];
    [delegate.exchangeDetaiArray addObject:[myExchangeArray objectAtIndex:(int)[sender btnClickTag]]];
    [delegate.exchangeDetaiArray addObject:[NSString stringWithFormat:@"%d",exchangeType]];
    [delegate.exchangeDetaiArray addObject:[NSString stringWithFormat:@"-1"]];
    [delegate.exchangeDetaiArray addObject:[NSString stringWithFormat:@"%d",(int)[sender btnClickTag]]];
    
    ExchangeDetailPage * exchangeDetailPageObj = [[ExchangeDetailPage alloc]initWithNibName:@"ExchangeDetailPage" bundle:nil];
    [self.navigationController pushViewController:exchangeDetailPageObj animated:YES];
}


#pragma mark - TableViewDelagete
-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section
{
    return 0;
}

#pragma mark - ButtonAction

-(void)viewOrderBtnTapped:(id) sender
{
    PopupView.hidden = YES;
    [delegate.exchangeDetaiArray removeAllObjects];
    [delegate.exchangeDetaiArray addObject:[myExchangeArray objectAtIndex:(int)[sender tag]]];
    [delegate.exchangeDetaiArray addObject:[NSString stringWithFormat:@"%d",exchangeType]];
    [delegate.exchangeDetaiArray addObject:[NSString stringWithFormat:@"-1"]];
    [delegate.exchangeDetaiArray addObject:[NSString stringWithFormat:@"%d",(int)[sender tag]]];
    
    ExchangeDetailPage * exchangeDetailPageObj = [[ExchangeDetailPage alloc]initWithNibName:@"ExchangeDetailPage" bundle:nil];
    [self.navigationController pushViewController:exchangeDetailPageObj animated:YES];
}

-(IBAction)incomingExangeTapped:(id) sender
{
    if (exchangeType!=0)
    {
        exchangeType = 0;
        [incommingExchangeBtn setTitleColor:JoysaleColor forState:UIControlStateNormal];
        [outgoingExchangeBtn setTitleColor:filterHeadercolor forState:UIControlStateNormal];
        [successExchangeBtn setTitleColor:filterHeadercolor forState:UIControlStateNormal];
        [exchangeTableView setHidden:YES];
        [failedExchangeBtn setTitleColor:filterHeadercolor forState:UIControlStateNormal];
        [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
        [self myExchangePageParsingFunction];
    }
}

-(IBAction)outgoingExangeTapped:(id) sender
{
    if (exchangeType!=1)
    {
        exchangeType = 1;
        [incommingExchangeBtn setTitleColor:filterHeadercolor forState:UIControlStateNormal];
        [outgoingExchangeBtn setTitleColor:JoysaleColor forState:UIControlStateNormal];
        [successExchangeBtn setTitleColor:filterHeadercolor forState:UIControlStateNormal];
        [failedExchangeBtn setTitleColor:filterHeadercolor forState:UIControlStateNormal];
        [exchangeTableView setHidden:YES];
        [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
        [self myExchangePageParsingFunction];
    }
}

-(IBAction)successExangeTapped:(id) sender
{
    if (exchangeType!=2)
    {
        exchangeType = 2;
        [incommingExchangeBtn setTitleColor:filterHeadercolor forState:UIControlStateNormal];
        [outgoingExchangeBtn setTitleColor:filterHeadercolor forState:UIControlStateNormal];
        [successExchangeBtn setTitleColor:JoysaleColor forState:UIControlStateNormal];
        [failedExchangeBtn setTitleColor:filterHeadercolor forState:UIControlStateNormal];
        [exchangeTableView setHidden:YES];
        [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
        [self myExchangePageParsingFunction];
    }
}

-(IBAction)failedExangeTapped:(id) sender
{
    if (exchangeType!=3)
    {
        exchangeType = 3;
        [incommingExchangeBtn setTitleColor:filterHeadercolor forState:UIControlStateNormal];
        [outgoingExchangeBtn setTitleColor:filterHeadercolor forState:UIControlStateNormal];
        [successExchangeBtn setTitleColor:filterHeadercolor forState:UIControlStateNormal];
        [failedExchangeBtn setTitleColor:JoysaleColor forState:UIControlStateNormal];
        [exchangeTableView setHidden:YES];
        [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
        [self myExchangePageParsingFunction];
    }
}

-(void) setBtnConfig:(int) idx{
    
}


-(void) exchangePicBtnClicked:(id) sender
{
    
    [delegate.exchangeDetaiArray removeAllObjects];
    [delegate.exchangeDetaiArray addObject:[myExchangeArray objectAtIndex:(int)[sender tag]]];
    [delegate.exchangeDetaiArray addObject:[NSString stringWithFormat:@"%d",exchangeType]];
    [delegate.exchangeDetaiArray addObject:[NSString stringWithFormat:@"-1"]];
    [delegate.exchangeDetaiArray addObject:[NSString stringWithFormat:@"%d",(int)[sender tag]]];
    
    
    [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
    [self productDetaiPageNavigation:[[delegate.exchangeDetaiArray objectAtIndex:0]valueForKeyPath:@"exchange_product.item_id"]];
}
-(void) yourPicBtnClicked:(id) sender
{
    [delegate.exchangeDetaiArray removeAllObjects];
    [delegate.exchangeDetaiArray addObject:[myExchangeArray objectAtIndex:(int)[sender tag]]];
    [delegate.exchangeDetaiArray addObject:[NSString stringWithFormat:@"%d",exchangeType]];
    [delegate.exchangeDetaiArray addObject:[NSString stringWithFormat:@"-1"]];
    [delegate.exchangeDetaiArray addObject:[NSString stringWithFormat:@"%d",(int)[sender tag]]];
    
    
    [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
    [self productDetaiPageNavigation:[[delegate.exchangeDetaiArray objectAtIndex:0]valueForKeyPath:@"my_product.item_id"]];
}

-(void)productDetaiPageNavigation:(NSString*)itemId
{
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }else
    {
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@searchbyitem",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate =[NSString stringWithFormat:@"%@&item_id=%@&user_id=%@&lang_type=%@",restAuth,itemId,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[delegate gettingLanguageCode]];
        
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
                        NSMutableDictionary *defaultDict = [[NSMutableDictionary alloc]init];
                        NSMutableDictionary *temp = [[NSMutableDictionary alloc]init];
                        [temp addEntriesFromDictionary:responseDictionary];
                        [defaultDict addEntriesFromDictionary:[delegate.defensiveClassObj testingHomePageData:temp type:@""]];
                        [itemDetailArray removeAllObjects];
                        [itemDetailArray addObjectsFromArray:[[defaultDict objectForKey:@"result"]objectForKey:@"items"]];
                        [self performSelectorOnMainThread:@selector(pageRedirection) withObject:nil waitUntilDone:YES];
                    });
                    
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
//                    [HSUtility adminDisable];
                    if ([responseDictionary objectForKey:@"deleted_user"] != nil) {
                                       BOOL deleted_user = [responseDictionary objectForKey:@"deleted_user"];
                                        if (deleted_user) {
                                            [HSUtility DeletedAccount];
                                        }
                                        
                                    }else{
                                        [HSUtility adminDisable];
                                    }
                }
            }
        }];
        [dataTask resume];
    }
}
#pragma mark  Redirect to itemDetail
-(void) pageRedirection
{
    int tag =0;
    int viewCount =[[[itemDetailArray objectAtIndex:tag]objectForKey:@"views_count"]intValue];
    viewCount = viewCount+1;
    
    if ([NSString stringWithFormat:@"%d",viewCount] != (NSString*)[NSNull null])
    {
        if ([[itemDetailArray objectAtIndex:tag]isKindOfClass:[NSDictionary class]])
        {
            NSMutableDictionary * dict = [[NSMutableDictionary alloc]init];
            [dict addEntriesFromDictionary:[itemDetailArray objectAtIndex:tag]];
            [dict setObject:[NSString stringWithFormat:@"%d",viewCount] forKey:@"views_count"];
            [itemDetailArray replaceObjectAtIndex:tag withObject:dict];
            [dict release];
            
        }
    }
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
    
    ItemDetailPage * itemDetailPageObj = [[ItemDetailPage alloc]initWithNibName:@"ItemDetailPage" bundle:nil];
    [itemDetailPageObj detailPageArray:itemDetailArray selectedIndex:tag];
    [self.navigationController pushViewController:itemDetailPageObj animated:YES];
    
    
}
#pragma mark - ParsingFunction

-(void) myExchangePageParsingFunction
{
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }else{
        [noitemLbl setHidden:YES];
        [self.view setUserInteractionEnabled:NO];
        
        
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@myexchanges",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate ;
        if(exchangeType==0)
        {
            userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&type=incoming",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]];
        }
        else if(exchangeType==1)
        {
            userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&type=outgoing",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]];
        }
        else if(exchangeType==2)
        {
            userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&type=success",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]];
        }
        else
        {
            userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&type=failed",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]];
        }
        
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
                [delegate.exchangeDetaiArray removeAllObjects];
                [myExchangeArray removeAllObjects];
                
                NSError *parseError = nil;
                NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                {
                    dispatch_async(dispatch_get_main_queue(), ^{
                        [myExchangeArray addObjectsFromArray:[[responseDictionary objectForKey:@"result"]objectForKey:@"exchange"]];
                        [exchangeTableView reloadData];
                        [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                        [self checkifhaveData];
                        //                            [self performSelectorOnMainThread:@selector(checkifhaveData) withObject:nil waitUntilDone:YES];
                        [self.view setUserInteractionEnabled:YES];
                        [refreshControl endRefreshing];
                        
                    });
                    
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                    [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                }
                else
                {
                    dispatch_async(dispatch_get_main_queue(), ^{
                        [exchangeTableView reloadData];
                        [self checkifhaveData];
                        //                            [self performSelectorOnMainThread:@selector(checkifhaveData) withObject:nil waitUntilDone:YES];
                        [self stopLoading];
                        [self.view setUserInteractionEnabled:YES];
                        [refreshControl endRefreshing];
                        [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                    });
                }
            }
        }];
        [dataTask resume];
    }
}
#pragma mark  pulltoRefresh and  No loadmore ParsingFunction

- (void)refreshTable
{
    [myExchangeArray removeAllObjects];
    [exchangeTableView reloadData];
    
    if([[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]!=NULL)    {
        [self performSelectorOnMainThread:@selector(myExchangePageParsingFunction) withObject:nil waitUntilDone:YES];
    }
}




#pragma  mark - Dealloc and memory Warning

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
}

- (void)dealloc {
    [MainView release];
    [super dealloc];
}
@end
