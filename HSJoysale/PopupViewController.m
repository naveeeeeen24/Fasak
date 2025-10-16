//
//  PopupViewController.m
//  HSJoysale
//
//  Created by HTS-MAC2018 on 28/02/20.
//  Copyright © 2020 Hitasoft. All rights reserved.
//

#import "PopupViewController.h"

@interface PopupViewController ()

@end

@implementation PopupViewController

- (void)viewDidLoad {
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];

    [super viewDidLoad];
    [self.view setBackgroundColor:[UIColor colorWithRed:0/255.0f green:0/255.0f blue:0/255.0f alpha:0.7f]];
    [self.navigationController setNavigationBarHidden:YES];
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [self showchatPopup:YES];
    // Do any additional setup after loading the view from its nib.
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

        UITextView * couriernamelbl = [[[UITextView alloc] init] autorelease];
        [couriernamelbl setFont:[UIFont fontWithName:appFontRegular size:20]];
        [couriernamelbl setTextColor:headercolor];
        NSString *htmlString = [NSString stringWithFormat:@"%@",[[delegate.privacyDetailsDict objectForKey:@"privacy_content"]objectForKey:@"content"]];
            NSAttributedString *attributedString = [[NSAttributedString alloc]
                      initWithData: [htmlString dataUsingEncoding:NSUnicodeStringEncoding]
                           options: @{ NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType }
                documentAttributes: nil
                             error: nil
            ];
        [couriernamelbl setAttributedText:attributedString];
    //    [couriernamelbl setText:[NSString stringWithFormat:@"%@",[[delegate.privacyDetailsDict objectForKey:@"privacy_content"]objectForKey:@"content"]]];
        
        [couriernamelbl setEditable:NO];
    //    [couriernamelbl setTag:101];
        [couriernamelbl setFrame:CGRectMake(15, 60, callView.frame.size.width-30 , 210)];
        [couriernamelbl setDelegate:self];
        [callView addSubview:couriernamelbl];
        
        
        UIButton *close_Btn = [[UIButton alloc]init];
        [close_Btn setFrame:CGRectMake(0, 440, callView.frame.size.width, 40)];
        [close_Btn setBackgroundColor:redcolor];
//        close_Btn.layer.cornerRadius = 3.0f;
        close_Btn.clipsToBounds = true;
        [close_Btn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:16]];
        [close_Btn setTitleColor:whitecolor forState:UIControlStateNormal];
        [close_Btn setTitle:@"Ok continue to chat or call" forState:UIControlStateNormal];
//    [close_Btn setImage:[UIImage imageNamed:@"close-gray.png"] forState:UIControlStateNormal];
    [close_Btn addTarget:self action:@selector(closechatPopup) forControlEvents:UIControlEventTouchUpInside];
    [callView addSubview:close_Btn];
    
    
}

-(void)closechatPopup{
    [self showchatPopup:NO];
    [self dismissViewControllerAnimated:YES completion:nil];
//    NSLog(@"PopupViewcontrollerWillDismissScreen");
    
//   [[self navigationController] popViewControllerAnimated:NO];
//    [self.tabBarController.tabBar setHidden:NO];
//    [delegate.tabViewControllerObj.tabBarController showNewTabBar];
//    [self.navigationController setNavigationBarHidden:NO];
//    [messageTableView reloadData];
//    [self.navigationController setNavigationBarHidden:NO];
}

/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

@end
