//
//  ReportPage.m
//  HSJoysale
//
//  Created by HTS-MAC2018 on 06/11/20.
//  Copyright © 2020 Hitasoft. All rights reserved.
//

#import "ReportPage.h"

@interface ReportPage ()

@end

@implementation ReportPage
//@synthesize deselect;

- (void)viewDidLoad {
//    if(delegate.addSenseFlag){
//        [self loadAdMobIntersBanner];
//    }
//    [self loadAdMobIntersBanner];
    //Initalization
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }
    
    //Appearance
    if (isAboveiOSVersion7)
    {
        self.edgesForExtendedLayout = UIRectEdgeNone;
    }
   
    //Properties
    [[NSUserDefaults standardUserDefaults]setObject:@"" forKey:@"reportContent"];
    [[NSUserDefaults standardUserDefaults]setObject:@"" forKey:@"reportReason"];

    [MainView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight)];
//    [listTableview setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-120)];
    [MainView setBackgroundColor:BackGroundColor];
    [listTableview setFrame:CGRectMake(0,0,delegate.windowWidth,350)];
    [listTableview setSeparatorStyle:UITableViewCellSeparatorStyleNone];
    [listTableview setBackgroundColor:BackGroundColor];
    listTableview.delegate = self;
    listTableview.dataSource = self;
    [MainView addSubview:listTableview];
    deselect = @"YES";
    
    [otherCommentview setFrame:CGRectMake(10,listTableview.frame.size.height+listTableview.frame.origin.y,300,120)];
    [MainView addSubview:otherCommentview];
    
    othercommentlabel = [[[UILabel alloc]init]autorelease];
//       [othercommentlabel setFrame:CGRectMake(10,10,delegate.windowWidth-40,30)];
    [othercommentlabel setText:[delegate.languageDict valueForKey:@"other_report"]];
    [othercommentlabel setTextColor:headercolor];
    [othercommentlabel setFont:[UIFont fontWithName:appFontRegular size:16]];
    [othercommentlabel setFrame:CGRectMake(10,listTableview.frame.size.height+listTableview.frame.origin.y,300,50)];
    [otherCommentview setBackgroundColor:BackGroundColor];
    [otherCommentview addSubview:othercommentlabel];
    [MainView addSubview:othercommentlabel];
    
    commentTxtView = [[[UITextView alloc]init]autorelease];
    [commentTxtView setFrame:CGRectMake(10,othercommentlabel.frame.size.height+othercommentlabel.frame.origin.y+5,delegate.windowWidth-20,100)];
    [commentTxtView setBackgroundColor:whitecolor];
    [commentTxtView setFont:[UIFont fontWithName:appFontRegular size:16]];
    commentTxtView.editable = YES;
    [commentTxtView.layer setCornerRadius:5];
    commentTxtView.clipsToBounds = true;
    commentTxtView.tag = 123;
    commentTxtView.delegate = self;
    commentTxtView.dataDetectorTypes = UIDataDetectorTypeAll;
    [commentTxtView setText:[delegate.languageDict objectForKey:@"addcomment"]];
    [commentTxtView setTextColor:[UIColor lightGrayColor]];
//    [commentTxtView setTextAlignment:NSTextAlignmentLeft];
//    [commentTxtView setAttributedText:attributedString];
    [MainView addSubview:commentTxtView];
    
    
    //hidden otherscomment
    [commentTxtView setHidden:YES];
    [othercommentlabel setHidden:YES];
    
    
    //Functionality
    listArray = [[NSMutableArray alloc]initWithCapacity:0];
    
    //Function call
    [self barButtonFunction];
    [self configBottomButtons];
    [self viewAppearance];
    [self allocData];
    [listTableview reloadData];
    
   
    
    [super viewDidLoad];
}


#pragma mark - textview delegate
- (BOOL)textViewShouldBeginEditing:(UITextView *)textView{
 
    
    if (textView.tag==123){
        
         deselect = @"YES";
        [listTableview reloadData];
        if([textView.text isEqualToString:[delegate.languageDict objectForKey:@"addcomment"]]){
        //                [textView setFont:desFont];
                        textView.text = @"";
            //            [self setHTML:@""];
                        [textView setTextColor:headercolor];
                    }
    }
    
return YES;
}

- (BOOL)textView:(UITextView *)textView shouldChangeTextInRange:(NSRange)range replacementText:(NSString *)text{
    
    if(textView.text.length <=120 || text.length==0)
    {
        return YES;
    }
    else{
        return NO;
    }
   }

- (void)textViewDidEndEditing:(UITextView *)textView{
    [subcategoryLbl setTextColor:JoysaleColor];
    [checkiconimg setImage:[UIImage imageNamed:@"checkicon.png"]];
    deselect = @"YES";
    if (textView.tag==123) {
        if (textView.text.length == 0) {
           // deselect = @"NO";
            textView.text = [delegate.languageDict objectForKey:@"addcomment"];
            [[NSUserDefaults standardUserDefaults]setObject:textView.text forKey:@"reportReason"];
            [[NSUserDefaults standardUserDefaults] objectForKey:@"reportReason"];
            textView.textColor = [UIColor lightGrayColor];
        }
        else{
         //   deselect = @"YES";
            [[NSUserDefaults standardUserDefaults]setObject:textView.text forKey:@"reportContent"];
        }
    }
   // [listTableview reloadData];
  //  deselect = @"YES";
}

-(void) allocData{
    
    [listArray removeAllObjects];
    [listArray addObject:@"Fraud"];
    [listArray addObject:@"Asking for money in advance"];
    [listArray addObject:@"Asking ATM Pin or Scan QR Code"];
    [listArray addObject:@"Spam"];
    [listArray addObject:@"Product already sold"];
    [listArray addObject:@"Adult content"];
    [listArray addObject:@"Others"];
    [listTableview reloadData];
    
}


#pragma mark  appearance

- (void) viewAppearance
{
    
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
//    self.tabBarController.tabBar.layer.zPosition = -1;
}
#pragma mark - for backNavigation
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldBeRequiredToFailByGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer
{
    return YES;
}
#pragma mark - barButtonFunctions
-(void) barButtonFunction
{
    UIView * leftNaviNaviButtonView = [[UIView alloc] initWithFrame:CGRectMake(0, 0,delegate.windowWidth, 44)];
    [leftNaviNaviButtonView setBackgroundColor:AppThemeColor];
    UIBarButtonItem * negativeSpacer = [[[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFixedSpace target:nil action:nil]autorelease];
    self.navigationController.view.backgroundColor = AppThemeColor;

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
    [titleLabel setText:[delegate.languageDict objectForKey:@"report_ad"]];
    [titleLabel setTextColor:whitecolor];
    [titleLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
    [titleLabel setFrame:CGRectMake(50+[HSUtility adjustablePadding],7,delegate.windowWidth-100,30)];
    [leftNaviNaviButtonView addSubview:titleLabel];
    [titleLabel setTextAlignment:NSTextAlignmentCenter];
    
    [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:leftNaviNaviButtonView]autorelease], nil]];
    [leftNaviNaviButtonView release];
    
}


-(void)configBottomButtons{
    bottomView = [[UIView alloc] init];
    if (is_iPhoneX) {
        bottomView.frame = CGRectMake(0, delegate.windowHeight-70, delegate.windowWidth, 70);
    }else{
        bottomView.frame = CGRectMake(0, delegate.windowHeight-60, delegate.windowWidth, 60);
    }
    bottomView.backgroundColor = whitecolor;
    
    submitBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [submitBtn setFrame:CGRectMake((delegate.windowWidth/2)+2.5, 10, (delegate.windowWidth/2)-7.5, 40)];
    [submitBtn setTitle:[delegate.languageDict objectForKey:@"send"] forState:UIControlStateNormal];
    submitBtn.layer.borderWidth = 1;
    submitBtn.layer.borderColor = AppThemeColor.CGColor;
    submitBtn.layer.cornerRadius=4;
    submitBtn.layer.masksToBounds=YES;
    [submitBtn.titleLabel setFont:ButtonFont];
    [submitBtn setUserInteractionEnabled:YES];
    [submitBtn addTarget:self action:@selector(submitBtnTapped) forControlEvents:UIControlEventTouchUpInside];

    [submitBtn setTitleColor:whitecolor forState:UIControlStateNormal];
    [submitBtn setBackgroundColor:AppThemeColor];
    [bottomView addSubview:submitBtn];
    
    cancelBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [cancelBtn setFrame:CGRectMake(5, 10, (delegate.windowWidth/2)-7.5, 40)];
    [cancelBtn setTitle:[delegate.languageDict objectForKey:@"cancel"] forState:UIControlStateNormal];
    cancelBtn.layer.borderWidth = 1;
    cancelBtn.layer.borderColor = AppThemeColor.CGColor;
    cancelBtn.layer.cornerRadius=4;
    [cancelBtn.titleLabel setFont:ButtonFont];
    [cancelBtn setBackgroundColor:whitecolor];
    [cancelBtn setTitleColor:AppThemeColor forState:UIControlStateNormal];
    cancelBtn.layer.masksToBounds=YES;
    [cancelBtn addTarget:self action:@selector(cancelBtnTapped) forControlEvents:UIControlEventTouchUpInside];

    [bottomView addSubview:cancelBtn];
    
    
    [self.navigationController.view  addSubview:bottomView];
    [self.navigationController.view  bringSubviewToFront:bottomView];
    
}

#pragma mark Back Button action

-(void)backBtnTapped
{
    [[NSUserDefaults standardUserDefaults]setObject:@"" forKey:@"reportContent"];
    [[NSUserDefaults standardUserDefaults]setObject:@"" forKey:@"reportReason"];
    [self.navigationController popViewControllerAnimated:YES];
    [bottomView setHidden:YES];
    [bottomView removeFromSuperview];
}

#pragma mark - Alert
-(void) showAlertconroll:(NSString*)message tag:(int)tag
{
    UIAlertController *controller = [UIAlertController alertControllerWithTitle: @""
                                                                        message: message
                                                                 preferredStyle: UIAlertControllerStyleAlert];
    UIAlertAction *alertAction = [UIAlertAction actionWithTitle: [delegate.languageDict objectForKey:@"ok"]
                                                          style: UIAlertActionStyleDestructive
                                                        handler: ^(UIAlertAction *action) {
                                                            
                                                        }];
    [controller addAction: alertAction];
    [self.view.window.rootViewController presentViewController: controller animated: YES completion: nil];
}

-(void) submitBtnTapped
{
    if ([[[NSUserDefaults standardUserDefaults]objectForKey:@"reportContent"] isEqual: @""] ){
        [self showAlertconroll:@"Please choose one option" tag:0];
    }
    if ([[[NSUserDefaults standardUserDefaults]objectForKey:@"reportContent"] isEqual: @"Others"] && [commentTxtView.text isEqualToString:@"Post comment"] ){
        [self showAlertconroll:@"Please post your comment" tag:0];
    }
    else{
        BOOL inside = NO;
        int item_id = 0;
        BOOL sameArrayFlag = NO;
        if([pagefrom isEqualToString:@"message"]){
            if (![[[productArray objectForKey:@"report"]uppercaseString]isEqualToString:@"YES"])
            {
                inside = YES;
                item_id = [[productArray objectForKey:@"id"] intValue];
            }
            if([delegate.detailPageArray count]!=0){
                if([[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"id"] intValue]==[[productArray objectForKey:@"id"] intValue]){
                    sameArrayFlag = YES;
                }
            }
        }else{
            if (![[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"report"]uppercaseString]isEqualToString:@"YES"] )
            {
                inside = YES;
                item_id = [[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"id"] intValue];
            }
        }
        if (inside)
        {
            NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
            NSString *urlString = [NSString stringWithFormat:@"%@reportitem",restSiteURL];
            NSURL *url = [NSURL URLWithString:urlString];
            NSString *userUpdate;
            userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&item_id=%d&report_content=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],item_id,[[NSUserDefaults standardUserDefaults]objectForKey:@"reportContent"]];
            NSLog(@"Reportitem Userupdate=%@",userUpdate);
            [urlRequest setHTTPMethod:@"POST"];
            [urlRequest setURL:url];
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
                            
                            if ([[responseDictionary objectForKey:@"message"]isEqualToString:@"Reported Successfully"]) {
                                if(![pagefrom isEqualToString:@"message"] || sameArrayFlag){
                                [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]setObject:@"yes" forKey:@"report"];
                                }
                                [self showAlertconroll:[delegate.languageDict objectForKey:@"reported_successfully"] tag:0];
                            }
                            else
                            {
                                if(![pagefrom isEqualToString:@"message"] || sameArrayFlag){
                                [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]setObject:@"no" forKey:@"report"];
                                }
                            }
                            [bottomView setHidden:YES];
                            [self.navigationController popViewControllerAnimated:YES];
                        });
                    }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
//                        [HSUtility adminDisable];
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
}
-(void) cancelBtnTapped{
    [self.navigationController popViewControllerAnimated:YES];
    [bottomView setHidden:YES];
    [bottomView removeFromSuperview];
}
#pragma mark - TableViewDataSource
-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{

    return 1;
}


-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    return 50;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return [listArray count];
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
    cell.accessoryType = UITableViewCellAccessoryNone;
    [cell setSelectionStyle:UITableViewCellSelectionStyleNone];
    
    UIView * contentview = [[[UIView alloc]init]autorelease];
    [contentview setBackgroundColor:whitecolor];
    
    
    
    cell.accessoryType = UITableViewCellAccessoryNone;
    
    UILabel * subcategoryLbl = [[[UILabel alloc]init]autorelease];
    [subcategoryLbl setFrame:CGRectMake(10,0,delegate.windowWidth-40,50)];
    [subcategoryLbl setText:[listArray objectAtIndex:indexPath.row]];
    [subcategoryLbl setTextColor:headercolor];
    [subcategoryLbl setFont:[UIFont fontWithName:appFontRegular size:14]];
   // [subcategoryLbl setBackgroundColor:redcolor];
    [contentview addSubview:subcategoryLbl];
    
   
        UIView * Separator = [[[UIView alloc]init]autorelease];
        [Separator setFrame:CGRectMake(10,subcategoryLbl.frame.size.height+subcategoryLbl.frame.origin.y+3,delegate.windowWidth,1)];
        [Separator setBackgroundColor:lineviewColor];
        [contentview addSubview:Separator];
  
    [contentview setFrame:CGRectMake(0,0,delegate.windowWidth-0,61)];
    
    if ([deselect  isEqual: @"YES"]) {
        UIImageView *checkiconimg = [[[UIImageView alloc] init] autorelease];
            [checkiconimg setFrame:CGRectMake(delegate.windowWidth-40, 15, 20, 20)];
        if([listArray objectAtIndex:indexPath.row] == [[NSUserDefaults standardUserDefaults]objectForKey:@"reportContent"]){
            [subcategoryLbl setTextColor:JoysaleColor];
                    [checkiconimg setImage:[UIImage imageNamed:@"checkicon.png"]];
                    [contentview addSubview:checkiconimg];
        }
        else{
            
        }
    }
    else{
        [subcategoryLbl setTextColor:BlackTextColor];
        checkiconimg.image = nil;
    }
    
    
    
//    if([delegate.languageSelected isEqualToString:@"Arabic"]){
//        [subcategoryLbl setTextAlignment:NSTextAlignmentRight];
//        [checkiconimg setFrame:CGRectMake(10, 10, 30, 30)];
//    }
    [cell.contentView addSubview:contentview];
    [cell.contentView setBackgroundColor:[UIColor clearColor]];
    [cell setBackgroundColor:[UIColor clearColor]];
    
    return cell;
}


#pragma mark TableViewDelegate
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    selectedcheck = (int)[listArray count];
    selectedcheck = indexPath.row;
    UILabel * subcategoryLbl = [[[UILabel alloc]init]autorelease];
    UIView * contentview = [[[UIView alloc]init]autorelease];
    UIImageView *checkiconimg = [[[UIImageView alloc] init] autorelease];
        [checkiconimg setFrame:CGRectMake(delegate.windowWidth-40, 15, 20, 20)];
     for(int i=0;i<[listArray count];i++){
         if(selectedcheck == indexPath.row){
             
             
            
             
             content = [listArray objectAtIndex:indexPath.row];
             
             if([content isEqualToString:@"Others"])
             {
                 [subcategoryLbl setTextColor:JoysaleColor];
                 [checkiconimg setImage:[UIImage imageNamed:@"checkicon.png"]];
                 [commentTxtView setHidden:NO];
                 [othercommentlabel setHidden:NO];
               //  [otherCommentview setHidden:NO];
                
             }
             else{
                 [commentTxtView setHidden:YES];
                 [othercommentlabel setHidden:YES];
               
             }
             
             [[NSUserDefaults standardUserDefaults]setObject:content forKey:@"reportContent"];
             
           //  [[NSUserDefaults standardUserDefaults]setObject:commentTxtView forKey:@"reportReason"];
             [contentview addSubview:checkiconimg];
             
         }
     }
    
//    selectedcheck = [indexPath.row ];
    [listTableview reloadData];
}

#pragma  mark - Dealloc and memory Warning

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
}


- (void)dealloc {
    [MainView release];
    [listTableview release];
    [listArray release];
    [super dealloc];
}


#pragma check User interest
-(void)checkListAvailability{
    if ([listArray count]==0) {
        [listTableview setHidden:YES];
    }else{
        [listTableview setHidden:NO];
        [listTableview reloadData];
    }
}
-(void)pageFromMethod :(NSString*) page_from  itemArray:(NSMutableArray*)itemArray{
    pagefrom = page_from;
    productArray = [itemArray mutableCopy];
}


@end

