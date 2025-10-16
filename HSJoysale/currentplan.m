//
//  AdvertiseDetails.m
//  HSJoysale
//   srinivas
//  Created by HTS-Product on 23/07/19.
//  Copyright © 2019 Hitasoft. All rights reserved.
//

#import "currentplan.h"
#import "SubscriptionHistroy.h"

@interface currentplan ()<UIScrollViewDelegate>

@end

@implementation currentplan

@synthesize newUserFlag;

- (void)viewDidLoad {
    //add
    
    [self loadSubscriptionData];

    subscriptionArray = [[NSMutableArray alloc]initWithCapacity:0];
    email = [[delegate.UserDetailArray objectAtIndex:0] objectForKey:@"email"];

    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
//    [self loadingIndicator];
    [self performSelectorOnMainThread:@selector(startLoading) withObject:nil waitUntilDone:YES];

    [self initialSetup];

    [noimg setFrame:CGRectMake(delegate.windowWidth/2-100, delegate.windowHeight/2-150, 200, 150)];
    [lbl setFrame:CGRectMake(delegate.windowWidth/2-100,noimg.frame.size.height+noimg.frame.origin.y, 200,30)];
    [delegate.tabViewControllerObj.tabBarController setHidesBottomBarWhenPushed:YES];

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
   [self loadingIndicator];

    [super viewWillAppear:YES];
    }
}

#pragma mark - config initia set up
-(void)initialSetup{

    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    self.view.backgroundColor = lineviewColor;
    [self checking];
    [Noitemlbl setText:@"You Have No Plan Now."];
    [Noitemlbl setTextColor:[UIColor blackColor]];
    [Noitemlbl setBackgroundColor:clearcolor];
    [Noitemlbl setFont:[UIFont fontWithName:appFontRegular size:20]];
    [Noitemlbl setFrame:CGRectMake(0,5,delegate.windowWidth,delegate.windowHeight/2)];
    [Noitemlbl setTextAlignment:NSTextAlignmentCenter];
    //add
    [subscriptionArray removeAllObjects];

 //   [self newAcctDesign];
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
    [titleName setTextColor:loginColor];
    [titleName setBackgroundColor:clearcolor];
    [titleName setFont:[UIFont fontWithName:appFontRegular size:20]];
    [titleName setFrame:CGRectMake(0,5,delegate.windowWidth,34)];
    [titleName setTextAlignment:NSTextAlignmentCenter];
    [leftNaviNaviButtonView addSubview:titleName];
    
    UILabel * PromotionTitle = [[[UILabel alloc]init]autorelease];
    [PromotionTitle setText:[delegate.languageDict objectForKey:@"sub_det"]];
    [PromotionTitle setTextColor:[UIColor whiteColor]];
    [PromotionTitle setBackgroundColor:clearcolor];
    [PromotionTitle setFont:[UIFont fontWithName:appFontRegular size:20]];
    [PromotionTitle setFrame:CGRectMake(50+[HSUtility adjustablePadding],5,delegate.windowWidth-100,34)];
    [PromotionTitle setTextAlignment:NSTextAlignmentCenter];
    [leftNaviNaviButtonView addSubview:PromotionTitle];
    
    UIButton * moreBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [moreBtn setFrame:CGRectMake(delegate.windowWidth-45,12,30,20)];
    [moreBtn addTarget:self action:@selector(historyPage:) forControlEvents:UIControlEventTouchUpInside];
    [moreBtn setImage:[UIImage imageNamed:@"advertise_history.png"] forState:UIControlStateNormal];
    [moreBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [leftNaviNaviButtonView addSubview:moreBtn];

    
    [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:leftNaviNaviButtonView]autorelease], nil]];
    [leftNaviNaviButtonView release];
}

#pragma mark ButtonAction
-(void) backBtnClicked{
    [self.navigationController popViewControllerAnimated:YES];
}
#pragma subscriptionhistory page
-(void) historyPage:(id)sender{
    SubscriptionHistroy * historyObj = [[SubscriptionHistroy alloc] init];
    [self.navigationController pushViewController:historyObj animated:YES];
}

-(void)configDesign{
    
    UIScrollView * contenscroll = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight)];
    contenscroll.showsVerticalScrollIndicator=YES;
    contenscroll.scrollEnabled=YES;
    
    UIView * contentView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, delegate.windowWidth, 800)];
    contentView.backgroundColor = whitecolor;
    UILabel * validityTxt = [[[UILabel alloc]init]autorelease];
    [validityTxt setFrame:CGRectMake(30+[HSUtility adjustablePadding],10,delegate.windowWidth-50,34)];
    [validityTxt setTextAlignment:NSTextAlignmentCenter];
    [validityTxt setBackgroundColor:clearcolor];
    [validityTxt setText:@"Subscription Plan Validity 30 Days Only"];
    
    NSMutableAttributedString * text = [[NSMutableAttributedString alloc]initWithAttributedString:validityTxt.attributedText];
    [text addAttribute:NSForegroundColorAttributeName value:[UIColor redColor] range:NSMakeRange(0, 34)];
    [validityTxt setAttributedText:text];
    [contentView addSubview:validityTxt];
    
    if(newUserFlag == YES)
    {
        // Remain free post
        [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, 100)];
        [contentView.layer setMasksToBounds:YES];

        UILabel * remainFreeLbl = [[[UILabel alloc]init]autorelease];
        //  [remainFreeLbl setText:[delegate.languageDict objectForKey:@""]];
        [remainFreeLbl setText:[[NSString stringWithFormat:@"Remaining Free Post"]uppercaseString]];
        [remainFreeLbl setFont:[UIFont fontWithName:appFontRegular size:12]];
        [remainFreeLbl setTextColor:filterHeadercolor];
        [remainFreeLbl setFrame:CGRectMake(10, 50, delegate.windowWidth-20, 20)];
        [contentView addSubview:remainFreeLbl];
        if([remainFree intValue]<0){
            remainFree = @"0";
        }
        if([remainPaid intValue]<0){
            remainPaid = @"0";
        }
        //Remain free post value
        UILabel * remainFreetxt = [[[UILabel alloc] init] autorelease];
        [remainFreetxt setText:[NSString stringWithFormat:@"%@", remainFree]];
        [remainFreetxt setFont:[UIFont fontWithName:appFontRegular size:18]];
        [remainFreetxt setTextColor:headercolor];
        [remainFreetxt setFrame:CGRectMake(10, 68, delegate.windowWidth-20, 30)];
        [contentView addSubview:remainFreetxt];
        
        
        // Remain paid post
        UILabel * remainPaidLbl = [[[UILabel alloc]init]autorelease];
        //  [remainPaidLbl setText:[delegate.languageDict objectForKey:@""]];
        [remainPaidLbl setText:[[NSString stringWithFormat:@"Remaining Paid Post"]uppercaseString]];
        [remainPaidLbl setFont:[UIFont fontWithName:appFontRegular size:12]];
        [remainPaidLbl setTextColor:filterHeadercolor];
        [remainPaidLbl setFrame:CGRectMake(delegate.windowWidth/2, 50, delegate.windowWidth-20, 20)];
        [contentView addSubview:remainPaidLbl];
        
        //Remain paid post value
        UILabel * remainPaidtxt = [[[UILabel alloc] init] autorelease];
        [remainPaidtxt setText:[NSString stringWithFormat:@"%@",remainPaid]];
        [remainPaidtxt setFont:[UIFont fontWithName:appFontRegular size:18]];
        [remainPaidtxt setTextColor:headercolor];
        [remainPaidtxt setFrame:CGRectMake(delegate.windowWidth/2, 68, delegate.windowWidth-20, 30)];
        [contentView addSubview:remainPaidtxt];
//                [self noItemFindFunction];
        [contenscroll addSubview:contentView];
        [self.view addSubview:contenscroll];

        
    }
    else{
        
        if([four isEqualToString:@"Expired"]){
            [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, 100)];
            [contentView.layer setMasksToBounds:YES];
                }
        // Remain free post
        UILabel * remainFreeLbl = [[[UILabel alloc]init]autorelease];
        //  [remainFreeLbl setText:[delegate.languageDict objectForKey:@""]];
        [remainFreeLbl setText:[[NSString stringWithFormat:@"Remaining Free Post"]uppercaseString]];
        [remainFreeLbl setFont:[UIFont fontWithName:appFontRegular size:12]];
        [remainFreeLbl setTextColor:filterHeadercolor];
        [remainFreeLbl setFrame:CGRectMake(10, 50, delegate.windowWidth-20, 20)];
        [contentView addSubview:remainFreeLbl];
        if([remainFree intValue]<0){
            remainFree = @"0";
        }
        if([remainPaid intValue]<0){
            remainPaid = @"0";
        }
        //Remain free post value
        UILabel * remainFreetxt = [[[UILabel alloc] init] autorelease];
        [remainFreetxt setText:[NSString stringWithFormat:@"%@", remainFree]];
        [remainFreetxt setFont:[UIFont fontWithName:appFontRegular size:18]];
        [remainFreetxt setTextColor:headercolor];
        [remainFreetxt setFrame:CGRectMake(10, 68, delegate.windowWidth-20, 30)];
        [contentView addSubview:remainFreetxt];
        
        
        // Remain paid post
        UILabel * remainPaidLbl = [[[UILabel alloc]init]autorelease];
        //  [remainPaidLbl setText:[delegate.languageDict objectForKey:@""]];
        [remainPaidLbl setText:[[NSString stringWithFormat:@"Remaining Paid Post"]uppercaseString]];
        [remainPaidLbl setFont:[UIFont fontWithName:appFontRegular size:12]];
        [remainPaidLbl setTextColor:filterHeadercolor];
        [remainPaidLbl setFrame:CGRectMake(delegate.windowWidth/2, 50, delegate.windowWidth-20, 20)];
        [contentView addSubview:remainPaidLbl];
        
        //Remain paid post value
        UILabel * remainPaidtxt = [[[UILabel alloc] init] autorelease];
        [remainPaidtxt setText:[NSString stringWithFormat:@"%@",remainPaid]];
        [remainPaidtxt setFont:[UIFont fontWithName:appFontRegular size:18]];
        [remainPaidtxt setTextColor:headercolor];
        [remainPaidtxt setFrame:CGRectMake(delegate.windowWidth/2, 68, delegate.windowWidth-20, 30)];
        [contentView addSubview:remainPaidtxt];
        
        //Paid Amount
//        UILabel * validityLbl = [[[UILabel alloc] init] autorelease];
//        [validityLbl setText:[NSString stringWithFormat:@"%@", [[delegate.languageDict objectForKey:@"Subscription plan"] uppercaseString]]];
//        [validityLbl setFont:[UIFont fontWithName:appFontRegular size:12]];
//        [validityLbl setTextColor:filterHeadercolor];
//        [validityLbl setFrame:CGRectMake(10, 105, delegate.windowWidth-20, 20)];
//        [contentView addSubview:validityLbl];
//
//        //Paid amount value
//        UILabel * valdity = [[[UILabel alloc] init] autorelease];
//        [valdity setText:[NSString stringWithFormat:@"%@", subscriptionplan]];
//        [valdity setFont:[UIFont fontWithName:appFontRegular size:18]];
//        [valdity setTextColor:JoysaleColor];
//        [valdity setFrame:CGRectMake(10, 123, delegate.windowWidth-20, 30)];
//        [contentView addSubview:valdity];
        
        // Total paid post
        UILabel * totPaidlbl = [[[UILabel alloc]init]autorelease];
        //  [remainPaidLbl setText:[delegate.languageDict objectForKey:@""]];
//        [totPaidlbl setText:[[NSString stringWithFormat:@"%@",@"Total Paid Post"]uppercaseString]];
        [totPaidlbl setText:[[NSString stringWithFormat:@"%@",@"Paid Amount"]uppercaseString]];
        [totPaidlbl setFont:[UIFont fontWithName:appFontRegular size:12]];
        [totPaidlbl setTextColor:filterHeadercolor];
//        [totPaidlbl setFrame:CGRectMake(10, 170, delegate.windowWidth-20, 20)];
        [totPaidlbl setFrame:CGRectMake(10, 105, delegate.windowWidth-20, 20)];
        [contentView addSubview:totPaidlbl];

        //total paid post value
        UILabel * totPaidtxt = [[[UILabel alloc] init] autorelease];
        [totPaidtxt setText:[NSString stringWithFormat:@"%@",three]];
        [totPaidtxt setFont:[UIFont fontWithName:appFontRegular size:18]];
        [totPaidtxt setTextColor:headercolor];
//        [totPaidtxt setFrame:CGRectMake(10, 188, delegate.windowWidth-20, 30)];
        [totPaidtxt setFrame:CGRectMake(10, 123, delegate.windowWidth-20, 30)];
        [contentView addSubview:totPaidtxt];
        
        
        //price
        //Total paid Post
        UILabel * paidAmtLbl = [[[UILabel alloc] init] autorelease];
        [paidAmtLbl setText:[[NSString stringWithFormat:@"%@",@"Total Paid Post"]uppercaseString]];
        [paidAmtLbl setFont:[UIFont fontWithName:appFontRegular size:12]];
        [paidAmtLbl setTextColor:filterHeadercolor];
//        [paidAmtLbl setFrame:CGRectMake(delegate.windowWidth/2, 170, delegate.windowWidth-20, 20)];
        [paidAmtLbl setFrame:CGRectMake(10, 226, delegate.windowWidth-20, 20)];
        [contentView addSubview:paidAmtLbl];
        
        //total paid post value
        UILabel * priceLbl = [[[UILabel alloc] init] autorelease];
        [priceLbl setText:[NSString stringWithFormat:@"%@", one]];
        [priceLbl setFont:[UIFont fontWithName:appFontRegular size:18]];
        [priceLbl setTextColor:headercolor];
        [priceLbl setFrame:CGRectMake(10, 241, delegate.windowWidth-20, 30)];
        [contentView addSubview:priceLbl];
        
        //transaction id
        UILabel * transactionidLbl = [[[UILabel alloc] init] autorelease];
        [transactionidLbl setText:[[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"Transaction_id"]]uppercaseString]];
        [transactionidLbl setFont:[UIFont fontWithName:appFontRegular size:12]];
        [transactionidLbl setTextColor:filterHeadercolor];
        [transactionidLbl setFrame:CGRectMake(10, 168, delegate.windowWidth-20, 20)];
//        [transactionidLbl setFrame:CGRectMake(10, 223, delegate.windowWidth-20, 20)];
        [contentView addSubview:transactionidLbl];
        
        //transaction id value
        UILabel * idLbl = [[[UILabel alloc] init] autorelease];
        [idLbl setText:two];
        [idLbl setFont:[UIFont fontWithName:appFontRegular size:18]];
        [idLbl setTextColor:headercolor];
//        [idLbl setFrame:CGRectMake(10, 241, delegate.windowWidth-20, 30)];
        [idLbl setFrame:CGRectMake(10, 188, delegate.windowWidth-20, 30)];
        [contentView addSubview:idLbl];
        
        
        
        //status
        UILabel * statusLbl = [[[UILabel alloc] init] autorelease];
        [statusLbl setText:[delegate.languageDict objectForKey:@"Status"]];
        [statusLbl setFont:[UIFont fontWithName:appFontRegular size:12]];
        [statusLbl setTextColor:filterHeadercolor];
        [statusLbl setFrame:CGRectMake(10, 280, delegate.windowWidth-20, 20)];
        [contentView addSubview:statusLbl];
        
        UILabel * status = [[[UILabel alloc] init] autorelease];
        [status setFont:[UIFont fontWithName:appFontRegular size:18]];
        [status setText:four];
        [status setFrame:CGRectMake(10, 298, delegate.windowWidth-20, 30)];
        [contentView addSubview:status];
        //    [self.view addSubview:contentView];
        
        //Add
        
        UIView *lineview = [[[UIView alloc] init] autorelease];
        [lineview setBackgroundColor:lineviewColor];
        [lineview setFrame:CGRectMake(0, status.frame.origin.y+status.frame.size.height+10, delegate.windowWidth, 0)];
        [contentView addSubview:lineview];
        
        
        UILabel * PaidLbl = [[[UILabel alloc] init] autorelease];
        [PaidLbl setText:[delegate.languageDict objectForKey:@"Paid_amount"]];
        [PaidLbl setFont:[UIFont fontWithName:appFontRegular size:12]];
        [PaidLbl setTextColor:filterHeadercolor];
        [PaidLbl setFrame:CGRectMake(10, lineview.frame.origin.y+lineview.frame.size.height, delegate.windowWidth-20, 20)];
        [contentView addSubview:PaidLbl];
        
        
        UILabel * AmountLabel = [[[UILabel alloc] init] autorelease];
        [AmountLabel setText:[NSString stringWithFormat:@"%@ ",[delegate.languageDict objectForKey:@"Paid_amount"]]];
        [AmountLabel setFont:[UIFont fontWithName:appFontRegular size:15]];
        [AmountLabel setTextColor:filterHeadercolor];
        [AmountLabel setFrame:CGRectMake(10, PaidLbl.frame.origin.y+PaidLbl.frame.size.height, 150, 0)];
        [contentView addSubview:AmountLabel];
        
        UILabel * paidAmtlbl = [[[UILabel alloc] init] autorelease];
        [paidAmtlbl setText:[NSString stringWithFormat:@"%@", three]];
        [paidAmtlbl setFont:[UIFont fontWithName:appFontRegular size:15]];
        [paidAmtlbl setTextColor:headercolor];
        [paidAmtlbl setFrame:CGRectMake(delegate.windowWidth/2, PaidLbl.frame.origin.y+PaidLbl.frame.size.height, (delegate.windowWidth/2)-20, 0)];
        [paidAmtlbl setTextAlignment:NSTextAlignmentRight];
        [contentView addSubview:paidAmtlbl];
        
        UIView *promotionlineview = [[[UIView alloc] init] autorelease];
        [promotionlineview setBackgroundColor:lineviewColor];
        [promotionlineview setFrame:CGRectMake(0, AmountLabel.frame.origin.y+AmountLabel.frame.size.height+10, delegate.windowWidth, 0)];
        [contentView addSubview:promotionlineview];
        
        
        if( [taxArray count] != 0)
        {
            
            UIView *igstlineview = [[[UIView alloc] init] autorelease];
            [igstlineview setBackgroundColor:lineviewColor];
            [igstlineview setFrame:CGRectMake(0, promotionlineview.frame.origin.y+promotionlineview.frame.size.height+10, delegate.windowWidth, 0)];
            //       [contentView addSubview:igstlineview];
            
            
            
            
            int y = igstlineview.frame.origin.y+igstlineview.frame.size.height;
            UILabel * taxLabel;
            UILabel * taxTxt = nil;
            UIView *taxlineview = nil  ;
            
            for(NSString *obj in taxArray)
            {
                NSLog(@"i==> %@",obj);
                
                taxLabel = [[[UILabel alloc] init] autorelease];
                [taxLabel setText:[[obj valueForKey:@"name"] uppercaseString]];
                [taxLabel setFont:[UIFont fontWithName:appFontRegular size:15]];
                [taxLabel setTextColor:filterHeadercolor];
                [taxLabel setFrame:CGRectMake(10, y,delegate.windowWidth, 20)];
                [contentView addSubview:taxLabel];
                
                
                taxTxt = [[[UILabel alloc] init] autorelease];
                
                _taxvalFloat =  [[obj valueForKey:@"percentage"]floatValue];
                
                [taxTxt setText:[NSString stringWithFormat:@"%@ %.2f",currency,_taxvalFloat]];
                
                
                [taxTxt setFont:[UIFont fontWithName:appFontRegular size:15]];
                [taxTxt setTextColor:headercolor];
                [taxTxt setFrame:CGRectMake((delegate.windowWidth/2), y,  (delegate.windowWidth/2)-20, 20)];
                [contentView addSubview:taxTxt];
                [taxTxt setTextAlignment:NSTextAlignmentRight];
                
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
            [overallLabel setFrame:CGRectMake(14, taxlineview.frame.size.height+taxlineview.frame.origin.y+10, 170, 0)];
            //           [contentView addSubview:overallLabel];
            
            overallAmtlbl = [[[UILabel alloc] init] autorelease];
            
            NSLog(@"float val%.1f",totpriceFloat);
            [overallAmtlbl setText:[NSString stringWithFormat:@"%.2f",totpriceFloat]];
            
            
            [overallAmtlbl setFont:[UIFont fontWithName:appFontRegular size:18]];
            [overallAmtlbl setTextColor:headercolor];
            [overallAmtlbl setFrame:CGRectMake(280, taxlineview.frame.size.height+taxlineview.frame.origin.y, 150, 0)];
            //           [contentView addSubview:overallAmtlbl];
            [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, overallAmtlbl.frame.origin.y+overallLabel.frame.size.height)];
            
        }
        if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
            [statusLbl setTextAlignment:NSTextAlignmentRight];
            [status setTextAlignment:NSTextAlignmentRight];
//            [valdity setTextAlignment:NSTextAlignmentRight];
//            [validityLbl setTextAlignment:NSTextAlignmentRight];
            [idLbl setTextAlignment:NSTextAlignmentRight];
            [transactionidLbl setTextAlignment:NSTextAlignmentRight];
            [priceLbl setTextAlignment:NSTextAlignmentRight];
            [paidAmtLbl setTextAlignment:NSTextAlignmentRight];
            
        }
//        [contenscroll addSubview:contentView];
//        [self.view addSubview:contenscroll];
//        [self.view addSubview:contentView];
        [contenscroll addSubview:contentView];
        [self.view addSubview:contenscroll];
//        [contenscroll setContentOffset:CGPointMake(0, contentView.frame.size.height)];
        
        


        bottomView = [UIView new];
        [bottomView setFrame:CGRectMake(0, contentView.frame.origin.y+contentView.frame.size.height+20, delegate.windowWidth, 60)];
        bottomView.backgroundColor = green_color;
        [contenscroll addSubview:bottomView];
        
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
        [invoiceBtn addTarget:self action:@selector(sendinvoice:) forControlEvents:UIControlEventTouchUpInside];
        [invoiceBtn setUserInteractionEnabled:YES];
        [bottomView addSubview:invoiceBtn];
        
        if([four isEqualToString:@"Expired"]){
            [bottomView setHidden:YES];
        }
//        [contenscroll setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight)];
        
        [contenscroll setContentSize:CGSizeMake(contentView.frame.size.width, contentView.frame.size.height+bottomView.frame.size.height+100)];

    }
    
}

#pragma mark - If no data in parsing it show alert

-(void) noItemFindFunction
{
    UIImageView *loadingErrorImageView = [[UIImageView alloc]init];
    loadingErrorImageView.frame = CGRectMake(delegate.windowWidth/2-100, delegate.windowHeight/2-150, 200, 150);
    [loadingErrorImageView setBackgroundColor:[UIColor clearColor]];
    [loadingErrorImageView setContentMode:UIViewContentModeScaleAspectFit];
    [loadingErrorImageView setImage:[UIImage imageNamed:@"no-product_image.png"]];
    [loadingErrorViewBG addSubview:loadingErrorImageView];
    
    UILabel * sorryTextLabel = [[[UILabel alloc]init]autorelease];
    [sorryTextLabel setText:[delegate.languageDict objectForKey:@"sorry"]];
    [sorryTextLabel setTextColor:NoItemFindColor];
    [sorryTextLabel setFont:[UIFont fontWithName:appFontBold size:16]];
    [loadingErrorViewBG addSubview:sorryTextLabel];
    sorryTextLabel.frame = CGRectMake(delegate.windowWidth/2-100,loadingErrorImageView.frame.size.height+loadingErrorImageView.frame.origin.y, 200,30);
    [sorryTextLabel setTextAlignment:NSTextAlignmentCenter];
    
    UILabel * noItemFindLabel = [[[UILabel alloc]init]autorelease];
    [noItemFindLabel setText:[delegate.languageDict objectForKey:@"noItemfound"]];
    [noItemFindLabel setTextColor:NoItemFindColor];
    [noItemFindLabel setFont:[UIFont fontWithName:appFontBold size:16]];
    [loadingErrorViewBG addSubview:noItemFindLabel];
    noItemFindLabel.frame = CGRectMake(delegate.windowWidth/2-125,sorryTextLabel.frame.size.height+sorryTextLabel.frame.origin.y,250,30);
    [noItemFindLabel setTextAlignment:NSTextAlignmentCenter];
    
    [self.view addSubview:loadingErrorViewBG];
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
    browser.displayActionButton = NO;
//    [browser._doneButton setTitle:[delegate.languageDict objectForKey:@"Done"] forState:UIControlStateNormal];
//    [browser._doneButton setTitle:[delegate.languageDict objectForKey:@"Done"] forState:UIControlStateSelected];
    [self.view.window.rootViewController presentViewController:browser animated:YES completion:nil];
}

#pragma mark - View Item image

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
-(void)checking{

        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@mysubscription",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]];
        NSLog(@"%@", userUpdate);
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
                NSArray *ResultCheck = [responseDictionary objectForKey:@"result"];
                
                NSLog(@"subscription response=%@",responseDictionary);
                if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                {
                    dispatch_sync(dispatch_get_main_queue(), ^{
                        if ([[ResultCheck[0] valueForKey:@"status"]  isEqual: @"Expired"]) {
                            remainFree = [ResultCheck[0] valueForKey:@"remaining_free_post"];
                            remainPaid = [ResultCheck[0] valueForKey:@"remaining_paid_post"];
                            four = [ResultCheck[0] valueForKey:@"status"];
                            [lbl setHidden:YES];
                            [noimg setHidden:YES];

                            [self configDesign];

                        }
                        else{
                            [lbl setHidden:YES];
                            [noimg setHidden:YES];
                            one = [ResultCheck[0] valueForKey:@"total_post"];
    //                        one = [NSString ssubscriptiontringWithFormat:@"%.2f",[[ResultCheck[0] valueForKey:@"paid_amount"]floatValue]];
                            two = [ResultCheck[0] valueForKey:@"transaction_id"];
    //                        three = [NSString stringWithFormat:@"%.2f",[[ResultCheck[0] valueForKey:@"paid_amount"]floatValue]];
                            three = [NSString stringWithFormat:@"%.2f",[[ResultCheck[0] valueForKey:@"paid_amount"]floatValue]];
                            four = [ResultCheck[0] valueForKey:@"status"];
                            remainFree = [ResultCheck[0] valueForKey:@"remaining_free_post"];
                            remainPaid = [ResultCheck[0] valueForKey:@"remaining_paid_post"];
                            totPaid = [ResultCheck[0] valueForKey:@"total_paid_post"];
                            subscriptionplan = [ResultCheck[0] valueForKey:@"subscription_plan"];
                            currency = [ResultCheck[0] valueForKey:@"currency_symbol"];

                            //Add
                              
                                taxArray = [[NSMutableArray alloc] init];
                                [taxArray addObjectsFromArray:[[[responseDictionary objectForKey:@"result"] objectAtIndex:0] objectForKey:@"percentage_details"]];
                            
    //                        three = [NSString stringWithFormat:@"%.2f",[[[[[[responseDictionary objectForKey:@"result"] objectAtIndex:0] objectForKey:@"percentage_details"] objectAtIndex:3] objectForKey:@"total_Paid_amount"]floatValue]];
                            
                                NSLog(@"Promotion Tax array=> %@", taxArray);
                                
                            [self configDesign];
                        }

                    });
                   
                }
               else if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"false"])
                {
                    dispatch_sync(dispatch_get_main_queue(), ^{
                        [lbl setHidden:YES];
                        [noimg setHidden:YES];
                        remainFreeNewUser = [ResultCheck[0] valueForKey:@"remaining_free_post"];
                        newUserFlag = YES;
                        
                        [self loadUserProfile];
                      [self configDesign];
                    });
                   
                }
                
                else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                }
            }
        }];
        [dataTask resume];
    
}
//add

-(void)loadSubscriptionData
{
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@mysubscription",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]];
        NSLog(@"%@", userUpdate);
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
                //adding
                NSArray *ResultCheck = [responseDictionary objectForKey:@"result"];

                NSLog(@"subscription response=%@",responseDictionary);
                if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                {

                    dispatch_sync(dispatch_get_main_queue(), ^{
                        
                        [subscriptionArray addObjectsFromArray:[responseDictionary objectForKey:@"result"]];
//                        [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                        
                    });
                   
                }
               else if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"false"])
                {
                    dispatch_sync(dispatch_get_main_queue(), ^{
                        //adding
                        [lbl setHidden:YES];
                        [noimg setHidden:YES];
//                        remainFreeNewUser = [ResultCheck[0] valueForKey:@"remaining_free_post"];

                        [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];

                    });
                }
                
                else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    dispatch_sync(dispatch_get_main_queue(), ^{
                        [HSUtility adminDisable];
                        [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];


                    });
                }
            }
        }];
        [dataTask resume];
    
}
#pragma mark send invoice btn

-(void)sendinvoice:(id)sender{
    int section = (int)[sender tag];
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }
    else
    {
        [self loadingIndicator];
//        dispatch_async(dispatch_get_main_queue(), ^{
            [self performSelectorOnMainThread:@selector(startLoading) withObject:nil waitUntilDone:YES];
            NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
            NSString *urlString = [NSString stringWithFormat:@"%@sendinvoiceformat",restSiteURL];
            NSURL *url = [NSURL URLWithString:urlString];

//            NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&email=%@&",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],email];
            NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&email=%@&invoice_id=%@&subscription_id=%@&type=subscription",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[delegate.UserDetailArray objectAtIndex:0] objectForKey:@"email"],[[subscriptionArray objectAtIndex:section] objectForKey:@"invoice_id"],[[subscriptionArray objectAtIndex:section] objectForKey:@"transaction_id"]];

            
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
                    NSLog(@"RESPONSING %@ ",responseDictionary);
                    
                  
               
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
                    }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"false"]){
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
//
                                                        }];
                            [alert addAction:yesButton];
                            [self presentViewController:alert animated:YES completion:nil];

                            });

                   }
                    
                    
                         else{
                        dispatch_async(dispatch_get_main_queue(), ^{
                            [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];

//                            [loadingErrorViewBG setHidden:FALSE];
                        });
                    }
                }
                
            }];
            [dataTask resume];
        //});
    }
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
//    [self.view setUserInteractionEnabled:NO];
}
-(void) stopLoading
{
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
//    [self.view setUserInteractionEnabled:YES];
}
- (void) loadUserProfile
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
                    
                    NSMutableArray * profileArray = [[NSMutableArray alloc] init];
                    [profileArray addObjectsFromArray:[delegate.defensiveClassObj profileParsing:[responseDictionary objectForKey:@"result"]]];
                    remainFree = [NSString stringWithFormat:@"%@",[[profileArray objectAtIndex:0] objectForKey:@"remaining_free_post"]];
                    remainPaid = [NSString stringWithFormat:@"%@",[[profileArray objectAtIndex:0] objectForKey:@"remaining_paid_post"]];
                    if([remainFree intValue]<0){
                        remainFree = @"0";
                    }
                    if([remainPaid intValue]<0){
                        remainPaid = @"0";
                    }
                    [self configDesign];


                    
                });
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                [HSUtility adminDisable];
            }
        }
    }];
    [dataTask resume];
}


- (void)dealloc {
    [lbl release];
    [noimg release];
    [super dealloc];
}
@end

