//
//  BillingandInvoice.m
//  HSJoysale
//
//  Created by APPLE on 30/05/20.
//  Copyright © 2020 Hitasoft. All rights reserved.
//

#import "BillingandInvoice.h"
#import "AdvertiseHistory.h"
#import "currentplan.h"
#import "MyPromotion.h"
#import "BillingAddress.h"
#import "SubscriptionHistroy.h"
#import "ExtraPaymentViewController.h"

@interface BillingandInvoice ()

@end

@implementation BillingandInvoice

- (void)viewDidLoad {
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    billingListArray = [[NSMutableArray alloc]initWithCapacity:0];

    [billingListArray addObject:[delegate.languageDict objectForKey:@"my_ads_subcription"]];
    [billingListArray addObject:[delegate.languageDict objectForKey:@"my_promotion"]];
    [billingListArray addObject:[delegate.languageDict objectForKey:@"my_banner_history"]];
//    [billingListArray addObject:[delegate.languageDict objectForKey:@"extra_payment"]];  //Sathish
    [billingListArray addObject:[delegate.languageDict objectForKey:@"billing_address"]];
   // [billingListArray addObject:[delegate.languageDict objectForKey:@"BillingAndInvoice"]];

    if (isAboveiOSVersion7)
    {
        self.edgesForExtendedLayout = UIRectEdgeNone;
    }
    [self.view setBackgroundColor:BackGroundColor];
    [self.navigationController setNavigationBarHidden:NO];
    
    //Properties
    billingInvoiceTable = [[UITableView alloc] init];
    billingInvoiceTable.delegate=self;
    billingInvoiceTable.dataSource=self;
    [billingInvoiceTable setBackgroundColor:BackGroundColor];
    [billingInvoiceTable reloadData];
    [billingInvoiceTable setFrame:CGRectMake(0,0,delegate.windowWidth,delegate.windowHeight-110)];
    [billingInvoiceTable setSeparatorColor:clearcolor];
    [self.view addSubview:billingInvoiceTable];
    
    loadingErrorViewBG = [[UIView alloc]init];
    loadingErrorViewBG.frame = CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight);
    [loadingErrorViewBG setBackgroundColor:[UIColor clearColor]];
    [loadingErrorViewBG setHidden:YES];

    [self barButtonFunction];

    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
}

- (void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:NO];
    [delegate.tabViewControllerObj.tabBarController showNewTabBar];
    [billingInvoiceTable setUserInteractionEnabled:YES];
}

-(void) barButtonFunction
{

    UIView * leftNaviNaviButtonView = [[UIView alloc] initWithFrame:CGRectMake(0, 0,delegate.windowWidth, 44)];
    [leftNaviNaviButtonView setBackgroundColor:AppThemeColor];
//    self.navigationController.view.backgroundColor = AppThemeColor;

    UIBarButtonItem * negativeSpacer = [[[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFixedSpace target:nil action:nil]autorelease];

    if (isAboveiOSVersion7)
    {
        negativeSpacer.width = -20;
    }
    else
    {
        negativeSpacer.width = -16;
    }
    UIButton *backBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [backBtn setBackgroundColor:[UIColor clearColor]];
    [backBtn setTag:1000];
    [backBtn setFrame:CGRectMake(0+[HSUtility adjustablePadding],2,45,40)];
    backBtn.imageEdgeInsets = UIEdgeInsetsMake(8, 0, 8, 0);
    [backBtn setImage:[UIImage imageNamed:@"back_btnitem.png"] forState:UIControlStateNormal];
    [backBtn setImage:[UIImage imageNamed:@"back_btnitem.png"] forState:UIControlStateHighlighted];
    [backBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [backBtn addTarget:self action:@selector(backBtnTapped) forControlEvents:UIControlEventTouchUpInside];
    [leftNaviNaviButtonView addSubview:backBtn];
    
    UILabel * titleLabel = [[[UILabel alloc]init]autorelease];
    [titleLabel setText:[NSString stringWithFormat:@" %@",[delegate.languageDict objectForKey:@"BillingAndInvoice"]]];
    [titleLabel setTextColor:whitecolor];
    [titleLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
    [titleLabel setFrame:CGRectMake(50+[HSUtility adjustablePadding],7,delegate.windowWidth-100,30)];
    [leftNaviNaviButtonView addSubview:titleLabel];
    [titleLabel setTextAlignment:NSTextAlignmentCenter];
    
    [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:leftNaviNaviButtonView]autorelease], nil]];
    [leftNaviNaviButtonView release];
}

-(void)backBtnTapped
{
    [self.navigationController popViewControllerAnimated:YES];
}

/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

#pragma mark - TableViewDataSource
-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    
    return 1;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    return 55;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return [billingListArray count];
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
    [contentview setBackgroundColor:[UIColor whiteColor]];
    [contentview setFrame:CGRectMake(0,0,delegate.windowWidth,50)];
    
    UILabel * contentLable = [[[UILabel alloc]init]autorelease];
    [contentLable setFrame:CGRectMake(15,0,318,50)];
    [contentLable setBackgroundColor:[UIColor clearColor]];
    [contentLable setFont:[UIFont fontWithName:appFontRegular size:15]];
    [contentLable setText:[billingListArray objectAtIndex:indexPath.row]];
    [contentLable setTextColor:headercolor];
    [contentLable setTextAlignment:NSTextAlignmentLeft];
    [contentview addSubview:contentLable];
    
    
    if([delegate.languageSelected isEqualToString:@"Arabic"]){
        [contentLable setFrame:CGRectMake(45,0,((contentview.frame.size.width))-53,50)];
        [contentLable setTextAlignment:NSTextAlignmentRight];
        UIImageView *arrowImg = [[[UIImageView alloc] init] autorelease];
        [arrowImg setImage:[UIImage imageNamed:@"OutArrowImg.png"]];
        [arrowImg setContentMode:UIViewContentModeScaleAspectFit];
        [arrowImg setFrame:CGRectMake(5, 15, 20, 20)];
        [contentview addSubview:arrowImg];
    }else{
        UIImageView *arrowImg = [[[UIImageView alloc] init] autorelease];
        [arrowImg setImage:[UIImage imageNamed:@"InArrowImg.png"]];
        [arrowImg setContentMode:UIViewContentModeScaleAspectFit];
        [arrowImg setFrame:CGRectMake(delegate.windowWidth-30, 15, 18, 18)];
        [contentview addSubview:arrowImg];
//      cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
//      cell.tintColor = [UIColor colorWithRed:228.0/255.0 green:0.0/255.0 blue:70.0/255.0 alpha:1.0];
    }
    UIView * lineview = [[[UIView alloc]init]autorelease];
    [lineview setBackgroundColor:lineviewColor];
    [lineview setFrame:CGRectMake(0,50,contentview.frame.size.width,0.7)];
    [contentview addSubview:lineview];
    
    [cell.contentView addSubview:contentview];
    [cell.contentView setBackgroundColor:[UIColor clearColor]];
    [cell setBackgroundColor:[UIColor clearColor]];

    return cell;
}


#pragma mark TableViewDelegate
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    [billingInvoiceTable setUserInteractionEnabled:NO];
//    HelpDetailPage * helpDetailPageObj = [[HelpDetailPage alloc]initWithNibName:@"HelpDetailPage" bundle:nil];
//    [helpDetailPageObj loadcontent:[HelpArray objectAtIndex:indexPath.row]];
//    [self.navigationController pushViewController:helpDetailPageObj animated:YES];
    if ([[billingListArray objectAtIndex:indexPath.row]isEqualToString:[delegate.languageDict objectForKey:@"my_ads_subcription"]])
    {
        NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
        if ([defaultuser objectForKey:@"USERID"]!=NULL)
        {
            currentplan * currentplaneObj = [[currentplan alloc]init];
            [self.navigationController pushViewController:currentplaneObj animated:YES];
            [currentplaneObj release];
        }
    }
//    else if ([[billingListArray objectAtIndex:indexPath.row]isEqualToString:[delegate.languageDict objectForKey:@"BillingAndInvoice"]])
//    {
//        NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
//        if ([defaultuser objectForKey:@"USERID"]!=NULL)
//        {
//            SubscriptionHistroy * currentplaneObj = [[SubscriptionHistroy alloc]init];
//            [self.navigationController pushViewController:currentplaneObj animated:YES];
//            [currentplaneObj release];
//        }
//    }
    else if ([[billingListArray objectAtIndex:indexPath.row]isEqualToString:[delegate.languageDict objectForKey:@"my_promotion"]])
    {
        NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
        if ([defaultuser objectForKey:@"USERID"]!=NULL)
        {
            MyPromotion * promotePageObj = [[MyPromotion alloc]init];
            [self.navigationController pushViewController:promotePageObj animated:YES];
            [promotePageObj release];
        }
    }
    else if ([[billingListArray objectAtIndex:indexPath.row]isEqualToString:[delegate.languageDict objectForKey:@"my_banner_history"]])
    {
        NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
        if ([defaultuser objectForKey:@"USERID"]!=NULL)
        {
            AdvertiseHistory * AdvertiseHistoryPageObj = [[AdvertiseHistory alloc]init];
            [self.navigationController pushViewController:AdvertiseHistoryPageObj animated:YES];
            [AdvertiseHistoryPageObj release];
        }
    }
    /*   //Sathish
    else if ([[billingListArray objectAtIndex:indexPath.row]isEqualToString:[delegate.languageDict objectForKey:@"extra_payment"]])
    {
        NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
        if ([defaultuser objectForKey:@"USERID"]!=NULL)
        {
            ExtraPaymentViewController * ExtraPaymentPageObj = [[ExtraPaymentViewController alloc]init];
            [self.navigationController pushViewController:ExtraPaymentPageObj animated:YES];
            [ExtraPaymentPageObj release];
        }
    }
     */  //Sathish
    else if ([[billingListArray objectAtIndex:indexPath.row]isEqualToString:[delegate.languageDict objectForKey:@"billing_address"]])
    {
        NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
        if ([defaultuser objectForKey:@"USERID"]!=NULL)
        {
            BillingAddress * BillingAddressObj = [[BillingAddress alloc]init];
            [self.navigationController pushViewController:BillingAddressObj animated:YES];
            [BillingAddressObj release];
        }
    }
}



@end
