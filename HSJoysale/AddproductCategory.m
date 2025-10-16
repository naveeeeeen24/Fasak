 //
//  AddproductCategory.m
//  HSJoysale
//
//  Created by HiatsoftMac1 on 04/07/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//
/*
 * Add / edit product select category (subcategory)
 */
#import "AddproductCategory.h"

@interface AddproductCategory ()

@end

@implementation AddproductCategory

- (void)viewDidLoad {
    
    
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
    [MainView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight)];
    if (is_iPhoneX) {
        [CategoryTableview setFrame:CGRectMake(0, 0, 120, delegate.windowHeight-120)];
        [subCategoryTableView setFrame:CGRectMake(120, 0, delegate.windowWidth-120, delegate.windowHeight-120)];
    }else{
        [CategoryTableview setFrame:CGRectMake(0, 0, 120, delegate.windowHeight-65)];
        [subCategoryTableView setFrame:CGRectMake(120, 0, delegate.windowWidth-120, delegate.windowHeight-65)];
    }
    product_subcatID = @"";
    [CategoryTableview setTag:100];
    [subCategoryTableView setTag:101];
    [CategoryTableview setShowsVerticalScrollIndicator:NO];

    if([delegate.languageSelected isEqualToString:@"Arabic"]){
        if (is_iPhoneX) {
            [CategoryTableview setFrame:CGRectMake(delegate.windowWidth-120, 0, 120, delegate.windowHeight-120)];
            [subCategoryTableView setFrame:CGRectMake(0, 0, delegate.windowWidth-120, delegate.windowHeight-120)];
        }else{
        [CategoryTableview setFrame:CGRectMake(delegate.windowWidth-120, 0, 120, delegate.windowHeight-65)];
        [subCategoryTableView setFrame:CGRectMake(0, 0, delegate.windowWidth-120, delegate.windowHeight-65)];
        }
    }
    //Functionality
    subcategoryArray =  [[NSMutableArray alloc]initWithCapacity:0];
    childcategoryArray = [[NSMutableArray alloc]initWithCapacity:0];
    
    subCategorySelected = false;
    childCategorySelected = false;
    
    if ([self.viewType isEqualToString:@"search"]) {
        if([[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:7]] isEqualToString:@""]){
            [delegate.HomeSearchtempArray replaceObjectAtIndex:7 withObject:[[[delegate.addcategoryFilterDict objectForKey:@"category"] objectAtIndex:0] objectForKey:@"category_id"]];
            [delegate.HomeSearchtempArray replaceObjectAtIndex:8 withObject:[[[delegate.addcategoryFilterDict objectForKey:@"category"] objectAtIndex:0] objectForKey:@"category_name"]];
            [delegate.HomeSearchtempArray replaceObjectAtIndex:10 withObject:@""];
            [delegate.HomeSearchtempArray replaceObjectAtIndex:9 withObject:@""];
            filterArray = [[NSMutableArray alloc] initWithArray:[[[delegate.addcategoryFilterDict objectForKey:@"category"] objectAtIndex:0] objectForKey:@"filters"]];
            [subcategoryArray removeAllObjects];
            [subcategoryArray addObject:[[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:0]objectForKey:@"subcategory"]];
            [self arrangeFilterArray];
        }
    }else{
    if(![[NSString stringWithFormat:@"%@",[delegate.postProductArray objectAtIndex:0]] isEqualToString:@""]){
        if(![[NSString stringWithFormat:@"%@",[delegate.postProductArray objectAtIndex:1]] isEqualToString:@""]){
            product_subcatID = [NSString stringWithFormat:@"%@",[delegate.postProductArray objectAtIndex:1]];
        }
    }else{
        [delegate.postProductArray replaceObjectAtIndex:0 withObject:[[[delegate.addcategoryFilterDict objectForKey:@"category"] objectAtIndex:0] objectForKey:@"category_id"]];
        [delegate.postProductArray replaceObjectAtIndex:1 withObject:@""];
    }
//        filterArray = [[NSMutableArray alloc] initWithArray:[[[delegate.addcategoryFilterDict objectForKey:@"category"] objectAtIndex:0] objectForKey:@"filters"]];
//        [subcategoryArray removeAllObjects];
//        [subcategoryArray addObject:[[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:0]objectForKey:@"subcategory"]];
//        [self arrangeFilterArray];
    }
    
    //Function call
    [self barButtonFunction];
    
    [subCategoryTableView reloadData];
    [CategoryTableview reloadData];
    [super viewDidLoad];
}
- (void)loadAdMobIntersBanner
{
    //    admob1 = [[NSUserDefaults standardUserDefaults] objectForKey:@"interstitial_key"];
//    NSString *admob1 = @"ca-app-pub-3940256099942544/1033173712";
//    _interstitia = [[GADInterstitial alloc] initWithAdUnitID:admob1];
//    _interstitia.delegate = self;
//    GADRequest *request = [GADRequest request];
//    [_interstitia loadRequest:request];
}
- (void)interstitialDidReceiveAd:(GADInterstitialAd *)ad
{
    [_interstitia presentFromRootViewController:self];
}
- (void)interstitialDidDismissScreen:(GADInterstitialAd *)interstitial {
    NSLog(@"interstitialWillDismissScreen");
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
    [titleLabel setText:[delegate.languageDict objectForKey:@"categories"]];
    [titleLabel setTextColor:whitecolor];
    [titleLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
    [titleLabel setFrame:CGRectMake(50+[HSUtility adjustablePadding],7,delegate.windowWidth-100,30)];
    [leftNaviNaviButtonView addSubview:titleLabel];
    [titleLabel setTextAlignment:NSTextAlignmentCenter];
    
    [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:leftNaviNaviButtonView]autorelease], nil]];
    [leftNaviNaviButtonView release];
}

#pragma mark Back button Tapped

-(void)backBtnTapped
{
    
    if ([self.viewType isEqualToString:@"search"]) {
        if ([[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:9]] isEqualToString:@""]) {
            if ([subcategoryArray count] != 0) {
                [self clearFilterInfo];
            }else{
                if (!subCategorySelected) {
                    [self clearFilterInfo];
                }
            }
        }
    }else{
    if ([[NSString stringWithFormat:@"%@",[delegate.postProductArray objectAtIndex:1]]isEqualToString:@""]) {
        NSLog(@"mspandi");
        [delegate.postProductArray replaceObjectAtIndex:0 withObject:@""];
        filterArray = [[NSMutableArray alloc] init];
        [delegate.postProductArray replaceObjectAtIndex:17 withObject:filterArray];
        [delegate.postProductArray replaceObjectAtIndex:16 withObject:filterArray];
    }
    }
    [self.navigationController popViewControllerAnimated:YES];
//    if ([self.view_froms isEqualToString:@"edit"]) {
//        if([filterArray count]!=0){
//            delegate.filterchk = @"filterchk";
//            [delegate.postProductArray replaceObjectAtIndex:16 withObject:filterArray];
//            [self.navigationController popViewControllerAnimated:YES];
//        }else{
//            [self.navigationController popViewControllerAnimated:YES];
//
//        }
//    }else{
//        [self.navigationController popViewControllerAnimated:YES];
//    }
 
    NSLog(@"mass2");
}

-(void)clearFilterInfo{
    [delegate.HomeSearchtempArray replaceObjectAtIndex:7 withObject:@""];
    [delegate.HomeSearchtempArray replaceObjectAtIndex:8 withObject:@""];
    [delegate.HomeSearchtempArray replaceObjectAtIndex:10 withObject:@""];
    filterArray = [[NSMutableArray alloc] init];
    [delegate.HomeSearchtempArray replaceObjectAtIndex:13 withObject:filterArray];
    [delegate.HomeSearchtempArray replaceObjectAtIndex:14 withObject:filterArray];
}
#pragma mark - TableViewDataSource
-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    if(tableView.tag==100){
        return 1;
    }else{
        for(int i=0;i<[[delegate.addcategoryFilterDict objectForKey:@"category"] count];i++){
            if ([self.viewType isEqualToString:@"search"]) {
                if([[NSString stringWithFormat:@"%@",[[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"category_id"]] isEqualToString:[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:7]]]){
                    [subcategoryArray removeAllObjects];
                    [subcategoryArray addObject:[[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"subcategory"]];
                    return [[subcategoryArray objectAtIndex:0] count]+1;
                    
                }
            }else{
            if([[NSString stringWithFormat:@"%@",[[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"category_id"]] isEqualToString:[NSString stringWithFormat:@"%@",[delegate.postProductArray objectAtIndex:0]]]){
                [subcategoryArray removeAllObjects];
                [subcategoryArray addObject:[[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"subcategory"]];
                return [[subcategoryArray objectAtIndex:0] count]+1;
                
            }
            }
        }
        return 0;
    }
    return 1;
}


-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    if(tableView.tag==100){
    return 110;
    }
    else if (tableView.tag==101){
        if(![self.viewType isEqualToString:@"search"]){
            if(indexPath.row==0){
            return 0;
            }
        }
        return 51;
    }
    return 51;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    if(tableView.tag==100){
        return [[delegate.addcategoryFilterDict objectForKey:@"category"] count];
    }
    else if (tableView.tag==101){
        if(section==0){
            return 0;
        }
        if([childcategoryArray count]!=0){
            BOOL returncount = NO;
            if([self.viewType isEqualToString:@"search"]){
                if([[[childcategoryArray objectAtIndex:0] objectForKey:@"sub_id"] isEqualToString:[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:9]]]){
                    returncount = YES;
                }
            }else{
                if([[[childcategoryArray objectAtIndex:0] objectForKey:@"sub_id"] isEqualToString:[NSString stringWithFormat:@"%@",product_subcatID]]){
                    returncount = YES;
                }
            }
            if(returncount){
                if([[[childcategoryArray objectAtIndex:0] objectForKey:@"child_category"] count]!=0){
                    if([[[[subcategoryArray objectAtIndex:0] objectAtIndex:section-1] objectForKey:@"sub_id"] isEqual:[[childcategoryArray objectAtIndex:0] objectForKey:@"sub_id"]]){
                    return [[[childcategoryArray objectAtIndex:0] objectForKey:@"child_category"] count]+1;
                    }
                }
            }
            }
            
        }
        return  0;
}
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
//    [self loadAdMobIntersBanner];
    static NSString *cellIdentifier = @"cellIdentifier";
    
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
    //    UITableViewCellAccessoryDisclosureIndicator
    if (cell == nil)
    {
        cell = [[[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault
                                       reuseIdentifier:cellIdentifier] autorelease];
    }
//    if ([[[[delegate.addcategoryFilterDict objectForKey:@"category"] objectAtIndex:indexPath.row] objectForKey:@"product_condition"] isEqualToString:@"enable"]) {
//        [delegate.HomeSearchtempArray replaceObjectAtIndex:16 withObject:@"true"];
//    }else{
//        [delegate.HomeSearchtempArray replaceObjectAtIndex:16 withObject:@"false"];
//    }
    [[cell.contentView subviews] makeObjectsPerformSelector:@selector(removeFromSuperview)];
    cell.accessoryType = UITableViewCellAccessoryNone;
    [cell setSelectionStyle:UITableViewCellSelectionStyleNone];

    if(tableView.tag==100){
        cell.accessoryType = UITableViewCellAccessoryNone;

        UIView * contentview = [[[UIView alloc]init]autorelease];
        [contentview setBackgroundColor:whitecolor];
        [contentview setFrame:CGRectMake(0,0,120,110)];
        
        UIView * Lineview = [[[UIView alloc]init]autorelease];
        [Lineview setBackgroundColor:JoysaleColor];
        [Lineview setFrame:CGRectMake(0,0,3,110)];
        
        UIImageView * arrowImageview = [[[UIImageView alloc]init]autorelease];
        [arrowImageview setFrame:CGRectMake(110,45,10,20)];
        [arrowImageview setBackgroundColor:whitecolor];
        [arrowImageview setContentMode:UIViewContentModeScaleAspectFit];
        arrowImageview.layer.masksToBounds=YES;
        [arrowImageview setImage:[UIImage imageNamed:@"trianglemark.png"]];
        
        if ([self.viewType isEqualToString:@"search"]) {

            if([[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:7]] isEqualToString:@""]) {
                if(indexPath.row==0){
                    [contentview addSubview:Lineview];
                    [contentview addSubview:arrowImageview];
                }
            }
            else if([[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:7]] isEqualToString:[[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:indexPath.row]objectForKey:@"category_id"]]){
                [contentview addSubview:Lineview];
                [contentview addSubview:arrowImageview];
            }
        }else{
        if([[NSString stringWithFormat:@"%@",[delegate.postProductArray objectAtIndex:0]] isEqualToString:@""]) {
            if(indexPath.row==0){
                [contentview addSubview:Lineview];
                [contentview addSubview:arrowImageview];
            }
        }
        else if([[NSString stringWithFormat:@"%@",[delegate.postProductArray objectAtIndex:0]] isEqualToString:[[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:indexPath.row]objectForKey:@"category_id"]]){
            [contentview addSubview:Lineview];
            [contentview addSubview:arrowImageview];
        }
        }
        UIImageView * categoryImageview = [[[UIImageView alloc]init]autorelease];
        [categoryImageview setFrame:CGRectMake(20,10,70,60)];
        [categoryImageview setBackgroundColor:whitecolor];
        categoryImageview.layer.borderWidth = 0;
        categoryImageview.layer.borderColor = AdvanceSearchPageColor.CGColor;
        [categoryImageview setUserInteractionEnabled:YES];
        [categoryImageview setContentMode:UIViewContentModeScaleAspectFit];
        categoryImageview.layer.masksToBounds=YES;
        NSString *cat_imgstr = [NSString stringWithFormat:@"%@",[[[delegate.getcategoryDict objectForKey:@"category"]objectAtIndex:indexPath.row]objectForKey:@"category_img"]];
//        NSString *cat_imgstr = [NSString stringWithFormat:@"%@",[[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:indexPath.row]objectForKey:@"category_img"]];
        cat_imgstr = [cat_imgstr stringByReplacingOccurrencesOfString:@"resized/40"
                                                           withString:@"resized/200"];

        [categoryImageview sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",cat_imgstr]]placeholderImage:[UIImage imageNamed:@"applogo.png"]];
        [contentview addSubview:categoryImageview];
        
        UILabel * categoryLbl = [[[UILabel alloc]init]autorelease];
        [categoryLbl setFrame:CGRectMake(10,80,100,20)];
        [categoryLbl setText:[[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:indexPath.row]objectForKey:@"category_name"]];
        [categoryLbl setTextColor:headercolor];
        [categoryLbl setTextAlignment:NSTextAlignmentCenter];
        [categoryLbl setFont:[UIFont fontWithName:appFontRegular size:17]];
        [contentview addSubview:categoryLbl];
        
        UIView * lineviewbottom = [[[UIView alloc]init]autorelease];
        [lineviewbottom setBackgroundColor:lineviewColor];
        [lineviewbottom setFrame:CGRectMake(0,109,120,1)];
        [contentview addSubview:lineviewbottom];
        
        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [Lineview setFrame:CGRectMake(117,0,3,110)];
            [arrowImageview setFrame:CGRectMake(0,45,10,20)];
            [arrowImageview setImage:[UIImage imageNamed:@"trianglemarkreverse.png"]];
        }
        
        [cell.contentView addSubview:contentview];
        [cell.contentView setBackgroundColor:[UIColor clearColor]];
        [cell setBackgroundColor:[UIColor clearColor]];
    }
    else if(tableView.tag==101){
        
        UIView * contentview = [[[UIView alloc]init]autorelease];
        [contentview setBackgroundColor:BackGroundColor];
        
        UIView * lineviewbottom = [[[UIView alloc]init]autorelease];
        [lineviewbottom setBackgroundColor:lineviewColor];
        
        cell.accessoryType = UITableViewCellAccessoryNone;
        
        UILabel * subcategoryLbl = [[[UILabel alloc]init]autorelease];
        [subcategoryLbl setFrame:CGRectMake(20,0,delegate.windowWidth-40,50)];
        if(indexPath.row==0){
            [subcategoryLbl setText:@"View all"];
        }else{
        [subcategoryLbl setText:[[[[childcategoryArray objectAtIndex:0] objectForKey:@"child_category"]objectAtIndex:indexPath.row-1] objectForKey:@"child_name"]];
        }
        [subcategoryLbl setTextColor:headercolor];
        [subcategoryLbl setFont:[UIFont fontWithName:appFontRegular size:17]];
        [contentview addSubview:subcategoryLbl];
        
        UIImageView *checkiconimg = [[[UIImageView alloc] init] autorelease];
        [checkiconimg setFrame:CGRectMake(delegate.windowWidth-160, 15, 20, 20)];
        NSString * postID;
        if ([self.viewType isEqualToString:@"search"]) {
           postID = [NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:11]];
        }else{
           postID = [NSString stringWithFormat:@"%@",[delegate.postProductArray objectAtIndex:21]];
        }
        if(indexPath.row!=0){
        if ([postID isEqualToString:[NSString stringWithFormat:@"%@",[[[[childcategoryArray objectAtIndex:0] objectForKey:@"child_category"] objectAtIndex:indexPath.row-1] objectForKey:@"child_id"]]]) {
            [subcategoryLbl setTextColor:JoysaleColor];
            [checkiconimg setImage:[UIImage imageNamed:@"checkicon.png"]];
            [contentview addSubview:checkiconimg];
        }
        }else{
            if([self.viewType isEqualToString:@"search"]){
                if([[delegate.HomeSearchtempArray objectAtIndex:9] isEqual:[delegate.HomeSearchtempArray objectAtIndex:11]]){
                    [subcategoryLbl setTextColor:JoysaleColor];
                    [checkiconimg setImage:[UIImage imageNamed:@"checkicon.png"]];
                    [contentview addSubview:checkiconimg];
                }
            }else{
                if([[delegate.postProductArray objectAtIndex:1] isEqual:[delegate.postProductArray objectAtIndex:21]]){
                    [subcategoryLbl setTextColor:JoysaleColor];
                    [checkiconimg setImage:[UIImage imageNamed:@"checkicon.png"]];
                    [contentview addSubview:checkiconimg];
                }
            }
        }
        if([[subcategoryArray objectAtIndex:0] count]-1==indexPath.row){
            [contentview setFrame:CGRectMake(0,0,delegate.windowWidth-120,51)];
            [lineviewbottom setFrame:CGRectMake(10,50,delegate.windowWidth-140,1)];
            [contentview addSubview:lineviewbottom];
        }else{
            [contentview setFrame:CGRectMake(0,0,delegate.windowWidth-120,51)];
            [lineviewbottom setFrame:CGRectMake(20,50,delegate.windowWidth-140,1)];
            [contentview addSubview:lineviewbottom];
        }
        if(![self.viewType isEqualToString:@"search"]){
            if(indexPath.row==0){
                [contentview setFrame:CGRectMake(0,0,delegate.windowWidth-120,0)];
                [contentview.layer setMasksToBounds:YES];
            }
        }
        
        UIView * lineview = [[[UIView alloc]init]autorelease];
        [lineview setBackgroundColor:linegraycolor];
        [lineview setFrame:CGRectMake(0,50,contentview.frame.size.width,1)];
        [contentview addSubview:lineview];
        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [checkiconimg setFrame:CGRectMake(10, 15, 20, 20)];
            [subcategoryLbl setFrame:CGRectMake(50,0,contentview.frame.size.width-60,50)];
            [subcategoryLbl setTextAlignment:NSTextAlignmentRight];
            [lineview setFrame:CGRectMake(0,50,contentview.frame.size.width,1)];
        }
        
        [cell.contentView addSubview:contentview];
        [cell.contentView setBackgroundColor:[UIColor clearColor]];
        [cell setBackgroundColor:[UIColor clearColor]];
        
    }
    
    return cell;
}
-(UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section
{
    UIView * view = [[[UIView alloc]init]autorelease];
    [view setFrame:CGRectMake(0,0,320,0)];
    
    [view setBackgroundColor:whitecolor];
    if(tableView.tag==101){
        [view setFrame:CGRectMake(0,0,tableView.frame.size.width,50)];
        UILabel * headerLabel = [[[UILabel alloc]init]autorelease];
        view.backgroundColor = BackGroundColor;
        UIButton * subcatBtn = [[UIButton alloc] init];
        
        [headerLabel setFrame:CGRectMake(10,0,view.frame.size.width-65,50)];
        [headerLabel setTextColor:filterHeadercolor];
        UIView * lineview = [[[UIView alloc]init]autorelease];
        [lineview setFrame:CGRectMake(10,50,delegate.windowWidth-20,0.7)];
        [lineview setBackgroundColor:lineviewColor];
        if(section==0){
            [headerLabel setFont:[UIFont fontWithName:appFontBold size:17]];
            [headerLabel setText:@"View All"];
            [subcatBtn setTag:0];
        }else{
            //soooooo
            [headerLabel setFont:[UIFont fontWithName:appFontRegular size:17]];
            [headerLabel setText:[[[subcategoryArray objectAtIndex:0] objectAtIndex:section-1] objectForKey:@"sub_name"]];
            [subcatBtn setTag:[[[[subcategoryArray objectAtIndex:0] objectAtIndex:section-1] objectForKey:@"sub_id"] intValue]];
        }
        [view addSubview:headerLabel];
        [view addSubview:lineview];
        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [headerLabel setTextAlignment:NSTextAlignmentRight];
        }
        subcatBtn.frame = view.frame;
        [subcatBtn addTarget:self action:@selector(selectSubCategory:) forControlEvents:UIControlEventTouchUpInside];
        [view addSubview:subcatBtn];
        
        UIImageView *checkiconimg = [[[UIImageView alloc] init] autorelease];
        [checkiconimg setFrame:CGRectMake(view.frame.size.width-60, 15, 20, 20)];
        [checkiconimg setImage:[UIImage imageNamed:@"checkicon.png"]];
        if([self.viewType isEqualToString:@"search"] && section!=0){
            if([[delegate.HomeSearchtempArray objectAtIndex:9] isEqual:[[[subcategoryArray objectAtIndex:0] objectAtIndex:section-1] objectForKey:@"sub_id"]]){
                
                [view addSubview:checkiconimg];
                if([childcategoryArray count]==0){
                if([[[[subcategoryArray objectAtIndex:0] objectAtIndex:section-1] objectForKey:@"child_category"] count]>0){
                    [childcategoryArray removeAllObjects];
                    [childcategoryArray addObject:[[subcategoryArray objectAtIndex:0] objectAtIndex:section-1]];
                    [subCategoryTableView reloadData];
                }
                }
            }
        }else{
            if(section!=0){
                if([product_subcatID isEqualToString:[NSString stringWithFormat:@"%@",[[[subcategoryArray objectAtIndex:0] objectAtIndex:section-1] objectForKey:@"sub_id"]]]){
                    [view addSubview:checkiconimg];
                    if([childcategoryArray count]==0){
                    if([[[[subcategoryArray objectAtIndex:0] objectAtIndex:section-1] objectForKey:@"child_category"] count]>0){
                        [childcategoryArray removeAllObjects];
                        [childcategoryArray addObject:[[subcategoryArray objectAtIndex:0] objectAtIndex:section-1]];
                        [subCategoryTableView reloadData];
                    }
                    }
                }
            }
        }

        UIImageView *arrowImg = [[[UIImageView alloc] init] autorelease];
        [arrowImg setImage:[UIImage imageNamed:@"DownArrowImg.png"]];
        [arrowImg setContentMode:UIViewContentModeScaleAspectFit];
        [arrowImg setFrame:CGRectMake(view.frame.size.width-30, 16, 18, 18)];
        if(section!=0){
        if([[[[subcategoryArray objectAtIndex:0] objectAtIndex:section-1] objectForKey:@"child_category"] count]>0){
            [view addSubview:arrowImg];
        }else{
            [checkiconimg setFrame:CGRectMake(view.frame.size.width-30, 15, 20, 20)];
        }
        }else{
            //viewall
            [checkiconimg setFrame:CGRectMake(view.frame.size.width-30, 15, 20, 20)];
        }
    }
    return view;
}
-(void) selectSubCategory:(id)sender
{
    int section = (int)[sender tag];
    NSLog(@"section123 :%d",section);
    if(section==0){
        NSLog(@"kannan1");
        [delegate.HomeSearchtempArray replaceObjectAtIndex:9 withObject:[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:7]]];
        [delegate.HomeSearchtempArray replaceObjectAtIndex:10 withObject:[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:8]]];
        [delegate.HomeSearchtempArray replaceObjectAtIndex:11 withObject:@""];
        [delegate.HomeSearchtempArray replaceObjectAtIndex:12 withObject:@""];

        //Add
        [delegate.HomeSearchtempArray replaceObjectAtIndex:19 withObject:@""];
        [delegate.HomeSearchtempArray replaceObjectAtIndex:20 withObject:@""];
        
        [delegate.HomeSearchtempArray replaceObjectAtIndex:21 withObject:@""];
        [delegate.HomeSearchtempArray replaceObjectAtIndex:22 withObject:@""];
        [delegate.HomeSearchtempArray replaceObjectAtIndex:23 withObject:@""];
        [delegate.HomeSearchtempArray replaceObjectAtIndex:24 withObject:@""];
       
        [subCategoryTableView reloadData];
        [self.navigationController popViewControllerAnimated:YES];
        NSLog(@"mass3");
 }else{
     NSLog(@"kannan2");
        for(int i=0;i<[[subcategoryArray objectAtIndex:0] count];i++){
            if([[[[subcategoryArray objectAtIndex:0] objectAtIndex:i] objectForKey:@"sub_id"] intValue]==section){ //selected subcategory
                [childcategoryArray removeAllObjects];
                [childcategoryArray addObject:[[subcategoryArray objectAtIndex:0] objectAtIndex:i]];
                if([self.viewType isEqualToString:@"search"]){
                    NSLog(@"kannan3");
                    [delegate.HomeSearchtempArray replaceObjectAtIndex:11 withObject:@""];
                    [delegate.HomeSearchtempArray replaceObjectAtIndex:12 withObject:@""];
                    [delegate.HomeSearchtempArray replaceObjectAtIndex:9 withObject:[NSString stringWithFormat:@"%d",section]];
                    [delegate.HomeSearchtempArray replaceObjectAtIndex:10 withObject:[NSString stringWithFormat:@"%@",[[[subcategoryArray objectAtIndex:0] objectAtIndex:i] objectForKey:@"sub_name"]]];
                    //Add
                    [delegate.HomeSearchtempArray replaceObjectAtIndex:19 withObject:[[[subcategoryArray objectAtIndex:0] objectAtIndex:i] objectForKey:@"filter_min_value"]];
                    [delegate.HomeSearchtempArray replaceObjectAtIndex:20 withObject:[[[subcategoryArray objectAtIndex:0] objectAtIndex:i] objectForKey:@"filter_max_value"]];
                    
                    [delegate.HomeSearchtempArray replaceObjectAtIndex:21 withObject:[[[subcategoryArray objectAtIndex:0] objectAtIndex:i] objectForKey:@"filter_min_value"]];
                    [delegate.HomeSearchtempArray replaceObjectAtIndex:22 withObject:[[[subcategoryArray objectAtIndex:0] objectAtIndex:i] objectForKey:@"filter_max_value"]];
                    [delegate.HomeSearchtempArray replaceObjectAtIndex:23 withObject:@""];
                    [delegate.HomeSearchtempArray replaceObjectAtIndex:24 withObject:@""];
                    
                    
                    for(int j=0;j<[[delegate.addcategoryFilterDict objectForKey:@"category"] count];j++){
                        if([[NSString stringWithFormat:@"%@",[[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:j]objectForKey:@"category_id"]] isEqualToString:[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:7]]]){
                            filterArray = [[NSMutableArray alloc] initWithArray:[[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:j]objectForKey:@"filters"]];
                            [filterArray addObjectsFromArray:[[[subcategoryArray objectAtIndex:0] objectAtIndex:i] objectForKey:@"filters"]];
                            break;
                        }
                    }
                    if([[[childcategoryArray objectAtIndex:0] objectForKey:@"child_category"] count]==0){
                        [self arrangeFilterArray];
                        
                            [self.navigationController popViewControllerAnimated:YES];
                        NSLog(@"mass4");
                    }
                }else{
                    delegate.superstr = @"catagorypage";
                    NSLog(@"%@arrrrrr", subcategoryArray);
                    NSLog(@"kannan4");
                    if([[[[subcategoryArray objectAtIndex:0] objectAtIndex:i] objectForKey:@"child_category"] count]!=0){
                        product_subcatID = [NSString stringWithFormat:@"%@",[[[subcategoryArray objectAtIndex:0] objectAtIndex:i] objectForKey:@"sub_id"]];
                        NSLog(@"filtertone%@",[NSString stringWithFormat:@"%@",[[[subcategoryArray objectAtIndex:0] objectAtIndex:i] objectForKey:@"sub_name"]]);
                        [delegate.postProductArray replaceObjectAtIndex:1 withObject:[[[subcategoryArray objectAtIndex:0] objectAtIndex:i] objectForKey:@"sub_id"]];
                        [delegate.postProductArray replaceObjectAtIndex:19 withObject:[[[subcategoryArray objectAtIndex:0] objectAtIndex:i] objectForKey:@"sub_name"]];
                            for(int k=0;k<[[delegate.addcategoryFilterDict objectForKey:@"category"] count];k++){
                            if([[NSString stringWithFormat:@"%@",[[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:k]objectForKey:@"category_id"]] isEqualToString:[NSString stringWithFormat:@"%@",[delegate.postProductArray objectAtIndex:0]]]){
                                filterArray = [[NSMutableArray alloc] initWithArray:[[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:k]objectForKey:@"filters"]];
                                [filterArray addObjectsFromArray:[[[subcategoryArray objectAtIndex:0] objectAtIndex:i] objectForKey:@"filters"]];
                                NSLog(@"filterarrr: %@",filterArray);
                                break;
                            }
                                
                        }
                    }else{
                        NSLog(@"kannan5");
                        [delegate.postProductArray replaceObjectAtIndex:1 withObject:[NSString stringWithFormat:@"%d",section]];
                        [delegate.postProductArray replaceObjectAtIndex:19 withObject:[NSString stringWithFormat:@"%@",[[[subcategoryArray objectAtIndex:0] objectAtIndex:i] objectForKey:@"sub_name"]]];
                        [delegate.postProductArray replaceObjectAtIndex:21 withObject:@""];
                        [delegate.postProductArray replaceObjectAtIndex:22 withObject:@""];
                        for(int k=0;k<[[delegate.addcategoryFilterDict objectForKey:@"category"] count];k++){
                                                    if([[NSString stringWithFormat:@"%@",[[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:k]objectForKey:@"category_id"]] isEqualToString:[NSString stringWithFormat:@"%@",[delegate.postProductArray objectAtIndex:0]]]){
                                                        filterArray = [[NSMutableArray alloc] initWithArray:[[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:k]objectForKey:@"filters"]];
                                                        [filterArray addObjectsFromArray:[[[subcategoryArray objectAtIndex:0] objectAtIndex:i] objectForKey:@"filters"]];
                                                        break;
                                                    }
                                                }
                                                if([[[childcategoryArray objectAtIndex:0] objectForKey:@"child_category"] count]==0){
                                                    [self arrangeFilterArray];
                                                }
                        
                        delegate.superstr = @"catagorypage";
//                        delegate.filterchk = @"";
                        [self.navigationController popViewControllerAnimated:YES];
                        NSLog(@"mass5");
                    }
                    
                    
                }
                [subCategoryTableView reloadData];
            }
        }
    }
}
-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section
{
    if(tableView.tag==100){
        return 0;
    }
    if(![self.viewType isEqualToString:@"search"]){
        if(section==0){
        return 0;
        }
    }
    return 51;

}

#pragma mark TableViewDelegate
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    
    
    if ([[[[delegate.addcategoryFilterDict objectForKey:@"category"] objectAtIndex:indexPath.row] objectForKey:@"product_condition"] isEqualToString:@"enable"]) {
        [delegate.HomeSearchtempArray replaceObjectAtIndex:16 withObject:@"true"];
    }else{
        [delegate.HomeSearchtempArray replaceObjectAtIndex:16 withObject:@"false"];
    }
    if(tableView.tag==100){
        if ([self.viewType isEqualToString:@"search"]) {
            [delegate.HomeSearchtempArray replaceObjectAtIndex:7 withObject:[[[delegate.addcategoryFilterDict objectForKey:@"category"] objectAtIndex:indexPath.row] objectForKey:@"category_id"]];
            [delegate.HomeSearchtempArray replaceObjectAtIndex:8 withObject:[[[delegate.addcategoryFilterDict objectForKey:@"category"] objectAtIndex:indexPath.row] objectForKey:@"category_name"]];
            if ([[[[delegate.addcategoryFilterDict objectForKey:@"category"] objectAtIndex:indexPath.row] objectForKey:@"product_condition"] isEqualToString:@"enable"]) {
                [delegate.HomeSearchtempArray replaceObjectAtIndex:16 withObject:@"true"];
            }else{
                [delegate.HomeSearchtempArray replaceObjectAtIndex:16 withObject:@"false"];
            }
            [delegate.HomeSearchtempArray replaceObjectAtIndex:10 withObject:@""];
            [delegate.HomeSearchtempArray replaceObjectAtIndex:9 withObject:@""];
            [delegate.HomeSearchtempArray replaceObjectAtIndex:11 withObject:@""];
            [delegate.HomeSearchtempArray replaceObjectAtIndex:12 withObject:@""];
        }else{
            product_subcatID = @"";
            [delegate.postProductArray replaceObjectAtIndex:0 withObject:[[[delegate.addcategoryFilterDict objectForKey:@"category"] objectAtIndex:indexPath.row] objectForKey:@"category_id"]];
            [delegate.postProductArray replaceObjectAtIndex:1 withObject:@""];
            [delegate.postProductArray replaceObjectAtIndex:19 withObject:@""];
        }
        filterArray = [[NSMutableArray alloc] initWithArray:[[[delegate.addcategoryFilterDict objectForKey:@"category"] objectAtIndex:indexPath.row] objectForKey:@"filters"]];
        if([[[[delegate.addcategoryFilterDict objectForKey:@"category"] objectAtIndex:indexPath.row] objectForKey:@"subcategory"] count]==0){
            [self.navigationController popViewControllerAnimated:YES];
            NSLog(@"mass6");
        }else{
            [subcategoryArray removeAllObjects];
            [subcategoryArray addObject:[[[delegate.addcategoryFilterDict objectForKey:@"category"] objectAtIndex:indexPath.row] objectForKey:@"subcategory"]];
            [subCategoryTableView reloadData];
        }
    }else if(tableView.tag==101){
        subCategorySelected = true;
        if ([self.viewType isEqualToString:@"search"]) {
            if(indexPath.row!=0){
            [delegate.HomeSearchtempArray replaceObjectAtIndex:11 withObject:[[[[childcategoryArray objectAtIndex:0] objectForKey:@"child_category"]objectAtIndex:indexPath.row-1] objectForKey:@"child_id"]];
            [delegate.HomeSearchtempArray replaceObjectAtIndex:12 withObject:[[[[childcategoryArray objectAtIndex:0] objectForKey:@"child_category"]objectAtIndex:indexPath.row-1] objectForKey:@"child_name"]];
                [delegate.HomeSearchtempArray replaceObjectAtIndex:19 withObject:[[[[childcategoryArray objectAtIndex:0] objectForKey:@"child_category"]objectAtIndex:indexPath.row-1] objectForKey:@"filter_min_value"]];
                [delegate.HomeSearchtempArray replaceObjectAtIndex:20 withObject:[[[[childcategoryArray objectAtIndex:0] objectForKey:@"child_category"]objectAtIndex:indexPath.row-1] objectForKey:@"filter_max_value"]];
                
                [delegate.HomeSearchtempArray replaceObjectAtIndex:21 withObject:[[[[childcategoryArray objectAtIndex:0] objectForKey:@"child_category"]objectAtIndex:indexPath.row-1] objectForKey:@"filter_min_value"]];
                [delegate.HomeSearchtempArray replaceObjectAtIndex:22 withObject:[[[[childcategoryArray objectAtIndex:0] objectForKey:@"child_category"]objectAtIndex:indexPath.row-1] objectForKey:@"filter_max_value"]];
                [delegate.HomeSearchtempArray replaceObjectAtIndex:23 withObject:@""];
                [delegate.HomeSearchtempArray replaceObjectAtIndex:24 withObject:@""];
            }else{
                [delegate.HomeSearchtempArray replaceObjectAtIndex:11 withObject:[[childcategoryArray objectAtIndex:0] objectForKey:@"sub_id"]];
                [delegate.HomeSearchtempArray replaceObjectAtIndex:12 withObject:[[childcategoryArray objectAtIndex:0] objectForKey:@"sub_name"]];
                [delegate.HomeSearchtempArray replaceObjectAtIndex:19 withObject:[[childcategoryArray objectAtIndex:0] objectForKey:@"filter_min_value"]];
                [delegate.HomeSearchtempArray replaceObjectAtIndex:20 withObject:[[childcategoryArray objectAtIndex:0] objectForKey:@"filter_max_value"]];
                
                [delegate.HomeSearchtempArray replaceObjectAtIndex:21 withObject:[[childcategoryArray objectAtIndex:0] objectForKey:@"filter_min_value"]];
                [delegate.HomeSearchtempArray replaceObjectAtIndex:22 withObject:[[childcategoryArray objectAtIndex:0] objectForKey:@"filter_max_value"]];
                [delegate.HomeSearchtempArray replaceObjectAtIndex:23 withObject:@""];
                [delegate.HomeSearchtempArray replaceObjectAtIndex:24 withObject:@""];

                
            }
            for(int i=0;i<[[delegate.addcategoryFilterDict objectForKey:@"category"] count];i++){
                if([[NSString stringWithFormat:@"%@",[[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"category_id"]] isEqualToString:[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:7]]]){
                    filterArray = [[NSMutableArray alloc] initWithArray:[[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"filters"]];
                    [filterArray addObjectsFromArray:[[childcategoryArray objectAtIndex:0] objectForKey:@"filters"]];
                    if(indexPath.row!=0){
                    [filterArray addObjectsFromArray:[[[[childcategoryArray objectAtIndex:0] objectForKey:@"child_category"]objectAtIndex:indexPath.row-1] objectForKey:@"filters"]];
                    }

                    
                    break;
                }
            }

        }else{
            if(indexPath.row!=0){
                
                [delegate.postProductArray replaceObjectAtIndex:1 withObject:[[childcategoryArray objectAtIndex:0] objectForKey:@"sub_id"]];
                [delegate.postProductArray replaceObjectAtIndex:19 withObject:[NSString stringWithFormat:@"%@",[[childcategoryArray objectAtIndex:0] objectForKey:@"sub_name"]]];
                [delegate.postProductArray replaceObjectAtIndex:21 withObject:[[[[childcategoryArray objectAtIndex:0] objectForKey:@"child_category"]objectAtIndex:indexPath.row-1] objectForKey:@"child_id"]];
                [delegate.postProductArray replaceObjectAtIndex:22 withObject:[[[[childcategoryArray objectAtIndex:0] objectForKey:@"child_category"]objectAtIndex:indexPath.row-1] objectForKey:@"child_name"]];
                }else{
                    [delegate.postProductArray replaceObjectAtIndex:21 withObject:[[childcategoryArray objectAtIndex:0] objectForKey:@"sub_id"]];
                    [delegate.postProductArray replaceObjectAtIndex:22 withObject:[[childcategoryArray objectAtIndex:0] objectForKey:@"sub_name"]];
                }
            
            for(int i=0;i<[[delegate.addcategoryFilterDict objectForKey:@"category"] count];i++){
                if([[NSString stringWithFormat:@"%@",[[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"category_id"]] isEqualToString:[NSString stringWithFormat:@"%@",[delegate.postProductArray objectAtIndex:0]]]){
                    filterArray = [[NSMutableArray alloc] initWithArray:[[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"filters"]];
                    [filterArray addObjectsFromArray:[[childcategoryArray objectAtIndex:0] objectForKey:@"filters"]];
                    if(indexPath.row!=0){
                        [filterArray addObjectsFromArray:[[[[childcategoryArray objectAtIndex:0] objectForKey:@"child_category"]objectAtIndex:indexPath.row-1] objectForKey:@"filters"]];
                    }
                    break;
                }
            }
        }
        
        [self.navigationController popViewControllerAnimated:YES];
        NSLog(@"mass1");
    }
    [self arrangeFilterArray];
    [CategoryTableview reloadData];
    [subCategoryTableView reloadData];
}


-(void)arrangeFilterArray{
    NSMutableArray * newArray = [[NSMutableArray alloc] init];
    for (NSDictionary * dict in filterArray) {
        NSMutableDictionary * newDict = [[NSMutableDictionary alloc] init];
        NSString * filter_type = [dict valueForKey:@"type"];
        [newDict setObject:[dict valueForKey:@"label"] forKey:@"parent_label"];
        [newDict setObject:[dict valueForKey:@"id"] forKey:@"parent_id"];
        [newDict setObject:filter_type forKey:@"type"];

        if([filter_type isEqualToString:@"range"]){
            [newDict setObject:@"" forKey:@"value"];
            [newDict setObject:[dict valueForKey:@"max_value"] forKey:@"max_value"];
            [newDict setObject:[dict valueForKey:@"min_value"] forKey:@"min_value"];
            if ([self.viewType isEqualToString:@"search"]) {
                [newDict setObject:[dict valueForKey:@"max_value"] forKey:@"sel_max_value"];
                [newDict setObject:[dict valueForKey:@"min_value"] forKey:@"sel_min_value"];
            }
        }else if ([filter_type isEqualToString:@"dropdown"]){
            [newDict setObject:@"" forKey:@"child_label"];
            [newDict setObject:@"" forKey:@"child_id"];
        }else if ([filter_type isEqualToString:@"multilevel"]){
            [newDict setObject:@"" forKey:@"child_label"];
            [newDict setObject:@"" forKey:@"child_id"];
            [newDict setObject:@"" forKey:@"subparent_label"];
            [newDict setObject:@"" forKey:@"subparent_id"];
        }
        [newArray addObject:newDict];
    }
    
    if ([self.viewType isEqualToString:@"search"]) {
        if(filterArray!=nil){
        [delegate.HomeSearchtempArray replaceObjectAtIndex:13 withObject:newArray];
        [delegate.HomeSearchtempArray replaceObjectAtIndex:14 withObject:filterArray];
        }else{
            [delegate.HomeSearchtempArray replaceObjectAtIndex:13 withObject:newArray];
            NSMutableArray * emptyArray = [[NSMutableArray alloc] init];
            [delegate.HomeSearchtempArray replaceObjectAtIndex:14 withObject:emptyArray];
        }
        NSLog(@"filter list %@",newArray);

    }else{
        [delegate.postProductArray replaceObjectAtIndex:17 withObject:filterArray];
        [delegate.postProductArray replaceObjectAtIndex:16 withObject:newArray];
    }
}
#pragma  mark - Dealloc and memory Warning

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
}

- (void)dealloc {
    [subCategoryTableView release];
    [CategoryTableview release];
    [MainView release];
    [super dealloc];
}
@end
