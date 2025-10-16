//
//  SubscriptionHistroy.m
//  HSJoysale
//
//  Created by APPLE on 04/08/21.
//  Copyright © 2021 Hitasoft. All rights reserved.
//

#import "SubscriptionHistroy.h"

@interface SubscriptionHistroy ()

@end

@implementation SubscriptionHistroy

- (void)viewDidLoad {
    //initialization

    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    refreshControl = [[UIRefreshControl alloc]init];
    loadingErrorViewBG = [[UIView alloc]init];
    subscriptionArray = [[NSMutableArray alloc]initWithCapacity:0];

    [self.view setBackgroundColor:BackGroundColor];
    [subscriptionTable setBackgroundColor:BackGroundColor];
    //Appearance
    email = [[delegate.UserDetailArray objectAtIndex:0] objectForKey:@"email"];

    if (isAboveiOSVersion7)
    {
        self.edgesForExtendedLayout = UIRectEdgeNone;
    }
    [self.view setBackgroundColor:BackGroundColor];

    //Properties
    CustomInfiniteIndicator *indicator = [[[CustomInfiniteIndicator alloc] initWithFrame:CGRectMake(0, 0, 24, 24)] autorelease];
    refreshControl.tintColor = [UIColor grayColor];
    [refreshControl addTarget:self action:@selector(refreshTable) forControlEvents:UIControlEventValueChanged];
    [subscriptionTable addSubview:refreshControl];
    subscriptionTable.alwaysBounceVertical = YES;
    if (is_iPhoneX) {
        [subscriptionTable setFrame:CGRectMake(0, 10, delegate.windowWidth, delegate.windowHeight-170)];
    }else{
        [subscriptionTable setFrame:CGRectMake(0, 10, delegate.windowWidth, delegate.windowHeight-115)];
    }
    subscriptionTable.infiniteScrollIndicatorView = indicator;
    subscriptionTable.infiniteScrollIndicatorMargin = 40;
    
    //Function call
    [self noItemFindFunction];
    [self barButtonFunction];
    [self loadingIndicator];
    [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
    [self loadSubscriptionData];
    [super viewDidLoad];
    [delegate.tabViewControllerObj.tabBarController setHidesBottomBarWhenPushed:YES];

}

- (UIStatusBarStyle)preferredStatusBarStyle
{
    
    return UIStatusBarStyleLightContent;
}
-(void)viewWillAppear:(BOOL)animated
{
    //appearance
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }else{
//    [self setNeedsStatusBarAppearanceUpdate];
//    [self.tabBarController.tabBar setHidden:YES];
//    [delegate.tabViewControllerObj.tabBarController showNewTabBar];
//    [self.navigationController setNavigationBarHidden:NO];
        [self.tabBarController.tabBar setHidden:YES];
        [self viewAppearance];
        [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
        [self setNeedsStatusBarAppearanceUpdate];

    }

}
- (void) viewAppearance{
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
//    self.tabBarController.tabBar.layer.zPosition = -1;
}


#pragma mark - If no data in parsing it show alert

-(void) noItemFindFunction
{
    loadingErrorViewBG.frame = CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight);
    [loadingErrorViewBG setBackgroundColor:[UIColor clearColor]];
    [loadingErrorViewBG setHidden:YES];
    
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
    [noItemFindLabel setText:[delegate.languageDict objectForKey:@"noSubscriptionfound"]];
    [noItemFindLabel setTextColor:NoItemFindColor];
    [noItemFindLabel setFont:[UIFont fontWithName:appFontBold size:16]];
    [loadingErrorViewBG addSubview:noItemFindLabel];
    noItemFindLabel.frame = CGRectMake(delegate.windowWidth/2-125,sorryTextLabel.frame.size.height+sorryTextLabel.frame.origin.y,250,30);
    [noItemFindLabel setTextAlignment:NSTextAlignmentCenter];
    
    [subscriptionTable addSubview:loadingErrorViewBG];
}

#pragma mark  show and hide noitemfound

-(void)checkIfhavsData
{
    if ([subscriptionArray count]==0)
    {
        [loadingErrorViewBG setHidden:NO];
    }
    else
    {
        [loadingErrorViewBG setHidden:YES];
        if(subscriptionArray.count==1){
                if([[NSString stringWithFormat:@"%@", [[subscriptionArray objectAtIndex:0] objectForKey:@"status"]] isEqualToString:@"Live"]){
                    [loadingErrorViewBG setHidden:NO];

                }
        }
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
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
    [self.view addSubview:_multiColorLoader];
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

#pragma mark - barButtonFunctions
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
    [backBtn addTarget:self action:@selector(backBtnTapped) forControlEvents:UIControlEventTouchUpInside];
    [leftNaviNaviButtonView addSubview:backBtn];
    
    
    
    UILabel * PromotionTitle = [[[UILabel alloc]init]autorelease];
    [PromotionTitle setText:[delegate.languageDict objectForKey:@"sub_det"]];
    [PromotionTitle setTextColor:whitecolor];
    [PromotionTitle setBackgroundColor:clearcolor];
    [PromotionTitle setFont:[UIFont fontWithName:appFontRegular size:20]];
    [PromotionTitle setFrame:CGRectMake(50+[HSUtility adjustablePadding],5,delegate.windowWidth-100,34)];
    [PromotionTitle setTextAlignment:NSTextAlignmentCenter];
    [leftNaviNaviButtonView addSubview:PromotionTitle];
    
    [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:leftNaviNaviButtonView]autorelease], nil]];
    [leftNaviNaviButtonView release];
}

#pragma mark back Button action

-(void)backBtnTapped
{
    [self.navigationController popViewControllerAnimated:YES];
}

#pragma mark - TableViewDataSource
-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 1;
}


-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    if(subscriptionArray.count!=0){
        if([[NSString stringWithFormat:@"%@", [[subscriptionArray objectAtIndex:indexPath.row] objectForKey:@"status"]] isEqualToString:@"Live"]){
            return 0;
        }

    }
    return 320;
}
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    
    return [subscriptionArray count];
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
//    static NSString *cellIdentifier = @"cellIdentifier";
//
//    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
//    if (cell == nil)
//    {
//        cell = [[[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault
//                                       reuseIdentifier:cellIdentifier] autorelease];
//    }
//    cell.selectionStyle = NO;
//    [[cell.contentView subviews] makeObjectsPerformSelector:@selector(removeFromSuperview)];
//    cell.accessoryType = UITableViewCellAccessoryNone;
//    [cell setSelectionStyle:UITableViewCellSelectionStyleNone];

    static NSString *cellIdentifier = @"cellIdentifier";
    
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
    
    if (cell == nil)
    {
        cell = [[[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault
                                       reuseIdentifier:cellIdentifier] autorelease];
    }
    
    [[cell.contentView subviews] makeObjectsPerformSelector:@selector(removeFromSuperview)];
    [cell setSelectionStyle:UITableViewCellSelectionStyleNone];
//    cell.selectionStyle = UITableViewCellEditingStyleNone;
    [cell.contentView.layer setMasksToBounds:YES];
    
    UIView * contentview = [[[UIView alloc]init]autorelease];
    [contentview setBackgroundColor:whitecolor];
    [contentview setFrame:CGRectMake(0,0,delegate.windowWidth,310)];
    
    
    UILabel * SubscriptionPlanLbl = [[[UILabel alloc] init] autorelease];
    [SubscriptionPlanLbl setText:[NSString stringWithFormat:@"%@", [[delegate.languageDict objectForKey:@"Subscription plan"] uppercaseString]]];
    [SubscriptionPlanLbl setFont:[UIFont fontWithName:appFontRegular size:14]];
    [SubscriptionPlanLbl setTextColor:SecondaryTextColor];
    [SubscriptionPlanLbl setFrame:CGRectMake(20, 20, delegate.windowWidth-20, 30)];
    [contentview addSubview:SubscriptionPlanLbl];
    
    UILabel * SubscriptionValueLbl = [[[UILabel alloc] init] autorelease];
    [SubscriptionValueLbl setText:[NSString stringWithFormat:@"%@", [[subscriptionArray objectAtIndex:indexPath.row] objectForKey:@"subscription_plan"]]];
    [SubscriptionValueLbl setFont:[UIFont fontWithName:appFontRegular size:16]];
    [SubscriptionValueLbl setTextColor:JoysaleColor];
    [SubscriptionValueLbl setFrame:CGRectMake(20, SubscriptionPlanLbl.frame.origin.y+SubscriptionPlanLbl.frame.size.height, delegate.windowWidth-20, 30)];
    [contentview addSubview:SubscriptionValueLbl];
   
    UILabel * transactionLbl = [[[UILabel alloc] init] autorelease];
    [transactionLbl setText:[NSString stringWithFormat:@"%@", [[delegate.languageDict objectForKey:@"Transaction_id"] uppercaseString]]];
    [transactionLbl setFont:[UIFont fontWithName:appFontRegular size:14]];
    [transactionLbl setTextColor:SecondaryTextColor];
    [transactionLbl setFrame:CGRectMake(20, SubscriptionValueLbl.frame.origin.y+SubscriptionValueLbl.frame.size.height, delegate.windowWidth-20, 30)];
    [contentview addSubview:transactionLbl];
    
    UILabel * transactionValueLbl = [[[UILabel alloc] init] autorelease];
    [transactionValueLbl setText:[NSString stringWithFormat:@"%@", [[subscriptionArray objectAtIndex:indexPath.row] objectForKey:@"transaction_id"]]];
    [transactionValueLbl setFont:[UIFont fontWithName:appFontRegular size:16]];
    [transactionValueLbl setTextColor:AppTextColor];
    [transactionValueLbl setFrame:CGRectMake(20, transactionLbl.frame.origin.y+transactionLbl.frame.size.height, delegate.windowWidth-20, 30)];
    [contentview addSubview:transactionValueLbl];
    
    UILabel * availablepostLbl = [[[UILabel alloc] init] autorelease];
    [availablepostLbl setText:[NSString stringWithFormat:@"%@", [[delegate.languageDict objectForKey:@"Available post"] uppercaseString]]];
    [availablepostLbl setFont:[UIFont fontWithName:appFontRegular size:14]];
    [availablepostLbl setTextColor:SecondaryTextColor];
    [availablepostLbl setFrame:CGRectMake(20, transactionValueLbl.frame.origin.y+transactionValueLbl.frame.size.height, delegate.windowWidth-20, 30)];
    [contentview addSubview:availablepostLbl];
    
    UILabel * availablepostLblValueLbl = [[[UILabel alloc] init] autorelease];
    [availablepostLblValueLbl setText:[NSString stringWithFormat:@"%@", [[subscriptionArray objectAtIndex:indexPath.row] objectForKey:@"total_post"]]];
    [availablepostLblValueLbl setFont:[UIFont fontWithName:appFontRegular size:16]];
    [availablepostLblValueLbl setTextColor:AppTextColor];
    [availablepostLblValueLbl setFrame:CGRectMake(20, availablepostLbl.frame.origin.y+availablepostLbl.frame.size.height, delegate.windowWidth-20, 30)];
    [contentview addSubview:availablepostLblValueLbl];

    UILabel * statusLbl = [[[UILabel alloc] init] autorelease];
    [statusLbl setText:[NSString stringWithFormat:@"%@", [[delegate.languageDict objectForKey:@"Status"] uppercaseString]]];
    [statusLbl setFont:[UIFont fontWithName:appFontRegular size:14]];
    [statusLbl setTextColor:SecondaryTextColor];
    [statusLbl setFrame:CGRectMake(20, availablepostLblValueLbl.frame.origin.y+availablepostLblValueLbl.frame.size.height, delegate.windowWidth-20, 30)];
    [contentview addSubview:statusLbl];
    
    UILabel * statusValueLbl = [[[UILabel alloc] init] autorelease];
    [statusValueLbl setText:[NSString stringWithFormat:@"%@", [[subscriptionArray objectAtIndex:indexPath.row] objectForKey:@"status"]]];
    [statusValueLbl setFont:[UIFont fontWithName:appFontRegular size:16]];
    [statusValueLbl setTextColor:JoysaleColor];
    [statusValueLbl setFrame:CGRectMake(20, statusLbl.frame.origin.y+statusLbl.frame.size.height, delegate.windowWidth-20, 30)];
    [contentview addSubview:statusValueLbl];
    
    
    //Send invoice btn
    UIButton * invoiceBtn = [[UIButton alloc] init];
    [invoiceBtn setFrame:CGRectMake(20,statusValueLbl.frame.origin.y+statusValueLbl.frame.size.height+5,105,28)];
    [invoiceBtn setBackgroundColor:JoysaleColor];
    [invoiceBtn setTitle:[delegate.languageDict objectForKey:@"send invoice"] forState:UIControlStateNormal];
    [invoiceBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:15]];
    [invoiceBtn.titleLabel setTextColor:whitecolor];
    [invoiceBtn.layer setCornerRadius:5];
    [invoiceBtn.layer setMasksToBounds:YES];
    [invoiceBtn setTag:indexPath.row];
    [invoiceBtn addTarget:self action:@selector(redirectToFilter:) forControlEvents:UIControlEventTouchUpInside];
//    [invoiceBtn setUserInteractionEnabled:YES];
    [contentview addSubview:invoiceBtn];
    [cell.contentView addSubview:contentview];
    [cell.contentView setBackgroundColor:[UIColor clearColor]];
    [cell setBackgroundColor:[UIColor clearColor]];
    
    
    
    return cell;
}

#pragma mark TableViewDelegate
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
}

#pragma mark send invoice btn
-(void) redirectToFilter:(id)sender
{
//-(void)sendinvoice:(id)sender{
    
    int section = (int)[sender tag];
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

//            NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&email=%@&",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],email];
            NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&email=%@&invoice_id=%@&subscription_id=%@&type=subscription",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],email,[[subscriptionArray objectAtIndex:section] objectForKey:@"invoice_id"],[[subscriptionArray objectAtIndex:section] objectForKey:@"transaction_id"]];

            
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

                            [loadingErrorViewBG setHidden:FALSE];
                        });
                    }
                }
                
            }];
            [dataTask resume];
        });
    }
}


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
                        [subscriptionTable reloadData];
                        
                        [self checkIfhavsData];
                        [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                        
                     //adding
                        
                        [lbl setHidden:YES];
                        [noimg setHidden:YES];
                        one = [ResultCheck[0] valueForKey:@"total_post"];
                        two = [ResultCheck[0] valueForKey:@"transaction_id"];
                        three = [ResultCheck[0] valueForKey:@"paid_amount"];
                        four = [ResultCheck[0] valueForKey:@"status"];
                        remainFree = [ResultCheck[0] valueForKey:@"remaining_free_post"];
                        remainPaid = [ResultCheck[0] valueForKey:@"remaining_paid_post"];
                        totPaid = [ResultCheck[0] valueForKey:@"total_paid_post"];

                    });
                   
                }
               else if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"false"])
                {
                    dispatch_sync(dispatch_get_main_queue(), ^{
                        //adding
                        [lbl setHidden:YES];
                        [noimg setHidden:YES];
//                        remainFreeNewUser = [ResultCheck[0] valueForKey:@"remaining_free_post"];

                        [refreshControl endRefreshing];
                        [subscriptionTable finishInfiniteScroll];
                        [self checkIfhavsData];
                        [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];

                    });
                }
                
                else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    dispatch_sync(dispatch_get_main_queue(), ^{
                        [HSUtility adminDisable];
                        [refreshControl endRefreshing];
                        [subscriptionTable finishInfiniteScroll];
                        [self checkIfhavsData];
                        [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];


                    });
                }
            }
        }];
        [dataTask resume];
    
}
- (void)refreshTable
{
    
    [refreshControl endRefreshing];

    [subscriptionArray removeAllObjects];
    [subscriptionTable reloadData];
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }else{
        [self loadSubscriptionData];
    }
}



@end
