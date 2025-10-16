//
//  AdvertiseHistory.m
//  HSJoysale
//
//  Created by HTS-Product on 12/07/19.
//  Copyright © 2019 Hitasoft. All rights reserved.
//

#import "AdvertiseHistory.h"
#import "AdvertiseDetails.h"

@interface AdvertiseHistory ()<UITableViewDelegate,UITableViewDataSource>

@end

@implementation AdvertiseHistory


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
    if (is_iPhoneX) {
        adHistoryTableView = [[UITableView alloc] initWithFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-80)];
    }else{
        adHistoryTableView = [[UITableView alloc] initWithFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-60)];
    }
    email = [[delegate.UserDetailArray objectAtIndex:0] objectForKey:@"email"];

    adHistoryTableView.delegate = self;
    adHistoryTableView.dataSource = self;
    adHistoryTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    adHistoryTableView.showsVerticalScrollIndicator = NO;
    [self.view addSubview:adHistoryTableView];
    [self getHistory];
    [self noItemFindFunction];
    [self loadingIndicator];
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
    
    UILabel * UserName = [[[UILabel alloc]init]autorelease];
    [UserName setText:[delegate.languageDict valueForKey:@"advertise_history"]];
    [UserName setTextColor:whitecolor];
    [UserName setBackgroundColor:clearcolor];
    [UserName setFont:[UIFont fontWithName:appFontRegular size:20]];
    [UserName setFrame:CGRectMake(0,5,delegate.windowWidth,34)];
    [UserName setTextAlignment:NSTextAlignmentCenter];
    [leftNaviNaviButtonView addSubview:UserName];

    [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:leftNaviNaviButtonView]autorelease], nil]];
    [leftNaviNaviButtonView release];
}

#pragma mark ButtonAction
-(void) backBtnClicked{
    if([self.view_from isEqualToString:@"addbanner"]){
        self.view_from = @"";
        NSLog(@"addbannerpage");
        [self.navigationController popToRootViewControllerAnimated:YES];
    }else{
        NSLog(@"elseaddbanner");
        [self.navigationController popViewControllerAnimated:YES];
}
}

-(void)getHistory{
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }
    else
    {
        dispatch_async(dispatch_get_main_queue(), ^{
            NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
            NSString *urlString = [NSString stringWithFormat:@"%@getadhistory",restSiteURL];
            NSURL *url = [NSURL URLWithString:urlString];
            NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]];
            NSLog(@"Base Api: %@",urlString);
            NSLog(@"Params: %@",userUpdate);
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
                    NSLog(@"RESPONSE getadhistory %@ ",responseDictionary);
                    
                  
//                    [[NSUserDefaults standardUserDefaults] setObject:[responseDictionary objectForKey:@"tot_price"] forKey:@"TOT_PRICE" ] ;
//
               
                    if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                    {
                        dispatch_async(dispatch_get_main_queue(), ^{

                            
//                            igstName = [taxArray[0] valueForKey:@"name"];
//                            igstVal = [taxArray[0] valueForKey:@"Percentage"];
//                            sgstName = [taxArray[1] valueForKey:@"name"];
//                            sgstVal = [taxArray[1] valueForKey:@"Percentage"];
//                            exName = [taxArray[2] valueForKey:@"name"];
//                            exVal = [taxArray[2] valueForKey:@"Percentage"];
//
                        historyArray = [[NSMutableArray alloc] init];
                        [historyArray addObjectsFromArray:[responseDictionary valueForKey:@"ad_history"]];

                        if ([historyArray count] != 0) {
                            [adHistoryTableView reloadData];
                        }else{
                            [loadingErrorViewBG setHidden:FALSE];
                        }
                        });
                    }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                        [HSUtility adminDisable];
                        [loadingErrorViewBG setHidden:FALSE];
                    }else{
                        dispatch_async(dispatch_get_main_queue(), ^{
                            [loadingErrorViewBG setHidden:FALSE];
                        });
                    }
                }
                
            }];
            [dataTask resume];
        });
    }
}
#pragma mark send invoice btn
-(void) sendinvoice:(id)sender {
    int section = (int)[sender tag];
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }
    else
    {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self performSelectorOnMainThread:@selector(startLoading) withObject:nil waitUntilDone:YES];

            NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
            NSString *urlString = [NSString stringWithFormat:@"%@sendinvoiceformat",restSiteURL];
            NSURL *url = [NSURL URLWithString:urlString];

//            NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&email=%@&",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],email];
            NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&email=%@&invoice_id=%@&subscription_id=%@&type=banner",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],email,[[historyArray objectAtIndex:section] objectForKey:@"invoice_id"],[[historyArray objectAtIndex:section] objectForKey:@"transaction_id"]];

            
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
                if(data!=nil){
                    NSError *parseError = nil;
                    
                    NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                    NSLog(@"RESPONSES %@ ",responseDictionary);
                    
                  
               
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
                        
//                        [HSUtility adminDisable];
//                        [loadingErrorViewBG setHidden:FALSE];
                    }else{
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




#pragma mark - TableViewDatasource

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView{
    return 1;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{
    return 140;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    return [historyArray count];
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    static NSString *cellIdentifier = @"cellIdentifier";
    
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
    
    if (cell == nil)
    {
        cell = [[[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault
                                       reuseIdentifier:cellIdentifier] autorelease];
    }
    
    [[cell.contentView subviews] makeObjectsPerformSelector:@selector(removeFromSuperview)];
    [cell setSelectionStyle:UITableViewCellSelectionStyleNone];
    NSDictionary * historyDict = [[NSDictionary alloc] init];
    historyDict = [historyArray objectAtIndex:indexPath.row];
    
    UIView * contentview = [[[UIView alloc]init]autorelease];
    contentview.frame = CGRectMake(0, 0, delegate.windowWidth, 140);
    [contentview setBackgroundColor:whitecolor];
 
    
    UILabel * timeLbl = [[[UILabel alloc]init]autorelease];
    [timeLbl setText:[[NSString stringWithFormat:@"%@ %@",[delegate.languageDict valueForKey:@"posted_on"],[self convertLocal:[historyDict valueForKey:@"posted_date"] format:@"dd MMM yyyy"]]uppercaseString]];
    [timeLbl setFont:[UIFont fontWithName:appFontRegular size:12]];
    [timeLbl setTextAlignment:NSTextAlignmentLeft];
    [timeLbl setNumberOfLines:1];
    [timeLbl setTextColor:SecondaryTextColor];
    [timeLbl setFrame:CGRectMake(10,10 ,delegate.windowWidth-20,20)];
    [timeLbl setBackgroundColor:clearcolor];
    [contentview addSubview:timeLbl];
    
    
    UILabel * durationLbl = [[[UILabel alloc]init]autorelease];
    [durationLbl setText:[NSString stringWithFormat:@"%@ to %@",[self convertLocal:[historyDict valueForKey:@"start_date"] format:@"dd-MMM-yyyy"],[self convertLocal:[historyDict valueForKey:@"end_date"] format:@"dd-MMM-yyyy"]]];
    [durationLbl setFont:[UIFont fontWithName:appFontRegular size:19]];
    [durationLbl setTextAlignment:NSTextAlignmentLeft];
    [durationLbl setNumberOfLines:1];
    [durationLbl setTextColor:headercolor];
    [durationLbl setFrame:CGRectMake(10,34 ,delegate.windowWidth-20,25)];
    [durationLbl setBackgroundColor:clearcolor];
    [contentview addSubview:durationLbl];
    
    NSString * status = [historyDict valueForKey:@"approve_status"];
    UILabel * statusLbl = [[[UILabel alloc]init]autorelease];
    [statusLbl setFont:[UIFont fontWithName:appFontRegular size:17]];
    [statusLbl setTextAlignment:NSTextAlignmentLeft];
    [statusLbl setNumberOfLines:2];
    [statusLbl setTextColor:whitecolor];
    [statusLbl.layer setCornerRadius:5.0f];
    [statusLbl setClipsToBounds:true];

    if ([status isEqualToString:@"approved"]){
        [statusLbl setTextColor:green_color];
        [statusLbl setText:[[delegate.languageDict valueForKey:@"approved"]capitalizedString]];
    }else if ([status isEqualToString:@"Pending"]){
        [statusLbl setTextColor:bluecolor];
        [statusLbl setText:[delegate.languageDict valueForKey:@"pending"]];
    }else{
        [statusLbl setTextColor:redcolor];
        [statusLbl setText:[status capitalizedString]];
    }

    [statusLbl setFrame:CGRectMake(10,60 ,delegate.windowWidth-20,25)];
    [contentview addSubview:statusLbl];
    
    //Send invoice btn
    UIButton * invoiceBtn = [[UIButton alloc] init];
    [invoiceBtn setFrame:CGRectMake(10,95,105,28)];
    [invoiceBtn setBackgroundColor:JoysaleColor];
    [invoiceBtn setTitle:[delegate.languageDict objectForKey:@"send invoice"] forState:UIControlStateNormal];
    [invoiceBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:15]];
    [invoiceBtn.titleLabel setTextColor:whitecolor];
    [invoiceBtn.layer setCornerRadius:5];
    [invoiceBtn.layer setMasksToBounds:YES];
    [invoiceBtn setTag:indexPath.row];
    [invoiceBtn addTarget:self action:@selector(sendinvoice:) forControlEvents:UIControlEventTouchUpInside];
    [invoiceBtn setUserInteractionEnabled:YES];
    [contentview addSubview:invoiceBtn];

    
   
    if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
        [statusLbl setTextAlignment:NSTextAlignmentRight];
        [durationLbl setTextAlignment:NSTextAlignmentRight];
        [timeLbl setTextAlignment:NSTextAlignmentRight];
    }
    
    UILabel * separatorLbl = [[UILabel alloc]initWithFrame:CGRectMake(0, 139, delegate.windowWidth, 1)];
    [separatorLbl setBackgroundColor:lineviewColor];
    [contentview addSubview:separatorLbl];
    [cell.contentView addSubview:contentview];
    return cell;
}
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    NSDictionary * historyDict = [historyArray objectAtIndex:indexPath.row];

    [[NSUserDefaults standardUserDefaults] setObject:[historyDict objectForKey:@"promotion_price"] forKey:@"BANNER_PRICE" ];

    AdvertiseDetails * detailObj = [[AdvertiseDetails alloc] init];
    [detailObj setAdDict:historyDict];

//    if([taxDict count]!=0)
//    {
//        delegate.gstTag = YES;
//        [detailObj setAdTaxOne:[taxDict objectAtIndex:0]];
//        [detailObj setAdTaxTwo:[taxDict objectAtIndex:1]];
//        [detailObj setAdTaxThree:[taxDict objectAtIndex:2]];
//    }
//    else{
//        delegate.gstTag = NO;
//    }
    [self.navigationController pushViewController:detailObj animated:YES];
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

-(void) noItemFindFunction
{
    loadingErrorViewBG=[[UIView alloc] init];
    loadingErrorViewBG.frame = CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight);
    [loadingErrorViewBG setBackgroundColor:[UIColor clearColor]];
    [self.view addSubview:loadingErrorViewBG];
    
    UIImageView *loadingErrorImageView = [[UIImageView alloc]init];
    loadingErrorImageView.frame = CGRectMake(delegate.windowWidth/2-100, (loadingErrorViewBG.frame.size.height/2-200), 200, 150);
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
    [noItemFindLabel setText:[delegate.languageDict objectForKey:@"nohistoryfound"]];
    [noItemFindLabel setTextColor:NoItemFindColor];
    [noItemFindLabel setFont:[UIFont fontWithName:appFontBold size:16]];
    [loadingErrorViewBG addSubview:noItemFindLabel];
    noItemFindLabel.frame = CGRectMake(delegate.windowWidth/2-125,sorryTextLabel.frame.size.height+sorryTextLabel.frame.origin.y,250,30);
    [noItemFindLabel setTextAlignment:NSTextAlignmentCenter];
    [self.view  addSubview:loadingErrorViewBG];
    [loadingErrorViewBG setHidden:TRUE];
}

-(void) startLoading
{
    dispatch_async(dispatch_get_main_queue(), ^{
        
        [_multiColorLoader setHidden:NO];
        [_multiColorLoader startAnimation];
    });
}

-(void) stopLoading
{
    dispatch_async(dispatch_get_main_queue(), ^{
        
        [_multiColorLoader setHidden:YES];
        [_multiColorLoader stopAnimation];
    });
}-(void) loadingIndicator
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


@end
