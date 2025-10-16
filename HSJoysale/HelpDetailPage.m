//
//  HelpDetailPage.m
//  HSJoysale
//
//  Created by HiatsoftMac1 on 29/07/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//

#import "HelpDetailPage.h"
#import "NSString+HTML.h"
#import "SignInFrontPage.h"
#import "welcomeScreen.h"

@interface HelpDetailPage ()

@end

@implementation HelpDetailPage

#pragma  mark - View load

- (void)viewDidLoad {
    
    //class Initialization
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];

    //Apperance
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    self.navigationController.navigationBar.barTintColor = AppThemeColor;

    if (is_iPhoneX){
        [mainView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-100)];

    }else{
        [mainView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-60)];
    }
    [self.view addSubview:mainView];

    detailWebView = [[[WKWebView alloc] init] autorelease];
    detailWebView.navigationDelegate = self;
    detailWebView.backgroundColor = whitecolor;
    [detailWebView setFrame:CGRectMake(0, 0, delegate.windowWidth,mainView.frame.size.height)];
    if ([self.viewType isEqualToString:@"insight"]) {
        NSString * htmlStr = [NSString stringWithFormat:@"<div style=\"font-family: %@;text-align:justify;width:%f;word-wrap:break-word; font-size: %i\">%@</div>",
                              appFontRegular,delegate.windowWidth-30,
                              40,
                              self.tipsContent];
        
        [detailWebView loadHTMLString:htmlStr baseURL:nil];
    }else{
         NSString *size = @"<header><meta name='viewport' content='width=device-width, initial-scale=1.0, maximum-scale=1.0, minimum-scale=1.0, user-scalable=no'></header>";
        NSString *htmlString;
        if([self.view_from isEqualToString:@"signInpage"]){
            htmlString = [NSString stringWithFormat:@"%@",[helpContent objectAtIndex:0]];
        }else if([self.view_from isEqualToString:@"welcomeScreen"]){
            htmlString = [NSString stringWithFormat:@"%@",[helpContent objectAtIndex:0]];
        }
        else{
            htmlString = [[helpContent objectAtIndex:0] objectForKey:@"page_content"];
        }
//        NSString * htmlStr = [NSString stringWithFormat:@"<div style=\"font-family: %@;text-align:justify;width:%f;word-wrap:break-word; font-size: %i\">%@</div>",
//                              appFontRegular,delegate.windowWidth-30,
//                              16,
//                              [[helpContent objectAtIndex:0] objectForKey:@"page_content"]];
        [detailWebView loadHTMLString:[size stringByAppendingString:htmlString] baseURL:nil];
    }
    [detailWebView.scrollView setBounces:NO];
    [detailWebView.scrollView setBouncesZoom:NO];
    
    //Properties
    
    //Function Call
    [mainView addSubview:detailWebView];

    [self barButtonFunction];
    [super viewDidLoad];
}
- (void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    [self.tabBarController.tabBar setHidden:YES];
    [self.navigationController setNavigationBarHidden:NO];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
}
#pragma mark - for backNavigation
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldBeRequiredToFailByGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer
{
    return YES;
}
#pragma barButtonFunctions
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
    [backBtn setImage:[UIImage imageNamed:@"back_btnitem.png"] forState:UIControlStateHighlighted];
    [backBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [backBtn addTarget:self action:@selector(backBtnTapped) forControlEvents:UIControlEventTouchUpInside];
    [leftNaviNaviButtonView addSubview:backBtn];
    
    UILabel * titleLabel = [[[UILabel alloc]init]autorelease];
    if ([self.viewType isEqualToString:@"insight"]) {
        [titleLabel setText:[delegate.languageDict valueForKey:@"tips"]];
    }else if ([self.view_from isEqualToString:@"signInpage"]) {
        [titleLabel setText:self.view_title];
    }else if ([self.view_from isEqualToString:@"welcomeScreen"]) {
        [titleLabel setText:self.view_title];
    }
    else{
        [titleLabel setText:[[helpContent objectAtIndex:0] objectForKey:@"page_name"]];
    }
    [titleLabel setTextColor:whitecolor];
    [titleLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
    [titleLabel setFrame:CGRectMake(50+[HSUtility adjustablePadding],7,delegate.windowWidth-100,30)];
    [leftNaviNaviButtonView addSubview:titleLabel];
    [titleLabel setTextAlignment:NSTextAlignmentCenter];
    
    [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:leftNaviNaviButtonView]autorelease], nil]];
    [leftNaviNaviButtonView release];
}

#pragma mark- barButtonFunctions

-(void)backBtnTapped
{
    if([self.view_from isEqualToString:@"signInpage"]){
        self.view_from = @"";
    SignInFrontPage * SignInFrontPageObj = [[SignInFrontPage alloc]initWithNibName:@"SignInFrontPage" bundle:nil];
    SignInFrontPageObj.modalPresentationStyle = UIModalPresentationFullScreen;
        [self presentViewController:SignInFrontPageObj animated:YES completion:nil];
    }else if([self.view_from isEqualToString:@"welcomeScreen"]){
        self.view_from = @"";
    welcomeScreen * SignInFrontPageObj = [[welcomeScreen alloc]initWithNibName:@"welcomeScreen" bundle:nil];
    SignInFrontPageObj.modalPresentationStyle = UIModalPresentationFullScreen;
        [self presentViewController:SignInFrontPageObj animated:YES completion:nil];
    }
    else{
    [self.navigationController popViewControllerAnimated:YES];
    }
}


#pragma mark - LoadContent

-(void)loadcontent:(NSMutableArray *)helpcontent
{
    helpContent = [[NSMutableArray alloc] init];
    [helpContent addObject:helpcontent];
}


#pragma  mark - Dealloc and memory Warning

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
}

- (void)dealloc {
    [mainView release];
    [super dealloc];
}
@end
