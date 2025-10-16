//
//  NotificationPage.m
//  HSJoysale
//
//  Created by BTMANI on 16/09/14.
//  Copyright (c) 2014 BTMANI. All rights reserved.
//

#import "NotificationPage.h"
#import "AppDelegate.h"
#import "UIImage+FontAwesome.h"
#import "ItemDetailPage.h"
#import "ExchangePage.h"
#import "NSDate+DateMath.h"
#import "MessageDetailPage.h"
#import "OrderScrollPage.h"
#import "AdvertiseDetails.h"
#import "ProfileDetailPage.h"
#import <objc/runtime.h>

@interface NotificationPage ()

@property  NSArray* dataList;

@end

@implementation NotificationPage

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
    }
    return self;
}

- (void)viewDidLoad
{
    //initialization

    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    refreshControl = [[UIRefreshControl alloc]init];
    loadingErrorViewBG = [[UIView alloc]init];
    itemDetailArray = [NSMutableArray new];
    notificationArray = [[NSMutableArray alloc]initWithCapacity:0];
    chatIDValue = @"";
    //Appearance
    [[NSUserDefaults standardUserDefaults] removeObjectForKey:@"page_redirection"];

    if (isAboveiOSVersion7)
    {
        self.edgesForExtendedLayout = UIRectEdgeNone;
    }
    [self.view setBackgroundColor:BackGroundColor];

    //Properties
    CustomInfiniteIndicator *indicator = [[[CustomInfiniteIndicator alloc] initWithFrame:CGRectMake(0, 0, 24, 24)] autorelease];
    refreshControl.tintColor = [UIColor grayColor];
    [refreshControl addTarget:self action:@selector(refreshTable) forControlEvents:UIControlEventValueChanged];
    [notificationTable addSubview:refreshControl];
    notificationTable.alwaysBounceVertical = YES;
    if (is_iPhoneX) {
        [notificationTable setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-170)];
    }else{
        [notificationTable setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-115)];
    }
    notificationTable.infiniteScrollIndicatorView = indicator;
    notificationTable.infiniteScrollIndicatorMargin = 40;
    
    //Function call
    [self noItemFindFunction];
    [self barButtonFunction];
    [self loadingIndicator];
    [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
    [self loadnotification];
    [super viewDidLoad];
}

- (void)viewDidAppear:(BOOL)animated{
    [notificationTable setUserInteractionEnabled:YES];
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
    //appearance
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }else{
    [self setNeedsStatusBarAppearanceUpdate];
    [delegate.tabViewControllerObj.tabBarController performSelectorOnMainThread:@selector(countUpdate) withObject:nil waitUntilDone:YES];


    activeSelect=YES;
    [self.tabBarController.tabBar setHidden:NO];
    [delegate.tabViewControllerObj.tabBarController showNewTabBar];
    [self.navigationController setNavigationBarHidden:NO];
    }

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
    [noItemFindLabel setText:[delegate.languageDict objectForKey:@"nonotificationfound"]];
    [noItemFindLabel setTextColor:NoItemFindColor];
    [noItemFindLabel setFont:[UIFont fontWithName:appFontBold size:16]];
    [loadingErrorViewBG addSubview:noItemFindLabel];
    noItemFindLabel.frame = CGRectMake(delegate.windowWidth/2-125,sorryTextLabel.frame.size.height+sorryTextLabel.frame.origin.y,250,30);
    [noItemFindLabel setTextAlignment:NSTextAlignmentCenter];
    
    [notificationTable addSubview:loadingErrorViewBG];
}

#pragma mark  show and hide noitemfound

-(void)checkIfhavsData
{
    if ([notificationArray count]==0)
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
    _multiColorLoader.colorArray = [NSArray arrayWithObjects:AppThemeColor, nil];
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
    [self.view setUserInteractionEnabled:NO];
}

-(void) stopLoading
{
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
    [self.view setUserInteractionEnabled:YES];
}

#pragma mark - barButtonFunctions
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
        negativeSpacer.width = -16;
    }
    UIButton *backBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [backBtn setBackgroundColor:[UIColor clearColor]];
    [backBtn setTag:1000];
    [backBtn setFrame:CGRectMake(0+[HSUtility adjustablePadding],2,45,40)];
    backBtn.imageEdgeInsets = UIEdgeInsetsMake(8, 0, 8, 0);
    [backBtn setImage:[UIImage imageNamed:@"back_btnitem.png"] forState:UIControlStateNormal];
    [backBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [backBtn addTarget:self action:@selector(backBtnTapped) forControlEvents:UIControlEventTouchUpInside];
    [leftNaviNaviButtonView addSubview:backBtn];
    
    UILabel * titleLabel = [[[UILabel alloc]init]autorelease];
    [titleLabel setText:[delegate.languageDict objectForKey:@"notifications"]];
    [titleLabel setTextColor:whitecolor];
    [titleLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
    [titleLabel setFrame:CGRectMake(50+[HSUtility adjustablePadding],7,delegate.windowWidth-100,30)];
    [titleLabel setTextAlignment:NSTextAlignmentCenter];
    [leftNaviNaviButtonView addSubview:titleLabel];
    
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
-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath1:(NSIndexPath *)indexPath
{
    return  85;;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    @try {
        NSString * username=@"";
        NSString * content=@"";
        NSString * message=@"";
        NSString *temp=@"";
        if ([[notificationArray objectAtIndex:indexPath.row] objectForKey:@"user_name"]!=NULL)
        {
            username=[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"user_name"];

        }
        if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"admin"]){
            username=@"Fasak Support";
            content=[delegate.languageDict objectForKey:@"a_post"];
            message=[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"];
        }
        /*else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"adminpayment"]){
            username=AppName;
            message=[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"];
        }else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"banner"]){
            username=AppName;
            if ([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] rangeOfString:@"approved your banner. Banner Id :"].location != NSNotFound) {
                NSString * orderid =[[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] stringByReplacingOccurrencesOfString:@"approved your banner. Banner Id :" withString:@""];
                message = [NSString stringWithFormat:@"%@ %@",[delegate.languageDict objectForKey:@"approved your banner. Banner Id :"],orderid];
            }
        }else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"like"]){
            content=[delegate.languageDict objectForKey:@"liked_your_product"];
            NSAttributedString *tittleattributedString = [[NSAttributedString alloc]
                                                          initWithData: [[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"item_title"] dataUsingEncoding:NSUnicodeStringEncoding]
                                                          options: @{ NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType }
                                                          documentAttributes: nil
                                                          error: nil
            ];
            message=tittleattributedString.string;
        }else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"add"]){
            if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"]  isEqualToString:@"added a product"]){
                content=[delegate.languageDict objectForKey:@"addedProduct"];
            }
            NSAttributedString *tittleattributedString = [[NSAttributedString alloc]
                                                          initWithData: [[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"item_title"] dataUsingEncoding:NSUnicodeStringEncoding]
                                                          options: @{ NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType }
                                                          documentAttributes: nil
                                                          error: nil
            ];
            
            
            message=tittleattributedString.string;
            
        }else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"follow"]){
            content=[delegate.languageDict objectForKey:@"start_following_you"];
        }else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"myoffer1"]){
            
            if([[[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] uppercaseString] isEqualToString:@"REACHED YOU FOR YOUR PRODUCT"]){
                content = [delegate.languageDict objectForKey:@"reached_your_product"];
                
            }else {
                NSString *amount = [[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] stringByReplacingOccurrencesOfString:@"sent offer request " withString:@""];
                amount = [amount stringByReplacingOccurrencesOfString:@"on your product" withString:@""];
                
                NSString *filterAmount = [amount stringByReplacingOccurrencesOfString:@"<i class=" withString:@""];
                
                content = [NSString stringWithFormat:@"%@ %@ %@",[delegate.languageDict objectForKey:@"sent_offer_request"],filterAmount,[delegate.languageDict objectForKey:@"on_your_product"]];
            }
            //  content=[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"];
            NSAttributedString *tittleattributedString = [[NSAttributedString alloc]
                                                          initWithData: [[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"item_title"] dataUsingEncoding:NSUnicodeStringEncoding]
                                                          options: @{ NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType }
                                                          documentAttributes: nil
                                                          error: nil
            ];
            
            
            message=[NSString stringWithFormat:@"%@ %@ %@",tittleattributedString.string,[delegate.languageDict objectForKey:@"for Request Price"],[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"request_price"]];
        }else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"promotion_active"]){
            username=@"";
            content=[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"];
            message=[NSString stringWithFormat:@"%@ for %@",[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"paid_amount"],[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"promotion_days"]];
        }else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"promotion_expired"]){
            username=@"";
            content=[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"];
            NSAttributedString *tittleattributedString = [[NSAttributedString alloc]
                                                          initWithData: [[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"item_title"] dataUsingEncoding:NSUnicodeStringEncoding]
                                                          options: @{ NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType }
                                                          documentAttributes: nil
                                                          error: nil
            ];
            
            message=[NSString stringWithFormat:@"%@ on %@",tittleattributedString.string,[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"expire_date"]];
        }else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"exchange"]){
            if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] isEqualToString:@"declined your exchange request on"]){
                content=[delegate.languageDict objectForKey:@"declined_your_exchange_request_on"];
            }else  if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] isEqualToString:@"successed your exchange request on"]){
                content=[delegate.languageDict objectForKey:@"successed_your_exchange_request_on"];
            }else  if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] isEqualToString:@"accepted your exchange request on"]){
                content=[delegate.languageDict objectForKey:@"accepted_your_exchange_request_on"];
            }else  if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] isEqualToString:@"canceled your exchange request on"]){
                content=[delegate.languageDict objectForKey:@"canceled_your_exchange_request_on"];
            }else  if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] isEqualToString:@"sent exchange request to your product"]){
                content=[delegate.languageDict objectForKey:@"sent_exchange_request_to_your_product"];
            }else  if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] isEqualToString:@"failed your exchange request on"]){
                content=[delegate.languageDict objectForKey:@"failed_your_exchange_request_on"];
            }
            
            NSAttributedString *tittleattributedString = [[NSAttributedString alloc]
                                                          initWithData: [[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"item_title"] dataUsingEncoding:NSUnicodeStringEncoding]
                                                          options: @{ NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType }
                                                          documentAttributes: nil
                                                          error: nil
            ];
            
            message=[NSString stringWithFormat:@"%@",tittleattributedString.string];
        }else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"comment"]){
            content=[delegate.languageDict objectForKey:@"comment_on_your_product"];
            NSAttributedString *tittleattributedString = [[NSAttributedString alloc]
                                                          initWithData: [[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"item_title"] dataUsingEncoding:NSUnicodeStringEncoding]
                                                          options: @{ NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType }
                                                          documentAttributes: nil
                                                          error: nil
            ];
            
            message=[NSString stringWithFormat:@"%@",tittleattributedString.string];
        }else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"order"]){
            NSString * orderid = @"";
            if ([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] rangeOfString:@"added tracking details for your order. Order Id :"].location != NSNotFound) {
                orderid =[[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] stringByReplacingOccurrencesOfString:@"added tracking details for your order. Order Id :" withString:@""];
                content = [NSString stringWithFormat:@"%@ %@",[delegate.languageDict objectForKey:@"added tracking details for your order. Order Id : "],orderid];
            }else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] rangeOfString:@"your order has been cancelled Order Id :"].location != NSNotFound){
                orderid =[[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] stringByReplacingOccurrencesOfString:@"your order has been cancelled Order Id :" withString:@""];
                content = [NSString stringWithFormat:@"%@ %@",[delegate.languageDict objectForKey:@"your order has been cancelled Order Id :"],orderid];
            }else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] rangeOfString:@"has marked your order as delivered. Order Id :"].location != NSNotFound){
                orderid =[[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] stringByReplacingOccurrencesOfString:@"has marked your order as delivered. Order Id :" withString:@""];
                content = [NSString stringWithFormat:@"%@ %@",[delegate.languageDict objectForKey:@"has marked your order as delivered. Order Id :"],orderid];
                //
            }
            else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] rangeOfString:@"your order has been marked as delivered Order Id :"].location != NSNotFound){
                orderid =[[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] stringByReplacingOccurrencesOfString:@"your order has been marked as delivered Order Id :" withString:@""];
                content = [NSString stringWithFormat:@"%@ %@",[delegate.languageDict objectForKey:@"your order has been marked as delivered Order Id :"],orderid];
            }
            else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] rangeOfString:@"your order has been marked as shipped Order Id :"].location != NSNotFound){
                orderid =[[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] stringByReplacingOccurrencesOfString:@"your order has been marked as shipped Order Id :" withString:@""];
                content = [NSString stringWithFormat:@"%@ %@",[delegate.languageDict objectForKey:@"your order has been marked as shipped Order Id :"],orderid];
            }else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] rangeOfString:@"your order has been marked as processing Order Id :"].location != NSNotFound){
                orderid =[[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] stringByReplacingOccurrencesOfString:@"your order has been marked as processing Order Id :" withString:@""];
                content = [NSString stringWithFormat:@"%@ %@",[delegate.languageDict objectForKey:@"your order has been marked as processing Order Id :"],orderid];
            }else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] rangeOfString:@"made a purchase on your item"].location != NSNotFound){
                content = [NSString stringWithFormat:@"%@ %@",[delegate.languageDict objectForKey:@"made a purchase on your item"],orderid];
            }
            else {
                content=[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"];
            }
            
            
            if(![[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"item_title"] isEqualToString:@"Json Error"]){
                content=[content stringByAppendingString:@" "];
                content=[content stringByAppendingString:[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"item_title"]];
            }
        }
        //    content = [delegate.languageDict objectForKey:[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"]];
        
        temp=[temp stringByAppendingString:username];
        temp=[temp stringByAppendingString:@" "];
        temp=[temp stringByAppendingString:content];
        temp=[temp stringByAppendingString:@" "];
        temp=[temp stringByAppendingString:message];
        NSLog(@"Index path :%ld , temp val :%@",(long)indexPath.row,temp);
       
       
       */
    /*    if ([[notificationArray objectAtIndex:indexPath.row] objectForKey:@"user_name"]!=NULL)
        {
            username=[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"user_name"];
        }
        if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"admin"]){
            username=AppName;
            content=[delegate.languageDict objectForKey:@"a_post"];
            message=[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"];
        }else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"banner"]){
            username=AppName;
            if ([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] rangeOfString:@"approved your banner. Banner Id :"].location != NSNotFound) {
                NSString * orderid =[[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] stringByReplacingOccurrencesOfString:@"approved your banner. Banner Id :" withString:@""];
                message = [NSString stringWithFormat:@"%@ %@",[delegate.languageDict objectForKey:@"approved your banner. Banner Id :"],orderid];
            }
        }else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"adminpayment"]){
            username=AppName;
            message=[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"];
        }else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"like"]){
            content=[delegate.languageDict objectForKey:@"liked_your_product"];
            NSAttributedString *tittleattributedString = [[NSAttributedString alloc]
                                                          initWithData: [[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"item_title"] dataUsingEncoding:NSUnicodeStringEncoding]
                                                          options: @{ NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType }
                                                          documentAttributes: nil
                                                          error: nil
            ];
            
            message=tittleattributedString.string;
        }else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"add"]){
            if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"]  isEqualToString:@"added a product"]){
                content=[delegate.languageDict objectForKey:@"addedProduct"];
            }
            NSAttributedString *tittleattributedString = [[NSAttributedString alloc]
                                                          initWithData: [[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"item_title"] dataUsingEncoding:NSUnicodeStringEncoding]
                                                          options: @{ NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType }
                                                          documentAttributes: nil
                                                          error: nil
            ];
            
            message=tittleattributedString.string;
        }else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"follow"]){
            content=[delegate.languageDict objectForKey:@"start_following_you"];
        }else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"myoffer"]){
            
            //REACHED YOU FOR YOUR PRODUCT
            if([[[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] uppercaseString] isEqualToString:@"REACHED YOU FOR YOUR PRODUCT"]){
                
                content = [delegate.languageDict objectForKey:@"reached_your_product"];
                
                //                if([[[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] uppercaseString] isEqualToString:@"CONTACTED YOU ON YOUR PRODUCT"]){
                //
                //                    content = [delegate.languageDict objectForKey:@"contacted_you_on_your_product"];
                //
                
            }else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] rangeOfString:@"acceptedyour offer request on"].location != NSNotFound){
                NSString * price =[[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] stringByReplacingOccurrencesOfString:@"acceptedyour offer request on" withString:@""];
                content = [NSString stringWithFormat:@"%@ %@",[delegate.languageDict objectForKey:@"acceptedyour offer request on"],price];
            }
            else {
                NSString *amount = [[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] stringByReplacingOccurrencesOfString:@"sent offer request " withString:@""];
                amount = [amount stringByReplacingOccurrencesOfString:@"on your product" withString:@""];
                
                NSString *filterAmount = [amount stringByReplacingOccurrencesOfString:@"<i class=" withString:@""];
                
                content = [NSString stringWithFormat:@"%@ %@ %@",[delegate.languageDict objectForKey:@"sent_offer_request"],filterAmount,[delegate.languageDict objectForKey:@"on_your_product"]];
            }
            //  content=[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"];
            NSAttributedString *tittleattributedString = [[NSAttributedString alloc]
                                                          initWithData: [[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"item_title"] dataUsingEncoding:NSUnicodeStringEncoding]
                                                          options: @{ NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType }
                                                          documentAttributes: nil
                                                          error: nil
            ];
            
            message=[NSString stringWithFormat:@" %@",tittleattributedString.string];
        }else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"promotion_active"]){
            username=@"";
            content=[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"];
            message=[NSString stringWithFormat:@"%@ for %@",[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"paid_amount"],[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"promotion_days"]];
        }else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"promotion_expired"]){
            username=@"";
            content=[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"];
            NSAttributedString *tittleattributedString = [[NSAttributedString alloc]
                                                          initWithData: [[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"item_title"] dataUsingEncoding:NSUnicodeStringEncoding]
                                                          options: @{ NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType }
                                                          documentAttributes: nil
                                                          error: nil
            ];
            
            message=[NSString stringWithFormat:@"%@ on %@",tittleattributedString.string,[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"expire_date"]];
        }else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"exchange"]){
            if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] isEqualToString:@"declined your exchange request on"]){
                content=[delegate.languageDict objectForKey:@"declined_your_exchange_request_on"];
            }else  if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] isEqualToString:@"successed your exchange request on"]){
                content=[delegate.languageDict objectForKey:@"successed_your_exchange_request_on"];
            }else  if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] isEqualToString:@"accepted your exchange request on"]){
                content=[delegate.languageDict objectForKey:@"accepted_your_exchange_request_on"];
            }else  if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] isEqualToString:@"canceled your exchange request on"]){
                content=[delegate.languageDict objectForKey:@"canceled_your_exchange_request_on"];
            }else  if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] isEqualToString:@"sent exchange request to your product"]){
                content=[delegate.languageDict objectForKey:@"sent_exchange_request_to_your_product"];
            }else  if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] isEqualToString:@"failed your exchange request on"]){
                content=[delegate.languageDict objectForKey:@"failed_your_exchange_request_on"];
            }
            NSAttributedString *tittleattributedString = [[NSAttributedString alloc]
                                                          initWithData: [[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"item_title"] dataUsingEncoding:NSUnicodeStringEncoding]
                                                          options: @{ NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType }
                                                          documentAttributes: nil
                                                          error: nil
            ];
            
            
            message=[NSString stringWithFormat:@"%@",tittleattributedString.string];
        }else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"comment"]){
            content=[delegate.languageDict objectForKey:@"comment_on_your_product"];
            NSAttributedString *tittleattributedString = [[NSAttributedString alloc]
                                                          initWithData: [[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"item_title"] dataUsingEncoding:NSUnicodeStringEncoding]
                                                          options: @{ NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType }
                                                          documentAttributes: nil
                                                          error: nil
            ];
            message=[NSString stringWithFormat:@"%@",tittleattributedString.string];
        }else  if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"order"]){
            NSString * orderid = @"";
            if ([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] rangeOfString:@"added tracking details for your order. Order Id :"].location != NSNotFound) {
                orderid =[[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] stringByReplacingOccurrencesOfString:@"added tracking details for your order. Order Id :" withString:@""];
                content = [NSString stringWithFormat:@"%@ %@",[delegate.languageDict objectForKey:@"added tracking details for your order. Order Id : "],orderid];
            }else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] rangeOfString:@"your order has been cancelled Order Id :"].location != NSNotFound){
                orderid =[[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] stringByReplacingOccurrencesOfString:@"your order has been cancelled Order Id :" withString:@""];
                content = [NSString stringWithFormat:@"%@ %@",[delegate.languageDict objectForKey:@"your order has been cancelled Order Id :"],orderid];
            }else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] rangeOfString:@"has marked your order as delivered. Order Id :"].location != NSNotFound){
                orderid =[[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] stringByReplacingOccurrencesOfString:@"has marked your order as delivered. Order Id :" withString:@""];
                content = [NSString stringWithFormat:@"%@ %@",[delegate.languageDict objectForKey:@"has marked your order as delivered. Order Id :"],orderid];
                //
            }else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] rangeOfString:@"your order has been marked as delivered Order Id :"].location != NSNotFound){
                orderid =[[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] stringByReplacingOccurrencesOfString:@"your order has been marked as delivered Order Id :" withString:@""];
                content = [NSString stringWithFormat:@"%@ %@",[delegate.languageDict objectForKey:@"your order has been marked as delivered Order Id :"],orderid];
            }
            else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] rangeOfString:@"your order has been marked as shipped Order Id :"].location != NSNotFound){
                orderid =[[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] stringByReplacingOccurrencesOfString:@"your order has been marked as shipped Order Id :" withString:@""];
                content = [NSString stringWithFormat:@"%@ %@",[delegate.languageDict objectForKey:@"your order has been marked as shipped Order Id :"],orderid];
            }else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] rangeOfString:@"your order has been marked as processing Order Id :"].location != NSNotFound){
                orderid =[[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] stringByReplacingOccurrencesOfString:@"your order has been marked as processing Order Id :" withString:@""];
                content = [NSString stringWithFormat:@"%@ %@",[delegate.languageDict objectForKey:@"your order has been marked as processing Order Id :"],orderid];
            }else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] rangeOfString:@"placed an order in your shop, Order Id :"].location != NSNotFound){
                orderid =[[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] stringByReplacingOccurrencesOfString:@"placed an order in your shop, Order Id :" withString:@""];
                content = [NSString stringWithFormat:@"%@ %@",[delegate.languageDict objectForKey:@"placed_an_order_in_your_shop"],orderid];
            }else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] rangeOfString:@"made a purchase on your item"].location != NSNotFound){
                content = [NSString stringWithFormat:@"%@ %@",[delegate.languageDict objectForKey:@"made a purchase on your item"],orderid];
            }
            else {
                content=[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"];
            }
            
            if(![[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"item_title"] isEqualToString:@"Json Error"]){
                content=[content stringByAppendingString:@" "];
                content=[content stringByAppendingString:[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"item_title"]];
            }
        } */
        temp=[temp stringByAppendingString:username];
        temp=[temp stringByAppendingString:@" "];
        temp=[temp stringByAppendingString:content];
        temp=[temp stringByAppendingString:@" "];
        temp=[temp stringByAppendingString:message];
        NSString * labelTxt=temp;
        
        CGRect textRect = [labelTxt boundingRectWithSize: CGSizeMake(delegate.windowWidth-120, MAXFLOAT) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:[UIFont fontWithName:appFontRegular size:16]} context:nil];
        
        if(textRect.size.height>20){
            if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"admin"] || [[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"adminpayment"] || [[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"order"] ||[[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"banner"]){
                return textRect.size.height+50;
            }
        }
        return 85;
        
        
        
    } @catch (NSException *exception) {
        NSLog(@"exception notify:%@",exception);
        return 85;
        
    } @finally {
        
    }
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    
    return [notificationArray count];
}
//- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath1:(NSIndexPath *)indexPath
//{
//
//    /*
//         *   This is an important bit, it asks the table view if it has any available cells
//         *   already created which it is not using (if they are offScreen), so that it can
//         *   reuse them (saving the time of alloc/init/load from xib a new cell ).
//         *   The identifier is there to differentiate between different types of cells
//         *   (you can display different types of cells in the same table view)
//         */
//
//        UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"MyIdentifier"];
//
//        /*
//         *   If the cell is nil it means no cell was available for reuse and that we should
//         *   create a new one.
//         */
//        if (cell == nil) {
//
//            /*
//             *   Actually create a new cell (with an identifier so that it can be dequeued).
//             */
//
//            cell = [[[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:@"MyIdentifier"] autorelease];
//
//            cell.selectionStyle = UITableViewCellSelectionStyleNone;
//
//        }
//
//        /*
//         *   Now that we have a cell we can configure it to display the data corresponding to
//         *   this row/section
//         */
//
//
//    cell.textLabel.text = [NSString stringWithFormat:@"%ld",(long)indexPath.row];
//    cell.detailTextLabel.text = [NSString stringWithFormat:@"%ld",(long)indexPath.row];
////        NSString *path = [[NSBundle mainBundle] pathForResource:[item objectForKey:@"imageKey"] ofType:@"png"];
////        UIImage *theImage = [UIImage imageWithContentsOfFile:path];
////        cell.imageView.image = theImage;
//
//        /* Now that the cell is configured we return it to the table view so that it can display it */
//
//        return cell;
//}
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString *cellIdentifier = @"cellIdentifier";

    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
    if (cell == nil)
    {
        cell = [[[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault
                                       reuseIdentifier:cellIdentifier] autorelease];
    }
    cell.selectionStyle = NO;
    [[cell.contentView subviews] makeObjectsPerformSelector:@selector(removeFromSuperview)];
    cell.accessoryType = UITableViewCellAccessoryNone;
    [cell setSelectionStyle:UITableViewCellSelectionStyleNone];
    cell.hidden = NO;
    UIView * contentview = [[[UIView alloc]init]autorelease];
    [contentview setBackgroundColor:whitecolor];
    [contentview setFrame:CGRectMake(0,0,delegate.windowWidth,80)];
    
    
    UIImageView *userImageView = [[[UIImageView alloc] init] autorelease];
    if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"admin"] || [[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"banner"] || [[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"adminpayment"] || [[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"monthlyfreecount"] ){
        [userImageView setImage:[UIImage imageNamed:@"applogo.png"]];
    } else if ([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"block"] || [[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"add"] || [[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"myoffer"] || [[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"like"] || [[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"comment"] || [[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"exchange"]){
        [userImageView sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"item_image"]]] placeholderImage:[UIImage imageNamed:@"profilelogo.png"]];
    }else if ([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"banner"]){
        [userImageView sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"app_banner_url"]]] placeholderImage:[UIImage imageNamed:@"profilelogo.png"]];
    }else{
    [userImageView sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"user_image"]]] placeholderImage:[UIImage imageNamed:@"profilelogo.png"]];
        [userImageView setTag:[[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"user_id"]intValue]];

    }
    
    if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"admin"] || [[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"block"]){
            UITapGestureRecognizer *usergesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(admingesterAction:)];
            [usergesture setNumberOfTapsRequired:1];
            [userImageView addGestureRecognizer:usergesture];
            [userImageView setUserInteractionEnabled:YES];
    }else{
        UITapGestureRecognizer *usergesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(usergesterAction:)];

        if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"expire"]){
            usergesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(itemgesterAction:)] ;
        }
        [usergesture setNumberOfTapsRequired:1];
        [userImageView addGestureRecognizer:usergesture];
        [userImageView setUserInteractionEnabled:YES];
        
    }
    if(indexPath.row==0)
    {
    }
    
    NSString * username=@"";
    NSString * content=@"";
    NSString * message=@"";
    NSString *temp=@"";
    
    @try {
        if ([[notificationArray objectAtIndex:indexPath.row] objectForKey:@"user_name"]!=NULL)
        {
            username=[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"user_name"];
        }
        if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"admin"]){
            username=@"Fasak Support";
            content=[delegate.languageDict objectForKey:@"a_post"];
            message=[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"];
        }
        //add
        
       else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"monthlyfreecount"]){
            username=[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"user_name"];
            message=[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"];
        }
        else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"banner"]){
            username=@"Fasak Support";
            if ([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] rangeOfString:@"approved your banner. Banner Id :"].location != NSNotFound) {
                NSString * orderid =[[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] stringByReplacingOccurrencesOfString:@"approved your banner. Banner Id :" withString:@""];
                message = [NSString stringWithFormat:@"%@ %@",[delegate.languageDict objectForKey:@"approved your banner. Banner Id :"],orderid];
            }
        }else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"adminpayment"]){
            username=@"Fasak Support";
            message=[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"];
        }else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"like"]){
            //add
            username=[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"user_name"];

            content=[delegate.languageDict objectForKey:@"liked_your_product"];
            NSAttributedString *tittleattributedString = [[NSAttributedString alloc]
                                                          initWithData: [[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"item_title"] dataUsingEncoding:NSUnicodeStringEncoding]
                                                          options: @{ NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType }
                                                          documentAttributes: nil
                                                          error: nil
            ];
            
            message=tittleattributedString.string;
        }else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"add"]){
            //add
            username=@"Fasak Support";
            
            if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"]  isEqualToString:@"Approved a product"]){
                content=[delegate.languageDict objectForKey:@"Approved a product"];
            }
            NSAttributedString *tittleattributedString = [[NSAttributedString alloc]
                                                          initWithData: [[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"item_title"] dataUsingEncoding:NSUnicodeStringEncoding]
                                                          options: @{ NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType }
                                                          documentAttributes: nil
                                                          error: nil
            ];

            message=tittleattributedString.string;
        }else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"follow"]){
            content=[delegate.languageDict objectForKey:@"start_following_you"];
        }else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"myoffer"]){
            
            //REACHED YOU FOR YOUR PRODUCT
            if([[[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] uppercaseString] isEqualToString:@"REACHED YOU FOR YOUR PRODUCT"]){
                
                content = [delegate.languageDict objectForKey:@"reached_your_product"];
                
                //                if([[[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] uppercaseString] isEqualToString:@"CONTACTED YOU ON YOUR PRODUCT"]){
                //
                //                    content = [delegate.languageDict objectForKey:@"contacted_you_on_your_product"];
                //
                
            }else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] rangeOfString:@"acceptedyour offer request on"].location != NSNotFound){
                NSString * price =[[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] stringByReplacingOccurrencesOfString:@"acceptedyour offer request on" withString:@""];
                content = [NSString stringWithFormat:@"%@ %@",[delegate.languageDict objectForKey:@"acceptedyour offer request on"],price];
            }
            else {
                NSString *amount = [[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] stringByReplacingOccurrencesOfString:@"sent offer request " withString:@""];
                amount = [amount stringByReplacingOccurrencesOfString:@"on your product" withString:@""];
                
                NSString *filterAmount = [amount stringByReplacingOccurrencesOfString:@"<i class=" withString:@""];
                
                content = [NSString stringWithFormat:@"%@ %@ %@",[delegate.languageDict objectForKey:@"sent_offer_request"],filterAmount,[delegate.languageDict objectForKey:@"on_your_product"]];
            }
            //  content=[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"];
            NSAttributedString *tittleattributedString = [[NSAttributedString alloc]
                                                          initWithData: [[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"item_title"] dataUsingEncoding:NSUnicodeStringEncoding]
                                                          options: @{ NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType }
                                                          documentAttributes: nil
                                                          error: nil
            ];
            
            message=[NSString stringWithFormat:@" %@",tittleattributedString.string];
        }else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"promotion_active"]){
            username=@"";
            content=[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"];
            message=[NSString stringWithFormat:@"%@ for %@",[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"paid_amount"],[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"promotion_days"]];
        }else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"promotion_expired"]){
            username=@"";
            content=[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"];
            NSAttributedString *tittleattributedString = [[NSAttributedString alloc]
                                                          initWithData: [[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"item_title"] dataUsingEncoding:NSUnicodeStringEncoding]
                                                          options: @{ NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType }
                                                          documentAttributes: nil
                                                          error: nil
            ];
            
            message=[NSString stringWithFormat:@"%@ on %@",tittleattributedString.string,[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"expire_date"]];
        }else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"exchange"]){
            if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] isEqualToString:@"declined your exchange request on"]){
                content=[delegate.languageDict objectForKey:@"declined_your_exchange_request_on"];
            }else  if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] isEqualToString:@"successed your exchange request on"]){
                content=[delegate.languageDict objectForKey:@"successed_your_exchange_request_on"];
            }else  if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] isEqualToString:@"accepted your exchange request on"]){
                content=[delegate.languageDict objectForKey:@"accepted_your_exchange_request_on"];
            }else  if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] isEqualToString:@"canceled your exchange request on"]){
                content=[delegate.languageDict objectForKey:@"canceled_your_exchange_request_on"];
            }else  if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] isEqualToString:@"sent exchange request to your product"]){
                content=[delegate.languageDict objectForKey:@"sent_exchange_request_to_your_product"];
            }else  if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] isEqualToString:@"failed your exchange request on"]){
                content=[delegate.languageDict objectForKey:@"failed_your_exchange_request_on"];
            }
            NSAttributedString *tittleattributedString = [[NSAttributedString alloc]
                                                          initWithData: [[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"item_title"] dataUsingEncoding:NSUnicodeStringEncoding]
                                                          options: @{ NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType }
                                                          documentAttributes: nil
                                                          error: nil
            ];
            
            
            message=[NSString stringWithFormat:@"%@",tittleattributedString.string];
        }else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"comment"]){
            content=[delegate.languageDict objectForKey:@"comment_on_your_product"];
            NSAttributedString *tittleattributedString = [[NSAttributedString alloc]
                                                          initWithData: [[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"item_title"] dataUsingEncoding:NSUnicodeStringEncoding]
                                                          options: @{ NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType }
                                                          documentAttributes: nil
                                                          error: nil
            ];
            
            message=[NSString stringWithFormat:@"%@",tittleattributedString.string];
        }else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"order"]){
            NSString * orderid = @"";
            if ([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] rangeOfString:@"added tracking details for your order. Order Id :"].location != NSNotFound) {
                orderid =[[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] stringByReplacingOccurrencesOfString:@"added tracking details for your order. Order Id :" withString:@""];
                content = [NSString stringWithFormat:@"%@ %@",[delegate.languageDict objectForKey:@"added tracking details for your order. Order Id : "],orderid];
            }else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] rangeOfString:@"your order has been cancelled Order Id :"].location != NSNotFound){
                orderid =[[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] stringByReplacingOccurrencesOfString:@"your order has been cancelled Order Id :" withString:@""];
                content = [NSString stringWithFormat:@"%@ %@",[delegate.languageDict objectForKey:@"your order has been cancelled Order Id :"],orderid];
            }else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] rangeOfString:@"has marked your order as delivered. Order Id :"].location != NSNotFound){
                orderid =[[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] stringByReplacingOccurrencesOfString:@"has marked your order as delivered. Order Id :" withString:@""];
                content = [NSString stringWithFormat:@"%@ %@",[delegate.languageDict objectForKey:@"has marked your order as delivered. Order Id :"],orderid];
                //
            }else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] rangeOfString:@"your order has been marked as delivered Order Id :"].location != NSNotFound){
                orderid =[[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] stringByReplacingOccurrencesOfString:@"your order has been marked as delivered Order Id :" withString:@""];
                content = [NSString stringWithFormat:@"%@ %@",[delegate.languageDict objectForKey:@"your order has been marked as delivered Order Id :"],orderid];
            }
            else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] rangeOfString:@"your order has been marked as shipped Order Id :"].location != NSNotFound){
                orderid =[[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] stringByReplacingOccurrencesOfString:@"your order has been marked as shipped Order Id :" withString:@""];
                content = [NSString stringWithFormat:@"%@ %@",[delegate.languageDict objectForKey:@"your order has been marked as shipped Order Id :"],orderid];
            }else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] rangeOfString:@"your order has been marked as processing Order Id :"].location != NSNotFound){
                orderid =[[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] stringByReplacingOccurrencesOfString:@"your order has been marked as processing Order Id :" withString:@""];
                content = [NSString stringWithFormat:@"%@ %@",[delegate.languageDict objectForKey:@"your order has been marked as processing Order Id :"],orderid];
            }else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] rangeOfString:@"placed an order in your shop, Order Id :"].location != NSNotFound){
                orderid =[[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] stringByReplacingOccurrencesOfString:@"placed an order in your shop, Order Id :" withString:@""];
                content = [NSString stringWithFormat:@"%@ %@",[delegate.languageDict objectForKey:@"placed_an_order_in_your_shop"],orderid];
            }else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"] rangeOfString:@"made a purchase on your item"].location != NSNotFound){
                content = [NSString stringWithFormat:@"%@ %@",[delegate.languageDict objectForKey:@"made a purchase on your item"],orderid];
            }
            else {
                content=[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"];
            }
            
            if(![[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"item_title"] isEqualToString:@"Json Error"]){
                content=[content stringByAppendingString:@" "];
                content=[content stringByAppendingString:[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"item_title"]];
            }
        }
        else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"block"]){
            username=@"Fasak Support";

            content=[delegate.languageDict objectForKey:@"block the product"];
            NSAttributedString *tittleattributedString = [[NSAttributedString alloc]
                                                          initWithData: [[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"item_title"] dataUsingEncoding:NSUnicodeStringEncoding]
                                                          options: @{ NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType }
                                                          documentAttributes: nil
                                                          error: nil
            ];
            [userImageView setTag:[[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"item_id"]intValue]];
            message=tittleattributedString.string;
        }else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"expire"]){
            content=[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"];
            NSAttributedString *tittleattributedString = [[NSAttributedString alloc]
                                                          initWithData: [[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"item_title"] dataUsingEncoding:NSUnicodeStringEncoding]
                                                          options: @{ NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType }
                                                          documentAttributes: nil
                                                          error: nil
            ];
            [userImageView sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"item_image"]]] placeholderImage:[UIImage imageNamed:@"applogo.png"]];
                [userImageView setTag:[[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"item_id"]intValue]];

            message=tittleattributedString.string;
        }
        
        //        content = [delegate.languageDict objectForKey:[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"message"]];
        if(indexPath.row==0)
        {
        }
        
        temp=[temp stringByAppendingString:username];
        temp=[temp stringByAppendingString:@" "];
        temp=[temp stringByAppendingString:content];
        temp=[temp stringByAppendingString:@" "];
        temp=[temp stringByAppendingString:message];
        
        temp = [temp stringByReplacingOccurrencesOfString:@"\n" withString:@""];
        
        NSString * labelTxt=temp;
        
        [userImageView setContentMode:UIViewContentModeScaleAspectFill];
        [userImageView setFrame:CGRectMake(10, 10, 55, 55)];
        userImageView.layer.cornerRadius=27.5;
        userImageView.layer.masksToBounds=YES;
        [userImageView setBackgroundColor:AppThemeColor];
        [contentview addSubview:userImageView];
        
        
        UILabel * contentLabel = [[[UILabel alloc] init] autorelease];
        [contentLabel setTextColor:filterHeadercolor];
        [contentLabel setNumberOfLines:2];
        [contentLabel setFont:[UIFont fontWithName:appFontRegular size:16]];
        [contentview addSubview:contentLabel];
        
        CGRect textRect = [labelTxt boundingRectWithSize: CGSizeMake(delegate.windowWidth-120, MAXFLOAT) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:[UIFont fontWithName:appFontRegular size:16]} context:nil];
        
        if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"admin"] || [[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"adminpayment"] || [[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"order"]){
            textRect = [labelTxt boundingRectWithSize: CGSizeMake(delegate.windowWidth-120, MAXFLOAT) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:[UIFont fontWithName:appFontRegular size:16]} context:nil];
            
        }
        NSString * myString =labelTxt;
        NSMutableAttributedString * string = [[NSMutableAttributedString alloc] initWithString:myString];
        NSRange range = [myString rangeOfString:username];
        NSRange rangeg = [myString rangeOfString:content];
        NSRange rangeb = [myString rangeOfString:message];
        [string addAttribute:NSForegroundColorAttributeName value:msgsendbtnColor range:range];
        [string addAttribute:NSForegroundColorAttributeName value:filterHeadercolor range:rangeg];
        [string addAttribute:NSForegroundColorAttributeName value:headercolor range:rangeb];
        contentLabel.attributedText = string;
        [contentLabel sizeToFit];
        
        if(textRect.size.height>20){
            if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"admin"]||[[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"banner"] || [[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"adminpayment"] ||[[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"order"]){
                [contentLabel setNumberOfLines:0];
                
                [contentLabel setFrame:CGRectMake(75, 10, delegate.windowWidth-120, textRect.size.height)];
            }else{
                [contentLabel setFrame:CGRectMake(75, 10, delegate.windowWidth-120,40)];
            }
        }else{
            [contentLabel setFrame:CGRectMake(75, 10, delegate.windowWidth-120, 20)];
        }
        
        UILabel * dateLabel = [[[UILabel alloc] init] autorelease];
        [dateLabel setFrame:CGRectMake(75, contentLabel.frame.origin.y+5+contentLabel.frame.size.height, delegate.windowWidth-90, 20)];
        [dateLabel setTextColor:filterHeadercolor];
        [dateLabel setNumberOfLines:2];
        [dateLabel setFont:[UIFont fontWithName:appFontRegular size:15]];
        
        
        [dateLabel setText:[self Changemonth:[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"event_time"]]];
        
        
        // [dateLabel setText:[NSString stringWithFormat:@"%@",[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"event_time"]]];
        [contentview addSubview:dateLabel];
        if(textRect.size.height>20){
            if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"admin"] || [[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"adminpayment"]||[[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"banner"] || [[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"order"]){
                [contentview setFrame:CGRectMake(0,0,delegate.windowWidth,contentLabel.frame.origin.y+5+contentLabel.frame.size.height+30)];
            }
        }
        UIImageView *arrowImg = [[[UIImageView alloc] init] autorelease];
        [arrowImg setImage:[UIImage imageNamed:@"InArrowImg.png"]];
        [arrowImg setContentMode:UIViewContentModeScaleAspectFit];
        [arrowImg setFrame:CGRectMake(delegate.windowWidth-35, 25, 20, 20)];
        if (![[[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"]uppercaseString] isEqualToString:@"ADMIN"] && ![[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"adminpayment"] && ![[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"order"])
        {
            [contentview addSubview:arrowImg];
        }
        //Add
        
//      [notificationTable setUserInteractionEnabled:YES];

        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [contentLabel setTextAlignment:NSTextAlignmentRight];
            [dateLabel setTextAlignment:NSTextAlignmentRight];
            [userImageView setFrame:CGRectMake(delegate.windowWidth-65, 10, 55, 55)];
            [contentLabel setFrame:CGRectMake(50, 10, delegate.windowWidth-120, contentLabel.frame.size.height)];
            [dateLabel setFrame:CGRectMake(50, contentLabel.frame.origin.y+5+contentLabel.frame.size.height, delegate.windowWidth-120, 20)];
            [arrowImg setFrame:CGRectMake(10, 25, 20, 20)];
            [arrowImg setImage:[UIImage imageNamed:@"OutArrowImg.png"]];
            
        }
        [cell.contentView addSubview:contentview];
        [cell.contentView setBackgroundColor:[UIColor clearColor]];
        [cell setBackgroundColor:[UIColor clearColor]];
        
    } @catch (NSException *exception) {
        NSLog(@"exception Notification:%@",exception);
    } @finally {
        
    }
    cell.hidden = NO;
    return cell;
    
}

#pragma mark TableViewDelegate
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    [notificationTable setUserInteractionEnabled:NO];
    NSLog(@"type %@",[notificationArray objectAtIndex:indexPath.row]);
//    if(activeSelect){
        activeSelect=NO;
    if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"admin"])
    {
        [notificationTable setUserInteractionEnabled:YES];
    }if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"banner"])
    {
        activeSelect=YES;
        NSDictionary * historyDict = [notificationArray objectAtIndex:indexPath.row];
        AdvertiseDetails * detailObj = [[AdvertiseDetails alloc] init];
        [detailObj setAdDict:historyDict];
        [self.navigationController pushViewController:detailObj animated:YES];
    }

    else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"adminpayment"])
    {
            activeSelect=YES;
    }
    else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"add"] || [[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"expire"])
    {
        [self productDetaiPageNavigation:[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"item_id"]];
    }

    else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"like"] || [[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"chat"])
    {
//        [self RedirectToMessagepage:(int)indexPath.row];
        [self showchatPopup:TRUE index:indexPath.row];
    }
    else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"monthlyfreecount"])
    {
        //solaichk
        [self userDetailPageNavigation:[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"user_id"]];
//        [notificationTable setUserInteractionEnabled:YES];
    }
    else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"follow"])
    {
        [self userDetailPageNavigation:[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"user_id"]];
    }
    else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"myoffer"])
    {
//        [self RedirectToMessagepage:(int)indexPath.row];
        [self showchatPopup:TRUE index:indexPath.row];
    }

            
    else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"block"]){


     [self productDetaiPageNavigation:[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"item_id"]];


}
    
    else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"promotion"])
    {
        [self productDetaiPageNavigation:[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"item_id"]];
    }
    else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"promotion"])
    {
        [self productDetaiPageNavigation:[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"item_id"]];
    }
    else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"exchange"])
    {
        if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"redirect_key"] isEqualToString:@"request"]){
            [self exchangePageRedirection:0];
        }
        else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"redirect_key"] isEqualToString:@"accept"]){
            [self exchangePageRedirection:1];
        }
        else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"redirect_key"] isEqualToString:@"cancel"] || [[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"redirect_key"] isEqualToString:@"decline"]){
            [self exchangePageRedirection:3];
        }
        else{
            [self exchangePageRedirection:0];
        }
    }
    else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"comment"])
    {
        [self productDetaiPageNavigation:[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"item_id"]];
    }else if([[[notificationArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqualToString:@"order"]){
        OrderScrollPage * OrderScrollPageObj = [[OrderScrollPage alloc]init];
        [self.navigationController pushViewController:OrderScrollPageObj animated:YES];
        [OrderScrollPageObj release];
    }
//    }
}
-(void) showchatPopup:(BOOL*)approveflag index:(int)index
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
    [close_Btn setTag:index];
    [close_Btn addTarget:self action:@selector(closechatPopup:) forControlEvents:UIControlEventTouchUpInside];
    [callView addSubview:close_Btn];
}

-(void)closechatPopup:(UIButton *)sender{
    [self.popup hideAnimated:TRUE];
    [self RedirectToMessagepage:(int)sender.tag];
}

-(void)RedirectToMessagepage : (int) index{
    //  [self messagePageRedirection];
      
      NSDictionary *notificationDict = [[NSDictionary alloc]init];
      
      notificationDict = [notificationArray objectAtIndex:index ];
      NSLog(@"notifi dict=> %@",notificationDict);
      
     // [delegate notificationRedirectionPagesNotifi:notificationDict :@""];
      
      NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
      NSString *urlString = [NSString stringWithFormat:@"%@getchatid",restSiteURL];
      NSURL *url = [NSURL URLWithString:urlString];
  //    NSString *userUpdate =[NSString stringWithFormat:@"%@&sender_id=%@&receiver_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"seller_id"]];
      
          NSString *userUpdate =[NSString stringWithFormat:@"%@&sender_id=%@&receiver_id=%@&product_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[notificationDict objectForKey:@"user_id"],[notificationDict objectForKey:@"item_id"]];

      
      
      
      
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
                      chatIDValue = [responseDictionary objectForKey:@"chat_id"];
                      
                      NSMutableArray * messagePageArray = [NSMutableArray new];
                  
                      NSMutableDictionary * temp = [NSMutableDictionary new];
                  
                      [temp setObject:[notificationDict objectForKey:@"user_name"] forKey:@"full_name"];
                      [temp setObject:[notificationDict objectForKey:@"user_name"] forKey:@"user_name"];
                      [temp setObject:[notificationDict objectForKey:@"message"] forKey:@"message"];
                      [temp setObject:[notificationDict objectForKey:@"user_image"] forKey:@"user_image"];
                      [temp setObject:[notificationDict objectForKey:@"user_id"] forKey:@"user_id"];
                  
                      [temp setObject:@"normal" forKey:@"type"];
                      [temp setObject:chatIDValue forKey:@"message_id"];

                  
                  [messagePageArray addObject:temp];
                      NSLog(@"MessagePageArray==> %@",messagePageArray);
                  
                      [delegate.receiverdataArray replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%@",[[messagePageArray objectAtIndex:0]objectForKey:@"user_id"]]];
                      [delegate.receiverdataArray replaceObjectAtIndex:1 withObject:[NSString stringWithFormat:@"%@",[[messagePageArray objectAtIndex:0]objectForKey:@"user_name"]]];
                      [delegate.receiverdataArray replaceObjectAtIndex:2 withObject:[NSString stringWithFormat:@"%@",[[messagePageArray objectAtIndex:0]objectForKey:@"user_image"]]];
                      [delegate.receiverdataArray replaceObjectAtIndex:3 withObject:[NSString stringWithFormat:@"item"]];
                      [delegate.receiverdataArray replaceObjectAtIndex:7 withObject:[NSString stringWithFormat:@"%@",[[messagePageArray objectAtIndex:0]objectForKey:@"full_name"]]];
                      [delegate.receiverdataArray replaceObjectAtIndex:8 withObject:[NSString stringWithFormat:@"%@",chatIDValue]];
                      [delegate.receiverdataArray replaceObjectAtIndex:9 withObject:[NSString stringWithFormat:@"%@",[[notificationArray objectAtIndex:index] objectForKey:@"product_blocked"]]];
                      [delegate.receiverdataArray replaceObjectAtIndex:4 withObject:[NSString stringWithFormat:@"%@",[notificationDict objectForKey:@"item_id"]]];
                      [delegate.receiverdataArray replaceObjectAtIndex:2 withObject:[NSString stringWithFormat:@"%@",[notificationDict objectForKey:@"item_image"]]];

//                      [delegate.receiverdataArray replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%@",[notificationDict objectForKey:@"item_image"]]];
                      [delegate.receiverdataArray replaceObjectAtIndex:6 withObject:[NSString stringWithFormat:@"%@",[notificationDict objectForKey:@"item_title"]]];
                      

                      
                  
                  //    [tabViewControllerObj.tabBarController selectTab:3];
                  //    tabID = 3;
                      delegate.backact = YES;
                      AHKNavigationController * vc = [delegate.tabViewControllerObj.tabBarController.viewControllers objectAtIndex:delegate.tabID];
                      MessageDetailPage * NotificationPageObj = [[MessageDetailPage alloc]initWithNibName:@"MessageDetailPage" bundle:nil];
                      [NotificationPageObj getChatId:messagePageArray index:0 pageFrom:@"message"];
                      [vc pushViewController:NotificationPageObj animated:YES];
                      [NotificationPageObj release];


                                      });
                  
              }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
//                  [HSUtility adminDisable];
                  if ([responseDictionary objectForKey:@"deleted_user"] != nil) {
                      deleted_user = [responseDictionary objectForKey:@"deleted_user"];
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
#pragma mark - send Request Proxy

#pragma mark load notification data
-(void) loadnotification{
    [notificationArray removeAllObjects];
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }else{
        
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@notification",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate =[NSString stringWithFormat:@"%@&userId=%@&offset=0&limit=20",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]];
        
        //create the Method "GET" or "POST"
        [urlRequest setHTTPMethod:@"POST"];
        [urlRequest setURL:url];
        //Convert the String to Data
        NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
        NSLog(@"User Update %@",userUpdate);
        //Apply the data to the body
        [urlRequest setHTTPBody:data1];
        
        NSURLSession *session = [NSURLSession sharedSession];
        NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
            if(data!=nil){
                NSError *parseError = nil;
                NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                NSLog(@"responseDictionary:%@",responseDictionary);
                if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                {
                    dispatch_async(dispatch_get_main_queue(), ^{
                        [self updateNotificationCount];

                        NSMutableDictionary *temp = [[NSMutableDictionary alloc]init];
                        [temp addEntriesFromDictionary:responseDictionary];
                        NSMutableDictionary * defaultDict = [[NSMutableDictionary alloc]init];
                        [defaultDict addEntriesFromDictionary:[delegate.defensiveClassObj notificationPageData:temp]];
                        [notificationArray removeAllObjects];
                        [notificationArray addObjectsFromArray:[[defaultDict objectForKey:@"result"] objectForKey:@"notification"]];
                        NSLog(@"Notification %@",notificationArray);
                        [notificationTable reloadData];
                        if([notificationArray count]%20 == 0 && [notificationArray count]>=20)
                        {
                            [notificationTable addInfiniteScrollWithHandler:^(UICollectionView *collectionView) {
                                [self bottomrefreshTable:^{
                                }];
                            }];
                        }
                        activeSelect=YES;
                        [refreshControl endRefreshing];
                        [notificationTable finishInfiniteScroll];
                        [self checkIfhavsData];
                        [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                    });
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                }
                else
                {
                    dispatch_async(dispatch_get_main_queue(), ^{
                    [refreshControl endRefreshing];
                    [notificationTable finishInfiniteScroll];
                    [self checkIfhavsData];
                        [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];

                    });
                }
            }
        }];
        [dataTask resume];
    }
}
#pragma mark  pulltoRefresh and loadmore ParsingFunction

- (void)refreshTable
{
    [notificationArray removeAllObjects];
    [notificationTable reloadData];
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }else{
            NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
            NSString *urlString = [NSString stringWithFormat:@"%@notification",restSiteURL];
            NSURL *url = [NSURL URLWithString:urlString];
            NSString *userUpdate =[NSString stringWithFormat:@"%@&userId=%@&offset=0&limit=20",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]];
            
            //create the Method "GET" or "POST"
            [urlRequest setHTTPMethod:@"POST"];
            [urlRequest setURL:url];
            //Convert the String to Data
            NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
        NSLog(@"User Update %@",userUpdate);
            //Apply the data to the body
            [urlRequest setHTTPBody:data1];
            
            NSURLSession *session = [NSURLSession sharedSession];
            NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
                if(data!=nil){
                    NSError *parseError = nil;
                    NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                    NSLog(@"Response Dictionary: %@",responseDictionary);
                    if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                    {
                        dispatch_async(dispatch_get_main_queue(), ^{
                            [self updateNotificationCount];
                            [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                            NSMutableDictionary *temp = [[NSMutableDictionary alloc]init];
                            [temp addEntriesFromDictionary:responseDictionary];
                            NSMutableDictionary * defaultDict = [[NSMutableDictionary alloc]init];
                            [defaultDict addEntriesFromDictionary:[delegate.defensiveClassObj notificationPageData:temp]];
                            [notificationArray addObjectsFromArray:[[defaultDict objectForKey:@"result"] objectForKey:@"notification"]];
                            [notificationTable reloadData];
                            if([notificationArray count]%20 == 0 && [notificationArray count]>=20)
                            {
                                [notificationTable addInfiniteScrollWithHandler:^(UICollectionView *collectionView) {
                                    [self bottomrefreshTable:^{
                                    }];
                                }];
                            }
                            [refreshControl endRefreshing];
                            [notificationTable finishInfiniteScroll];
                            [self checkIfhavsData];
                        });
                        
                    }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                        [HSUtility adminDisable];
                    }else{
                        dispatch_async(dispatch_get_main_queue(), ^{
                        [refreshControl endRefreshing];
                        [notificationTable finishInfiniteScroll];
                        [self checkIfhavsData];
                        });
                    }
                }
            }];
            [dataTask resume];
    }
}



-(void)updateNotificationCount{
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@getcountdetails",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]];
    
    NSLog(@"COUNT PARAMS %@",userUpdate);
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
            NSLog(@"COUNT PARAMS  responseDictionary %@", responseDictionary);
            [delegate.tabViewControllerObj.tabBarController clearCountsLbl];
            [delegate.countDetailDict removeAllObjects];
            [delegate.countDetailDict addEntriesFromDictionary:responseDictionary];
        }
    }];
    [dataTask resume];
}

- (void)bottomrefreshTable:(void(^)(void))completion
{
    if([notificationArray count]%20 == 0 && [notificationArray count]>=20)
    {
        if ([delegate connectedToNetwork] == NO)
        {
            [delegate networkError];
        }else{
            NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
            NSString *urlString = [NSString stringWithFormat:@"%@notification",restSiteURL];
            NSURL *url = [NSURL URLWithString:urlString];
            NSString *userUpdate =[NSString stringWithFormat:@"%@&userId=%@&offset=%d&limit=20",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],(int)[notificationArray count]];
            
            //create the Method "GET" or "POST"
            [urlRequest setHTTPMethod:@"POST"];
            [urlRequest setURL:url];
            //Convert the String to Data
            NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
            NSLog(@"User Update %@",userUpdate);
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
                            NSMutableDictionary *temp = [[NSMutableDictionary alloc]init];
                            [temp addEntriesFromDictionary:responseDictionary];
                            NSMutableDictionary * defaultDict = [[NSMutableDictionary alloc]init];
                            [defaultDict addEntriesFromDictionary:[delegate.defensiveClassObj notificationPageData:temp]];
                            [notificationArray addObjectsFromArray:[[defaultDict objectForKey:@"result"] objectForKey:@"notification"]];
                            [notificationTable reloadData];
                            NSLog(@"The bottom refresh Dictionary: %@",responseDictionary);
                            if([notificationArray count]%20 == 0 && [notificationArray count]>=20)
                            {
                                [notificationTable addInfiniteScrollWithHandler:^(UICollectionView *collectionView) {
                                    [self bottomrefreshTable:^{
                                    }];
                                }];
                            }
                            [refreshControl endRefreshing];
                            [notificationTable finishInfiniteScroll];
                            [self checkIfhavsData];
                        });
                        
                    }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                        [HSUtility adminDisable];
                    }
                    else
                    {
                        dispatch_async(dispatch_get_main_queue(), ^{
                            [refreshControl endRefreshing];
                            [notificationTable finishInfiniteScroll];
                            [self checkIfhavsData];
                        });
                    }
                }
            }];
            [dataTask resume];
        }
    }
    if(completion) {
        completion();
    }
    
}
#pragma mark load particular product data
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
//                        [HSUtility adminDisable];
                        if ([responseDictionary objectForKey:@"deleted_user"] != nil) {
                                            deleted_user = [responseDictionary objectForKey:@"deleted_user"];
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

#pragma mark - Redirection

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
    ItemDetailPage * itemDetailPageObj = [[ItemDetailPage alloc]initWithNibName:@"ItemDetailPage" bundle:nil];
    [itemDetailPageObj detailPageArray:itemDetailArray selectedIndex:tag];
    [self.navigationController pushViewController:itemDetailPageObj animated:YES];
    [itemDetailPageObj release];
}

#pragma mark  Redirect to Profile
-(void)userDetailPageNavigation:(NSString*)itemId
{
    NSLog(@"exception notify123:%@",itemId);
    if([itemId intValue]==0){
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
   
        activeSelect=YES;

    }else{
        
        ProfileDetailPage * newprofilePageObj = [[ProfileDetailPage alloc]init];
        [newprofilePageObj loadingUserDetails:itemId];
    [self.navigationController pushViewController:newprofilePageObj animated:NO];
    }
}
-(void)messagePageRedirection
{
    [delegate.tabViewControllerObj.tabBarController selectTab:3];
}
-(void)exchangePageRedirection:(int)idx
{
    //ExchangePage
    ExchangePage * exchangePageObj = [[ExchangePage alloc]init];
    exchangePageObj.view_from = @"notification";
    delegate.exchangeTypeIndex = idx;
    [self.navigationController pushViewController:exchangePageObj animated:YES];
    [exchangePageObj release];

}
//Add

-(void)itemPageRedirection :  (int) index
{
    //ItemDetailPage
    
    NSDictionary *notificationDict = [[NSDictionary alloc]init];
    
    notificationDict = [notificationArray objectAtIndex:index ];
    NSLog(@"notifi dict=> %@",notificationDict);
    
   // [delegate notificationRedirectionPagesNotifi:notificationDict :@""];
    
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@getchatid",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    
        NSString *userUpdate =[NSString stringWithFormat:@"%@&sender_id=%@&receiver_id=%@&product_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[notificationDict objectForKey:@"user_id"],[notificationDict objectForKey:@"item_id"]];

    
    
    
    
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
                    
                    ItemDetailPage * itemPageObj = [[ItemDetailPage alloc]init];
                    [self.navigationController pushViewController:itemPageObj animated:YES];
                    [itemPageObj release];


                                    });
                
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
//                [HSUtility adminDisable];
                if ([responseDictionary objectForKey:@"deleted_user"] != nil) {
                    deleted_user = [responseDictionary objectForKey:@"deleted_user"];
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

-(void)usergesterAction:(UITapGestureRecognizer *) sender
{
    [self userDetailPageNavigation:[NSString stringWithFormat:@"%ld",(long)(UIGestureRecognizer*)[sender.view tag]]];
    
}
-(void)admingesterAction:(UITapGestureRecognizer *) sender
{
//    [self userDetailPageNavigation:[NSString stringWithFormat:@"%ld",(long)(UIGestureRecognizer*)[sender.view tag]]];
    
}
-(void)itemgesterAction:(UITapGestureRecognizer *) sender
{
    [self productDetaiPageNavigation:[NSString stringWithFormat:@"%ld",(long)(UIGestureRecognizer*)[sender.view tag]]];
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

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
}

@end
