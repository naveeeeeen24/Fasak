//
//  MessagePage.m
//  HSJoysale
//
//  Created by BTMANI on 11/09/14.
//  Copyright (c) 2014 BTMANI. All rights reserved.
//

#import "MessagePage.h"
#import "AppDelegate.h"
#import "MessageDetailPage.h"
#import "createPromotion.h"
#import "SDWebImage/UIImageView+WebCache.h"
#import "NSDate+DateMath.h"
#import "CheckoutPage.h"
#import "ProfileDetailPage.h"
#import "PopupViewController.h"

@interface MessagePage ()

@end

@implementation MessagePage
@synthesize bannerView1;
- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
    }
    return self;
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    
//    PopupViewController * popupPageObj = [[PopupViewController alloc]initWithNibName:@"PopupViewController" bundle:nil];
//        //    [popupPageObj getChatId:delegate.receiverdataArray index:0 pageFrom:@"item"];
//            popupPageObj.modalPresentationStyle = UIModalPresentationFullScreen;
//            [self presentViewController:popupPageObj animated:YES completion:nil];
    //initialization
    
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    messagePageArray = [[NSMutableArray alloc]initWithCapacity:0];
    dateFormatter=[[NSDateFormatter alloc]init];
    
    //Appearance
    
    if (isAboveiOSVersion7)
    {
        self.edgesForExtendedLayout = UIRectEdgeNone;
    }

    [self.view setBackgroundColor:BackGroundColor];

    //Properties
    
    if (is_iPhoneX) {
        [messageTableView setFrame:CGRectMake(0,0,delegate.windowWidth,delegate.windowHeight-170)];
    }else{
        [messageTableView setFrame:CGRectMake(0,0,delegate.windowWidth,delegate.windowHeight-115)];
    }
    [messageTableView setBackgroundColor:BackGroundColor];
    refreshControl = [[UIRefreshControl alloc]init];
    [refreshControl addTarget:self action:@selector(refreshTable) forControlEvents:UIControlEventValueChanged];
    [messageTableView addSubview:refreshControl];
    [messageTableView addInfiniteScrollWithHandler:^(UITableView *tableView) {
        [self bottomrefreshTable:^{
        }];
    }];
    
    [dateFormatter setLocale:[NSLocale currentLocale]];
    [dateFormatter setDateFormat:@"EEE, dd MMM yy HH:mm:ss VVVV"];
    
    
    //Fuction call
    [self noItemFindFunction];
    if(delegate.addSenseFlag){
        [self configureBannerView];
    }
    [messageTableView reloadData];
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
//    @"ca-app-pub-3940256099942544/6300978111"
    NSLog(@"valuesssadmob:%@",admob);
    //    NSLog(@"valueAdd:%@",[[NSUserDefaults standardUserDefaults]objectForKey:@"admob_Banner_id"]);
    self.bannerView1.adUnitID = admob;//adsenseKey;
    bannerView1.rootViewController = self;
    self.bannerView1.delegate = self;
    [bannerMainView addSubview:bannerView1];
    [bannerView1 loadRequest:[GADRequest request]];
}


#pragma mark  Show Sucessful popup

-(void)showchatPopup:(BOOL) approveflag
{
    PopupView = [[[UIView alloc] init] autorelease];
    [PopupView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight)];
    [PopupView setBackgroundColor:[UIColor colorWithRed:0/255.0f green:0/255.0f blue:0/255.0f alpha:0.7f]];
    //         [self.navigationController setNavigationBarHidden:YES];
    //         [self.tabBarController.tabBar setHidden:YES];
    //         [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    //         [self.view addSubview:PopupView];
    
    self.popup = [KOPopupView popupView];
    [self.popup hideAnimated:YES];
    [self.popup.handleView addSubview:PopupView];
    PopupView.center = CGPointMake(self.popup.handleView.frame.size.width/2.0,
                                   self.popup.handleView.frame.size.height/2.0);
    
    [self.popup show];
    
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
//    NSString *htmlString = [[delegate.privacyDetailsDict objectForKey:@"privacy_content"]objectForKey:@"content"];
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
    //    [close_Btn setImage:[UIImage imageNamed:@"close-gray.png"] forState:UIControlStateNormal];
    [close_Btn addTarget:self action:@selector(closechatPopup) forControlEvents:UIControlEventTouchUpInside];
    [callView addSubview:close_Btn];
    
    
}

-(void)closechatPopup{
    
    
    [self.popup hideAnimated:TRUE];
/*
    PopupView.hidden = YES;
    [self.navigationController setNavigationBarHidden:NO];
    if(delegate.addSenseFlag){
        [self configureBannerView];
    }
//    [self dismissViewControllerAnimated:YES completion:nil];
//    NSLog(@"PopupViewcontrollerWillDismissScreen");
    
//   [[self navigationController] popViewControllerAnimated:NO];
    [self.tabBarController.tabBar setHidden:NO];
    [delegate.tabViewControllerObj.tabBarController showNewTabBar];
 */
}

#pragma  mark - view appear

- (UIStatusBarStyle)preferredStatusBarStyle
{
    
    return UIStatusBarStyleLightContent;
}
-(void)viewWillAppear:(BOOL)animated
{
    [messageTableView setUserInteractionEnabled:YES];
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }else{
    [delegate adminchecking];
    [self setNeedsStatusBarAppearanceUpdate];
    [delegate.tabViewControllerObj.tabBarController performSelectorOnMainThread:@selector(countUpdate) withObject:nil waitUntilDone:YES];

    //appearance
    [self.tabBarController.tabBar setHidden:NO];
    [delegate.tabViewControllerObj.tabBarController showNewTabBar];
    [self.navigationController setNavigationBarHidden:NO];
    
    //Function call
    [self barButtonFunction];
    [self loadingIndicator];
    [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
    [self performSelectorOnMainThread:@selector(messagePageParsingFunction) withObject:nil waitUntilDone:YES];
        delegate.searchtap = YES;
    [super viewWillAppear:YES];
        
        if(delegate.camFlag)
        {
            delegate.camFlag = NO;
        }
       else if (delegate.backact){
            [self showchatPopup:YES];
           delegate.backact = NO;
        }
       else{
        
       }
    }
}


#pragma mark - NavigationBar view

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
    
    UIView * titleView = [[[UIView alloc]init]autorelease];
    [titleView setFrame:CGRectMake(50+[HSUtility adjustablePadding],0,delegate.windowWidth-100,44)];
    [titleView setBackgroundColor:[UIColor clearColor]];
    [leftNaviNaviButtonView addSubview:titleView];
    
    UILabel * titleLabel = [[[UILabel alloc]init]autorelease];
    [titleLabel setText:[delegate.languageDict objectForKey:@"chat"]];
    [titleLabel setTextColor:whitecolor];
    [titleLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
    [titleLabel setFrame:CGRectMake(0+[HSUtility adjustablePadding],0,titleView.frame.size.width,44)];
    [titleLabel setTextAlignment:NSTextAlignmentCenter];
    [titleView addSubview:titleLabel];
    
   UIButton * backBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [backBtn setBackgroundColor:clearcolor];
    [backBtn setTag:1000];
    [backBtn setFrame:CGRectMake(0+[HSUtility adjustablePadding],2,45,40)];
    backBtn.imageEdgeInsets = UIEdgeInsetsMake(8, 0, 8, 0);
    [backBtn setImage:[UIImage imageNamed:@"back_btnitem.png"] forState:UIControlStateNormal];
    [backBtn setImage:[UIImage imageNamed:@"back_btnitem.png"] forState:UIControlStateHighlighted];
    [backBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [backBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [backBtn addTarget:self action:@selector(backBtnClicked) forControlEvents:UIControlEventTouchUpInside];
//    [leftNaviNaviButtonView addSubview:backBtn];

    
    [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:leftNaviNaviButtonView]autorelease], nil]];
}
-(void) backBtnClicked
{
    CheckoutPage * messageDetailPageObj = [[CheckoutPage alloc]initWithNibName:@"CheckoutPage" bundle:nil];
    //    [messageDetailPageObj setMessagedelegate:self];
    [self.navigationController pushViewController:messageDetailPageObj animated:YES];
    [messageDetailPageObj release];
}

#pragma mark - If no data in parsing it show alert

-(void) noItemFindFunction
{
    loadingErrorViewBG = [[UIView alloc]init];
    loadingErrorViewBG.frame = CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight);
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
    [noItemFindLabel setText:[delegate.languageDict objectForKey:@"nomessagefound"]];
    [noItemFindLabel setTextColor:NoItemFindColor];
    [noItemFindLabel setFont:[UIFont fontWithName:appFontBold size:16]];
    [loadingErrorViewBG addSubview:noItemFindLabel];
    noItemFindLabel.frame = CGRectMake(delegate.windowWidth/2-125,sorryTextLabel.frame.size.height+sorryTextLabel.frame.origin.y,250,30);
    [noItemFindLabel setTextAlignment:NSTextAlignmentCenter];
    [messageTableView addSubview:loadingErrorViewBG];
}


#pragma mark  show and hide noitemfound

-(void)checkIfhavsData
{
    if ([messagePageArray count]==0)
    {
        [loadingErrorViewBG setHidden:NO];
    }
    else
    {
        [loadingErrorViewBG setHidden:YES];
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
#pragma mark - ParsingFunction

-(void) messagePageParsingFunction
{
    if ([[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] != NULL) {
        
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }
    else
    {
    [messagePageArray removeAllObjects];
    [messageTableView reloadData];
    
            NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
            NSString *urlString = [NSString stringWithFormat:@"%@messages",restSiteURL];
            NSURL *url = [NSURL URLWithString:urlString];
            NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&offset=0&limit=20",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]];
        NSLog(@"%@ Base URL",urlString);
        NSLog(@"%@ Params",userUpdate);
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
                    NSLog(@"responseDictionary:%@", responseDictionary);
                    if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                    {
                        dispatch_async(dispatch_get_main_queue(),
                                       ^{
                                           NSMutableDictionary *temp = [[NSMutableDictionary alloc]init];
                                           [temp addEntriesFromDictionary:responseDictionary];
                            NSMutableDictionary * defaultDict = [[NSMutableDictionary alloc]init];
                                           
                            [defaultDict addEntriesFromDictionary:[delegate.defensiveClassObj testingMessagePageData:temp]];
                            [messagePageArray addObjectsFromArray:[[defaultDict objectForKey:@"result"]objectForKey:@"message"]];
                            NSLog(@"messagePageArray:%@",messagePageArray);
                            [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                            [self checkIfhavsData];
                            [refreshControl endRefreshing];
                            [messageTableView finishInfiniteScroll];
                            [messageTableView reloadData];
                        });
                    }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                        [HSUtility adminDisable];
                    }
                    else
                    {
                            dispatch_async(dispatch_get_main_queue(),
                                           ^{

                            [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                                               [self checkIfhavsData];
                                               [refreshControl endRefreshing];
                                               [messageTableView finishInfiniteScroll];
                                           });
                    }
                }
                else
                {
                    [self messagePageParsingFunction];
                }
            }];
            [dataTask resume];
    }
    }

}

#pragma mark  LoadMore and RefreshTable

//Pull to Refresh
- (void)refreshTable
{
    if ([[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] != NULL) {

    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }else{
    [messagePageArray removeAllObjects];
    [messageTableView reloadData];
    if([[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]!=NULL)
    {
            NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
            NSString *urlString = [NSString stringWithFormat:@"%@messages",restSiteURL];
            NSURL *url = [NSURL URLWithString:urlString];
            NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&offset=0&limit=20",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]];
            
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
                        dispatch_async(dispatch_get_main_queue(),
                                       ^{
                                           NSMutableDictionary *temp = [[NSMutableDictionary alloc]init];
                                           [temp addEntriesFromDictionary:responseDictionary];
                                           NSMutableDictionary * defaultDict = [[NSMutableDictionary alloc]init];
                                           
                                           [defaultDict addEntriesFromDictionary:[delegate.defensiveClassObj testingMessagePageData:temp]];
                                           [messagePageArray addObjectsFromArray:[[defaultDict objectForKey:@"result"]objectForKey:@"message"]];
                                           NSLog(@"messagePageArray:%@",messagePageArray);
                                           [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                                           [self checkIfhavsData];
                                           [refreshControl endRefreshing];
                                           [messageTableView finishInfiniteScroll];
                                           [messageTableView reloadData];
                                       });
                        
                    }
                    
                    else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                        [HSUtility adminDisable];
                    }
                    else
                    {
                        @try {
                            [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                        }
                        @catch (NSException * e) {
                            NSLog(@"Exception: %@", e);
                        }
                        [self checkIfhavsData];
                        [refreshControl endRefreshing];
                        [messageTableView finishInfiniteScroll];
                    }
                }
            }];
            [dataTask resume];
    }
    }
    }
}

//Load More
- (void)bottomrefreshTable:(void(^)(void))completion
{
    if ([[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] != NULL) {

    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }else{
        if([[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]!=NULL)
        {
            if([messagePageArray count]%20==0 && [messagePageArray count]>=20)
            {
                
                {
                    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
                    NSString *urlString = [NSString stringWithFormat:@"%@messages",restSiteURL];
                    NSURL *url = [NSURL URLWithString:urlString];
                    NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&offset=%d&limit=20",restSiteURL,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],(int)[messagePageArray count]];
                    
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
                                dispatch_async(dispatch_get_main_queue(),
                                               ^{
                                                   NSMutableDictionary *temp = [[NSMutableDictionary alloc]init];
                                                   [temp addEntriesFromDictionary:responseDictionary];
                                                   NSMutableDictionary * defaultDict = [[NSMutableDictionary alloc]init];
                                                   
                                                   [defaultDict addEntriesFromDictionary:[delegate.defensiveClassObj testingMessagePageData:temp]];
                                                   [messagePageArray addObjectsFromArray:[[defaultDict objectForKey:@"result"]objectForKey:@"message"]];
                                                   NSLog(@"messagePageArray:%@",messagePageArray);
                                                   [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                                                   [self checkIfhavsData];
                                                   [refreshControl endRefreshing];
                                                   [messageTableView finishInfiniteScroll];
                                                   [messageTableView reloadData];
                                               });
                                
                            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                                [HSUtility adminDisable];
                            }
                            else
                            {
                                @try {
                                    [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                                }
                                @catch (NSException * e) {
                                    NSLog(@"Exception: %@", e);
                                }
                                [self checkIfhavsData];
                                [refreshControl endRefreshing];
                                [messageTableView finishInfiniteScroll];
                            }
                        }
                    }];
                    [dataTask resume];
                }
                
            }
            else
            {
                [refreshControl endRefreshing];
                [messageTableView finishInfiniteScroll];
            }
            if(completion) {
                completion();
            }
        }
    }
    if(completion) {
        completion();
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
    if(indexPath.row==0){
        NSString * commentStr = [[messagePageArray objectAtIndex:indexPath.row]objectForKey:@"message"];
        CGSize commentLableSuggestionSize = [delegate.sizeMakeClass lableSuggetionSize:commentStr font:[UIFont fontWithName:appFontRegular size:16] lableWidth:delegate.windowWidth-100 lableHeight:FLT_MAX];
        if(commentLableSuggestionSize.height>20){
            return 110;//105
        }else{
            return 90;//85
        }
    }
    else
    {
        NSString * commentStr = [[messagePageArray objectAtIndex:indexPath.row]objectForKey:@"message"];
        CGSize commentLableSuggestionSize = [delegate.sizeMakeClass lableSuggetionSize:commentStr font:[UIFont fontWithName:appFontRegular size:16] lableWidth:delegate.windowWidth-100 lableHeight:FLT_MAX];
        if(commentLableSuggestionSize.height>20){
            return 113;//108
        }else{
            return 93;//88
        }
    }
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return [messagePageArray count];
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
    
    NSString * commentStr = [[messagePageArray objectAtIndex:indexPath.row]objectForKey:@"message"];
    NSRange r;
    while ((r = [commentStr rangeOfString:@"<[^>]+>" options:NSRegularExpressionSearch]).location != NSNotFound)
        commentStr = [commentStr stringByReplacingCharactersInRange:r withString:@""];
    commentStr =[commentStr stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    
    NSString * usernameStr =[NSString stringWithFormat:@"%@",[[messagePageArray objectAtIndex:indexPath.row]objectForKey:@"item_name"]];
    
    UIView * contentview = [[[UIView alloc]init]autorelease];
    [contentview setBackgroundColor:whitecolor];
    
    UIScrollView * imageScroll = [[[UIScrollView alloc]init] autorelease];
    [imageScroll setFrame:CGRectMake(10,15,60,60)];
    
    UIImageView * userImageview = [[[UIImageView alloc]init]autorelease];
    [userImageview setFrame:CGRectMake(0,0,60,60)];
    [userImageview sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[messagePageArray objectAtIndex:indexPath.row]objectForKey:@"user_image"]]]placeholderImage:[UIImage imageNamed:@"profilelogo.png"]];
    [userImageview setContentMode:UIViewContentModeScaleAspectFill];
    userImageview.layer.cornerRadius = 30;
    userImageview.layer.masksToBounds=YES;
    if([usernameStr isEqualToString:@"Json Error"]){
        [userImageview setTag:0];
    }else{
        [userImageview setTag:[[[messagePageArray objectAtIndex:indexPath.row]objectForKey:@"user_id"]intValue]];
    }
    [imageScroll addSubview:userImageview];
    [contentview addSubview:imageScroll];
    
    UITapGestureRecognizer *usergesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(usergestureAction:)];
//    [userImageview addGestureRecognizer:usergesture];
    userImageview.userInteractionEnabled = YES;
    
    UIImageView * unreadImage = [[[UIImageView alloc]init]autorelease];
    [unreadImage setFrame:CGRectMake(delegate.windowWidth-50,5,35,35)];
    [unreadImage setBackgroundColor:clearcolor];
    unreadImage.layer.masksToBounds=YES;
   
    UILabel * usernameLable = [[[UILabel alloc]init]autorelease];
    [usernameLable setText:usernameStr];
    [usernameLable setFont:[UIFont fontWithName:appFontRegular size:20]];
    [usernameLable setTextAlignment:NSTextAlignmentLeft];
    [usernameLable setNumberOfLines:1];
    [usernameLable setTextColor:msgsendbtnColor];
    [usernameLable setFrame:CGRectMake(85,10  ,delegate.windowWidth-150,25)];
    [usernameLable setBackgroundColor:clearcolor];
    [contentview addSubview:usernameLable];

   
    
    [contentview addSubview:unreadImage];
    
    

    UILabel * commentLable = [[[UILabel alloc] init]autorelease];
    UIFont *f = [UIFont fontWithName:appFontRegular size:16];
    commentLable.text = commentStr;
    commentLable.font = f;
    commentLable.numberOfLines = 2;
    commentLable.textColor = filterHeadercolor;
    [commentLable setBackgroundColor:clearcolor];
    [contentview addSubview:commentLable];
    
    CGSize commentLableSuggestionSize = [delegate.sizeMakeClass lableSuggetionSize:commentStr font:[UIFont fontWithName:appFontRegular size:16] lableWidth:delegate.windowWidth-100 lableHeight:FLT_MAX];
    if(commentLableSuggestionSize.height>20){
        [commentLable setFrame:CGRectMake(85,35,delegate.windowWidth-100,40)];
    }else{
        [commentLable setFrame:CGRectMake(85,35,delegate.windowWidth-100,20)];
    }
    double unixTimeStamp =[[[messagePageArray objectAtIndex:indexPath.row]objectForKey:@"message_time"] doubleValue];
    NSTimeInterval timeInterval=unixTimeStamp;
    NSDate *date = [NSDate dateWithTimeIntervalSince1970:timeInterval];
    NSString *dateString=[dateFormatter stringFromDate:date];
    
    
    //new add
    
    NSString * username =[NSString stringWithFormat:@"%@",[[messagePageArray objectAtIndex:indexPath.row]objectForKey:@"user_name"]];

    UILabel * nameLable = [[[UILabel alloc]init]autorelease];
    [nameLable setText:username];
    [nameLable setFont:[UIFont fontWithName:appFontBold size:17]];
    [nameLable setTextAlignment:NSTextAlignmentLeft];
    [nameLable setNumberOfLines:1];
    [nameLable setTextColor:headercolor];
    [nameLable setFrame:CGRectMake(85,commentLable.frame.origin.y+commentLable.frame.size.height+2 ,delegate.windowWidth-150,17)];
    [nameLable setBackgroundColor:clearcolor];
    [contentview addSubview:nameLable];

   
    

    UILabel * cmdTimeLable = [[[UILabel alloc] init]autorelease];
    UIFont *d = [UIFont fontWithName:appFontRegular size:14];
    [cmdTimeLable setText:[NSDate dateDiff:dateString]];
    cmdTimeLable.font = d;
    cmdTimeLable.lineBreakMode = NSLineBreakByWordWrapping;
    cmdTimeLable.numberOfLines = 0;
    cmdTimeLable.textColor = CommentDaysTextColor;
    [cmdTimeLable setBackgroundColor:clearcolor];
    [cmdTimeLable setFrame:CGRectMake(285,commentLable.frame.origin.y+commentLable.frame.size.height+2,delegate.windowWidth-100,15)];
    [contentview addSubview:cmdTimeLable];
    if(indexPath.row==0){
        [contentview setFrame:CGRectMake(0,0,delegate.windowWidth, cmdTimeLable.frame.origin.y+cmdTimeLable.frame.size.height+15)];
    }else{
        [contentview setFrame:CGRectMake(0,3,delegate.windowWidth, cmdTimeLable.frame.origin.y+cmdTimeLable.frame.size.height+15)];
    }
    [cell.contentView addSubview:contentview];
    if([delegate.languageSelected isEqualToString:@"Arabic"]){
        [imageScroll setFrame:CGRectMake(delegate.windowWidth-70,10,60,60)];
        [unreadImage setFrame:CGRectMake(10,5,35,35)];
        [usernameLable setFrame:CGRectMake(10, 10, delegate.windowWidth-90,25)];
        if(commentLableSuggestionSize.height>20){
            [commentLable setFrame:CGRectMake(10,35,delegate.windowWidth-90,40)];
        }else{
            [commentLable setFrame:CGRectMake(10,35,delegate.windowWidth-90,20)];
        }
        [cmdTimeLable setFrame:CGRectMake(10,commentLable.frame.origin.y+commentLable.frame.size.height+2,delegate.windowWidth-90,15)];
        [usernameLable setTextAlignment:NSTextAlignmentRight];
        [commentLable setTextAlignment:NSTextAlignmentRight];
        [cmdTimeLable setTextAlignment:NSTextAlignmentRight];
        
        UILabel * newlbl = [[[UILabel alloc]init]autorelease];
        [newlbl setText:usernameStr];
        [newlbl setFont:[UIFont fontWithName:appFontRegular size:10]];
        [newlbl setTextAlignment:NSTextAlignmentRight];
        [newlbl setNumberOfLines:1];
        [newlbl setTextColor:whitecolor];
        [newlbl setFrame:CGRectMake(5,5,20,25)];
        [newlbl setBackgroundColor:clearcolor];
        [newlbl setText:[delegate.languageDict objectForKey:@"new"]];
        
        if([[[messagePageArray objectAtIndex:indexPath.row]objectForKey:@"last_repliedto"] isEqualToString:@"0"] || [[[messagePageArray objectAtIndex:indexPath.row]objectForKey:@"last_repliedto"] isEqualToString:[[messagePageArray objectAtIndex:indexPath.row]objectForKey:@"user_id"]]){
            [usernameLable setTextColor:msgsendbtnColor];
            [unreadImage setImage:[UIImage imageNamed:@""]];
        }
        else{
            [usernameLable setTextColor:AppThemeColor];

        }
    }
    
    if ([[[messagePageArray objectAtIndex:indexPath.row]objectForKey:@"type"]isEqualToString:@"image"])
    {
        [commentLable setText:[delegate.languageDict objectForKey: @"Shared an Image"]];
    }
    else if ([[[messagePageArray objectAtIndex:indexPath.row]objectForKey:@"type"]isEqualToString:@"location"])
    {
        [commentLable setText:[delegate.languageDict objectForKey:@"Shared an Location"]];
    }else if ([[NSString stringWithFormat:@"%@",[[messagePageArray objectAtIndex:indexPath.row]objectForKey:@"message"]]containsString:@".jpg"] || [[NSString stringWithFormat:@"%@",[[messagePageArray objectAtIndex:indexPath.row]objectForKey:@"message"]]containsString:@".png"])
    {
        [commentLable setText:@"image.jpg"];
    }
    [cell setBackgroundColor:[UIColor clearColor]];
    [cell.contentView setBackgroundColor:[UIColor clearColor]];
    [cell setBackgroundColor:[UIColor clearColor]];
    [cell.contentView setBackgroundColor:[UIColor clearColor]];
    
    
    if([[NSString stringWithFormat:@"%@",[[messagePageArray objectAtIndex:indexPath.row]objectForKey:@"last_repliedto"]] isEqualToString:@"0"] || [[NSString stringWithFormat:@"%@",[[messagePageArray objectAtIndex:indexPath.row]objectForKey:@"last_repliedto"]] isEqualToString:[NSString stringWithFormat:@"%@",[[messagePageArray objectAtIndex:indexPath.row]objectForKey:@"user_id"]]]){
        [usernameLable setTextColor:msgsendbtnColor];
        [unreadImage setImage:[UIImage imageNamed:@""]];
        cmdTimeLable.textColor = filterHeadercolor;
        commentLable.textColor = filterHeadercolor;
        [usernameLable setFont:[UIFont fontWithName:appFontRegular size:20]];
        [commentLable setFont:[UIFont fontWithName:appFontRegular size:16]];
    }else{
        [usernameLable setTextColor:msgsendbtnColor];
        cmdTimeLable.textColor = headercolor;
        commentLable.textColor = headercolor;
        [usernameLable setFont:[UIFont fontWithName:appFontBold size:20]];
        [commentLable setFont:[UIFont fontWithName:appFontBold size:16]];
    }
    
    return cell;
}

#pragma mark  TableViewDelegate

//Redirect to message Details page
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    [messageTableView setUserInteractionEnabled:NO];
    [delegate.receiverdataArray replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%@",[[messagePageArray objectAtIndex:indexPath.row]objectForKey:@"user_id"]]];
    [delegate.receiverdataArray replaceObjectAtIndex:1 withObject:[NSString stringWithFormat:@"%@",[[messagePageArray objectAtIndex:indexPath.row]objectForKey:@"user_name"]]];
    [delegate.receiverdataArray replaceObjectAtIndex:2 withObject:[NSString stringWithFormat:@"%@",[[messagePageArray objectAtIndex:indexPath.row]objectForKey:@"user_image"]]];
    [delegate.receiverdataArray replaceObjectAtIndex:3 withObject:[NSString stringWithFormat:@"message"]];
    [delegate.receiverdataArray replaceObjectAtIndex:4 withObject:[[messagePageArray objectAtIndex:indexPath.row]objectForKey:@"item_id"]];
    [delegate.receiverdataArray replaceObjectAtIndex:7 withObject:[NSString stringWithFormat:@"%@",[[messagePageArray objectAtIndex:indexPath.row]objectForKey:@"full_name"]]];
    [delegate.receiverdataArray replaceObjectAtIndex:8 withObject:[NSString stringWithFormat:@"%@",[[messagePageArray objectAtIndex:indexPath.row]objectForKey:@"message_id"]]];
    [delegate.receiverdataArray replaceObjectAtIndex:6 withObject:[NSString stringWithFormat:@"%@",[[messagePageArray objectAtIndex:indexPath.row]objectForKey:@"item_name"]]];
    [delegate.receiverdataArray replaceObjectAtIndex:9 withObject:[NSString stringWithFormat:@"%@",[[messagePageArray objectAtIndex:indexPath.row]objectForKey:@"product_blocked"]]];

    MessageDetailPage * messageDetailPageObj = [[MessageDetailPage alloc]initWithNibName:@"MessageDetailPage" bundle:nil];
    [messageDetailPageObj getChatId:messagePageArray index:(int)indexPath.row pageFrom:@"message"];
    messageDetailPageObj.view_from = @"chat";
    [self.navigationController pushViewController:messageDetailPageObj animated:YES];
    [messageDetailPageObj release];
}


#pragma mark - GestureAction Redirect to profile page

-(void)usergestureAction:(UITapGestureRecognizer *) sender
{
    if([[NSString stringWithFormat:@"%ld",(long)(UIGestureRecognizer*)[sender.view tag]] intValue]==0){
        
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                     message:[delegate.languageDict objectForKey:@"user_not_registered_yet"]
                                     preferredStyle:UIAlertControllerStyleAlert];
                
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
                                    }];
        
        [alert addAction:yesButton];
        [self presentViewController:alert animated:YES completion:nil];
    
        
    }else{
        [delegate.userIDArray removeAllObjects];
        [delegate.userIDArray addObject:[NSString stringWithFormat:@"%ld",(long)(UIGestureRecognizer*)[sender.view tag]]];
        ProfileDetailPage * newprofilePageObj = [[ProfileDetailPage alloc]init];
        [newprofilePageObj loadingUserDetails:[NSString stringWithFormat:@"%ld",(long)(UIGestureRecognizer*)[sender.view tag]] ];
        [self.navigationController pushViewController:newprofilePageObj animated:NO];
    }
}

#pragma  mark - Dealloc and memory Warning

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
}

- (void)dealloc {
    [super dealloc];
}

@end
