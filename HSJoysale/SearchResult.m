//
//  SearchResult.m
//  HSJoysale
//
//  Created by HiatsoftMac1 on 15/06/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//

#import "SearchResult.h"
#import "ItemDetailPage.h"
#import "AdvanceSearchPage.h"

#import "CHTCollectionViewWaterfallCell.h"
#import "CHTCollectionViewWaterfallHeader.h"
#import "CHTCollectionViewWaterfallFooter.h"

#import "NSDate+DateMath.h"

#define CELL_IDENTIFIER @"WaterfallCell"
#define HEADER_IDENTIFIER @"WaterfallHeader"
#define FOOTER_IDENTIFIER @"WaterfallFooter"

@interface SearchResult ()

@property (nonatomic, strong) NSMutableArray *cellSizes;

@end

@implementation SearchResult

#pragma mark -View Did load

- (void)viewDidLoad {
    [super viewDidLoad];
    
    //Initialization
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    homePageArray = [[NSMutableArray alloc]initWithCapacity:0];
    
    //Appearance
    
    [self.tabBarController.tabBar setHidden:NO];
    [self.navigationController setNavigationBarHidden:NO];
    
    
    advanceSearchArray = [[NSMutableArray alloc]initWithCapacity:0];
    [advanceSearchArray addObject:@""];
    
    loadingErrorViewBG = [[UIView alloc]init];
    loadingErrorViewBG.frame = CGRectMake(0, 0, 320, 508);
    [loadingErrorViewBG setBackgroundColor:[UIColor clearColor]];
    [loadingErrorViewBG setHidden:YES];
    
    
    [self barButtonFunction];
    
    
    searchHistoryTable = [UITableView new];
    [searchHistoryTable setFrame:CGRectMake(0, 50, delegate.windowWidth, delegate.windowHeight-150)];
    [searchHistoryTable setDataSource:self];
    [searchHistoryTable setDelegate:self];
    [searchHistoryTable setSeparatorStyle:UITableViewCellSeparatorStyleNone];
    [self.view addSubview:searchHistoryTable];
    
    [searchHistoryTable reloadData];
    //Functionality
    
    [self viewAppearance];
    //Function call
    [self noItemFindFunction];
}
#pragma mark  appearance

- (void) viewAppearance{
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
}
- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    
}
-(void)viewWillAppear:(BOOL)animated{
    //    [delegate adminchecking];
    self.navigationController.view.backgroundColor = AppThemeColor;
    if (@available(iOS 13.0, *)) {
        self.navigationController.navigationBar.standardAppearance.backgroundColor = AppThemeColor;
    } else {
        // Fallback on earlier versions
    }
    [self.navigationController.navigationBar setBarTintColor:AppThemeColor];
    [self.navigationController.navigationBar setTranslucent:NO];
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }else{
        
        NSArray *searchArrays = [[NSArray alloc]init];
        
        if(![[[NSUserDefaults standardUserDefaults] objectForKey:@"Search_History"]  isEqual: @""] && [[NSUserDefaults standardUserDefaults] objectForKey:@"Search_History"] != nil)
        {
            searchArrays = [[NSUserDefaults standardUserDefaults] objectForKey:@"Search_History" ];
            
            NSLog(@"search array ==> %@", searchArrays);
            
            delegate.searchHistoryArray = [[searchArrays mutableCopy]autorelease];
        }
        else{
            
        }
        
        
   
    [searchHistoryTable reloadData];
        
    if( [delegate.deleteProduct isEqualToString:@"YES"] || [delegate.promoteProduct isEqualToString:@"YES"])
    {
        delegate.deleteProduct =@"";
        delegate.promoteProduct =@"";
        [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
    }
    [self setNeedsStatusBarAppearanceUpdate];
    
    //Appearance
   // [delegate.tabViewControllerObj.tabBarController showNewTabBar];
    [self.navigationController.navigationBar setBottomBorderColor:lineviewColor height:0];
    }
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
    [titleLabel setText:[delegate.languageDict valueForKey:@"search"]];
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
    
    searchTF = [[UITextField alloc] initWithFrame:CGRectMake(20, 5, delegate.windowWidth-40, 40)];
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
 //   searchTF.keyboardType = UIKeyboardTypeWebSearch;
    [searchView addSubview:searchTF];
   // [searchTF becomeFirstResponder];
    
    [self.view addSubview:searchView];
    if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
        searchTF.semanticContentAttribute = UISemanticContentAttributeForceRightToLeft;
        searchTF.textAlignment = NSTextAlignmentRight;
    }
    
}



#pragma mark TableViewDataSource
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView{
    return 2;
}
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    if(section==0){
        return [delegate.searchHistoryArray count];
    }else{
        if([delegate.searchHistoryArray count]!=0){
            return 1;
        }else{
            return 0;
        }
    }
}
-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    
    return 45;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString *simpleTableIdentifier = @"SimpleTableItem";
    
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:simpleTableIdentifier];
    
    if (cell == nil) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:simpleTableIdentifier];
    }
    [[cell.contentView subviews]makeObjectsPerformSelector:@selector(removeFromSuperview)];
    
    
    UIView *contentView = [UIView new];
    [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, 45)];
    [contentView setBackgroundColor:[UIColor whiteColor]];
    
    UIView *lineView = [UIView new];
    [lineView setFrame:CGRectMake(50, 44.5, delegate.windowWidth-65, 0.5)];
    [lineView setBackgroundColor:lineviewColor];
    [contentView addSubview:lineView];
    
    
    UIImageView *searchTypeImg = [UIImageView new];
    [searchTypeImg setFrame:CGRectMake(17.5, 17.5, 15, 15)];
    [contentView addSubview:searchTypeImg];
    
    UILabel *searchStrLbl = [UILabel new];
    [searchStrLbl setTextColor:LightTextColor];
    [searchStrLbl setFont:[UIFont fontWithName:appFontRegular size:17]];
    [searchStrLbl setFrame:CGRectMake(50, 17.5, delegate.windowWidth-70, 18)];
    [contentView addSubview:searchStrLbl];
    if(indexPath.section==0)
        
    {

        
        
        [searchTypeImg setImage:[UIImage imageNamed:@"clock.png"]];
//        [searchStrLbl setText:[delegate.searchHistoryArray objectAtIndex:indexPath.row]];
        [searchStrLbl setText:[delegate.searchHistoryArray objectAtIndex:[delegate.searchHistoryArray count]-indexPath.row-1]];
        
        
        
        
    }
    else{
        [searchTypeImg setImage:[UIImage imageNamed:@"close-gray.png"]];
        [searchStrLbl setText:[delegate.languageDict valueForKey:@"Clear History"]];
    }
    if([delegate.languageSelected isEqualToString:@"Arabic"]){
        [searchTypeImg setFrame:CGRectMake(delegate.windowWidth-30, 17.5, 15, 15)];
        [searchStrLbl setFrame:CGRectMake(10, 15, delegate.windowWidth-55, 15)];
        [searchStrLbl setTextAlignment:NSTextAlignmentRight];
    }
    [cell.contentView addSubview:contentView];
    
    
    return cell;
}




#pragma mark Tableview Delegate

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    [self.view endEditing:YES];
    delegate.advancesearchFlag = YES;
    
    if (indexPath.section==0)
    {
//        [delegate.HomeSearchArray replaceObjectAtIndex:8 withObject:[delegate.searchHistoryArray objectAtIndex:indexPath.row]];
        [delegate.HomeSearchArray replaceObjectAtIndex:8 withObject:[delegate.searchHistoryArray objectAtIndex:[delegate.searchHistoryArray count]-indexPath.row-1]];
        [self.navigationController popViewControllerAnimated:YES];
    }
    else
    {
        [delegate.searchHistoryArray removeAllObjects];
        [[NSUserDefaults standardUserDefaults] removeObjectForKey:@"Search_History"];
        [searchHistoryTable reloadData];
        [delegate.HomeSearchArray replaceObjectAtIndex:8 withObject:@""];
    }
    
    
}

#pragma textfield delegate
- (BOOL)textFieldShouldReturn:(UITextField *)textField{
//    [advanceSearchArray replaceObjectAtIndex:0 withObject:textField.text];
//    delegate.advancesearchFlag = YES;
//    [delegate.HomeSearchArray replaceObjectAtIndex:8 withObject:textField.text];
//    if (![textField.text isEqualToString:@""])
//    {
//        [delegate.searchHistoryArray addObject:textField.text];
//        [searchHistoryTable reloadData];
//    }
    [textField resignFirstResponder];
//    [self.navigationController popViewControllerAnimated:YES];
    return YES;
}

- (void)textFieldDidEndEditing:(UITextField *)textField {
    [advanceSearchArray replaceObjectAtIndex:0 withObject:textField.text];
    delegate.advancesearchFlag = YES;
    [delegate.HomeSearchArray replaceObjectAtIndex:8 withObject:textField.text];
    if (![textField.text isEqualToString:@""])
    {
        [delegate.searchHistoryArray addObject:textField.text];
        
        [searchHistoryTable reloadData];
        [textField resignFirstResponder];
        
        [[NSUserDefaults standardUserDefaults] setObject:delegate.searchHistoryArray forKey:@"Search_History"];
        
        NSLog(@"history= %@",delegate.searchHistoryArray);
        NSLog(@"%@", [[NSUserDefaults standardUserDefaults] valueForKey:@"Search_History" ]);
        [self.navigationController popViewControllerAnimated:YES];
    }
   
    
  
}
#pragma mark - Loading Progresswheel Initialize

-(void) loadingIndicator
{
    _multiColorLoader=[[BLMultiColorLoader alloc]init];
    _multiColorLoader.lineWidth = 4.0;
    _multiColorLoader.colorArray = [NSArray arrayWithObjects:JoysaleColor, nil];
    [_multiColorLoader setFrame:CGRectMake((delegate.windowWidth-15)/2, (delegate.windowHeight-50)/2, 30, 30)];
    [_multiColorLoader startAnimation];
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
    [self.view addSubview:_multiColorLoader];
}

#pragma mark  Start and stop Loader

-(void) startLoadig
{
    [_multiColorLoader setHidden:NO];
    [_multiColorLoader startAnimation];
    [loadingErrorViewBG setHidden:YES];
}

-(void) stopLoading
{
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
    [refreshControl endRefreshing];
}

#pragma mark - If no data in parsing it show alert

-(void) noItemFindFunction
{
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
    [noItemFindLabel setText:[delegate.languageDict objectForKey:@"noItemfound"]];
    [noItemFindLabel setTextColor:NoItemFindColor];
    [noItemFindLabel setFont:[UIFont fontWithName:appFontBold size:16]];
    [loadingErrorViewBG addSubview:noItemFindLabel];
    noItemFindLabel.frame = CGRectMake(delegate.windowWidth/2-125,sorryTextLabel.frame.size.height+sorryTextLabel.frame.origin.y,250,30);
    [noItemFindLabel setTextAlignment:NSTextAlignmentCenter];
    
    [self.view addSubview:loadingErrorViewBG];
}



#pragma mark - Reset and Cancel Button Clicked


- (void)backBtnTapped
{
    [searchTF resignFirstResponder];
    delegate.searchtap = YES;
    [self.navigationController popViewControllerAnimated:YES];
}



-(void)advanceSearchTapped
{
    
    delegate.advancesearchFlag = YES;
    AdvanceSearchPage * advanceSearchPageObj = [[AdvanceSearchPage alloc]initWithNibName:@"AdvanceSearchPage" bundle:nil];
    [self.navigationController pushViewController:advanceSearchPageObj animated:YES];
    [advanceSearchPageObj release];
}



#pragma  mark - Dealloc and memory Warning

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
}

- (void)dealloc {

    [super dealloc];
}

@end


