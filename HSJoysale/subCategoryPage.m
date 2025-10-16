//
//  subCategoryPage.m
//  HSJoysale
//
//  Created by HTS-Product on 25/07/19.
//  Copyright © 2019 Hitasoft. All rights reserved.
//

#import "subCategoryPage.h"

@interface subCategoryPage ()

@end

@implementation subCategoryPage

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
    [delegate.HomeSearchtempArray replaceObjectAtIndex:9 withObject:[delegate.HomeSearchArray objectAtIndex:7]];
    //Properties
    [MainView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight)];
    [listTableview setFrame:CGRectMake(0, 50, delegate.windowWidth, delegate.windowHeight-115)];
    listTableview.delegate = self;
    listTableview.dataSource = self;
    listTableview.allowsMultipleSelection = true;
    
    [delegate.HomeSearchArray replaceObjectAtIndex:13 withObject:[self.categoryDict objectForKey:@"category_name"]];
//    filterArray = [[NSMutableArray alloc] initWithArray:[self.categoryDict objectForKey:@"filters"]];
//    [self arrangeFilterArray];
    
    
    //Functionality
    subcategoryArray =  [[NSMutableArray alloc]initWithCapacity:0];
    childcategoryArray = [[NSMutableArray alloc]initWithCapacity:0];
    listArray =  [[NSMutableArray alloc]initWithArray:[self.categoryDict valueForKey:@"subcategory"]];
    listMainArray =  [[NSMutableArray alloc]initWithArray:[self.categoryDict valueForKey:@"subcategory"]];
    listTempArray =  [[NSMutableArray alloc]initWithArray:[self.categoryDict valueForKey:@"subcategory"]];
    
//    [subcategoryArray removeAllObjects];
    [subcategoryArray addObjectsFromArray:[self.categoryDict objectForKey:@"subcategory"]];
    [delegate.HomeSearchtempArray replaceObjectAtIndex:7 withObject:[self.categoryDict objectForKey:@"category_id"]];
    [delegate.HomeSearchtempArray replaceObjectAtIndex:8 withObject:[self.categoryDict objectForKey:@"category_name"]];

    
    //Function call
    [self barButtonFunction];
    [self viewAppearance];
    [listTableview reloadData];
    

    [super viewDidLoad];
}
#pragma mark  appearance

- (void) viewAppearance
{
    
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
//    self.tabBarController.tabBar.layer.zPosition = -1;
}

- (void)viewWillAppear:(BOOL)animated{
    self.navigationController.view.backgroundColor = AppThemeColor;
    if (@available(iOS 13.0, *)) {
        self.navigationController.navigationBar.standardAppearance.backgroundColor = AppThemeColor;
    } else {
        // Fallback on earlier versions
    }
    [self.navigationController.navigationBar setBarTintColor:AppThemeColor];
    [self.navigationController.navigationBar setTranslucent:NO];
//    [self.view.layer setMasksToBounds:YES];

    [listTableview setUserInteractionEnabled:YES];
    [super viewWillAppear:animated];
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
    [titleLabel setText:[self.categoryDict objectForKey:@"category_name"]];
    [titleLabel setTextColor:whitecolor];
    [titleLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
    [titleLabel setFrame:CGRectMake(50+[HSUtility adjustablePadding],7,delegate.windowWidth-100,30)];
    [leftNaviNaviButtonView addSubview:titleLabel];
    [titleLabel setTextAlignment:NSTextAlignmentCenter];
    
    [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:leftNaviNaviButtonView]autorelease], nil]];
    [leftNaviNaviButtonView release];
    
    //search view
    UIView * searchView = [[UIView alloc] initWithFrame:CGRectMake(0, 0,delegate.windowWidth, 50)];
    searchView.backgroundColor = AppThemeColor;
    
    UIView * searchIconView = [[UIView alloc] initWithFrame:CGRectMake(0, 0,40, 40)];
    
    UIImageView * searchIcon  = [[UIImageView alloc] initWithFrame:CGRectMake(10, 10, 20, 20)];
    UIImage *image = [UIImage imageNamed:@"search_btn.png"];
    searchIcon.image = [image imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
    [searchIcon setTintColor:headercolor];
    [searchIconView addSubview:searchIcon];
    
    UITextField * searchTF = [[UITextField alloc] initWithFrame:CGRectMake(20, 5, delegate.windowWidth-40, 40)];
    searchTF.backgroundColor = whitecolor;
    searchTF.placeholder = [delegate.languageDict valueForKey:@"search"];
    searchTF.layer.cornerRadius = 5.0f;
    searchTF.clipsToBounds = true;
    searchTF.font = [UIFont fontWithName:appFontRegular size:16];
    searchTF.borderStyle = UITextBorderStyleNone;
    searchTF.clearButtonMode = UITextFieldViewModeWhileEditing;
    searchTF.leftView = searchIconView;
    searchTF.leftViewMode = UITextFieldViewModeAlways;
    searchTF.delegate = self;
    [searchView addSubview:searchTF];
    if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
        searchTF.semanticContentAttribute = UISemanticContentAttributeForceRightToLeft;
        searchTF.textAlignment = NSTextAlignmentRight;
    }
    [self.view addSubview:searchView];
}

#pragma mark Back Button action

-(void)backBtnTapped
{
    if ([[delegate.HomeSearchArray objectAtIndex:7] isEqualToString:@""]) {
        [delegate.HomeSearchArray replaceObjectAtIndex:6 withObject:@""];
        [delegate.HomeSearchArray replaceObjectAtIndex:13 withObject:@""];

    }
    [self.navigationController popViewControllerAnimated:YES];
}

#pragma mark - TableViewDataSource
-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    
    return [subcategoryArray count]+1;
}


-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    return 51;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    if(section==0){
        return 0;
    }
    if([childcategoryArray count]!=0){
        if([[[childcategoryArray objectAtIndex:0] objectForKey:@"sub_id"] isEqualToString:[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:9]]]){
            if([[[childcategoryArray objectAtIndex:0] objectForKey:@"child_category"] count]!=0){
                if([[[subcategoryArray objectAtIndex:section-1] objectForKey:@"sub_id"] isEqual:[[childcategoryArray objectAtIndex:0] objectForKey:@"sub_id"]]){
                return [[[childcategoryArray objectAtIndex:0] objectForKey:@"child_category"] count]+1;
                }
            }
        }
    }
    return  0;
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
    
    {
        
        UIView * contentview = [[[UIView alloc]init]autorelease];
        [contentview setBackgroundColor:BackGroundColor];
        
        UIView * lineviewbottom = [[[UIView alloc]init]autorelease];
        [lineviewbottom setBackgroundColor:lineviewColor];
        
        cell.accessoryType = UITableViewCellAccessoryNone;
        
        UILabel * subcategoryLbl = [[[UILabel alloc]init]autorelease];
        [subcategoryLbl setFrame:CGRectMake(20,0,delegate.windowWidth-40-20,50)];
        if(indexPath.row==0){
            [subcategoryLbl setText:@"View all"];
        }else{
        [subcategoryLbl setText:[[[[childcategoryArray objectAtIndex:0] objectForKey:@"child_category"]objectAtIndex:indexPath.row-1] objectForKey:@"child_name"]];
        }
        [subcategoryLbl setTextColor:headercolor];
        [subcategoryLbl setFont:[UIFont fontWithName:appFontRegular size:17]];
        [contentview addSubview:subcategoryLbl];
        
        UIImageView *checkiconimg = [[[UIImageView alloc] init] autorelease];
        [checkiconimg setFrame:CGRectMake(delegate.windowWidth-50, 15, 20, 20)];
        NSString * postID;
        if ([self.viewType isEqualToString:@"search"] || [self.viewType isEqualToString:@"categorytab"]) {
           postID = [NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:11]];
        }else{
           postID = [NSString stringWithFormat:@"%@",[delegate.postProductArray objectAtIndex:1]];
        }
        if(indexPath.row!=0){
        if ([postID isEqualToString:[NSString stringWithFormat:@"%@",[[[[childcategoryArray objectAtIndex:0] objectForKey:@"child_category"] objectAtIndex:indexPath.row-1] objectForKey:@"child_id"]]]) {
            [subcategoryLbl setTextColor:JoysaleColor];
            [checkiconimg setImage:[UIImage imageNamed:@"checkicon.png"]];
            [contentview addSubview:checkiconimg];
        }
        }else{
            if([[delegate.HomeSearchtempArray objectAtIndex:9] isEqual:[delegate.HomeSearchtempArray objectAtIndex:11]]){
                [subcategoryLbl setTextColor:JoysaleColor];
                [checkiconimg setImage:[UIImage imageNamed:@"checkicon.png"]];
                [contentview addSubview:checkiconimg];
            }
        }
        if([subcategoryArray count]-1==indexPath.row){
            [contentview setFrame:CGRectMake(0,0,delegate.windowWidth,51)];
            [lineviewbottom setFrame:CGRectMake(10,50,delegate.windowWidth,1)];
            [contentview addSubview:lineviewbottom];
        }else{
            [contentview setFrame:CGRectMake(0,0,delegate.windowWidth,51)];
            [lineviewbottom setFrame:CGRectMake(0,50,delegate.windowWidth,1)];
            [contentview addSubview:lineviewbottom];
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
-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section
{
   
    return 51;

}
-(UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section
{
    UIView * view = [[[UIView alloc]init]autorelease];
    [view setBackgroundColor:whitecolor];
    [view setFrame:CGRectMake(0,0,tableView.frame.size.width,50)];
    
    UILabel * headerLabel = [[[UILabel alloc]init]autorelease];
    [headerLabel setFrame:CGRectMake(10,0,view.frame.size.width-65,50)];
    [headerLabel setTextColor:filterHeadercolor];

    UIButton * subcatBtn = [[UIButton alloc] init];
    UIView * lineview = [[[UIView alloc]init]autorelease];
    [lineview setFrame:CGRectMake(10,50,delegate.windowWidth-20,0.7)];
    [lineview setBackgroundColor:lineviewColor];
    if(section==0){
        [headerLabel setFont:[UIFont fontWithName:appFontBold size:17]];
        [headerLabel setText:@"View All"];
        [subcatBtn setTag:0];
    }else{
        [headerLabel setFont:[UIFont fontWithName:appFontRegular size:17]];
        [headerLabel setText:[[subcategoryArray objectAtIndex:section-1] objectForKey:@"sub_name"]];
        [subcatBtn setTag:[[[subcategoryArray objectAtIndex:section-1] objectForKey:@"sub_id"] intValue]];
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
    if(section!=0){
        if([[delegate.HomeSearchtempArray objectAtIndex:9] isEqual:[[subcategoryArray objectAtIndex:section-1] objectForKey:@"sub_id"]]){
            [view addSubview:checkiconimg];
            if([childcategoryArray count]==0){
                if([[[subcategoryArray objectAtIndex:section-1] objectForKey:@"child_category"] count]>0){
                    [childcategoryArray removeAllObjects];
                    [childcategoryArray addObject:[subcategoryArray objectAtIndex:section-1]];
                    [listTableview reloadData];
                }
            }
        }
    }else{
        if([subcategoryArray count]!=0){
            if([[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:9]] isEqualToString:[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:7]]])
            {
                [view addSubview:checkiconimg];
            }
        }
    }
    
    UIImageView *arrowImg = [[[UIImageView alloc] init] autorelease];
    [arrowImg setImage:[UIImage imageNamed:@"DownArrowImg.png"]];
    [arrowImg setContentMode:UIViewContentModeScaleAspectFit];
    [arrowImg setFrame:CGRectMake(view.frame.size.width-30, 16, 18, 18)];
    if(section!=0){
                if([[[subcategoryArray objectAtIndex:section-1] objectForKey:@"child_category"] count]>0){
                    [view addSubview:arrowImg];
                }else{
                    [checkiconimg setFrame:CGRectMake(view.frame.size.width-30, 15, 20, 20)];
                }
    }else{
        //viewall
        [checkiconimg setFrame:CGRectMake(view.frame.size.width-30, 15, 20, 20)];
    }
    return view;
}


#pragma mark TableViewDelegate
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    
    delegate.searchtap = NO;
    [listTableview setUserInteractionEnabled:NO];
    
    if(indexPath.row!=0){
        NSDictionary *selectedCategory = [[[[childcategoryArray objectAtIndex:0] objectForKey:@"child_category"] objectAtIndex:indexPath.row-1] copy];
        
        NSString *categoryAdsType = [selectedCategory objectForKey:@"category_ads_type"];
        NSString *categoryAdsURL = [selectedCategory objectForKey:@"category_ads_url"];

        if ([categoryAdsType isEqualToString:@"ads"] && categoryAdsURL.length > 0) {
            // Redirect to category_ads_url
            [[UIApplication sharedApplication] openURL:[NSURL URLWithString:categoryAdsURL] options:@{} completionHandler:nil];
            return;
        }
        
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

    
    [self arrangeFilterArray];
    
    [delegate.HomeSearchArray replaceObjectAtIndex:6 withObject:[delegate.HomeSearchtempArray objectAtIndex:7]];
    [delegate.HomeSearchArray replaceObjectAtIndex:7 withObject:[delegate.HomeSearchtempArray objectAtIndex:9]];
    [delegate.HomeSearchArray replaceObjectAtIndex:13 withObject:[delegate.HomeSearchtempArray objectAtIndex:8]];
    [delegate.HomeSearchArray replaceObjectAtIndex:14 withObject:[delegate.HomeSearchtempArray objectAtIndex:10]];
    [delegate.HomeSearchArray replaceObjectAtIndex:24 withObject:[delegate.HomeSearchtempArray objectAtIndex:11]];
    [delegate.HomeSearchArray replaceObjectAtIndex:25 withObject:[delegate.HomeSearchtempArray objectAtIndex:12]];
    
    [delegate.HomeSearchArray replaceObjectAtIndex:18 withObject:[delegate.HomeSearchtempArray objectAtIndex:19]];
    [delegate.HomeSearchArray replaceObjectAtIndex:19 withObject:[delegate.HomeSearchtempArray objectAtIndex:20]];
    [delegate.HomeSearchArray replaceObjectAtIndex:20 withObject:[delegate.HomeSearchtempArray objectAtIndex:21]];
    [delegate.HomeSearchArray replaceObjectAtIndex:21 withObject:[delegate.HomeSearchtempArray objectAtIndex:22]];
    [delegate.HomeSearchArray replaceObjectAtIndex:22 withObject:[delegate.HomeSearchtempArray objectAtIndex:23]];
    [delegate.HomeSearchArray replaceObjectAtIndex:23 withObject:[delegate.HomeSearchtempArray objectAtIndex:24]];
    [HSUtility processFilterArray];

    
    if ([self.viewType isEqualToString:@"categorytab"]) {
        [delegate.tabViewControllerObj.tabBarController selectTab:0];
    }else{
        [self.navigationController popViewControllerAnimated:YES];
    }
}
-(void) selectSubCategory:(id)sender
{
    
    delegate.searchtap = NO;
    int section = (int)[sender tag];
    NSLog(@"section :%d",section);
    if(section==0){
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
        [listTableview reloadData];
        
        for(int j=0;j<[[delegate.addcategoryFilterDict objectForKey:@"category"] count];j++){
            if([[NSString stringWithFormat:@"%@",[[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:j]objectForKey:@"category_id"]] isEqualToString:[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:7]]]){
                filterArray = [[NSMutableArray alloc] initWithArray:[[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:j]objectForKey:@"filters"]];
                break;
            }
        }
        [self arrangeFilterArray];
        [delegate.HomeSearchArray replaceObjectAtIndex:6 withObject:[delegate.HomeSearchtempArray objectAtIndex:7]];
        [delegate.HomeSearchArray replaceObjectAtIndex:7 withObject:[delegate.HomeSearchtempArray objectAtIndex:9]];
        [delegate.HomeSearchArray replaceObjectAtIndex:13 withObject:[delegate.HomeSearchtempArray objectAtIndex:8]];
        [delegate.HomeSearchArray replaceObjectAtIndex:14 withObject:[delegate.HomeSearchtempArray objectAtIndex:10]];
        [delegate.HomeSearchArray replaceObjectAtIndex:24 withObject:[delegate.HomeSearchtempArray objectAtIndex:11]];
        [delegate.HomeSearchArray replaceObjectAtIndex:25 withObject:[delegate.HomeSearchtempArray objectAtIndex:12]];
        [delegate.HomeSearchArray replaceObjectAtIndex:18 withObject:[delegate.HomeSearchtempArray objectAtIndex:19]];
        [delegate.HomeSearchArray replaceObjectAtIndex:19 withObject:[delegate.HomeSearchtempArray objectAtIndex:20]];
        [delegate.HomeSearchArray replaceObjectAtIndex:20 withObject:[delegate.HomeSearchtempArray objectAtIndex:21]];
        [delegate.HomeSearchArray replaceObjectAtIndex:21 withObject:[delegate.HomeSearchtempArray objectAtIndex:22]];
        [delegate.HomeSearchArray replaceObjectAtIndex:22 withObject:[delegate.HomeSearchtempArray objectAtIndex:23]];
        [delegate.HomeSearchArray replaceObjectAtIndex:23 withObject:[delegate.HomeSearchtempArray objectAtIndex:24]];
        [HSUtility processFilterArray];

        if ([self.viewType isEqualToString:@"categorytab"]) {
            [delegate.tabViewControllerObj.tabBarController selectTab:0];
        }else{
            [self.navigationController popViewControllerAnimated:YES];
        }
 }else{
        for(int i=0;i<[subcategoryArray count];i++){
            NSDictionary *subcategory = [subcategoryArray objectAtIndex:i];
            if([[[subcategoryArray objectAtIndex:i] objectForKey:@"sub_id"] intValue]==section){ //selected subcategory
                [childcategoryArray removeAllObjects];
                [childcategoryArray addObject:subcategory];
//                [childcategoryArray addObject:[subcategoryArray objectAtIndex:i]];
                
                if ([[subcategory objectForKey:@"category_ads_type"] isEqualToString:@"ads"]) {
                            NSString *adsURL = [subcategory objectForKey:@"category_ads_url"];
                            if (adsURL.length > 0) {
                                [[UIApplication sharedApplication] openURL:[NSURL URLWithString:adsURL] options:@{} completionHandler:nil];
                                return;
                            }
                        }
                
                if([self.viewType isEqualToString:@"search"] || [self.viewType isEqualToString:@"categorytab"]){
                    [delegate.HomeSearchtempArray replaceObjectAtIndex:11 withObject:@""];
                    [delegate.HomeSearchtempArray replaceObjectAtIndex:12 withObject:@""];
                    [delegate.HomeSearchtempArray replaceObjectAtIndex:9 withObject:[NSString stringWithFormat:@"%d",section]];
                    [delegate.HomeSearchtempArray replaceObjectAtIndex:10 withObject:[NSString stringWithFormat:@"%@",[[subcategoryArray objectAtIndex:i] objectForKey:@"sub_name"]]];
                    //Add
                    [delegate.HomeSearchtempArray replaceObjectAtIndex:19 withObject:[[subcategoryArray objectAtIndex:i] objectForKey:@"filter_min_value"]];
                    [delegate.HomeSearchtempArray replaceObjectAtIndex:20 withObject:[[subcategoryArray objectAtIndex:i] objectForKey:@"filter_max_value"]];
                    
                    [delegate.HomeSearchtempArray replaceObjectAtIndex:21 withObject:[[subcategoryArray objectAtIndex:i] objectForKey:@"filter_min_value"]];
                    [delegate.HomeSearchtempArray replaceObjectAtIndex:22 withObject:[[subcategoryArray objectAtIndex:i] objectForKey:@"filter_max_value"]];
                    [delegate.HomeSearchtempArray replaceObjectAtIndex:23 withObject:@""];
                    [delegate.HomeSearchtempArray replaceObjectAtIndex:24 withObject:@""];
                    
                    
                    for(int j=0;j<[[delegate.addcategoryFilterDict objectForKey:@"category"] count];j++){
                        if([[NSString stringWithFormat:@"%@",[[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:j]objectForKey:@"category_id"]] isEqualToString:[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:7]]]){
                            filterArray = [[NSMutableArray alloc] initWithArray:[[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:j]objectForKey:@"filters"]];
                            [filterArray addObjectsFromArray:[[subcategoryArray objectAtIndex:i] objectForKey:@"filters"]];
                            break;
                        }
                    }
                    
                }
                if([[[childcategoryArray objectAtIndex:0] objectForKey:@"child_category"] count]==0){
                    [self arrangeFilterArray];
                    
                    [delegate.HomeSearchArray replaceObjectAtIndex:6 withObject:[delegate.HomeSearchtempArray objectAtIndex:7]];
                    [delegate.HomeSearchArray replaceObjectAtIndex:7 withObject:[delegate.HomeSearchtempArray objectAtIndex:9]];
                    [delegate.HomeSearchArray replaceObjectAtIndex:13 withObject:[delegate.HomeSearchtempArray objectAtIndex:8]];
                    [delegate.HomeSearchArray replaceObjectAtIndex:14 withObject:[delegate.HomeSearchtempArray objectAtIndex:10]];
                    [delegate.HomeSearchArray replaceObjectAtIndex:24 withObject:[delegate.HomeSearchtempArray objectAtIndex:11]];
                    [delegate.HomeSearchArray replaceObjectAtIndex:25 withObject:[delegate.HomeSearchtempArray objectAtIndex:12]];
                    [delegate.HomeSearchArray replaceObjectAtIndex:18 withObject:[delegate.HomeSearchtempArray objectAtIndex:19]];
                    [delegate.HomeSearchArray replaceObjectAtIndex:19 withObject:[delegate.HomeSearchtempArray objectAtIndex:20]];
                    [delegate.HomeSearchArray replaceObjectAtIndex:20 withObject:[delegate.HomeSearchtempArray objectAtIndex:21]];
                    [delegate.HomeSearchArray replaceObjectAtIndex:21 withObject:[delegate.HomeSearchtempArray objectAtIndex:22]];
                    [delegate.HomeSearchArray replaceObjectAtIndex:22 withObject:[delegate.HomeSearchtempArray objectAtIndex:23]];
                    [delegate.HomeSearchArray replaceObjectAtIndex:23 withObject:[delegate.HomeSearchtempArray objectAtIndex:24]];
                    [HSUtility processFilterArray];

                    
                    if ([self.viewType isEqualToString:@"categorytab"]) {
                        [delegate.tabViewControllerObj.tabBarController selectTab:0];
                    }else{
                        [self.navigationController popViewControllerAnimated:YES];
                    }
                }
                [listTableview reloadData];
            }
        }
    }
}
#pragma  mark - Dealloc and memory Warning

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
}


- (void)dealloc {
    [MainView release];
    [listTableview release];
    [View release];
    [super dealloc];
}

//text field delegate
- (BOOL)textFieldShouldReturn:(UITextField *)textField{
    [textField resignFirstResponder];
    return YES;
}
-(BOOL)textFieldShouldClear:(UITextField *)textField
{
    textField.text = @"";
    [textField resignFirstResponder];
    [listArray  removeAllObjects];
    listArray = [listMainArray mutableCopy];
    [self checkListAvailability];
    return NO;
}
- (BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string {
    // NSLog(@"textfield %@ and replace string %ta@",textField,string);
    if ([listMainArray count]==0) {
    }else{
        NSString *newString = [textField.text stringByReplacingCharactersInRange:range withString:string];
        listTableview.hidden = NO;
        [listArray  removeAllObjects];// remove all data that belongs to previous search
        if([newString isEqualToString:@""]||newString ==nil){
            listTableview.hidden = NO;
            listArray = [listMainArray mutableCopy];
            [self checkListAvailability];
            return YES;
        }
        NSInteger counter = 0;
        for(NSDictionary *dict in listTempArray){
            NSString *name = [[NSString alloc] init];
            name = [dict valueForKey:@"sub_name"];
            NSRange check = [name rangeOfString:newString options:NSCaseInsensitiveSearch];
            if(check.location != NSNotFound)
                [listArray addObject:dict];
            counter++;
        }
        [self checkListAvailability];
    }
    return YES;
}

- (void)loadAdMobIntersBanner
{
//    //    admob1 = [[NSUserDefaults standardUserDefaults] objectForKey:@"interstitial_key"];
//    NSString *admob1 = @"ca-app-pub-3940256099942544/1033173712";
//    _interstitia = [[GADInterstitialAd alloc] initWithAdUnitID:admob1];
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

#pragma check User interest
-(void)checkListAvailability{
    if ([listArray count]==0) {
        [listTableview setHidden:YES];
    }else{
        [listTableview setHidden:NO];
        [listTableview reloadData];
    }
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
            [newDict setObject:[dict valueForKey:@"max_value"] forKey:@"sel_max_value"];
            [newDict setObject:[dict valueForKey:@"min_value"] forKey:@"sel_min_value"];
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
    
        [delegate.HomeSearchArray replaceObjectAtIndex:10 withObject:newArray];
        [delegate.HomeSearchArray replaceObjectAtIndex:11 withObject:filterArray];
}
@end
