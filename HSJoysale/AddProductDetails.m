//
//  AddProductDetails.m
//  HSJoysale
//
//  Created by BTMANI on 17/07/15.
//  Copyright © 2016 Hitasoft. All rights reserved.
//1

#import "AddProductDetails.h"
#import "AppDelegate.h"
#import "AddproductCategory.h"
#import "AddproductCondition.h"
#import "createPromotion.h"
#import "ItemDetailPage.h"
#import "PKImagePickerViewController.h"
#import "JSON.h"
#import "NSString+HTML.h"
#import "PickLocation.h"
#import "ZSSRichTextEditor.h"


//For table view
#define placeholderFont [UIFont fontWithName:appFontRegular size:15]
#define textFont [UIFont fontWithName:appFontRegular size:15]
#define titleFont [UIFont fontWithName:appFontRegular size:17]
#define desFont [UIFont fontWithName:appFontRegular size:17]

#define ACCEPTABLE_CHARACTERS @" ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_."
#import "ParentFilterPage.h"
#import "ChildFilterPage.h"




@interface AddProductDetails () <UITextViewDelegate>

//Add photo page
@property (nonatomic,strong) PKImagePickerViewController *imagePicker;


@end
@implementation AddProductDetails


- (void)viewDidLoad {
    [super viewDidLoad];
    
    
    @try {
        NSLog(@"recived");
       

       
        //Initialization
        delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
        
        
        if (delegate.editFlag){
            if (delegate.showedit_product_interstitial_adsFlag){
                adkey =  delegate.edit_product_interstitial_ads_key;
                [self loadAdMobIntersBannerAd];
            }
        }else{
            if (delegate.showadd_product_interstitial_adsFlag){
                adkey = delegate.add_product_interstitial_ads_key;
                [self loadAdMobIntersBannerAd];
            }
        }
        
        filterArray = [[NSMutableArray alloc]init];
        //        [self richTextView];
        
        
        self.imagePicker = [[PKImagePickerViewController alloc]init];
        
        //Appearance
        [self.view setBackgroundColor:BackGroundColor];
        
        statusBarView = [UIView new];
        [statusBarView setFrame:CGRectMake(0, -64, delegate.windowWidth, 20)];
        if(is_iPhoneX)
        {
            [statusBarView setFrame:CGRectMake(0, -145, delegate.windowWidth, 44)];
            
        }
        [statusBarView setBackgroundColor:AppThemeColor];
        [self.view addSubview:statusBarView];
        
        
        [postBtn setUserInteractionEnabled:YES];
        [addproductTableView setUserInteractionEnabled:YES];
        [backBtn setUserInteractionEnabled:YES];
        [Laterbtn setUserInteractionEnabled:YES];
        [Laterbtn setUserInteractionEnabled:YES];
        
        //Properties
        
        
        [mainView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-65)];
        
        if (is_iPhoneX) {
            [addproductTableView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-160)];
        }else{
            [addproductTableView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-125)];
        }
        [addproductTableView setBackgroundColor:BackGroundColor];
        [addproductTableView setTag:1000];
        
        UITapGestureRecognizer *tapRecognizer = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapRecognizerTapped:)];
        [addproductTableView addGestureRecognizer:tapRecognizer];
        [tapRecognizer setNumberOfTapsRequired:1];
        
        if (is_iPhoneX) {
            [BottomView  setFrame:CGRectMake(0, delegate.windowHeight-160,delegate.windowWidth, 80)];
        }else{
            [BottomView  setFrame:CGRectMake(0, delegate.windowHeight-124,delegate.windowWidth, 60)];
        }
        [BottomView setBackgroundColor:whitecolor];
        BottomView.layer.masksToBounds = NO;
        [BottomView addSubview:postBtn];
        [BottomView addSubview:Laterbtn];
        
        [Laterbtn setFrame:CGRectMake(5, 10, (delegate.windowWidth/2)-7.5, 40)];
        Laterbtn.layer.borderWidth = 1;
        //        Laterbtn.layer.borderColor = AppThemeColor.CGColor;
        Laterbtn.layer.cornerRadius=4;
        Laterbtn.layer.masksToBounds=YES;
        [Laterbtn setBackgroundColor:whitecolor];
        [Laterbtn.titleLabel setFont:ButtonFont];
        [postBtn setFrame:CGRectMake((delegate.windowWidth/2)+2.5, 10, (delegate.windowWidth/2)-7.5, 40)];
        postBtn.layer.borderWidth = 1;
        postBtn.layer.borderColor = AppThemeColor.CGColor;
        postBtn.layer.cornerRadius=4;
        postBtn.layer.masksToBounds=YES;
        [postBtn.titleLabel setFont:ButtonFont];
        [postBtn setTitle:[delegate.languageDict objectForKey:@"post"] forState:UIControlStateNormal];
        [Laterbtn setTitle:[delegate.languageDict objectForKey:@"cancel"] forState:UIControlStateNormal];
        [postBtn setBackgroundColor:AppThemeColor];
        [Laterbtn setTitleColor:AppThemeColor forState:UIControlStateNormal];
        [postBtn setTitleColor:whitecolor forState:UIControlStateNormal];
        numberToolbar = [[UIToolbar alloc]initWithFrame:CGRectMake(0, 0, self.view.bounds.size.width, 44)];
        numberToolbar.barTintColor=AppThemeColor;
        [numberToolbar sizeToFit];
        
        UIBarButtonItem *flex = [[[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFlexibleSpace target:self action:nil] autorelease];
        
        UIBarButtonItem *rightButton = [[UIBarButtonItem alloc]initWithTitle:[delegate.languageDict objectForKey:@"Done"] style:UIBarButtonItemStylePlain target:self action:@selector(doneWithNumberPad)];
        [rightButton setTitleTextAttributes:[NSDictionary dictionaryWithObjectsAndKeys:
                                             [UIFont fontWithName:appFontBold size:17.0], NSFontAttributeName,
                                             whitecolor, NSForegroundColorAttributeName,
                                             nil] forState:UIControlStateNormal];
        numberToolbar.items = [NSArray arrayWithObjects:flex, rightButton, nil];
        
        
        //Fuctionalities :
        item_id =0;
        
        //Initialization
        responseStr = [[NSMutableArray alloc]initWithCapacity:0];
        responsebucketStr = [[NSMutableArray alloc]initWithCapacity:0];
        //      [delegate adminchecking];
        //Reset array
        priceIndicator = [[UILabel alloc]init];
        
        [delegate.postProductArray replaceObjectAtIndex:0 withObject:@""];
        [delegate.postProductArray replaceObjectAtIndex:1 withObject:@""];
        [delegate.postProductArray replaceObjectAtIndex:2 withObject:@""];
        [delegate.postProductArray replaceObjectAtIndex:3 withObject:@""];
        [delegate.postProductArray replaceObjectAtIndex:4 withObject:@""];
        [delegate.postProductArray replaceObjectAtIndex:5 withObject:[[[delegate.addcategoryFilterDict objectForKey:@"currency"]objectAtIndex:0]objectForKey:@"symbol"]];
        [delegate.postProductArray replaceObjectAtIndex:6 withObject:@""];
        [delegate.postProductArray replaceObjectAtIndex:7 withObject:@""];
        [delegate.postProductArray replaceObjectAtIndex:8 withObject:@"No"];
        [delegate.postProductArray replaceObjectAtIndex:9 withObject:@"No"];
        [delegate.postProductArray replaceObjectAtIndex:12 withObject:@"No"];
        [delegate.postProductArray replaceObjectAtIndex:13 withObject:@""];
        [delegate.postProductArray replaceObjectAtIndex:14 withObject:@""];
        [delegate.postProductArray replaceObjectAtIndex:15 withObject:@""];
        [delegate.postProductArray replaceObjectAtIndex:16 withObject:filterArray];
        [delegate.postProductArray replaceObjectAtIndex:17 withObject:@""];
        [delegate.postProductArray replaceObjectAtIndex:18 withObject:@""];
        [delegate.postProductArray replaceObjectAtIndex:19 withObject:@""];//sub category name
        //        [delegate.postProductArray replaceObjectAtIndex:22 withObject:@""];//item condition id
        [delegate.postProductArray replaceObjectAtIndex:21 withObject:@""];//sub category name
        [delegate.postProductArray replaceObjectAtIndex:22 withObject:@""];//sub category name
        
        //        if([[NSUserDefaults standardUserDefaults] objectForKey:@"search_temp_address"])
        //        {
        //            [delegate.postProductArray replaceObjectAtIndex:7 withObject:[NSString stringWithFormat:@"%@",[[NSUserDefaults standardUserDefaults] objectForKey:@"search_temp_address"]]];
        //            [delegate.postProductArray replaceObjectAtIndex:10 withObject:[NSString stringWithFormat:@"%@",[[NSUserDefaults standardUserDefaults] objectForKey:@"search_temp_lat"]]];
        //            [delegate.postProductArray replaceObjectAtIndex:11 withObject:[NSString stringWithFormat:@"%@",[[NSUserDefaults standardUserDefaults] objectForKey:@"search_temp_lng"]]];
        //        }
        
        if (delegate.currentlatitude!=0)
        {
            [delegate.postProductArray replaceObjectAtIndex:7 withObject:[NSString stringWithFormat:@"%@",[delegate.selectedLocationArray objectAtIndex:2]]];
            [delegate.postProductArray replaceObjectAtIndex:10 withObject:[NSString stringWithFormat:@"%@",[delegate.selectedLocationArray objectAtIndex:0]]];
            [delegate.postProductArray replaceObjectAtIndex:11 withObject:[NSString stringWithFormat:@"%@",[delegate.selectedLocationArray objectAtIndex:1]]];
        }
        
        if([[[[NSUserDefaults standardUserDefaults]objectForKey:@"location"]objectAtIndex:6] isEqualToString:@"WorldWide"]){
            if(![[[[NSUserDefaults standardUserDefaults]objectForKey:@"location"]objectAtIndex:3] isEqualToString:@""] && ![[[[NSUserDefaults standardUserDefaults]objectForKey:@"location"]objectAtIndex:3] isEqualToString:@"0"]){
                [delegate.postProductArray replaceObjectAtIndex:7 withObject:[NSString stringWithFormat:@"%@",[[[NSUserDefaults standardUserDefaults]objectForKey:@"location"]objectAtIndex:5]]];
                [delegate.postProductArray replaceObjectAtIndex:10 withObject:[NSString stringWithFormat:@"%@",[[[NSUserDefaults standardUserDefaults]objectForKey:@"location"]objectAtIndex:3]]];
                [delegate.postProductArray replaceObjectAtIndex:11 withObject:[NSString stringWithFormat:@"%@",[[[NSUserDefaults standardUserDefaults]objectForKey:@"location"]objectAtIndex:4]]];
            }
        }else if([[[[NSUserDefaults standardUserDefaults]objectForKey:@"location"]objectAtIndex:6] isEqualToString:@"setLocation"]){
            [delegate.postProductArray replaceObjectAtIndex:7 withObject:[NSString stringWithFormat:@"%@",[[[NSUserDefaults standardUserDefaults]objectForKey:@"choosedDataArray"]objectAtIndex:2]]];
            [delegate.postProductArray replaceObjectAtIndex:10 withObject:[NSString stringWithFormat:@"%@",[[[NSUserDefaults standardUserDefaults]objectForKey:@"choosedDataArray"]objectAtIndex:0]]];
            [delegate.postProductArray replaceObjectAtIndex:11 withObject:[NSString stringWithFormat:@"%@",[[[NSUserDefaults standardUserDefaults]objectForKey:@"choosedDataArray"]objectAtIndex:1]]];
        }
        
        freeProduct = NO;
        
        delegate.location_address = @"WorldWide";
        delegate.location_lat = 0;
        delegate.location_lng = 0;
        
        
        
        
        if (delegate.editFlag)
        {
            
            NSLog(@"detailArray:%@",[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]);
            
            delegate.location_address = [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"location"];
            delegate.location_lat = [[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"latitude"]floatValue];
            delegate.location_lng = [[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"longitude"]floatValue];
            
            
            NSAttributedString *attributedString = [[NSAttributedString alloc]
                                                    initWithData: [[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"item_description"] dataUsingEncoding:NSUnicodeStringEncoding]
                                                    options: @{ NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType }
                                                    documentAttributes: nil
                                                    error: nil
            ];
            editorContentHeight = [self heightForAttributedString:attributedString maxWidth:delegate.windowWidth-20]*2;
            [delegate.postProductArray replaceObjectAtIndex:0 withObject:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"category_id"]];
            [delegate.postProductArray replaceObjectAtIndex:1 withObject:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"subcat_id"]];
            [delegate.postProductArray replaceObjectAtIndex:2 withObject:[delegate attributestringtostring:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"item_title"]]];
            [delegate.postProductArray replaceObjectAtIndex:21 withObject:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"child_category_id"]];//sub category name
            [delegate.postProductArray replaceObjectAtIndex:22 withObject:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"child_category_name"]];//sub category name
            
            NSLog(@"%@",[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]);
            //            [delegate.postProductArray replaceObjectAtIndex:3 withObject:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"item_description"]];
            [delegate.postProductArray replaceObjectAtIndex:3 withObject:attributedString.string];
            
            [delegate.postProductArray replaceObjectAtIndex:4 withObject:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"price"]];
            [delegate.postProductArray replaceObjectAtIndex:6 withObject:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"item_condition"]];
            //            self.editorLoaded = TRUE;
            //            [self setHTML:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"item_description"]];
            //            [self.editorView loadHTMLString:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"item_description"] baseURL:self.baseURL];
            
            
            [delegate.postProductArray replaceObjectAtIndex:7 withObject:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"location"]];
            [delegate.postProductArray replaceObjectAtIndex:10 withObject:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"latitude"]];
            [delegate.postProductArray replaceObjectAtIndex:11 withObject:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"longitude"]];
            [delegate.postProductArray replaceObjectAtIndex:15 withObject:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"country_id"]];
            if ([[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"child_category_name"] isEqual:[NSNull null]]){
                [delegate.postProductArray replaceObjectAtIndex:20 withObject:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"child_category_id"]];
                [delegate.postProductArray replaceObjectAtIndex:21 withObject:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"child_category_name"]];
            }
            [delegate.postProductArray replaceObjectAtIndex:22 withObject:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"category_name"]];
            delegate.posted_type = [delegate.postProductArray objectAtIndex:22];
            NSArray * categoryArray = [delegate.addcategoryFilterDict objectForKey:@"category"];
            NSLog(@"catgarr113 %@",categoryArray);
            NSMutableArray * selectedFilter = [[NSMutableArray alloc] init];
            NSMutableArray * subCategory = [[NSMutableArray alloc] init];
            NSMutableArray * childCategory = [[NSMutableArray alloc] init];
            NSMutableArray * selectedFilterone = [[NSMutableArray alloc] init];
            
            for (NSDictionary * categoryDict in categoryArray) {
                NSString * category_id = [NSString stringWithFormat:@"%@",[categoryDict valueForKey:@"category_id"]];
                NSString * selected_category_id = [NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"category_id"]];
                if ([category_id isEqualToString:selected_category_id]) {
                    [selectedFilter addObjectsFromArray:[categoryDict valueForKey:@"filters"]];
                    [subCategory addObjectsFromArray:[categoryDict valueForKey:@"subcategory"]];
                  
                    NSLog(@"subcategory123 %@",subCategory);
                    NSLog(@"subcategory124 %@",selectedFilter);
                    if (subCategory.count == 0) {
                        break;
                    }
                    for (NSDictionary * subCategoryDict in subCategory) { // add subcategory filters
                        NSLog(@"subch1");
                        NSString * sub_id = [NSString stringWithFormat:@"%@",[subCategoryDict valueForKey:@"sub_id"]];
                        NSString * selected_subid = [NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"subcat_id"]];
                        NSLog(@"subCategoryDict123 %@",subCategoryDict);
                        NSLog(@"sub_id123 %@",sub_id);
                        NSLog(@"selected_subid123 %@",selected_subid);
                        if ([sub_id isEqualToString:selected_subid]) {
                            NSLog(@"subch2");
                            [delegate.postProductArray replaceObjectAtIndex:19 withObject:[subCategoryDict valueForKey:@"sub_name"]];
                            NSLog(@"sub_name123 %@",[subCategoryDict valueForKey:@"sub_name"]);
                            [selectedFilter addObjectsFromArray:[subCategoryDict valueForKey:@"filters"]];
                            [childCategory addObjectsFromArray:[subCategoryDict valueForKey:@"child_category"]];
                            NSLog(@"subcategory457 %@",[subCategoryDict valueForKey:@"filters"]);
                            if ([childCategory count] == 0) {
                                break;
                            }else{
                                NSLog(@"subch3");
                                for (NSDictionary * childCategoryDict in childCategory) { //add child category filters
                                    NSLog(@"subch4");
                                    NSString * child_id = [NSString stringWithFormat:@"%@",[childCategoryDict valueForKey:@"child_id"]];
                                    NSString * selected_child_id = [NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"child_category_id"]];
                                    if ([child_id isEqualToString:selected_child_id]) {
                                        NSLog(@"subch5");
                                        [selectedFilter addObjectsFromArray:[childCategoryDict valueForKey:@"filters"]];
                                        NSLog(@"subcategory125 %@",[childCategoryDict valueForKey:@"filters"]);
                                        break;
                                    }
                                }
                            }
                        }
                    }
                    
                    
                }
            }
            [delegate.postProductArray replaceObjectAtIndex:16 withObject:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"filters"]]; //filter params
            [delegate.postProductArray replaceObjectAtIndex:17 withObject:selectedFilter]; //filter
            NSLog(@"postProductArray12345 %@",selectedFilter);
            
            [delegate.postProductArray replaceObjectAtIndex:18 withObject:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"youtube_link"]];
            if([[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"exchange_buy"] uppercaseString] isEqualToString:@"1"]){
                [delegate.postProductArray replaceObjectAtIndex:8 withObject:@"Yes"];
            }else{
                [delegate.postProductArray replaceObjectAtIndex:8 withObject:@"No"];
            }
            
            if([[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"make_offer"] uppercaseString] isEqualToString:@"1"]){
                [delegate.postProductArray replaceObjectAtIndex:9 withObject:@"Yes"];
            }else{
                [delegate.postProductArray replaceObjectAtIndex:9 withObject:@"No"];
            }
            if(delegate.buynowModuleFlag){
                if([[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"instant_buy"] uppercaseString] isEqualToString:@"1"]){
                    [delegate.postProductArray replaceObjectAtIndex:12 withObject:@"Yes"];
                    [delegate.postProductArray replaceObjectAtIndex:13 withObject:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"paypal_id"]];
                    [delegate.postProductArray replaceObjectAtIndex:14 withObject:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"shipping_cost"]];
                }else{
                    [delegate.postProductArray replaceObjectAtIndex:12 withObject:@"No"];
                    [delegate.postProductArray replaceObjectAtIndex:13 withObject:@""];
                    [delegate.postProductArray replaceObjectAtIndex:14 withObject:@""];
                }
                if([[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"price"]intValue]==0)
                {
                    freeProduct = YES;
                    [delegate.postProductArray replaceObjectAtIndex:4 withObject:@""];
                    [delegate.postProductArray replaceObjectAtIndex:12 withObject:@"No"];
                }else{
                    NSArray * currency = [[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"currency_code"] componentsSeparatedByString:@"-"];
                    NSString * currencyformat = [NSString stringWithFormat:@"%@-%@",[currency objectAtIndex:1],[currency objectAtIndex:0]];
                    [delegate.postProductArray replaceObjectAtIndex:5 withObject:currencyformat];
                }
            }
            [delegate.addProductPhotos removeAllObjects];
            if([[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"photos"] count]>=1){
                [delegate.addProductPhotos addObjectsFromArray:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"photos"]];
            }
            [delegate.postProductArray replaceObjectAtIndex:20 withObject:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"show_location"]];
            
        }
        else
        {
            editorContentHeight = 90;
        }
        [self performSelectorOnMainThread:@selector(defaultDataParsing) withObject:nil waitUntilDone:YES];
        
        //FunctionCall
        [self loadingIndicator];
        [self pickerSetting];
        
        
    } @catch (NSException *exception) {
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                     message:@"Oops someThing Went Wrong, Check your internet connection"
                                     preferredStyle:UIAlertControllerStyleAlert];
        
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
        }];
        [alert addAction:yesButton];
        [self presentViewController:alert animated:YES completion:nil];
        
        
    } @finally {
    }
    
    [self barButtonFunction];
}
/*
 -(void)richTextView{
 NSString *customCSS = @"";
 [self setCSS:customCSS];
 self.alwaysShowToolbar = YES;
 self.receiveEditorDidChangeEvents = YES;
 // Export HTML
 self.shouldShowKeyboard = NO;
 // Set the HTML contents of the editor
 [self setPlaceholder:[delegate.languageDict objectForKey:@"describe_your_listing"]];
 self.sourceView.delegate = self;
 }
 
 
 - (void)editorDidChangeWithText:(NSString *)text andHTML:(NSString *)html {
 
 NSLog(@"Text Has Changed: %@", text);
 
 NSLog(@"HTML Has Changed: %@", html);
 
 [delegate.postProductArray replaceObjectAtIndex:3 withObject:html];
 
 
 }
 
 - (void)hashtagRecognizedWithWord:(NSString *)word {
 
 NSLog(@"Hashtag has been recognized: %@", word);
 
 }
 
 - (void)mentionRecognizedWithWord:(NSString *)word {
 
 NSLog(@"Mention has been recognized: %@", word);
 
 }*/

#pragma mark Attribute string size calculation

- (CGFloat)heightForAttributedString:(NSAttributedString *)text maxWidth:(CGFloat)maxWidth {
    if ([text isKindOfClass:[NSString class]] && !text.length) {
        // no text means no height
        return 0;
    }
    
    NSStringDrawingOptions options = NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading;
    CGSize size = [text boundingRectWithSize:CGSizeMake(maxWidth, CGFLOAT_MAX) options:options context:nil].size;
    
    CGFloat height = ceilf(size.height) + 1; // add 1 point as padding
    
    return height;
}

#pragma mark - View will Appear

- (UIStatusBarStyle)preferredStatusBarStyle
{
    
    return UIStatusBarStyleLightContent;
}
-(void)viewWillAppear:(BOOL)animated
{
    
    [self setNeedsStatusBarAppearanceUpdate];
//    NSLog(@"editImageFlag value is: %@", delegate.superstr);
    self.navigationController.view.backgroundColor = AppThemeColor;
    if (@available(iOS 13.0, *)) {
        self.navigationController.navigationBar.standardAppearance.backgroundColor = AppThemeColor;
    } else {
        // Fallback on earlier versions
    }
    [self.navigationController.navigationBar setBarTintColor:AppThemeColor];
    [self.navigationController.navigationBar setTranslucent:NO];
    [self.view.layer setMasksToBounds:YES];
    
    [postBtn setUserInteractionEnabled:YES];
    [addproductTableView setUserInteractionEnabled:YES];
    [backBtn setUserInteractionEnabled:YES];
    [Laterbtn setUserInteractionEnabled:YES];
    
    //Add observers for keyboard showing or hiding notifications
    if([[NSUserDefaults standardUserDefaults]objectForKey:@"addchoosedDataArray"] != (NSString*)[NSNull null] && [[NSUserDefaults standardUserDefaults]objectForKey:@"addchoosedDataArray"] != nil){
        [delegate.postProductArray replaceObjectAtIndex:7 withObject:[NSString stringWithFormat:@"%@",[[[NSUserDefaults standardUserDefaults]objectForKey:@"addchoosedDataArray"]objectAtIndex:2]]];
        [delegate.postProductArray replaceObjectAtIndex:10 withObject:[NSString stringWithFormat:@"%@",[[[NSUserDefaults standardUserDefaults]objectForKey:@"addchoosedDataArray"]objectAtIndex:0]]];
        [delegate.postProductArray replaceObjectAtIndex:11 withObject:[NSString stringWithFormat:@"%@",[[[NSUserDefaults standardUserDefaults]objectForKey:@"addchoosedDataArray"]objectAtIndex:1]]];
    }
    //Appearance
    [self.navigationController setNavigationBarHidden:NO];
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [addproductTableView reloadData];
    
    //    [self performSelector:@selector(dismissKeyboard) withObject:nil afterDelay:0.6];
    
}
#pragma mark - View Will Disappear Section
- (void)viewWillDisappear:(BOOL)animated {
    
    [super viewWillDisappear:animated];
    
}

#pragma mark - Loading Progresswheel Initialize

-(void) loadingIndicator
{
    _multiColorLoader=[[BLMultiColorLoader alloc]init];
    _multiColorLoader.lineWidth = 4.0;
    _multiColorLoader.colorArray = [NSArray arrayWithObjects:JoysaleColor, nil];
    [_multiColorLoader setFrame:CGRectMake((delegate.windowWidth/2)-15, (delegate.windowHeight-150)/2, 30, 30)];
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
    [self.view bringSubviewToFront:_multiColorLoader];
    [self.view addSubview:_multiColorLoader];
}

-(void) startLoading
{
    [_multiColorLoader setHidden:NO];
    [_multiColorLoader startAnimation];
    //        [delegate.window setUserInteractionEnabled:NO];
}

-(void) stopLoading
{
    //    [delegate.window setUserInteractionEnabled:YES];
    [_multiColorLoader setHidden:YES];
}

#pragma mark - Navigation Items

-(void) barButtonFunction
{
    self.navigationController.navigationBar.tintColor = AppThemeColor;
    UIView * leftNaviNaviButtonView = [[UIView alloc] initWithFrame:CGRectMake(0, 0,delegate.windowWidth, 44)];
    [leftNaviNaviButtonView setBackgroundColor:AppThemeColor];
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
    [backBtn addTarget:self action:@selector(backBtnClicked) forControlEvents:UIControlEventTouchUpInside];
    [leftNaviNaviButtonView addSubview:backBtn];
    
    //    backBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    //    [backBtn setBackgroundColor:clearcolor];
    //    [backBtn setFrame:CGRectMake(0+[HSUtility adjustablePadding],2,45,40)];
    //    backBtn.imageEdgeInsets = UIEdgeInsetsMake(8, 0, 8, 0);
    //    [backBtn setImage:[UIImage imageNamed:@"back_btn.png"] forState:UIControlStateNormal];
    //    [backBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    //    [backBtn addTarget:self action:@selector(backBtnClicked) forControlEvents:UIControlEventTouchUpInside];
    //    [leftNaviNaviButtonView addSubview:backBtn];
    
    
    UILabel * titleLabel = [[[UILabel alloc]init]autorelease];
    [titleLabel setText:[delegate.languageDict objectForKey:@"add_your_stuff"]];
    [titleLabel setTextColor:whitecolor];
    [titleLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
    [titleLabel setFrame:CGRectMake(50+[HSUtility adjustablePadding],7,delegate.windowWidth-100,30)];
    [leftNaviNaviButtonView addSubview:titleLabel];
    [titleLabel setTextAlignment:NSTextAlignmentCenter];
    
    [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:leftNaviNaviButtonView]autorelease], nil]];
    [leftNaviNaviButtonView release];
}

#pragma mark  back Button Clicked

-(void)backBtnClicked
{
    if(delegate.editFlag){
        delegate.editImageFlag = YES;
        [[NSUserDefaults standardUserDefaults] setValue:@"" forKey:@"view_from"];
        [delegate.imageCapturedArray removeAllObjects];
        [self.navigationController popViewControllerAnimated:YES];
    }else{
        [self redirecttoMain];
    }
}

#pragma mark - Load InterstitialAd
- (void)loadAdMobIntersBannerAd
{
    
    GADRequest *request = [GADRequest request];
    //    [GADInterstitialAd loadWithAdUnitID: @"ca-app-pub-3940256099942544/4411468910" //Test Key
    [GADInterstitialAd loadWithAdUnitID: adkey
                                request:request
                      completionHandler:^(GADInterstitialAd *ad, NSError *error) {
        if (error) {
            //NSLog(@"Failed to load interstitial ad with error: %@", [error localizedDescription]);
            return;
        }
        self.interstitial = ad;
        self.interstitial.fullScreenContentDelegate = self;
        [_interstitial presentFromRootViewController:self];
        
    }];
    
}
- (void)interstitialDidReceiveAd:(GADInterstitialAd *)ad
{
    [_interstitial presentFromRootViewController:self];
}
- (void)interstitialDidDismissScreen:(GADInterstitialAd *)interstitial {
    NSLog(@"interstitialWillDismissScreen");
}
/// Tells the delegate that the ad failed to present full screen content.
- (void)ad:(nonnull id<GADFullScreenPresentingAd>)ad
didFailToPresentFullScreenContentWithError:(nonnull NSError *)error {
    NSLog(@"Ad did fail to present full screen content.");
}

/// Tells the delegate that the ad presented full screen content.
- (void)adDidPresentFullScreenContent:(nonnull id<GADFullScreenPresentingAd>)ad {
    //NSLog(@"Ad did present full screen content.");
}

/// Tells the delegate that the ad dismissed full screen content.
- (void)adDidDismissFullScreenContent:(nonnull id<GADFullScreenPresentingAd>)ad {
    //ad dismissed
    NSLog(@"Ad dismissed successfully");
    [self.popup setHidden:YES];
}

#pragma mark - TableViewDataSource
-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    if(delegate.buynowModuleFlag)
    {
        return 7;
    }
    else
    {
        return 6;
    }
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return 1;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    
    if(tableView.tag==1000){
        if(indexPath.section==0){
            //For image scroll
            return 105;
        }
        if(indexPath.section==1){
            //Product title and description
            return 147;
        }
        
        if(indexPath.section==2)
        {
            //Giving Away
            if (adminFree){
                return 60;
            }
            else if (delegate.editFlag&&freeProduct&&!adminFree){
                return 60;
            }
            else if (!adminFree&&!freeProduct)
            {
                return 0;
            }
            
        }
        if(indexPath.section==3){
            
            if (freeProduct)
            {
                if ([[delegate.postProductArray objectAtIndex:16] count] != 0) {
                    return 120+([[delegate.postProductArray objectAtIndex:16] count]*50);
                }
                return 128+([[delegate.postProductArray objectAtIndex:16] count]*50);
            }
            else
            {
                if ([[delegate.postProductArray objectAtIndex:16] count] != 0) {
                    return 170+([[delegate.postProductArray objectAtIndex:16] count]*50);
                }
                return 178+([[delegate.postProductArray objectAtIndex:16] count]*50);
            }
        }
        
        if(indexPath.section==4){
            
            //Product condition,exchange buy, fixed price
            BOOL productCondition=NO;
            BOOL exchangeBuy=NO;
            BOOL fixedBuy=NO;
            for(int i=0;i<[[delegate.addcategoryFilterDict objectForKey:@"category"] count];i++){
                if ([[NSString stringWithFormat:@"%@",[delegate.postProductArray objectAtIndex:0]] isEqualToString:[[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"category_id"]]) {
                    if([[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"product_condition"] != [NSNull null]){
                        if([[[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"product_condition"] isEqualToString:@"enable"]){
                            productCondition=YES;
                        }}
                    if([[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"exchange_buy"] != [NSNull null]){
                        if([[[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"exchange_buy"] isEqualToString:@"enable"] && delegate.exchangeModuleFlag){
                            exchangeBuy=YES;
                        }
                    }
                    if([[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"make_offer"] != [NSNull null]){
                        if([[[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"make_offer"] isEqualToString:@"enable"]){
                            fixedBuy=YES;
                        }
                    }
                }
            }
            if (freeProduct)
            {
                fixedBuy = NO;
            }
            CGFloat height=0;
            if(productCondition){
                height+=50;
            }if(exchangeBuy){
                height+=50;
            }if(fixedBuy){
                height+=50;
            }
            if(height==0){
                return 0;
            }
            return height+10;
        }
        if(indexPath.section==5){
            //instant_buy
            BOOL instant_buy=NO;
            for(int i=0;i<[[delegate.addcategoryFilterDict objectForKey:@"category"] count];i++){
                
                if ([[NSString stringWithFormat:@"%@",[delegate.postProductArray objectAtIndex:0]] isEqualToString:[[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"category_id"]]) {
                    if([[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"instant_buy"] != [NSNull null]){
                        if([[[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"instant_buy"] isEqualToString:@"enable"]){
                            if (delegate.buynowModuleFlag) {
                                instant_buy=YES;
                            }
                        }}
                    break;
                }
            }
            if(instant_buy){
                if(![[delegate.postProductArray objectAtIndex:12] isEqualToString:@"Yes"]){
                    return 70;
                }else{
                    return 120;
                }
                
            }else{
                if (delegate.buynowModuleFlag) {
                    return 0;
                }else{
                    return 60;
                }
            }
        }
        
        if (indexPath.section == 6) {
            return 60;
        }
    }
    return 50;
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
    [cell setSelectionStyle:UITableViewCellSelectionStyleNone];
    
    if(tableView.tag==1000){
        UIView * contentview = [[[UIView alloc]init]autorelease];
        [contentview setBackgroundColor:BackGroundColor];
        
        UIView * lineviewbottom = [[[UIView alloc]init]autorelease];
        [lineviewbottom setBackgroundColor:BackGroundColor];
        
        if(indexPath.section==0){
            [contentview setFrame:CGRectMake(0, 0, delegate.windowWidth, 100)];
            
            UIScrollView *filterScroll=[[UIScrollView alloc] init];
            [filterScroll setFrame:CGRectMake(0, 0, delegate.windowWidth, 100)];
            [filterScroll setShowsVerticalScrollIndicator:YES];
            [filterScroll setScrollEnabled:YES];
            [filterScroll setBackgroundColor:clearcolor];
            for (UIView *subview in filterScroll.subviews) {
                [subview removeFromSuperview];
            }
            [self.view addSubview:filterScroll];
            
            float width=10;//Calculate next image x origin
            
            int count = 0;
            int post;
            if ([[[NSUserDefaults standardUserDefaults] valueForKey:@"view_from"] isEqualToString:@"edit"]){
                if ([delegate.posted_type isEqualToString:@"free"]){
                    post = [delegate.free_post_limit intValue];
                }else{
                    post = [delegate.paid_post_limit intValue];
                }
            }else{
                if ([[[NSUserDefaults standardUserDefaults]valueForKey:@"remaining_paid_post"] intValue] != 0){
                    post = [delegate.paid_post_limit intValue];
                }else{
                    post = [delegate.free_post_limit intValue];
                }
            }
            if ([delegate.addProductPhotos count]>=post){
                count = (int)[delegate.addProductPhotos count];
            }
            else{
                count = (int)[delegate.addProductPhotos count]+1;
            }
            
            for(int i=0;i<count;i++){
                UIView *Filterview =[[UIView alloc] init];
                [Filterview setBackgroundColor:clearcolor];
                Filterview.layer.masksToBounds=YES;
                [Filterview setFrame:CGRectMake(width,10, 80, 80)];
                
                UIImageView * itemImageView = [[[UIImageView alloc]init]autorelease];
                [itemImageView setFrame:CGRectMake(0, 0, 80, 80)];
                [itemImageView setBackgroundColor:whitecolor];
                itemImageView.layer.cornerRadius=3;
                [itemImageView setUserInteractionEnabled:YES];
                [itemImageView setContentMode:UIViewContentModeScaleAspectFill];
                itemImageView.layer.masksToBounds=YES;
                [Filterview addSubview:itemImageView];
                
                UIButton * filtercloseBtn = [[UIButton alloc] init];
                [filtercloseBtn setTag:i];
                [filtercloseBtn addTarget:self action:@selector(removeFilter:) forControlEvents:UIControlEventTouchUpInside];
                [filtercloseBtn setFrame:CGRectMake(50,0,30,30)];
                
                UIButton * filtercloseimage = [[UIButton alloc] init];
                [filtercloseimage setBackgroundImage:[UIImage imageNamed:@"delete.png"] forState:UIControlStateNormal];
                [filtercloseimage setFrame:CGRectMake(55,5,20,20)];
                
                if(i+1==count && [delegate.addProductPhotos count]<post){ // For Add Image
                    [itemImageView setImage:[UIImage imageNamed:@"plus_sign.png"]];
                    UITapGestureRecognizer *usergesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(editgestureAction:)];
                    [itemImageView addGestureRecognizer:usergesture];
                    itemImageView.userInteractionEnabled = YES;
                }else{
                    if (![[delegate.addProductPhotos objectAtIndex:i]isKindOfClass:[UIImage class]]){
                        [itemImageView sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[delegate.addProductPhotos objectAtIndex:i] objectForKey:@"item_url_main_350"]]]];
                    }else{
                        [itemImageView setImage:[delegate.addProductPhotos objectAtIndex:i]];
                    }
                    
                    [Filterview addSubview:filtercloseimage];
                    [Filterview addSubview:filtercloseBtn];
                }
                [filterScroll addSubview:Filterview];
                width=Filterview.frame.size.width+Filterview.frame.origin.x+7;
            }
            [filterScroll setContentSize:CGSizeMake(width, 45)];
            [contentview addSubview:filterScroll];
        }
        if(indexPath.section==1){
            [contentview setBackgroundColor:whitecolor];
            [contentview setFrame:CGRectMake(0,0,delegate.windowWidth,150)];
            
            UITextView * nameTextView = [[[UITextView alloc]init]autorelease];
            [nameTextView setFrame:CGRectMake(5, 10, delegate.windowWidth-10, 30)];
            [nameTextView setBackgroundColor:[UIColor whiteColor]];
            if([[delegate.postProductArray objectAtIndex:2] isEqualToString:@""]){
                [nameTextView setText:[delegate.languageDict objectForKey:@"what_are_you_selling"]];
                [nameTextView setTextColor:Placeholdercolor];
            }
            else{
                [nameTextView setText:[delegate.postProductArray objectAtIndex:2]];
                [nameTextView setTextColor:headercolor];
            }
            [nameTextView setFont:textFont];
            [nameTextView setDelegate:self];
            [nameTextView setTag:100];
            if ([[NSString stringWithFormat:@"%@",[delegate.postProductArray objectAtIndex:2]] length]!=0) {
                [nameTextView setText:[delegate.postProductArray objectAtIndex:2]];
                
            }
            CGFloat topCorrect = ([nameTextView bounds].size.height - [nameTextView contentSize].height * [nameTextView zoomScale])/2.0;
            topCorrect = ( topCorrect < 0.0 ? 0.0 : topCorrect );
            nameTextView.contentOffset = (CGPoint){ .x = 0, .y = -topCorrect};
            [nameTextView setTag:100];
            if ([[NSString stringWithFormat:@"%@",[delegate.postProductArray objectAtIndex:2]] length]!=0) {
                [nameTextView setText:[delegate.postProductArray objectAtIndex:2]];
                [nameTextView setTextColor:headercolor];
            }
            
            UIView * titleline = [[[UIView alloc] init] autorelease];
            [titleline setFrame:CGRectMake(0,53, delegate.windowWidth, 7)];
            [titleline setBackgroundColor:BackGroundColor];
            
            
            
            /*
             self.sourceView.frame = CGRectMake(0, 65, delegate.windowWidth, 80);
             self.editorView.frame = CGRectMake(0, 65, delegate.windowWidth, 80);
             
             __block NSString * description = @"";
             [self getHTML:^(NSString *htmlResult, NSError * _Nullable error) {
             description = htmlResult;
             }];
             
             if (delegate.editFlag){
             if (description.length==0){
             [self setHTML:[delegate.postProductArray objectAtIndex:3]];
             }else{
             [self setHTML:description];
             
             }
             }
             [contentview addSubview:self.editorView];
             [contentview addSubview:self.sourceView];
             */
            //description text view
            UITextView * desTextView = [[[UITextView alloc]init]autorelease];
            [desTextView setFrame:CGRectMake(5, 65, delegate.windowWidth-10, 80)];
            [desTextView setBackgroundColor:[UIColor whiteColor]];
            if([[delegate.postProductArray objectAtIndex:3] isEqualToString:@""]){
                [desTextView setText:[delegate.languageDict objectForKey:@"describe_your_listing"]];
                [desTextView setTextColor:Placeholdercolor];
            }else{
                [desTextView setText:[delegate.postProductArray objectAtIndex:3]];
                [desTextView setTextColor:headercolor];
            }
            desTextView.allowsEditingTextAttributes = true;
            desTextView.dataDetectorTypes = UIDataDetectorTypeAll;
            [desTextView setFont:textFont];
            [desTextView setDelegate:self];
            [desTextView setTag:101];
            
            if ([[NSString stringWithFormat:@"%@",[delegate.postProductArray objectAtIndex:3]] length]!=0) {
                [desTextView setText:[delegate.postProductArray objectAtIndex:3]];
                [desTextView setTextColor:headercolor];
            }
            
            
            
            [contentview addSubview:titleline];
            [contentview addSubview:nameTextView];
            [contentview addSubview:desTextView];
            
            if([delegate.languageSelected isEqualToString:@"Arabic"]){
                [nameTextView setFrame:CGRectMake(10, 10, delegate.windowWidth-20, 30)];
                [desTextView setFrame:CGRectMake(10, 65, delegate.windowWidth-20, 80)];
                [nameTextView setTextAlignment:NSTextAlignmentRight];
                [desTextView setTextAlignment:NSTextAlignmentRight];
                
            }
            
        }
        if(indexPath.section==2)
        {
            if(adminFree||freeProduct)
            {
                [contentview setFrame:CGRectMake(0,10,delegate.windowWidth-0,52)];
                [contentview setBackgroundColor:whitecolor];
                
                UILabel * givigAwayLbl = [[[UILabel alloc]init]autorelease];
                [givigAwayLbl setFont:titleFont];
                [givigAwayLbl setFrame:CGRectMake(10,0,delegate.windowWidth-80,52)];
                [givigAwayLbl setTextColor:headercolor];
                [givigAwayLbl setText:[delegate.languageDict objectForKey:@"giving_away"]];
                [contentview addSubview:givigAwayLbl];
                
                UISwitch *FreeSwitch = [[UISwitch alloc] initWithFrame:CGRectMake(delegate.windowWidth-65,10,45,45)];
                [FreeSwitch setTag:555];
                [FreeSwitch setOnTintColor:switchColor];
                [FreeSwitch addTarget:self action:@selector(expandablecell:) forControlEvents:UIControlEventValueChanged];
                [contentview addSubview:FreeSwitch];
                
                if(freeProduct){
                    [FreeSwitch setOn:YES];
                }else{
                    [FreeSwitch setOn:NO];
                    
                }
                if([delegate.languageSelected isEqualToString:@"Arabic"]){
                    [givigAwayLbl setTextAlignment:NSTextAlignmentRight];
                    [givigAwayLbl setFrame:CGRectMake(10,0,delegate.windowWidth-20,52)];
                    //                [exchangeBtn setFrame:CGRectMake(10,dividerone.frame.origin.y+dividerone.frame.size.height+3.5,45,45)];
                    
                    [FreeSwitch setFrame:CGRectMake(10,10,45,45)];
                    [FreeSwitch setHidden:NO];
                    
                }
            }
            
        }
        if(indexPath.section==3)
        {
            if (freeProduct)
            {
                [contentview setFrame:CGRectMake(0,10,delegate.windowWidth-0,100)];
            }
            else
            {
                [contentview setFrame:CGRectMake(0,10,delegate.windowWidth-0,150)];
            }
            [contentview setBackgroundColor:whitecolor];
            UIView * dividerone = [[[UIView alloc] init] autorelease];
            
            if (!freeProduct)
            {
                UILabel * PriceTitlelbl = [[[UILabel alloc] init] autorelease];
                [PriceTitlelbl setFrame:CGRectMake(10, 10, (delegate.windowWidth/2)-10, 30)];
                [PriceTitlelbl setText:[delegate.languageDict objectForKey:@"price"]];
                [PriceTitlelbl setTextColor:headercolor];
                [PriceTitlelbl setFont:titleFont];
                [contentview addSubview:PriceTitlelbl];
                
                UITextField * PriceTxt = [[[UITextField alloc] init] autorelease];
                [PriceTxt setFrame:CGRectMake((delegate.windowWidth/2)-50, 5, (delegate.windowWidth/2)-40 , 30)];
                if([[NSString stringWithFormat:@"%@",[delegate.postProductArray objectAtIndex:4]] isEqualToString:@""]){
                    [PriceTxt setTextColor:Placeholdercolor];
                    [PriceTxt setFont:placeholderFont];
                    [PriceTxt setPlaceholder:[delegate.languageDict objectForKey:@"enter_your_price"]];
                }else{
                    [PriceTxt setTextColor:headercolor];
                    [PriceTxt setFont:textFont];
                    
                    
                    [PriceTxt setText:[NSString stringWithFormat:@"%@",[delegate currency_separation:[NSString stringWithFormat:@"%@",[delegate.postProductArray objectAtIndex:4]] :@"editing"]]];
                    // [PriceTxt setText:[NSString stringWithFormat:@"%@",[delegate currency_separation:[NSString stringWithFormat:@"%@",[delegate.postProductArray objectAtIndex:4]] :@"ending"]]];
                    
                    
                    //[PriceTxt setText:[NSString stringWithFormat:@"%@",[delegate currency_WithoutCommas:[NSString stringWithFormat:@"%@",[delegate.postProductArray objectAtIndex:4]] :@"editing"]]];
                    
                    
                    //[PriceTxt setText:[]]
                    
                    
                    
                }
                
                [PriceTxt setTextColor:headercolor];
                [PriceTxt setDelegate:self];
                [PriceTxt setTextAlignment:NSTextAlignmentRight];
                [PriceTxt setTag:501];
                //   [PriceTxt setKeyboardType:UIKeyboardTypeDecimalPad];
                [PriceTxt setKeyboardType:UIKeyboardTypeNumberPad];
                PriceTxt.inputAccessoryView = numberToolbar;
                [contentview addSubview:PriceTxt];
                [priceIndicator setFrame:CGRectMake((delegate.windowWidth/2)-50, 35, (delegate.windowWidth/2)-40, 10)];
                [priceIndicator setTextAlignment:NSTextAlignmentRight];
                [priceIndicator setFont:placeholderFont];
                [priceIndicator setTextColor:Placeholdercolor];
                priceIndicator.font = [UIFont fontWithName:@"ArialMT" size:10];
                [priceIndicator setText:@"Zero"];
                [contentview addSubview:priceIndicator];
                
                NSNumberFormatter *formatter = [[NSNumberFormatter alloc] init];
                [formatter setGroupingSeparator: [[NSLocale currentLocale] objectForKey:NSLocaleGroupingSeparator]];
                [formatter setLocale:[[NSLocale alloc] initWithLocaleIdentifier:@"ta_IN"]];
                [formatter setNumberStyle:NSNumberFormatterDecimalStyle];
                [formatter setMaximumFractionDigits:2];
                
                NSString *numberWithoutCommas = [PriceTxt.text stringByReplacingOccurrencesOfString:@"," withString:@""];
                NSNumber *number = [formatter numberFromString:numberWithoutCommas];
                NSString *formattedString = [formatter stringFromNumber:number];
                
                NSString * rangeMax = [NSString stringWithFormat:@"%@",number];
                
                if([[NSString stringWithFormat:@"%@",rangeMax] isEqualToString:@"(null)"]){
                    rangeMax = @"";
                }
                
                if(PriceTxt.text==0) {
                    [priceIndicator setText:@""];
                }
                else  if(rangeMax.length<3) {
                    
                    [priceIndicator setText:@""];
                }
                
                else if(rangeMax.length==3) {
                    
                    [priceIndicator setText:@""];
                    
                }
                else if(rangeMax.length==4 || rangeMax.length==5) {
                    
                    [priceIndicator setText:@"Thousand"];
                    
                }
                else if(rangeMax.length==6 || rangeMax.length==7) {
                    [priceIndicator setText:@"Lakh"];
                    
                }
                else if(rangeMax.length>7) {
                    [priceIndicator setText:@"Crore"];
                }
                
                UIView * priceline = [[[UIView alloc] init] autorelease];
                [priceline setFrame:CGRectMake(delegate.windowWidth-71,10, 1, 30)];
                [priceline setBackgroundColor:BackGroundColor];
                [contentview addSubview:priceline];
                
                UILabel * currencyLable = [[[UILabel alloc]init]autorelease];
                [currencyLable setFrame:CGRectMake(delegate.windowWidth-70,10,60,30)];
                [currencyLable setFont:titleFont];
                [currencyLable setBackgroundColor:clearcolor];
                [currencyLable setText:[NSString stringWithFormat:@"  %@",[delegate.postProductArray objectAtIndex:5]]];
                [currencyLable setTextColor:JoysaleColor];
                [currencyLable setTextAlignment:NSTextAlignmentCenter];
                [contentview addSubview:currencyLable];
                
                UIButton * currencyBtn = [UIButton buttonWithType:UIButtonTypeCustom];
                [currencyBtn setFrame:CGRectMake(delegate.windowWidth-70,10,60,30)];
                [currencyBtn addTarget:self action:@selector(currencyButtonTapped) forControlEvents:UIControlEventTouchUpInside];
                [contentview addSubview:currencyBtn];
                [dividerone setFrame:CGRectMake(10,50, delegate.windowWidth-20, 1)];
                [dividerone setBackgroundColor:BackGroundColor];
                [contentview addSubview:dividerone];
                if([delegate.languageSelected isEqualToString:@"Arabic"])
                {
                    [PriceTitlelbl setFrame:CGRectMake(delegate.windowWidth-190, 10, delegate.windowWidth-200, 30)];
                    [PriceTxt setFrame:CGRectMake(90, 10, 100 , 30)];
                    [priceline setFrame:CGRectMake(79,10, 1, 30)];
                    [currencyLable setFrame:CGRectMake(10,10,60,30)];
                    [currencyBtn setFrame:CGRectMake(10,10,60,30)];
                    [PriceTitlelbl setTextAlignment:NSTextAlignmentRight];
                    [PriceTxt setTextAlignment:NSTextAlignmentLeft];
                    [currencyLable setTextAlignment:NSTextAlignmentLeft];
                }
            }
            else
            {
                [dividerone setFrame:CGRectMake(10,0, delegate.windowWidth-20, 0)];
                [dividerone setBackgroundColor:BackGroundColor];
                [contentview addSubview:dividerone];
            }
            
            
            UILabel * CategoryTitlelbl = [[[UILabel alloc] init] autorelease];
            [CategoryTitlelbl setFrame:CGRectMake(10, dividerone.frame.origin.y+10, (delegate.windowWidth/2)-10, 30)];
            [CategoryTitlelbl setText:[delegate.languageDict objectForKey:@"category"]];
            [CategoryTitlelbl setTextColor:headercolor];
            [CategoryTitlelbl setFont:titleFont];
            [contentview addSubview:CategoryTitlelbl];
            
            UILabel * selectedCategorylbl = [[[UILabel alloc] init] autorelease];
            [selectedCategorylbl setFrame:CGRectMake((delegate.windowWidth/2)-40, dividerone.frame.origin.y+10, (delegate.windowWidth/2) , 30)];
            if([[NSString stringWithFormat:@"%@",[delegate.postProductArray objectAtIndex:0]] isEqualToString:@""]){
                [selectedCategorylbl setText:[delegate.languageDict objectForKey:@"select_your_category"]];
                [selectedCategorylbl setTextColor:Placeholdercolor];
                [selectedCategorylbl setFont:placeholderFont];
            }else{
                if(![[NSString stringWithFormat:@"%@",[delegate.postProductArray objectAtIndex:21]] isEqualToString:@""]){
                    [selectedCategorylbl setText:[delegate.postProductArray objectAtIndex:22]];
                    [selectedCategorylbl setTextColor:headercolor];
                    [selectedCategorylbl setFont:textFont];
                }else if(![[NSString stringWithFormat:@"%@",[delegate.postProductArray objectAtIndex:1]] isEqualToString:@""]){
                    [selectedCategorylbl setText:[delegate.postProductArray objectAtIndex:19]];
                    [selectedCategorylbl setTextColor:headercolor];
                    [selectedCategorylbl setFont:textFont];
                }else if(![[NSString stringWithFormat:@"%@",[delegate.postProductArray objectAtIndex:0]] isEqualToString:@""]){
                    for(int i=0;i<[[delegate.getcategoryDict objectForKey:@"category"] count];i++){
                        NSString * selectedCat = [NSString stringWithFormat:@"%@",[delegate.postProductArray objectAtIndex:0]];
                        NSString * allCat = [NSString stringWithFormat:@"%@",[[[delegate.getcategoryDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"category_id"]];
                        
                        if ([selectedCat isEqualToString:allCat]) {
                            [selectedCategorylbl setText:[[[delegate.getcategoryDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"category_name"]];
                            [selectedCategorylbl setTextColor:headercolor];
                            [selectedCategorylbl setFont:textFont];
                        }
                    }
                }else{
                    [selectedCategorylbl setText:[delegate.languageDict objectForKey:@"select_your_category"]];
                    [selectedCategorylbl setTextColor:Placeholdercolor];
                    [selectedCategorylbl setFont:placeholderFont];
                }
            }
            
            [selectedCategorylbl setTextAlignment:NSTextAlignmentRight];
            [selectedCategorylbl setBackgroundColor:clearcolor];
            [contentview addSubview:selectedCategorylbl];
            
            UIImageView *dropdwnImg = [[[UIImageView alloc] init] autorelease];
            [dropdwnImg setFrame:CGRectMake(delegate.windowWidth-30, dividerone.frame.origin.y+15, 20, 20)];
            [dropdwnImg setImage:[UIImage imageNamed:@"InArrowImg.png"]];
            [dropdwnImg setContentMode:UIViewContentModeScaleAspectFit];
            [contentview addSubview:dropdwnImg];
            
            UIView * categorySepLbl = [[[UIView alloc] init] autorelease];
            [categorySepLbl setFrame:CGRectMake(0,dividerone.frame.origin.y+50, delegate.windowWidth, 10)];
            [categorySepLbl setBackgroundColor:BackGroundColor];
            [contentview addSubview:categorySepLbl];
            
            UIView * filterView = [[UIView alloc] init];
            [filterView setBackgroundColor:whitecolor];
            //filter section
            [filterArray removeAllObjects];
            [filterArray addObjectsFromArray:[delegate.postProductArray objectAtIndex:16]];
            
            if ([filterArray count]!=0) {
                filterView.frame = CGRectMake(0, categorySepLbl.frame.origin.y, delegate.windowWidth, (filterArray.count*50));
                [contentview addSubview:filterView];
                
                for (int i=0;i<filterArray.count;i++) {
                    NSDictionary * filterDict = [filterArray objectAtIndex:i];
                    NSString * filter_type = [filterDict  valueForKey:@"type"];
                    
                    if (i==0) {
                        UILabel * firstlineLbl = [[[UILabel alloc] init] autorelease];
                        [firstlineLbl setFrame:CGRectMake(0,0, delegate.windowWidth, 5)];
                        [firstlineLbl setBackgroundColor:BackGroundColor];
                        [filterView addSubview:firstlineLbl];
                    }
                    
                    UILabel * titleLbl = [[[UILabel alloc] init] autorelease];
                    if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
                        [titleLbl setFrame:CGRectMake((delegate.windowWidth/2)-10, (i*50), (delegate.windowWidth/2), 50)];
                        [titleLbl setTextAlignment:NSTextAlignmentRight];
                    }else{
                        [titleLbl setFrame:CGRectMake(10, (i*50), (delegate.windowWidth/2)-10, 50)];
                        [titleLbl setTextAlignment:NSTextAlignmentLeft];
                    }
                    NSLog(@"filterchk value is: %@", delegate.filterchk);
                    [titleLbl setText:[filterDict objectForKey:@"parent_label"]];
//                    if ([delegate.filterchk isEqualToString:@"filterchk"]) {
//
//                        [titleLbl setText:[filterDict objectForKey:@"label"]];
//                    }else{
//
//                    }
                    NSLog(@"parent_labelmain %@",[filterDict valueForKey:@"parent_label"]);
                    [titleLbl setTextColor:headercolor];
                    [titleLbl setFont:titleFont];
                    [filterView addSubview:titleLbl];
                    
                    UILabel * lineLbl = [[[UILabel alloc] init] autorelease];
                    if (i == filterArray.count-1) {
                        [lineLbl setFrame:CGRectMake(0,titleLbl.frame.origin.y+47.5, delegate.windowWidth, 10)];
                    }else{
                        [lineLbl setFrame:CGRectMake(0,titleLbl.frame.origin.y+47.5, delegate.windowWidth, 5)];
                    }
                    [lineLbl setBackgroundColor:BackGroundColor];
                    [filterView addSubview:lineLbl];
                    
                    if ([filter_type isEqualToString:@"range"]){
                        UITextField * detailsTF = [[[UITextField alloc] init] autorelease];
                        [detailsTF setFrame:CGRectMake((delegate.windowWidth/2)-20, titleLbl.frame.origin.y, (delegate.windowWidth/2) , 50)];
                        if([[NSString stringWithFormat:@"%@",[filterDict objectForKey:@"value"]] isEqualToString:@""]){
                            [detailsTF setTextColor:Placeholdercolor];
                            [detailsTF setFont:placeholderFont];
                            [detailsTF setPlaceholder:[NSString stringWithFormat:@"%@ - %@",[filterDict objectForKey:@"min_value"],[filterDict objectForKey:@"max_value"]]];
                        }else{
                            [detailsTF setTextColor:headercolor];
                            [detailsTF setFont:textFont];
                            [detailsTF setText:[NSString stringWithFormat:@"%@",[filterDict objectForKey:@"value"]]];
                        }
                        
                        [detailsTF setTextAlignment:NSTextAlignmentRight];
                        
                        if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
                            [detailsTF setFrame:CGRectMake(10, titleLbl.frame.origin.y, (delegate.windowWidth/2) , 50)];
                            [detailsTF setTextAlignment:NSTextAlignmentLeft];
                            
                        }
                        [detailsTF setTag:2000+i];
                        [detailsTF setTextColor:headercolor];
                        [detailsTF setDelegate:self];
                        [detailsTF setKeyboardType:UIKeyboardTypeDecimalPad];
                        detailsTF.inputAccessoryView = numberToolbar;
                        [filterView addSubview:detailsTF];
                        
                    }else{
                        UILabel * detailsLbl = [[[UILabel alloc] init] autorelease];
                        [detailsLbl setFrame:CGRectMake((delegate.windowWidth/2)-40, titleLbl.frame.origin.y, (delegate.windowWidth/2) , 50)];
                        [detailsLbl setNumberOfLines:2];
                        BOOL isEmpty = true;
                        if([[NSString stringWithFormat:@"%@",[filterDict objectForKey:@"child_label"]] isEqualToString:@""]){
                            isEmpty = true;
                        }else{
                            isEmpty = false;
                        }
                        if(isEmpty){
                            [detailsLbl setText:@""];
                            [detailsLbl setTextColor:Placeholdercolor];
                            [detailsLbl setFont:placeholderFont];
                        }else{
//                            
//                            if ([filterDict objectForKey:@"child_label"] != [NSNull null]){
//                                [detailsLbl setText:[filterDict objectForKey:@"child_label"]];
//                                NSLog(@"child_label123 %@",[filterDict objectForKey:@"child_label"]);
//                                
//                                
//                                [detailsLbl setTextColor:headercolor];
//                                [detailsLbl setFont:placeholderFont];
//                            }
                            NSArray *resultArray = [filterDict objectForKey:@"result"];
                            NSMutableArray *childLabels = [NSMutableArray array];

                            if ([resultArray isKindOfClass:[NSArray class]]) {
                                for (NSDictionary *childDict in resultArray) {
                                    NSString *childLabel = [childDict objectForKey:@"child_label"];
                                    if (childLabel && ![childLabel isKindOfClass:[NSNull class]]) {
                                        [childLabels addObject:[childLabel stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]]];
                                    }
                                }
                                NSString *combinedChildLabels = [childLabels componentsJoinedByString:@", "];

                                if (combinedChildLabels.length > 0) {
                                    [detailsLbl setText:combinedChildLabels];
                                    [detailsLbl setTextColor:headercolor];
                                    [detailsLbl setFont:placeholderFont];
                                } else {
                                    [detailsLbl setText:@""];
                                    [detailsLbl setTextColor:Placeholdercolor];
                                    [detailsLbl setFont:placeholderFont];
                                }
                            } else {
                                if ([filterDict objectForKey:@"child_label"] != [NSNull null]){
                                    [detailsLbl setText:[filterDict objectForKey:@"child_label"]];
                                    NSLog(@"child_label123 %@",[filterDict objectForKey:@"child_label"]);
                                    
                                    
                                    [detailsLbl setTextColor:headercolor];
                                    [detailsLbl setFont:placeholderFont];
                                }
                            }
                        }
                        [detailsLbl setTextAlignment:NSTextAlignmentRight];
                        [detailsLbl setBackgroundColor:clearcolor];
                        [filterView addSubview:detailsLbl];
                        
                        UIImageView *dropdwnImg = [[[UIImageView alloc] init] autorelease];
                        [dropdwnImg setFrame:CGRectMake(delegate.windowWidth-30, titleLbl.frame.origin.y+15, 20, 20)];
                        [dropdwnImg setImage:[UIImage imageNamed:@"InArrowImg.png"]];
                        [dropdwnImg setContentMode:UIViewContentModeScaleAspectFit];
                        [filterView addSubview:dropdwnImg];
                        
                        if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
                            [dropdwnImg setFrame:CGRectMake(10, titleLbl.frame.origin.y+15, 15, 20)];
                            [dropdwnImg setImage:[UIImage imageNamed:@"OutArrowImg.png"]];
                            [detailsLbl setFrame:CGRectMake(35, titleLbl.frame.origin.y, (delegate.windowWidth/2) , 50)];
                            [detailsLbl setTextAlignment:NSTextAlignmentLeft];
                            
                        }
                        UIButton *filterBtn = [[[UIButton alloc] init] autorelease];
                        [filterBtn setFrame:CGRectMake(0, titleLbl.frame.origin.y, delegate.windowWidth , 50)];
                        filterBtn.tag = i;
                        [filterBtn addTarget:self action:@selector(redirectToFilter:) forControlEvents:UIControlEventTouchUpInside];
                        [filterView addSubview:filterBtn];
                    }
                    
                }
            }
            
            
            UILabel * Locationlbl = [[[UILabel alloc] init] autorelease];
            if ([filterArray count]==0) {
                [Locationlbl setFrame:CGRectMake(10, categorySepLbl.frame.origin.y+categorySepLbl.frame.size.height+10, (delegate.windowWidth/2)-10, 30)];
            }else{
                [Locationlbl setFrame:CGRectMake(10, filterView.frame.origin.y+filterView.frame.size.height+20, (delegate.windowWidth/2)-10, 30)];
            }
            [Locationlbl setText:[delegate.languageDict objectForKey:@"location"]];
            [Locationlbl setTextColor:headercolor];
            [Locationlbl setFont:titleFont];
            [contentview addSubview:Locationlbl];
            
            SelectedLocationLbl = [[[UITextField alloc] init] autorelease];
            //            [SelectedLocationLbl setFrame:CGRectMake(220, Locationlbl.frame.origin.y, (delegate.windowWidth/2) , 30)];
            [SelectedLocationLbl setFrame:CGRectMake((delegate.windowWidth/2), Locationlbl.frame.origin.y, (delegate.windowWidth/2)-40, 30)];
            [SelectedLocationLbl setTextAlignment:NSTextAlignmentRight];
            [SelectedLocationLbl setFont:placeholderFont];
            [SelectedLocationLbl setTextColor:Placeholdercolor];
            //            [SelectedLocationLbl setNumberOfLines:2];
            if([[delegate.postProductArray objectAtIndex:7] isEqualToString:@""] || [[delegate.postProductArray objectAtIndex:7] isEqualToString:@"North Atlantic Ocean"]){
                [SelectedLocationLbl setPlaceholder:[delegate.languageDict objectForKey:@"change_location"]];
                [SelectedLocationLbl setTextColor:Placeholdercolor];
                [SelectedLocationLbl setFont:placeholderFont];
                
            }
            else if(delegate.dismissTagProd)
            {
                [[NSUserDefaults standardUserDefaults]setObject:[delegate.postProductArray objectAtIndex:([delegate.postProductArray count]-4)] forKey:@"get_last_location"] ;

//                [SelectedLocationLbl setText:[NSString stringWithFormat:@"%@", delegate.location_address]];
                
                [SelectedLocationLbl setText:[delegate.postProductArray objectAtIndex:([delegate.postProductArray count]-4)]];

                [SelectedLocationLbl setPlaceholder:[delegate.languageDict objectForKey:@"change_location"]];
                [SelectedLocationLbl setTextColor:Placeholdercolor];
                [SelectedLocationLbl setFont:placeholderFont];
            }
            
            else
            {
                //modified-AR
                //                    if(delegate.editFlag)
                if(delegate.editFlag || ![delegate.location_address isEqualToString:@"WorldWide"])
                {
                    
                    [[NSUserDefaults standardUserDefaults]setObject:[delegate.postProductArray objectAtIndex:([delegate.postProductArray count]-4)] forKey:@"get_last_location"] ;

//                    [SelectedLocationLbl setText:[NSString stringWithFormat:@"%@", delegate.location_address]];
                    [SelectedLocationLbl setText:[NSString stringWithFormat:@"%@", [delegate.postProductArray objectAtIndex:([delegate.postProductArray count]-4)]]];

                    [SelectedLocationLbl setTextColor:headercolor];
                    [delegate.postProductArray replaceObjectAtIndex:7 withObject:delegate.location_address];
                    [delegate.postProductArray replaceObjectAtIndex:10 withObject:[NSString stringWithFormat:@"%f",delegate.location_lat]];
                    [delegate.postProductArray replaceObjectAtIndex:11 withObject:[NSString stringWithFormat:@"%f",delegate.location_lng]];
                }
                else{
                    [SelectedLocationLbl setTextColor:headercolor];
                    [SelectedLocationLbl setPlaceholder:[delegate.languageDict objectForKey:@"change_location"]];
                }
                
            }
            locationVal = SelectedLocationLbl.text;
            [SelectedLocationLbl setTextColor:headercolor];
            [SelectedLocationLbl setDelegate:self];
            [SelectedLocationLbl setTag:367];
            [SelectedLocationLbl setBackgroundColor:clearcolor];
            [contentview addSubview:SelectedLocationLbl];
            
            UIImageView *LocationdropdwnImg = [[[UIImageView alloc] init] autorelease];
            [LocationdropdwnImg setFrame:CGRectMake(delegate.windowWidth-30, Locationlbl.frame.origin.y+5, 20, 20)];
            [LocationdropdwnImg setImage:[UIImage imageNamed:@"InArrowImg.png"]];
            [LocationdropdwnImg setContentMode:UIViewContentModeScaleAspectFit];
            [contentview addSubview:LocationdropdwnImg];
            
            if([delegate.languageSelected isEqualToString:@"Arabic"]){
                [CategoryTitlelbl setFrame:CGRectMake((delegate.windowWidth/2)+60, dividerone.frame.origin.y+10, (delegate.windowWidth -((delegate.windowWidth/2)+60))-10, 30)];
                [selectedCategorylbl setFrame:CGRectMake(35, dividerone.frame.origin.y+10, (delegate.windowWidth/2) , 30)];
                [dropdwnImg setFrame:CGRectMake(10, dividerone.frame.origin.y+15, 15, 20)];
                [dropdwnImg setImage:[UIImage imageNamed:@"OutArrowImg.png"]];
                [CategoryTitlelbl setTextAlignment:NSTextAlignmentRight];
                [selectedCategorylbl setTextAlignment:NSTextAlignmentLeft];
                
                [Locationlbl setTextAlignment:NSTextAlignmentRight];
                [SelectedLocationLbl setTextAlignment:NSTextAlignmentLeft];
                if ([filterArray count]==0) {
                    [Locationlbl setFrame:CGRectMake((delegate.windowWidth/2)+60, categorySepLbl.frame.origin.y+categorySepLbl.frame.size.height+10, (delegate.windowWidth -((delegate.windowWidth/2)+60))-10, 30)];
                    [SelectedLocationLbl setFrame:CGRectMake(35, categorySepLbl.frame.origin.y+categorySepLbl.frame.size.height+10, (delegate.windowWidth/2) , 30)];
                    [LocationdropdwnImg setFrame:CGRectMake(10, categorySepLbl.frame.origin.y+categorySepLbl.frame.size.height+15, 15, 20)];
                }else{
                    [Locationlbl setFrame:CGRectMake((delegate.windowWidth/2)+60, filterView.frame.origin.y+filterView.frame.size.height+20, (delegate.windowWidth -((delegate.windowWidth/2)+60))-10, 30)];
                    [SelectedLocationLbl setFrame:CGRectMake(35, filterView.frame.origin.y+filterView.frame.size.height+15, (delegate.windowWidth/2) , 30)];
                    [LocationdropdwnImg setFrame:CGRectMake(10, filterView.frame.origin.y+filterView.frame.size.height+20, 15, 20)];
                }
                [LocationdropdwnImg setImage:[UIImage imageNamed:@"OutArrowImg.png"]];
            }
            
            [SelectedLocationLbl addTarget:self action:@selector(redirectTomap) forControlEvents:UIControlEventEditingDidBegin];
            
            
            
            UIButton *categoryBtn = [[[UIButton alloc] init] autorelease];
            [categoryBtn setFrame:CGRectMake(0, dividerone.frame.origin.y+10, delegate.windowWidth, 30)];
            [categoryBtn addTarget:self action:@selector(redirectToCategory) forControlEvents:UIControlEventTouchUpInside];
            [contentview addSubview:categoryBtn];
            
            
            UILabel * locationSepLbl = [[[UILabel alloc] init] autorelease];
            [locationSepLbl setFrame:CGRectMake(0,Locationlbl.frame.origin.y+Locationlbl.frame.size.height+10, delegate.windowWidth, 10)];
            [locationSepLbl setBackgroundColor:BackGroundColor];
            [contentview addSubview:locationSepLbl];
            
            
            
            [contentview setFrame:CGRectMake(0,10,delegate.windowWidth-0,locationSepLbl.frame.size.height+locationSepLbl.frame.origin.y)];
            
        }
        if(indexPath.section==4){
            
            [contentview setFrame:CGRectMake(0,0,delegate.windowWidth-0,150)];
            [contentview setBackgroundColor:whitecolor];
            BOOL productCondition=NO;
            BOOL exchangeBuy=NO;
            BOOL fixedBuy=NO;
            for(int i=0;i<[[delegate.addcategoryFilterDict objectForKey:@"category"] count];i++){
                if ([[NSString stringWithFormat:@"%@",[delegate.postProductArray objectAtIndex:0]] isEqualToString:[[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"category_id"]]) {
                    if([[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"product_condition"] != [NSNull null]){
                        if([[[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"product_condition"] isEqualToString:@"enable"]){
                            productCondition=YES;
                        }}
                    if([[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"exchange_buy"] != [NSNull null]){
                        if([[[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"exchange_buy"] isEqualToString:@"enable"] && delegate.exchangeModuleFlag){
                            exchangeBuy=YES;
                        }
                    }
                    if([[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"make_offer"] != [NSNull null]){
                        if([[[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"make_offer"] isEqualToString:@"enable"]){
                            fixedBuy=YES;
                        }
                    }
                }
            }
            if (freeProduct)
            {
                fixedBuy = NO;
            }
            UILabel * Productlbl = [[[UILabel alloc] init] autorelease];
            [Productlbl setFrame:CGRectMake(10, 0, (delegate.windowWidth/2)-10, 50)];
            [Productlbl setText:[delegate.languageDict objectForKey:@"itemcondition"]];
            [Productlbl setTextColor:headercolor];
            [Productlbl setFont:titleFont];
            [contentview addSubview:Productlbl];
            
            UILabel * selectedProductlbl = [[[UILabel alloc] init] autorelease];
            [selectedProductlbl setFrame:CGRectMake((delegate.windowWidth/2)-50, 0, (delegate.windowWidth/2) , 50)];
            if([[delegate.postProductArray objectAtIndex:6] isEqualToString:@""] || [[delegate.postProductArray objectAtIndex:6] isEqualToString:@"0"]){
                [selectedProductlbl setText:@""];
                [selectedProductlbl setTextColor:Placeholdercolor];
                [selectedProductlbl setFont:placeholderFont];
            }else{
                [selectedProductlbl setText:[delegate.postProductArray objectAtIndex:6]];
                [selectedProductlbl setTextColor:headercolor];
                [selectedProductlbl setFont:textFont];
            }
            
            [selectedProductlbl setTextAlignment:NSTextAlignmentRight];
            [selectedProductlbl setBackgroundColor:clearcolor];
            [contentview addSubview:selectedProductlbl];
            
            UIImageView *dropdwnImg = [[[UIImageView alloc] init] autorelease];
            [dropdwnImg setFrame:CGRectMake(delegate.windowWidth-30, 15, 20, 20)];
            [dropdwnImg setImage:[UIImage imageNamed:@"InArrowImg.png"]];
            [dropdwnImg setContentMode:UIViewContentModeScaleAspectFit];
            [contentview addSubview:dropdwnImg];
            
            UIButton *ProductBtn = [[[UIButton alloc] init] autorelease];
            [ProductBtn setFrame:CGRectMake(0, 5, delegate.windowWidth, 50)];
            [ProductBtn addTarget:self action:@selector(redirectconditionType) forControlEvents:UIControlEventTouchUpInside];
            [contentview addSubview:ProductBtn];
            
            UIView * dividerone = [[[UIView alloc] init] autorelease];
            [dividerone setFrame:CGRectMake(0,50, delegate.windowWidth, 1)];
            [dividerone setBackgroundColor:BackGroundColor];
            [contentview addSubview:dividerone];
            
            if([delegate.languageSelected isEqualToString:@"Arabic"]){
                
                [Productlbl setFrame:CGRectMake((delegate.windowWidth/2)+60, 0, (delegate.windowWidth -((delegate.windowWidth/2)+60))-10, 50)];
                [selectedProductlbl setFrame:CGRectMake(35, 0, (delegate.windowWidth/2) , 50)];
                [dropdwnImg setFrame:CGRectMake(10, 20, 15, 20)];
                [dropdwnImg setImage:[UIImage imageNamed:@"OutArrowImg.png"]];
                [ProductBtn setFrame:CGRectMake(0, 5, delegate.windowWidth , 50)];
                [Productlbl setTextAlignment:NSTextAlignmentRight];
                [selectedProductlbl setTextAlignment:NSTextAlignmentLeft];
            }
            if(!productCondition){
                [Productlbl setFrame:CGRectMake(10, 0, (delegate.windowWidth/2)-10, 0)];
                [selectedProductlbl setFrame:CGRectMake((delegate.windowWidth/2)-50, 10, (delegate.windowWidth/2) , 0)];
                [dropdwnImg setFrame:CGRectMake(delegate.windowWidth-40, 10, 30, 0)];
                [ProductBtn setFrame:CGRectMake(0, 10, delegate.windowWidth, 0)];
                [dividerone setFrame:CGRectMake(10,Productlbl.frame.origin.y+Productlbl.frame.size.height, delegate.windowWidth-20, 0)];
            }
            
            UILabel * exchangetobuyLabel = [[[UILabel alloc]init]autorelease];
            [exchangetobuyLabel setFont:titleFont];
            [exchangetobuyLabel setFrame:CGRectMake(10,dividerone.frame.origin.y+dividerone.frame.size.height,delegate.windowWidth-20,50)];
            [exchangetobuyLabel setTextColor:headercolor];
            [exchangetobuyLabel setText:[delegate.languageDict objectForKey:@"exchangetobuy"]];
            [contentview addSubview:exchangetobuyLabel];
            
            //            UIButton * exchangeBtn = [[UIButton alloc] init];
            //            [exchangeBtn setTag:3];
            //            [exchangeBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
            //            [exchangeBtn setFrame:CGRectMake(delegate.windowWidth-55,dividerone.frame.origin.y+dividerone.frame.size.height+3.5,45,45)];
            //            [exchangeBtn addTarget:self action:@selector(expandablecell:) forControlEvents:UIControlEventTouchUpInside];
            //            [contentview addSubview:exchangeBtn];
            
            UISwitch *exchangeSwitch = [[UISwitch alloc] initWithFrame:CGRectMake(delegate.windowWidth-65,dividerone.frame.origin.y+dividerone.frame.size.height+10,45,45)];
            [exchangeSwitch setTag:3];
            [exchangeSwitch setOnTintColor:switchColor];
            [exchangeSwitch addTarget:self action:@selector(expandablecell:) forControlEvents:UIControlEventValueChanged];
            [contentview addSubview:exchangeSwitch];
            
            if([[delegate.postProductArray objectAtIndex:8] isEqualToString:@"Yes"]){
                //                [exchangeBtn setBackgroundImage:[UIImage imageNamed:@"selectedmode.png"] forState:UIControlStateNormal];
                
                [exchangeSwitch setOn:YES];
            }else{
                //                [exchangeBtn setBackgroundImage:[UIImage imageNamed:@"deselectedmode.png"] forState:UIControlStateNormal];
                
                [exchangeSwitch setOn:NO];
                
            }
            
            
            UIView * exchangetobuyline = [[[UIView alloc] init] autorelease];
            [exchangetobuyline setFrame:CGRectMake(0,exchangetobuyLabel.frame.origin.y+exchangetobuyLabel.frame.size.height, delegate.windowWidth, 1)];
            [exchangetobuyline setBackgroundColor:BackGroundColor];
            [contentview addSubview:exchangetobuyline];
            
            if([delegate.languageSelected isEqualToString:@"Arabic"]){
                [exchangetobuyLabel setTextAlignment:NSTextAlignmentRight];
                [exchangetobuyLabel setFrame:CGRectMake(10,dividerone.frame.origin.y+dividerone.frame.size.height,delegate.windowWidth-20,50)];
                //                [exchangeBtn setFrame:CGRectMake(10,dividerone.frame.origin.y+dividerone.frame.size.height+3.5,45,45)];
                
                [exchangeSwitch setFrame:CGRectMake(10,dividerone.frame.origin.y+dividerone.frame.size.height+10,45,45)];
                
                [exchangeSwitch setHidden:NO];
                
            }
            
            if(!exchangeBuy){
                [exchangetobuyLabel setFrame:CGRectMake(10,dividerone.frame.origin.y+dividerone.frame.size.height,delegate.windowWidth-20,0)];
                //                [exchangeBtn setFrame:CGRectMake(delegate.windowWidth-55,dividerone.frame.origin.y+dividerone.frame.size.height+3.5,45,0)];
                [exchangeSwitch setFrame:CGRectMake(delegate.windowWidth-55,dividerone.frame.origin.y+dividerone.frame.size.height+3.5,45,0)];
                
                [exchangetobuyline setFrame:CGRectMake(10,exchangetobuyLabel.frame.origin.y+exchangetobuyLabel.frame.size.height, delegate.windowWidth-20, 0)];
                
                [exchangeSwitch setHidden:YES];
                
            }
            
            UILabel * FixedPriceLabel = [[[UILabel alloc]init]autorelease];
            FixedPriceLabel.backgroundColor = whitecolor;
            [FixedPriceLabel setFont:titleFont];
            [FixedPriceLabel setFrame:CGRectMake(10,exchangetobuyline.frame.origin.y+exchangetobuyline.frame.size.height,delegate.windowWidth-20,50)];
            [FixedPriceLabel setTextColor:headercolor];
            [FixedPriceLabel setText:[delegate.languageDict objectForKey:@"fixedprice"]];
            [contentview addSubview:FixedPriceLabel];
            
            //            UIButton * fixedBtn = [[UIButton alloc] init];
            //            [fixedBtn setTag:4];
            //            [fixedBtn setFrame:CGRectMake(delegate.windowWidth-55,exchangetobuyline.frame.origin.y+exchangetobuyline.frame.size.height+3.5,45,45)];
            //            [fixedBtn addTarget:self action:@selector(expandablecell:) forControlEvents:UIControlEventTouchUpInside];
            //            [contentview addSubview:fixedBtn];
            
            UISwitch *fixedSwitch = [[UISwitch alloc] initWithFrame:CGRectMake(delegate.windowWidth-65,exchangetobuyline.frame.origin.y+exchangetobuyline.frame.size.height+10,45,45)];
            [fixedSwitch setOnTintColor:switchColor];
            [fixedSwitch addTarget:self action:@selector(expandablecell:) forControlEvents:UIControlEventValueChanged];
            [contentview addSubview:fixedSwitch];
            [fixedSwitch setTag:4];
            
            
            
            
            if([[delegate.postProductArray objectAtIndex:9] isEqualToString:@"Yes"])
            {
                //                [exchangeBtn setBackgroundImage:[UIImage imageNamed:@"selectedmode.png"] forState:UIControlStateNormal];
                
                [fixedSwitch setOn:YES animated:NO];
            }else{
                //                [exchangeBtn setBackgroundImage:[UIImage imageNamed:@"deselectedmode.png"] forState:UIControlStateNormal];
                
                [fixedSwitch setOn:NO animated:NO];
                
            }
            if([delegate.languageSelected isEqualToString:@"Arabic"]){
                [FixedPriceLabel setTextAlignment:NSTextAlignmentRight];
                [fixedSwitch setFrame:CGRectMake(10,exchangetobuyline.frame.origin.y+exchangetobuyline.frame.size.height+10,45,45)];
                [fixedSwitch setHidden:NO];
            }
            
            if(!fixedBuy){
                [FixedPriceLabel setFrame:CGRectMake(10,exchangetobuyline.frame.origin.y+exchangetobuyline.frame.size.height,delegate.windowWidth-20,0)];
                [fixedSwitch setFrame:CGRectMake(delegate.windowWidth-55,exchangetobuyline.frame.origin.y+exchangetobuyline.frame.size.height+3.5,45,0)];
                [fixedSwitch setHidden:YES];
                
            }
            [contentview setFrame:CGRectMake(0,10,delegate.windowWidth-0,FixedPriceLabel.frame.origin.y+FixedPriceLabel.frame.size.height)];
        }
        if(indexPath.section==5)
        {
            
            if (!freeProduct)
            {
                [contentview setFrame:CGRectMake(0,10,delegate.windowWidth-0,150)];
                [contentview setBackgroundColor:whitecolor];
                BOOL instant_buy=NO;
                for(int i=0;i<[[delegate.addcategoryFilterDict objectForKey:@"category"] count];i++){
                    if ([[NSString stringWithFormat:@"%@",[delegate.postProductArray objectAtIndex:0]] isEqualToString:[[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"category_id"]]) {
                        if([[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"instant_buy"] != [NSNull null]){
                            if([[[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"instant_buy"] isEqualToString:@"enable"]){
                                if (delegate.buynowModuleFlag) {
                                    instant_buy=YES;
                                }
                            }}
                        break;
                    }
                }
                
                UILabel * instantlbl = [[[UILabel alloc] init] autorelease];
                [instantlbl setFrame:CGRectMake(10, 0, (delegate.windowWidth/2)-10, 50)];
                [instantlbl setText:[delegate.languageDict objectForKey:@"instantbuy"]];
                [instantlbl setTextColor:headercolor];
                [instantlbl setFont:titleFont];
                [contentview addSubview:instantlbl];
                
                
                UISwitch *instantSwitch = [[UISwitch alloc] initWithFrame:CGRectMake(delegate.windowWidth-65,10,45,45)];
                [instantSwitch addTarget:self action:@selector(expandablecell:) forControlEvents:UIControlEventValueChanged];
                [instantSwitch setOnTintColor:switchColor];
                
                [contentview addSubview:instantSwitch];
                [instantSwitch setTag:5];
                
                
                
                if([[delegate.postProductArray objectAtIndex:12] isEqualToString:@"Yes"]){
                    [instantSwitch setOn:YES animated:NO];
                }else{
                    [instantSwitch setOn:NO animated:NO];
                }
                
                
                UIView * instantbuyline = [[[UIView alloc] init] autorelease];
                [instantbuyline setFrame:CGRectMake(10,instantlbl.frame.origin.y+instantlbl.frame.size.height, delegate.windowWidth-20, 1)];
                [instantbuyline setBackgroundColor:BackGroundColor];
                [contentview addSubview:instantbuyline];
                
                UILabel * paypallbl = [[[UILabel alloc] init] autorelease];
                [paypallbl setFrame:CGRectMake(10, instantbuyline.frame.origin.y+instantbuyline.frame.size.height, (delegate.windowWidth/2)-10, 0)];
                [paypallbl setText:[delegate.languageDict objectForKey:@"paypalID"]];
                [paypallbl setTextColor:headercolor];
                [paypallbl setFont:titleFont];
                [contentview addSubview:paypallbl];
                
                UITextField * paypalTxt = [[[UITextField alloc] init] autorelease];
                [paypalTxt setFrame:CGRectMake((delegate.windowWidth/2)-50, instantbuyline.frame.origin.y+instantbuyline.frame.size.height, (delegate.windowWidth/2)+35, 0)];
                if([[delegate.postProductArray objectAtIndex:13] isEqualToString:@""]){
                    [paypalTxt setTextColor:Placeholdercolor];
                    [paypalTxt setFont:placeholderFont];
                    [paypalTxt setPlaceholder:[delegate.languageDict objectForKey:@"enterpaypalID"]];
                    [paypalTxt setKeyboardType:UIKeyboardTypeEmailAddress];
                }else{
                    [paypalTxt setTextColor:headercolor];
                    [paypalTxt setFont:textFont];
                    [paypalTxt setText:[delegate.postProductArray objectAtIndex:13]];
                }
                [paypalTxt setKeyboardType:UIKeyboardTypeEmailAddress];
                [paypalTxt setTextColor:headercolor];
                [paypalTxt setDelegate:self];
                [paypalTxt setTextAlignment:NSTextAlignmentRight];
                [paypalTxt setTag:502];
                [contentview addSubview:paypalTxt];
                
                UIView * paypalline = [[[UIView alloc] init] autorelease];
                [paypalline setFrame:CGRectMake(10,paypalTxt.frame.origin.y+paypalTxt.frame.size.height, delegate.windowWidth-20, 1)];
                [paypalline setBackgroundColor:BackGroundColor];
                [contentview addSubview:paypalline];
                
                UILabel * shippinglbl = [[[UILabel alloc] init] autorelease];
                [shippinglbl setFrame:CGRectMake(10, paypalline.frame.origin.y+paypalline.frame.size.height, (delegate.windowWidth/2)-10, 50)];
                [shippinglbl setText:[delegate.languageDict objectForKey:@"shippingcost"]];
                [shippinglbl setTextColor:headercolor];
                [shippinglbl setFont:titleFont];
                [contentview addSubview:shippinglbl];
                
                UITextField * shippingTxt = [[[UITextField alloc] init] autorelease];
                [shippingTxt setFrame:CGRectMake((delegate.windowWidth/2)-50, paypalline.frame.origin.y+paypalline.frame.size.height, (delegate.windowWidth/2)+35, 50)];
                if([[NSString stringWithFormat:@"%@",[delegate.postProductArray objectAtIndex:14]] isEqualToString:@""]){
                    [shippingTxt setTextColor:Placeholdercolor];
                    [shippingTxt setFont:placeholderFont];
                    [shippingTxt setPlaceholder:[delegate.languageDict objectForKey:@"entershippingcost"]];
                }else{
                    [shippingTxt setTextColor:headercolor];
                    [shippingTxt setFont:textFont];
                    [shippingTxt setText:[NSString stringWithFormat:@"%@",[delegate.postProductArray objectAtIndex:14]]];
                }
                
                [shippingTxt setTextColor:headercolor];
                [shippingTxt setDelegate:self];
                [shippingTxt setTextAlignment:NSTextAlignmentRight];
                [shippingTxt setTag:503];
                [shippingTxt setKeyboardType:UIKeyboardTypeDecimalPad];
                shippingTxt.inputAccessoryView = numberToolbar;
                [contentview addSubview:shippingTxt];
                
                UIView * shippingline = [[[UIView alloc] init] autorelease];
                [shippingline setFrame:CGRectMake(10,shippinglbl.frame.origin.y+shippinglbl.frame.size.height, delegate.windowWidth-20, 1)];
                [shippingline setBackgroundColor:BackGroundColor];
                [contentview addSubview:shippingline];
                if(!instant_buy){
                    [instantSwitch setHidden:YES];
                    [instantlbl setFrame:CGRectMake(10, 0, (delegate.windowWidth/2)-10, 0)];
                    [instantSwitch setFrame:CGRectMake(delegate.windowWidth-55,0,45,0)];
                    [instantbuyline setFrame:CGRectMake(10,instantlbl.frame.origin.y+instantlbl.frame.size.height, delegate.windowWidth-20, 0)];
                    [paypallbl setFrame:CGRectMake(10, instantbuyline.frame.origin.y+instantbuyline.frame.size.height, (delegate.windowWidth/2)-10, 0)];
                    [paypalTxt setFrame:CGRectMake((delegate.windowWidth/2)-50, instantbuyline.frame.origin.y+instantbuyline.frame.size.height, (delegate.windowWidth/2)+35, 0)];
                    [paypalline setFrame:CGRectMake(10,paypalTxt.frame.origin.y+paypalTxt.frame.size.height, delegate.windowWidth-20, 0)];
                    [shippinglbl setFrame:CGRectMake(10, paypalline.frame.origin.y+paypalline.frame.size.height, (delegate.windowWidth/2)-10, 0)];
                    [shippingTxt setFrame:CGRectMake((delegate.windowWidth/2)-50, paypalline.frame.origin.y+paypalline.frame.size.height, (delegate.windowWidth/2)+35, 0)];
                    [shippingline setFrame:CGRectMake(10,shippinglbl.frame.origin.y+shippinglbl.frame.size.height, delegate.windowWidth-20, 0)];
                    [contentview setFrame:CGRectMake(0,0,delegate.windowWidth-0,0)];
                    [paypalTxt setHidden:YES];
                    [shippingTxt setHidden:YES];
                    
                }else{
                    if([delegate.languageSelected isEqualToString:@"Arabic"]){
                        [instantSwitch setHidden:NO];
                        [instantlbl setFrame:CGRectMake(10, 0, delegate.windowWidth-20, 50)];
                        [instantSwitch setFrame:CGRectMake(10,10,45,45)];
                        [instantlbl setTextAlignment:NSTextAlignmentRight];
                        [paypallbl setTextAlignment:NSTextAlignmentRight];
                        [paypalTxt setTextAlignment:NSTextAlignmentLeft];
                        [shippinglbl setTextAlignment:NSTextAlignmentRight];
                        [shippingTxt setTextAlignment:NSTextAlignmentLeft];
                        [paypallbl setFrame:CGRectMake((delegate.windowWidth/2)+5, instantbuyline.frame.origin.y+instantbuyline.frame.size.height, (delegate.windowWidth/2)-15, 0)];
                        [paypalTxt setFrame:CGRectMake(10, instantbuyline.frame.origin.y+instantbuyline.frame.size.height, (delegate.windowWidth/2)-15, 0)];
                        [shippinglbl setFrame:CGRectMake((delegate.windowWidth/2)+5, paypalline.frame.origin.y+paypalline.frame.size.height, (delegate.windowWidth/2)-15, 50)];
                        [shippingTxt setFrame:CGRectMake(10, paypalline.frame.origin.y+paypalline.frame.size.height, (delegate.windowWidth/2)-15, 50)];
                    }
                    if(![[delegate.postProductArray objectAtIndex:12] isEqualToString:@"Yes"]){
                        [paypallbl setFrame:CGRectMake(10, instantbuyline.frame.origin.y+instantbuyline.frame.size.height, (delegate.windowWidth/2)-10, 0)];
                        [paypalTxt setFrame:CGRectMake((delegate.windowWidth/2)-50, instantbuyline.frame.origin.y+instantbuyline.frame.size.height, (delegate.windowWidth/2)+35, 0)];
                        [paypalline setFrame:CGRectMake(10,paypalTxt.frame.origin.y+paypalTxt.frame.size.height, delegate.windowWidth-20, 0)];
                        [shippinglbl setFrame:CGRectMake(10, paypalline.frame.origin.y+paypalline.frame.size.height, (delegate.windowWidth/2)-10, 0)];
                        [shippingTxt setFrame:CGRectMake((delegate.windowWidth/2)-50, paypalline.frame.origin.y+paypalline.frame.size.height, (delegate.windowWidth/2)+35, 0)];
                        [shippingline setFrame:CGRectMake(10,shippinglbl.frame.origin.y+shippinglbl.frame.size.height, delegate.windowWidth-20, 0)];
                        [contentview setFrame:CGRectMake(0,0,delegate.windowWidth-0,0)];
                        [paypalTxt setHidden:YES];
                        [shippingTxt setHidden:YES];
                    }
                    [contentview setFrame:CGRectMake(0,10,delegate.windowWidth-0,shippingline.frame.origin.y+shippingline.frame.size.height)];
                }
            }
        }
        int index ;
        if (delegate.buynowModuleFlag) {
            index = 6;
        }else{
            index = 5;
        }
        if (indexPath.section == index) {
            [contentview setFrame:CGRectMake(0,0,delegate.windowWidth-0,50)];
            contentview.backgroundColor = whitecolor;
            UILabel * youtubeLbl = [[[UILabel alloc] init] autorelease];
            [youtubeLbl setFrame:CGRectMake(10,0, (delegate.windowWidth/2)-10, 50)];
            [youtubeLbl setText:[delegate.languageDict valueForKey:@"youtube_link"]];
            [youtubeLbl setTextColor:headercolor];
            [youtubeLbl setFont:titleFont];
            [contentview addSubview:youtubeLbl];
            
            UITextField * youtubeTF = [[[UITextField alloc] init] autorelease];
            [youtubeTF setFrame:CGRectMake((delegate.windowWidth/2)-30, youtubeLbl.frame.origin.y, (delegate.windowWidth/2) , 50)];
            if([[NSString stringWithFormat:@"%@",[delegate.postProductArray objectAtIndex:18]] isEqualToString:@""] || [[NSString stringWithFormat:@"%@",[delegate.postProductArray objectAtIndex:18]] isEqualToString:@"Json Error"]){
                [youtubeTF setTextColor:Placeholdercolor];
                [youtubeTF setFont:placeholderFont];
                [youtubeTF setPlaceholder:[delegate.languageDict valueForKey:@"optional"]];
            }else{
                [youtubeTF setTextColor:headercolor];
                [youtubeTF setFont:textFont];
                [youtubeTF setText:[NSString stringWithFormat:@"%@",[delegate.postProductArray objectAtIndex:18]]];
            }
            [youtubeTF setTextAlignment:NSTextAlignmentRight];
            
            if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
                
                [youtubeTF setFrame:CGRectMake(10,0, (delegate.windowWidth/2)-10, 50)];
                [youtubeLbl setFrame:CGRectMake((delegate.windowWidth/2)-10, youtubeLbl.frame.origin.y, (delegate.windowWidth/2) , 50)];
                [youtubeTF setTextAlignment:NSTextAlignmentLeft];
                [youtubeLbl setTextAlignment:NSTextAlignmentRight];
            }
            [youtubeTF setTag:504];
            [youtubeTF setTextColor:headercolor];
            [youtubeTF setDelegate:self];
            [youtubeTF setKeyboardType:UIKeyboardTypeURL];
            [contentview addSubview:youtubeTF];
            
        }
        [cell.contentView addSubview:contentview];
        
    }
    [cell.contentView setBackgroundColor:BackGroundColor];
    [cell setBackgroundColor:BackGroundColor];
    return cell;
}


- (void)tapRecognizerTapped:(UITapGestureRecognizer*)sender {
    
    [self.view endEditing:YES];
}

-(UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section
{
    
    UIView * view = [[[UIView alloc]init]autorelease];
    [view setFrame:CGRectMake(0,0,0,0)];
    [view setBackgroundColor:whitecolor];
    return view;
}

-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section
{
    return 0;
}

#pragma mark  TableViewDelegate
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath

{
    
    
}
-(void)scrollViewDidScroll:(UIScrollView *)scrollView
{
    if (scrollView.tag==1000)
    {
        if (scrollEnabled)
        {
            [self.view endEditing:YES];
        }
    }
}


#pragma mark - PickerView Initalization

-(void) pickerSetting
{
    pickerSelectedIndex=0;
    
    PickerBGView =[[UIView alloc]init];
    [PickerBGView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-65)];
    [PickerBGView setBackgroundColor:clearcolor];
    [self.view addSubview:PickerBGView];
    
    UIButton * hidePickerBtn = [[[UIButton alloc] init] autorelease];
    [hidePickerBtn setBackgroundImage:[UIImage imageNamed:@"transparentBtn.png"] forState:UIControlStateNormal];
    [hidePickerBtn setFrame:CGRectMake(0, 0, delegate.windowWidth, PickerBGView.frame.size.height-200)];
    [hidePickerBtn addTarget:self action:@selector(cancel) forControlEvents:UIControlEventTouchUpInside];
    [PickerBGView addSubview:hidePickerBtn];
    
    pickerview=[[UIView alloc]init];
    [pickerview setFrame:CGRectMake(0,PickerBGView.frame.size.height-250,delegate.windowWidth, 250)];
    [pickerview setBackgroundColor:whitecolor];
    [PickerBGView addSubview:pickerview];
    
    CGRect pickerFrame=CGRectMake(0, 44, delegate.windowWidth, 206);
    myPickerView=[[UIPickerView alloc]initWithFrame:pickerFrame];
    [myPickerView setBackgroundColor:clearcolor];
    myPickerView.delegate=self;
    if (!isAboveiOSVersion7)
    {
        myPickerView.showsSelectionIndicator = YES;
    }
    [pickerview addSubview:myPickerView];
    
    
    UIToolbar *toolBar=[[[UIToolbar alloc]initWithFrame:CGRectMake(0, 0,delegate.windowWidth, 44)]autorelease];
    [toolBar sizeToFit];
    toolBar.translucent=NO;
    toolBar.barTintColor=AppThemeColor;
    
    UIBarButtonItem *cancelButton=[[UIBarButtonItem alloc]initWithTitle:[delegate.languageDict objectForKey:@"cancel"] style:UIBarButtonItemStylePlain target:self action:@selector(cancel)];
    UIBarButtonItem *spacer=[[[UIBarButtonItem alloc]initWithBarButtonSystemItem:UIBarButtonSystemItemFlexibleSpace target:nil action:nil]autorelease];
    UIBarButtonItem *doneButton=[[UIBarButtonItem alloc]initWithTitle:[delegate.languageDict objectForKey:@"Done"] style:UIBarButtonItemStylePlain target:self action:@selector(done)];
    [toolBar setItems:[NSArray arrayWithObjects:cancelButton,spacer,doneButton, nil]animated:NO];
    [cancelButton setTitleTextAttributes:[NSDictionary dictionaryWithObjectsAndKeys:
                                          [UIFont fontWithName:appFontRegular size:17.0], NSFontAttributeName,
                                          redcolor, NSForegroundColorAttributeName,
                                          nil] forState:UIControlStateNormal];
    [doneButton setTitleTextAttributes:[NSDictionary dictionaryWithObjectsAndKeys:
                                        [UIFont fontWithName:appFontRegular size:15.0], NSFontAttributeName,
                                        redcolor, NSForegroundColorAttributeName,
                                        nil] forState:UIControlStateNormal];
    [pickerview addSubview:toolBar];
    [PickerBGView setHidden:YES];
}

#pragma mark  Picker View Data source
-(NSInteger)numberOfComponentsInPickerView:(UIPickerView *)pickerView{
    return 1;
}

-(NSInteger)pickerView:(UIPickerView *)pickerView numberOfRowsInComponent:(NSInteger)component{
    if(pickerIndex==3)
    {
        return [[delegate.addcategoryFilterDict objectForKey:@"currency"]count];
    }
    return 0;
}

#pragma mark  Picker View Delegate

-(void)pickerView:(UIPickerView *)pickerView didSelectRow: (NSInteger)row inComponent:(NSInteger)component{
    
    pickerSelectedIndex = (int)row;
}

- (UIView *)pickerView:(UIPickerView *)pickerView viewForRow:(NSInteger)row forComponent:(NSInteger)component reusingView:(UIView *)view{
    UILabel *label = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, pickerView.frame.size.width, 44)];
    label.backgroundColor = [UIColor whiteColor];
    label.textColor = headercolor;
    [label setTextAlignment:NSTextAlignmentCenter];
    label.font = [UIFont fontWithName:appFontRegular size:15];
    label.text = [NSString stringWithFormat:@" %@", [[[delegate.addcategoryFilterDict objectForKey:@"currency"]objectAtIndex:row]objectForKey:@"symbol"]];
    return label;
}

- (NSString *)pickerView:(UIPickerView *)pickerView titleForRow:
(NSInteger)row forComponent:(NSInteger)component
{
    return [[[delegate.addcategoryFilterDict objectForKey:@"currency"]objectAtIndex:row]objectForKey:@"symbol"];
}

-(void)cancel
{
    [PickerBGView setHidden:YES];
}

-(void)done
{
    if (pickerIndex==3)
    {
        [delegate.postProductArray replaceObjectAtIndex:5 withObject:[[[delegate.addcategoryFilterDict objectForKey:@"currency"]objectAtIndex:pickerSelectedIndex]objectForKey:@"symbol"]];
    }
    [PickerBGView setHidden:YES];
    [addproductTableView reloadData];
}

#pragma mark - TextFieldDelegate

- (void) animateTextField: (UITextField*) textField up: (BOOL) up
{
    const int movementDistance = 80; // tweak as needed
    const float movementDuration = 0.3f; // tweak as needed
    int movement = (up ? -movementDistance : movementDistance);
    [UIView beginAnimations: @"anim" context: nil];
    [UIView setAnimationBeginsFromCurrentState: YES];
    [UIView setAnimationDuration: movementDuration];
    self.view.frame = CGRectOffset(self.view.frame, 0, movement);
    [UIView commitAnimations];
}

- (void)textFieldDidBeginEditing:(UITextField *)textField
{
    scrollEnabled = NO;
    actifText = textField;
}

-(BOOL)textFieldShouldReturn:(UITextField *)textField
{
    scrollEnabled = YES;
    
    [textField resignFirstResponder];
    return YES;
}

- (BOOL)textFieldShouldEndEditing:(UITextField *)textField{
    if(textField.tag == 501){
        NSUInteger charlength = [textField.text length];
        
        textField.text = [delegate currency_separation:textField.text :@"editing"];
        //        NSNumberFormatter *formatter = [[NSNumberFormatter alloc] init];
        //        [formatter setGroupingSeparator: [[NSLocale currentLocale] objectForKey:NSLocaleGroupingSeparator]];
        //        [formatter setLocale:[[NSLocale alloc] initWithLocaleIdentifier:@"ta_IN"]];
        //        [formatter setNumberStyle:NSNumberFormatterDecimalStyle];
        //        [formatter setMaximumFractionDigits:2];
        //
        //        NSString *combinedText = textField.text;
        //        NSString *numberWithoutCommas = [combinedText stringByReplacingOccurrencesOfString:@"," withString:@""];
        //        NSNumber *number = [formatter numberFromString:numberWithoutCommas];
        //        NSString *formattedString = [formatter stringFromNumber:number];
        //            textField.text = [NSString stringWithFormat:@"%@.",formattedString];
        
        if(charlength>12){
            
            UIAlertController * alert = [UIAlertController
                                         alertControllerWithTitle:@"Alert"
                                         message:@"The Price Range can't be more than length 12"
                                         preferredStyle:UIAlertControllerStyleAlert];
            UIAlertAction* yesButton = [UIAlertAction
                                        actionWithTitle:@"ok"
                                        style:UIAlertActionStyleDefault
                                        handler:^(UIAlertAction * action) {
                long count;
                count = charlength - 12;
                for(int i=0;i<count;i++){
                    textField.text = [textField.text substringToIndex:[textField.text length] - 1];
                }
            }];
            [alert addAction:yesButton];
            
            //        [self.navigationController presentViewController:alert animated:true completion:nil];
            //        return NO;
            return YES;
            
        }
        return YES;
    }
    return YES;
    
}

-(void)textFieldDidEndEditing:(UITextField *)textField
{
    scrollEnabled = YES;
    
    [textField resignFirstResponder];
    actifText = nil;
    //for Price text
    if(textField.tag==501){
        if (!([textField.text length] == 0)) {
            if([textField.text containsString:@"."]){
                
                if (textField.text.length>1) {
                    NSString *temp_Value = [textField.text substringToIndex:[textField.text length]-1];
                    NSString *lastval = [textField.text stringByReplacingOccurrencesOfString:temp_Value withString:@""];
                    if ([lastval isEqualToString:@"."]) {
                        textField.text = [NSString stringWithFormat:@"%@00",textField.text];
                    }else {
                        textField.text = [NSString stringWithFormat:@"%@",textField.text];
                    }
                }
            }else{
                //  textField.text = [NSString stringWithFormat:@"%@.00",textField.text];
            }
            [delegate.postProductArray replaceObjectAtIndex:4 withObject:textField.text];
        }
    }else if (textField.tag==367){
        [delegate.postProductArray replaceObjectAtIndex:7 withObject:textField.text];
    }else if (textField.tag==502){
        [delegate.postProductArray replaceObjectAtIndex:13 withObject:textField.text];
    }else if (textField.tag==503){
        [delegate.postProductArray replaceObjectAtIndex:14 withObject:textField.text];
    }else if (textField.tag==504){
        [delegate.postProductArray replaceObjectAtIndex:18 withObject:textField.text];
    }else{
        int index = textField.tag%2000;
        NSLog(@"indxe %d",index);
        NSMutableDictionary * filterParams = [[NSMutableDictionary alloc] initWithDictionary:[[delegate.postProductArray objectAtIndex:16]objectAtIndex:index]];
        [filterParams removeObjectForKey:@"value"];
        [filterParams setObject:textField.text forKey:@"value"];
        [[delegate.postProductArray objectAtIndex:16] replaceObjectAtIndex:index withObject:filterParams];
    }
}

- (BOOL) textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string {
    NSString *resultText = [textField.text stringByReplacingCharactersInRange:range withString:string];
    
    if(textField.tag==501)
        //    {
        //
        //    return resultText.length <= 12;
        //    }
    {
        if (range.length > 1) {
            return NO;
        }
        if ([string isEqualToString:@""]) {
            NSNumberFormatter *formatter = [[NSNumberFormatter alloc] init];
            [formatter setGroupingSeparator: [[NSLocale currentLocale] objectForKey:NSLocaleGroupingSeparator]];
            [formatter setLocale:[[NSLocale alloc] initWithLocaleIdentifier:@"ta_IN"]];
            [formatter setNumberStyle:NSNumberFormatterDecimalStyle];
            [formatter setMaximumFractionDigits:2];
            
            NSString *combinedText = [textField.text stringByReplacingCharactersInRange:range withString:string];
            NSString *numberWithoutCommas = [combinedText stringByReplacingOccurrencesOfString:@"," withString:@""];
            NSNumber *number = [formatter numberFromString:numberWithoutCommas];
            NSString *formattedString = [formatter stringFromNumber:number];
            
            NSString * rangeMax = [NSString stringWithFormat:@"%@",number];
            
            if([[NSString stringWithFormat:@"%@",rangeMax] isEqualToString:@"(null)"]){
                rangeMax = @"";
            }
            
              if(textField.text==0) {
                   [priceIndicator setText:@"Zero"];
  
               }

           
          else  if(rangeMax.length<3) {
                 
                 [priceIndicator setText:@""];
             }

           else if(rangeMax.length==3) {
               
               [priceIndicator setText:@""];
               
           }
          else if(rangeMax.length==4 || rangeMax.length==5) {
               
               [priceIndicator setText:@"Thousand"];
               
           }
          else if(rangeMax.length==6 || rangeMax.length==7) {
              [priceIndicator setText:@"Lakh"];
           
          }
          else if(rangeMax.length>7) {
              [priceIndicator setText:@"Crore"];
          }
            //            NSNumberFormatter *formatter = [[NSNumberFormatter alloc] init];
            //            [formatter setGroupingSeparator: [[NSLocale currentLocale] objectForKey:NSLocaleGroupingSeparator]];
            //            [formatter setLocale:[[NSLocale alloc] initWithLocaleIdentifier:@"ta_IN"]];
            //            [formatter setNumberStyle:NSNumberFormatterDecimalStyle];
            //            [formatter setMaximumFractionDigits:2];
            //
            //            NSString *combinedText = [textField.text stringByReplacingCharactersInRange:range withString:string];
            //            NSString *numberWithoutCommas = [combinedText stringByReplacingOccurrencesOfString:@"," withString:@""];
            //            NSNumber *number = [formatter numberFromString:numberWithoutCommas];
            //            NSString *formattedString = [formatter stringFromNumber:number];
            //            if(numberWithoutCommas.length>12 && ![string isEqualToString:@"."] && [numberWithoutCommas rangeOfString:@"."].location == NSNotFound){
            ////                textField.text = [textField.text substringToIndex:textField.text.length];
            //            }
            //            if([string isEqualToString:@"."]){
            //                textField.text = [NSString stringWithFormat:@"%@.",formattedString];
            //
            //            }else{
            //                textField.text = [NSString stringWithFormat:@"%@",formattedString];
            //            }
            NSString * texting = [textField.text substringToIndex:[textField.text length]-1];
            NSString *numberWithoutCommas1 = [texting stringByReplacingOccurrencesOfString:@"," withString:@""];
            
            textField.text = [NSString stringWithFormat:@"%@,",[delegate currency_separation:numberWithoutCommas1 :@"editing"]];
            return YES;
        }
        
        //        if([textField.text containsString:@"."] && [string isEqualToString:@"0"]  )
        //        {
        //            return NO;
        //        }
        
        if (([string isEqualToString:@"0"]) && [textField.text rangeOfString:@"."].location < range.location) {
            
            
            NSString *combinedText = [textField.text stringByReplacingCharactersInRange:range withString:string];
            NSArray *stringsArray = [combinedText componentsSeparatedByString:@"."];
            if (stringsArray.count > 1)
            {
                NSString *centAmount = stringsArray[1];
                if (centAmount.length > 2)
                    return NO;
            }
            return YES;
        }
        
        if([textField.text containsString:@"."] && [string isEqualToString:@"."] ){
            return NO;
        }
        
        
        NSCharacterSet *cs = [[NSCharacterSet characterSetWithCharactersInString:@"0123456789"] invertedSet];
        NSString *filtered = [[string componentsSeparatedByCharactersInSet:cs] componentsJoinedByString:@""];
        bool isNumeric = [string isEqualToString:filtered];
        
        if (isNumeric || [string isEqualToString:@""] || ([string isEqualToString:@"."] &&
                                                          [textField.text rangeOfString:@"."].location == NSNotFound)) {
            
            // Create the decimal style formatter
            NSNumberFormatter *formatter = [[NSNumberFormatter alloc] init];
            [formatter setGroupingSeparator: [[NSLocale currentLocale] objectForKey:NSLocaleGroupingSeparator]];
            [formatter setLocale:[[NSLocale alloc] initWithLocaleIdentifier:@"ta_IN"]];
            [formatter setNumberStyle:NSNumberFormatterDecimalStyle];
            [formatter setMaximumFractionDigits:2];
            
            NSString *combinedText = [textField.text stringByReplacingCharactersInRange:range withString:string];
            NSString *numberWithoutCommas = [combinedText stringByReplacingOccurrencesOfString:@"," withString:@""];
            NSNumber *number = [formatter numberFromString:numberWithoutCommas];
            NSString *formattedString = [formatter stringFromNumber:number];
            
            NSString * rangeMax = [NSString stringWithFormat:@"%@",number];
            
            if([[NSString stringWithFormat:@"%@",rangeMax] isEqualToString:@"(null)"]){
                rangeMax = @"";
            }
            
              if(textField.text==0) {
                   [priceIndicator setText:@"Zero"];
  
               }

           
          else  if(rangeMax.length<3) {
                 
                 [priceIndicator setText:@""];
             }

           else if(rangeMax.length==3) {
               
               [priceIndicator setText:@""];
               
           }
          else if(rangeMax.length==4 || rangeMax.length==5) {
               
               [priceIndicator setText:@"Thousand"];
               
           }
          else if(rangeMax.length==6 || rangeMax.length==7) {
              [priceIndicator setText:@"Lakh"];
           
          }
          else if(rangeMax.length>7) {
              [priceIndicator setText:@"Crore"];
          }
//            if(numberWithoutCommas.length>12 && ![string isEqualToString:@"."] && [numberWithoutCommas rangeOfString:@"."].location == NSNotFound){
            if(numberWithoutCommas.length>10 && ![string isEqualToString:@"."] && [numberWithoutCommas rangeOfString:@"."].location == NSNotFound){
                //                textField.text = [textField.text substringToIndex:textField.text.length];
                return NO;
            }
            else if(numberWithoutCommas.length>16 && ![string isEqualToString:@"0"])
            {
                return NO;
            }
            
            NSArray *stringsArray = [combinedText componentsSeparatedByString:@"."];
            if (stringsArray.count > 1)
            {
                NSString *centAmount = stringsArray[1];
                if (centAmount.length > 2)
                    return NO;
            }
            
            
            
            
            if([string isEqualToString:@"."]){
                textField.text = [NSString stringWithFormat:@"%@.",[delegate currency_separation:textField.text :@"editing"]];
                
            }else{
                textField.text = [NSString stringWithFormat:@"%@",[delegate currency_separation:numberWithoutCommas :@"editing"]];
            }
            
            return NO;
        }
        return YES;
    }
    if(textField.tag==501||textField.tag==503){
        {
            
            
            NSCharacterSet *nonNumberSet = [[NSCharacterSet characterSetWithCharactersInString:@"0123456789."] invertedSet];
            // allow backspace
            if (range.length == 0 && [string length] == 0){
                return YES;
            }
            if ([string isEqualToString:@"."] ){
                if (range.location == 0) {
                    return NO;
                }
                if(dotLocation == 0){
                    dotLocation = (int)range.location;
                    return YES;
                }
                else{
                    return NO;
                }
            }
            if (range.location == dotLocation && string.length==0) {
                dotLocation = 0;
            }
            //            if (dotLocation > 0 && range.location > dotLocation+delegate.afterDecimalNotation) {
            //                return NO;
            //            }
            //            if(range.location >= delegate.beforeDecimalNotation)
            //            {
            //                //dotLocation = range.location;
            //                if (dotLocation>=delegate.beforeDecimalNotation || string.length==0) {
            //                    return YES;
            //                }
            //                else if(range.location > dotLocation+delegate.afterDecimalNotation){
            //                    return NO;
            //                }
            //
            //            }
            
            NSString *newValue = [[textField text] stringByReplacingCharactersInRange:range withString:string];
            newValue = [[newValue componentsSeparatedByCharactersInSet:nonNumberSet] componentsJoinedByString:@""];
            textField.text = newValue;
            
            return NO;
            
            
            
            //return resultText.length <= 9;
        }
        
    }
    
    if(textField.tag==502){
        return resultText.length <= 30;
    }
    else{
        return YES;
    }
    
    
}

#pragma mark - TextView Delegate

- (BOOL) textViewShouldBeginEditing:(UITextView *)textView
{
    scrollEnabled = YES;
    
    if (textView.tag==100)
    {
        if([textView.text isEqualToString:[delegate.languageDict objectForKey:@"what_are_you_selling"]]){
            textView.text = @"";
            [textView setTextColor:headercolor];
        }
    }
    else if (textView.tag==101)
    {
        if([textView.text isEqualToString:[delegate.languageDict objectForKey:@"describe_your_listing"]]){
            [textView setFont:desFont];
            textView.text = @"";
            //            [self setHTML:@""];
            [textView setTextColor:headercolor];
        }
    }
    return YES;
}


-(void)textViewDidEndEditing:(UITextView *)textView
{
    scrollEnabled = YES;
    
    [textView resignFirstResponder];
    if (textView.tag==100)
    {
        if(textView.text.length == 0){
            [textView setText:[delegate.languageDict objectForKey:@"what_are_you_selling"]];
            [textView setTextColor:Placeholdercolor];
        }
        [delegate.postProductArray replaceObjectAtIndex:2 withObject:textView.text];
    }
    else if (textView.tag==101)
    {
        if(textView.text.length == 0){
            [textView setTextColor:Placeholdercolor];
            [textView setText:[delegate.languageDict objectForKey:@"describe_your_listing"]];
        }
        [delegate.postProductArray replaceObjectAtIndex:3 withObject:textView.text];
    }
    
    
}

-(void) textViewDidChange:(UITextView *)textView
{
    
    if(textView.text.length == 0){
        textView.textColor = [UIColor lightGrayColor];
        if (textView.tag==100)
        {
            [textView setText:[delegate.languageDict objectForKey:@"what_are_you_selling"]];
            [textView setTextColor:headercolor];
        }
        [textView resignFirstResponder];
    }
}


- (void)textViewDidBeginEditing:(UITextView *)textView{
    NSLog(@"Text view begin change");
}


- (BOOL)textView:(UITextView *)textView shouldChangeTextInRange:(NSRange)range replacementText:(NSString *)text{
    
    NSLog(@"Typing");
    if (textView.tag==100){
        if([textView.text length]>0){
            NSString *lastChar = [textView.text substringFromIndex:[textView.text length] - 1];
            if([lastChar isEqualToString:@" "]){
                if([text isEqualToString:lastChar]){
                    return NO;
                }
            }
            if([text isEqualToString:@"\n"]){
                return NO;
            }
        }
        
        NSString *resultText = [textView.text stringByReplacingCharactersInRange:range withString:text];
        CGRect line = [textView caretRectForPosition:textView.selectedTextRange.start];
        CGFloat overflow = line.origin.y + line.size.height - ( textView.contentOffset.y + textView.bounds.size.height - textView.contentInset.bottom - textView.contentInset.top );
        if ( overflow > 0 ) {
            // We are at the bottom of the visible text and introduced a line feed, scroll down (iOS 7 does not do it)
            // Scroll caret to visible area
            CGPoint offset = textView.contentOffset;
            offset.y += overflow + 7; // leave 7 pixels margin
            // Cannot animate with setContentOffset:animated: or caret will not appear
            [UIView animateWithDuration:.2 animations:^{
                [textView setContentOffset:offset];
            }];
        }
        
        return resultText.length <= 70;
    }else if (textView.tag==101){
        return YES;
    }
    
    return YES;
    
}


-(void)doneWithNumberPad
{    [self.view endEditing:YES];
}

#pragma mark - ButtonAction

#pragma mark  GestureAction edit Photos
-(void)editgestureAction:(UITapGestureRecognizer *) sender
{
    [self.view endEditing:YES];
    delegate.editImageFlag = YES;
    NSLog(@"PREVIOUS PIC %@",delegate.addProductPhotos);
    //    [delegate.imageCapturedArray removeAllObjects];
    if (delegate.editFlag) {
        [delegate.imageCapturedArray removeAllObjects];
        [delegate.selectedImageArray removeAllObjects];
        [delegate.imageCapturedArray addObjectsFromArray:delegate.addProductPhotos];
        [delegate.selectedImageArray addObjectsFromArray:delegate.addProductPhotos];

    }else{
        
        [delegate.imageCapturedArray removeAllObjects];
        [delegate.selectedImageArray removeAllObjects];
        [delegate.imageCapturedArray addObjectsFromArray:delegate.addProductPhotos];
        [delegate.selectedImageArray addObjectsFromArray:delegate.addProductPhotos];

    }
    [self.navigationController pushViewController:self.imagePicker animated:YES];
}


#pragma mark  Toggle product condition

-(void) expandablecell:(UISwitch *)sender
{
    NSInteger tag = [sender tag];
    if((int)tag==3)
    {
        if([[delegate.postProductArray objectAtIndex:8] isEqualToString:@"Yes"])
        {
            [delegate.postProductArray replaceObjectAtIndex:8 withObject:@"No"];
        }
        else
        {
            [delegate.postProductArray replaceObjectAtIndex:8 withObject:@"Yes"];
        }
    }
    if((int)tag==4)
    {
        if([[delegate.postProductArray objectAtIndex:9] isEqualToString:@"Yes"])
        {
            [delegate.postProductArray replaceObjectAtIndex:9 withObject:@"No"];
        }
        else
        {
            [delegate.postProductArray replaceObjectAtIndex:9 withObject:@"Yes"];
        }
    }
    if((int)tag==5)
    {
        if([[delegate.postProductArray objectAtIndex:12] isEqualToString:@"Yes"])
        {
            [delegate.postProductArray replaceObjectAtIndex:12 withObject:@"No"];
        }
        else
        {
            [delegate.postProductArray replaceObjectAtIndex:12 withObject:@"Yes"];
        }
    }
    if((int)tag==555)
    {
        if (freeProduct)
        {
            freeProduct = NO;
        }
        else
        {
            freeProduct = YES;
            [delegate.postProductArray replaceObjectAtIndex:12 withObject:@"No"];
            [delegate.postProductArray replaceObjectAtIndex:9 withObject:@"No"];
            
        }
    }
    if (freeProduct)
    {
        [delegate.postProductArray replaceObjectAtIndex:9 withObject:@"No"];
        
    }
    [addproductTableView reloadData];
}

#pragma  mark  Select Curency Button Tapped

-(void)currencyButtonTapped
{
    [self.view endEditing:YES];
    pickerSelectedIndex=0;
    [pickerview setFrame:CGRectMake(0,delegate.windowHeight-304,delegate.windowWidth, 260)];
    [myPickerView setFrame:CGRectMake(0, 44, delegate.windowWidth, 216)];
    pickerIndex = 3;
    [PickerBGView setHidden:NO];
    [myPickerView selectedRowInComponent:0];
    [myPickerView reloadAllComponents];
}

#pragma mark  removePhotos
-(void)removeFilter:(UIButton *)sender{
    NSMutableArray * addProductPhotos;
    addProductPhotos = [[NSMutableArray alloc]initWithCapacity:0];
    addProductPhotos =   [delegate.addProductPhotos mutableCopy];
    if (![[delegate.addProductPhotos objectAtIndex:ImageIndex]isKindOfClass:[UIImage class]])
    {
        [delegate.removedItemArray addObject:[delegate.addProductPhotos objectAtIndex:(int)[sender tag]]];
    }
    id bucketString = [delegate.addProductPhotos objectAtIndex:(int)[sender tag]];

    // Log the bucketString to see its type
    NSLog(@"bucketString %@", bucketString);

    // Check if bucketString is a dictionary (which contains the 'BucketId')
    if ([bucketString isKindOfClass:[NSDictionary class]]) {
        NSString *BucketId = [bucketString valueForKey:@"BucketId"];
        NSLog(@"BucketId %@", BucketId);

        // Check if BucketId is not nil or empty
        if (BucketId != nil && ![BucketId isEqualToString:@""]) {
            if (!delegate.removedBucketArray) {
                delegate.removedBucketArray = [[NSMutableArray alloc] init];
            }
            [delegate.removedBucketArray addObject:BucketId];
            NSLog(@"removedBucketArray %@", delegate.removedBucketArray);
        } else {
            NSLog(@"BucketId is either nil or empty");
        }
    } else if ([bucketString isKindOfClass:[UIImage class]]) {
        NSLog(@"bucketString is an image, skipping this entry.");
    } else {
        NSLog(@"bucketString is of unexpected type: %@", [bucketString class]);
    }

    /*
    NSString * bucketString = [delegate.addProductPhotos objectAtIndex:(int)[sender tag]];
    NSLog(@"bucketString %@",bucketString);

    NSString * BucketId = [bucketString valueForKey:@"BucketId"];
    NSLog(@"BucketId %@",BucketId);

    if (!delegate.removedBucketArray) {
        delegate.removedBucketArray = [[NSMutableArray alloc] init];
    }

    [delegate.removedBucketArray addObject:BucketId];
    NSLog(@"removedBucketArray %@",delegate.removedBucketArray);
*/
    [delegate.addProductPhotos removeObjectAtIndex: (int)[sender tag]];
    //  [delegate.imageCapturedArray removeObjectAtIndex: (int)[sender tag]];
    //  [delegate.selectedImageArray removeObjectAtIndex: (int)[sender tag]];
    
    [addproductTableView reloadData];
}

#pragma mark  redirect to Category
-(void) redirectToCategory{
    [self.view endEditing:YES];
    [delegate.postProductArray replaceObjectAtIndex:6 withObject:@""];
    AddproductCategory * AddproductCategoryObj = [[AddproductCategory alloc] initWithNibName:@"AddproductCategory" bundle:nil];
    AddproductCategoryObj.view_froms = @"edit";
    delegate.filterchk = @"";
    [self.navigationController pushViewController:AddproductCategoryObj animated:NO];
    [AddproductCategoryObj release];
}

#pragma mark  redirect to filter


#pragma mark  redirect to filter
-(void) redirectToFilter:(id)sender
{
    
    if (delegate.editFlag) {
       
        NSLog(@"editImageFlag value is: %@", delegate.superstr);
        if ([delegate.superstr  isEqual: @"catagorypage"])  {
            [self.view endEditing:YES];
            int index = (int)[sender tag];
            NSDictionary * filterDict = [[delegate.postProductArray objectAtIndex:17]objectAtIndex:index];
            NSLog(@"filter %@",filterDict);
            ParentFilterPage * filterObj = [[ParentFilterPage alloc] initWithNibName:@"ParentFilterPage" bundle:nil];
            [filterObj setFilterDict:filterDict];
            [filterObj setSelectedIndex:index];
            [self.navigationController pushViewController:filterObj animated:NO];
        }else{
            [self.view endEditing:YES];
            int index = (int)[sender tag];
            NSArray * detailFullArray = [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"filters"];
            NSLog(@"detailFullArray %@",detailFullArray);
            NSArray * detailSelectedArray = [detailFullArray objectAtIndex:index];
            NSLog(@"detailSelectedArray %@",detailSelectedArray);
            NSString * detailSelectedId = [detailSelectedArray valueForKey:@"parent_id"];
            NSLog(@"detailSelectedId %@",detailSelectedId);
            NSLog(@"postProductArrayvarala %@",[delegate.postProductArray objectAtIndex:17]);
            for (NSDictionary * filterDict in [delegate.postProductArray objectAtIndex:17]) {
                NSString * filter_type = [filterDict valueForKey:@"id"];
                NSLog(@"filter_type123 %@",filter_type);
                if ([filter_type isEqual:detailSelectedId]) {
                    NSLog(@"Objects are equal.");
                    ParentFilterPage * filterObj = [[ParentFilterPage alloc] initWithNibName:@"ParentFilterPage" bundle:nil];
                    [filterObj setFilterDict:filterDict];
                    NSLog(@"pass filterdict %@",filterDict);
                    filterObj.viewType = @"edit";
                    [filterObj setSelectedIndex:index];
                    [self.navigationController pushViewController:filterObj animated:NO];
                    break;
                    
                     
                } else {
                    NSLog(@"Objects are not equal.");
                }
            }
            
        }
       
        
    }else{
       
            [self.view endEditing:YES];
            int index = (int)[sender tag];
            NSDictionary * filterDict = [[delegate.postProductArray objectAtIndex:17]objectAtIndex:index];
            NSLog(@"filter %@",filterDict);
            ParentFilterPage * filterObj = [[ParentFilterPage alloc] initWithNibName:@"ParentFilterPage" bundle:nil];
            [filterObj setFilterDict:filterDict];
            [filterObj setSelectedIndex:index];
            [self.navigationController pushViewController:filterObj animated:NO];
            
        
        
    }
    

     
    
    
  /*
    
    NSDictionary * filterDict = [[delegate.postProductArray objectAtIndex:17]objectAtIndex:index];
    
//    NSLog(@"idcheck %@",[[delegate.postProductArray objectAtIndex:17]objectForKey:@"id"]);
    
    NSLog(@"idcheck %@",[delegate.postProductArray objectAtIndex:17]);
//    NSLog(@"parent_id123 %@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"filters"]);

    
    for (NSDictionary * filterDict in [delegate.postProductArray objectAtIndex:16]) {
        NSString * filter_type = [filterDict valueForKey:@"parent_id"];
        NSLog(@"chktyp%@",filter_type);
        
        
            }
    
    ParentFilterPage * filterObj = [[ParentFilterPage alloc] initWithNibName:@"ParentFilterPage" bundle:nil];
    [filterObj setFilterDict:filterDict];
    NSLog(@"filtervalue123 %@",filterDict);
    NSLog(@"filtervalue1234 %@",[filterDict valueForKey:@"id"]);
    filterObj.viewType = @"edit";
    [filterObj setSelectedIndex:index];
    NSLog(@"The value of the integer is: %d", index);
    [self.navigationController pushViewController:filterObj animated:NO];
   */
}


#pragma mark  redirect to map
-(void) redirectTomap{
    
    [self.view endEditing:YES];
    //    if(delegate.googlemapFlag)
    //    {
    //    CLAuthorizationStatus status = [CLLocationManager authorizationStatus];
    //    // If the status is denied or only granted for when in use, display an alert
    //    if (status == kCLAuthorizationStatusDenied) {
    //        NSString *title;
    //        title = [delegate.languageDict valueForKey:@"alert"];
    //        NSString *message = [delegate.languageDict valueForKey:@"location_permission"];
    //        UIAlertController * alert = [UIAlertController
    //                                     alertControllerWithTitle:title
    //                                     message:message
    //                                     preferredStyle:UIAlertControllerStyleAlert];
    //        UIAlertAction* yesButton = [UIAlertAction
    //                                    actionWithTitle:@"Settings"
    //                                    style:UIAlertActionStyleDefault
    //                                    handler:^(UIAlertAction * action) {
    //                                        [[UIApplication sharedApplication] openURL:[NSURL  URLWithString:UIApplicationOpenSettingsURLString] options:@{} completionHandler:nil];}];
    //        [alert addAction:yesButton];
    //
    //        UIAlertAction* noButton = [UIAlertAction
    //                                   actionWithTitle:[delegate.languageDict objectForKey:@"cancel"]
    //                                   style:UIAlertActionStyleDefault
    //                                   handler:^(UIAlertAction * action) {
    //                                       //Handle no, thanks button
    //                                   }];
    //        [alert addAction:noButton];
    //
    //        [self.navigationController presentViewController:alert animated:true completion:nil];
    //
    //    }else{
    //    PickLocation * mapViewObj = [[PickLocation alloc] initWithNibName:@"PickLocation" bundle:nil];
    //    mapViewObj.view_from = @"addproduct";
    //    mapViewObj.delegate = self;
    //    [self.navigationController pushViewController:mapViewObj animated:NO];
    //    [mapViewObj release];
    //    }
    //    }
    //    else
    //    {
    PickLocation * mapViewObj = [[PickLocation alloc] initWithNibName:@"PickLocation" bundle:nil];
    mapViewObj.view_from = @"addproduct";
    mapViewObj.delegate = self;
    [self.navigationController pushViewController:mapViewObj animated:NO];
    [mapViewObj release];
    
    //  }
}
- (void)dismissWithLocation:(NSString *)address lat:(CGFloat)lat lng:(CGFloat)lng{
    delegate.dismissTagProd = YES;
    
    if (delegate.location_address !=nil && ![[NSString stringWithFormat:@"%@",delegate.location_address] isEqual:@"null"]) {
        address = delegate.location_address;
        lat = delegate.location_lat;
        lng = delegate.location_lng;
        
        [[NSUserDefaults standardUserDefaults]setObject:[delegate.postProductArray objectAtIndex:([delegate.postProductArray count]-4)] forKey:@"get_last_location"] ;

        NSLog(@"dismiss address =%@",address);
        NSLog(@"dismiss lati =%f",lat);
        NSLog(@"dismiss longi =%f",lng);
//        [SelectedLocationLbl setText:delegate.location_address];
        [SelectedLocationLbl setText:[delegate.postProductArray objectAtIndex:([delegate.postProductArray count]-4)]];
        
        [delegate.postProductArray replaceObjectAtIndex:7 withObject:address];
        [delegate.postProductArray replaceObjectAtIndex:10 withObject:[NSString stringWithFormat:@"%f",lat]];
        [delegate.postProductArray replaceObjectAtIndex:11 withObject:[NSString stringWithFormat:@"%f",lng]];
        
    }else{
        
        UIAlertController *controller = [UIAlertController alertControllerWithTitle: [delegate.languageDict objectForKey:@"alert"] message:[delegate.languageDict objectForKey:@"Pleaseselect_anylocation"] preferredStyle: UIAlertControllerStyleAlert];
        UIAlertAction *alertAction = [UIAlertAction actionWithTitle: [delegate.languageDict objectForKey:@"ok"] style: UIAlertActionStyleDestructive handler: ^(UIAlertAction *action) {
            [[NSNotificationCenter defaultCenter] postNotificationName:@"hiddenuncomplete" object:nil];
        }];
        [controller addAction: alertAction];
        [self presentViewController: controller animated: YES completion: nil];
        
    }
    
    
    // [[NSUserDefaults standardUserDefaults]setObject:address forKey:@"dismiss_loc_prod"];
    
    //  [[NSUserDefaults standardUserDefaults] setObject:address forKey:@"add_product_address"];
    
    [addproductTableView reloadData];
}


#pragma mark  redirect to ProductCondition
-(void) redirectconditionType
{
    [self.view endEditing:YES];
    AddproductCondition * AddproductConditionObj = [[AddproductCondition alloc] initWithNibName:@"AddproductCondition" bundle:nil];
    [self.navigationController pushViewController:AddproductConditionObj animated:NO];
    [AddproductConditionObj release];
}

#pragma mark  Redirect to Home
-(void)closePopup{
    
    [delegate.addProductPhotos removeAllObjects];
    [delegate.imageCapturedArray removeAllObjects];
    [delegate.selectedImageArray removeAllObjects];
    
    [SucessView setHidden:true];
    [delegate.tabViewControllerObj.tabBarController selectTab:0];
}

-(void) redirecttoMain
{
    NSString * msg;
    if (delegate.editFlag) {
        msg = [delegate.languageDict objectForKey:@"product_edit_discard_alert"];
    }else{
        msg = [delegate.languageDict objectForKey:@"product_discard_alert"];
    }
    
    UIAlertController * alert = [UIAlertController
                                 alertControllerWithTitle:nil
                                 message:msg
                                 preferredStyle:UIAlertControllerStyleAlert];
    UIAlertAction* yesButton = [UIAlertAction
                                actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                style:UIAlertActionStyleDefault
                                handler:^(UIAlertAction * action) {
        [[NSUserDefaults standardUserDefaults] setValue:@"" forKey:@"view_from"];
        delegate.dismissTagProd = NO;
        [delegate.addProductPhotos removeAllObjects];
        [delegate.imageCapturedArray removeAllObjects];
        [delegate.selectedImageArray removeAllObjects];
        [delegate.tabViewControllerObj.tabBarController selectTab:0];
        
        
    }];
    UIAlertAction* noButton = [UIAlertAction
                               actionWithTitle:[delegate.languageDict objectForKey:@"cancel"]
                               style:UIAlertActionStyleDefault
                               handler:^(UIAlertAction * action) {
        //Handle no, thanks button
    }];
    [alert addAction:yesButton];
    [alert addAction:noButton];
    [self presentViewController:alert animated:YES completion:nil];
    
    
}


#pragma mark  Redirect to PromotionPage
-(void) redirectPromotionPage{
    [SucessView setHidden:true];
    NSMutableArray * productDetailArray = [[[NSMutableArray alloc] init] autorelease];
    [productDetailArray addObject:[NSString stringWithFormat:@"%d",item_id]];
    [productDetailArray addObject:[delegate.postProductArray objectAtIndex:2]];
    delegate.fromAddproduct = @"YES";
    createPromotion * createPromotionPageObj = [[createPromotion alloc]initWithNibName:@"createPromotion" bundle:nil];
    [createPromotionPageObj loadproductHeaderValues:productDetailArray];
    [self.navigationController pushViewController:createPromotionPageObj animated:false];
    [createPromotionPageObj release];
}


#pragma mark  Cancel Product edit / new
- (IBAction)LaterBtnTapped:(id)sender {
    [self redirecttoMain];
}

#pragma mark  PostProduct
- (IBAction)postBtnTapped:(id)sender {
    
    delegate.dismissTagProd = NO;
    [self SaveProductBtnTapped];
}
-(void) SaveProductBtnTapped
{
    [self.view endEditing:YES];
    
    
    NSString * message=@"";
    NSString * description = [NSString stringWithFormat:@"%@",[delegate.postProductArray objectAtIndex:3]];
    if ([description isEqualToString:@"<br />"]){
        description = @"";
    }
    if([delegate.addProductPhotos count]==0){
        message=[delegate.languageDict objectForKey:@"uploadimage"];
    }else if([[delegate.postProductArray objectAtIndex:2] isEqualToString:@""] || [[delegate.postProductArray objectAtIndex:2] isEqualToString:[delegate.languageDict objectForKey:@"what_are_you_selling"]]){
        message=[delegate.languageDict objectForKey:@"titlecannotblank"];
    }else if([[delegate.postProductArray objectAtIndex:3] isEqualToString:@""] || [[delegate.postProductArray objectAtIndex:2] isEqualToString:[delegate.languageDict objectForKey:@"describe_your_listing"]]){
        message=[delegate.languageDict objectForKey:@"descriptioncannotblank"];
    }else if([[NSString stringWithFormat:@"%@",[delegate.postProductArray objectAtIndex:4]] isEqualToString:@""]&&!freeProduct){
        message=[delegate.languageDict objectForKey:@"pricecannotblank"];
    }
    //    else if([[delegate.postProductArray objectAtIndex:4]integerValue]==0&&!freeProduct)
    //    {
    //        //Entrez le prix valide
    //        message=[delegate.languageDict objectForKey:@"entervalidprice"];
    //    }
    else if([[NSString stringWithFormat:@"%@",[delegate.postProductArray objectAtIndex:5]] isEqualToString:@""]){
        message=[delegate.languageDict objectForKey:@"currencycodenotselected"];
    }else if([[NSString stringWithFormat:@"%@",[delegate.postProductArray objectAtIndex:0]] isEqualToString:@""]){
        message=[delegate.languageDict objectForKey:@"select_category"];
    }
    //    }else if([[delegate.postProductArray objectAtIndex:7] isEqualToString:@""]||[[delegate.postProductArray objectAtIndex:7] isEqualToString:@"North Atlantic Ocean"]){
    //        message=[delegate.languageDict objectForKey:@"locationnotselected"];
    else if([SelectedLocationLbl.text isEqualToString:@""]){
        message=[delegate.languageDict objectForKey:@"locationnotgiven"];
    }
    else if([[delegate.postProductArray objectAtIndex:12] isEqualToString:@"Yes"] && [[NSString stringWithFormat:@"%@",[delegate.postProductArray objectAtIndex:14]] isEqualToString:@""]){
        message = [delegate.languageDict objectForKey:@"entershippingcost"];
    }
    
    /*else if([[delegate.postProductArray objectAtIndex:12] isEqualToString:@"Yes"] && [[delegate.postProductArray objectAtIndex:13] isEqualToString:@""]){
     message = [delegate.languageDict objectForKey:@"enterpaypalID"];
     }else if([[delegate.postProductArray objectAtIndex:12] isEqualToString:@"Yes"] && ![[delegate.postProductArray objectAtIndex:13] isEqualToString:@""] && ![self validateEmail:[delegate.postProductArray objectAtIndex:13]]){
     message = [delegate.languageDict objectForKey:@"enteremail"];
     }*/
    
    for (NSDictionary * filterDict in [delegate.postProductArray objectAtIndex:16]) {
        NSString * filter_type = [filterDict valueForKey:@"type"];
        if ([filter_type isEqualToString:@"range"]) {
            int minVal = [[filterDict valueForKey:@"min_value"]intValue];
            int maxVal = [[filterDict valueForKey:@"max_value"]intValue];
            NSString * value = [filterDict valueForKey:@"value"];
            if ([value isEqualToString:@""]) {
                message = [NSString stringWithFormat:@"Enter %@",[filterDict valueForKey:@"parent_label"]];
                break;
            }else if (([value intValue]<minVal) || ([value intValue]>maxVal)){
                message = [NSString stringWithFormat:@"Enter range between %@ - %@ for %@",[filterDict valueForKey:@"min_value"],[filterDict valueForKey:@"max_value"],[filterDict valueForKey:@"parent_label"]];
                break;
            }
        }else if ([filter_type isEqualToString:@"multilevel"]) {
            NSString * subparent_id = [filterDict valueForKey:@"subparent_id"];
            NSString * child_id = [filterDict valueForKey:@"child_id"];
            if ([subparent_id isEqualToString:@""]) {
                message = [NSString stringWithFormat:@"Choose %@",[filterDict valueForKey:@"parent_label"]];
                break;
            }else if([child_id isEqualToString:@""]){
                message = [NSString stringWithFormat:@"Choose %@ value for %@",[filterDict valueForKey:@"subparent_label"],[filterDict valueForKey:@"parent_label"]];
                break;
            }
        }else{
            NSString * child_id = [filterDict valueForKey:@"child_id"];
            if([child_id isEqualToString:@""]){
                message = [NSString stringWithFormat:@"Choose %@",[filterDict valueForKey:@"parent_label"]];
                break;
            }
        }
    }
    
    if (![[delegate.postProductArray objectAtIndex:18]isEqualToString:@""]) {
        if (![HSUtility validateUrl:[delegate.postProductArray objectAtIndex:18]]) {
            message = [delegate.languageDict valueForKey:@"youtube_link_format"];
        }
    }
    
    if(![[NSString stringWithFormat:@"%@",[delegate.postProductArray objectAtIndex:0]] isEqualToString:@""]){
        if([[delegate.postProductArray objectAtIndex:6] isEqualToString:@""]){
            for(int i=0;i<[[delegate.addcategoryFilterDict objectForKey:@"category"] count];i++){
                if ([[NSString stringWithFormat:@"%@",[delegate.postProductArray objectAtIndex:0]] isEqualToString:[[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"category_id"]]) {
                    if([[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"product_condition"] != [NSNull null]){
                        if([[[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"product_condition"] isEqualToString:@"enable"]){
                            message=[delegate.languageDict objectForKey:@"Product condition not selected"];
                        }
                    }}}
        }
    }
    if (freeProduct)
    {
        [delegate.postProductArray replaceObjectAtIndex:4 withObject:@"0"];
    }
    
    if([message isEqualToString:@""])
    {
        [postBtn setUserInteractionEnabled:NO];
        [addproductTableView setUserInteractionEnabled:NO];
        [backBtn setUserInteractionEnabled:NO];
        [Laterbtn setUserInteractionEnabled:NO];
        
        ImageIndex = 0;
        [self performSelectorOnMainThread:@selector(startLoading) withObject:nil waitUntilDone:YES];
        [self imageUplaodAndProductUploadFunction:ImageIndex];
    }
    else
    {
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                     message:message
                                     preferredStyle:UIAlertControllerStyleAlert];
        
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
            [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
            [addproductTableView reloadData];
        }];
        [alert addAction:yesButton];
        [self presentViewController:alert animated:YES completion:nil];
        
    }
}

-(BOOL) validateEmail:(NSString*) emailString
{
    NSString *regExPattern = @"^[A-Z0-9._%+-]+@[A-Z0-9.-]+\\.[A-Z]{2,4}$";
    NSRegularExpression *regEx = [[NSRegularExpression alloc] initWithPattern:regExPattern options:NSRegularExpressionCaseInsensitive error:nil];
    NSUInteger regExMatches = [regEx numberOfMatchesInString:emailString options:0 range:NSMakeRange(0, [emailString length])];
    // NSLog(@"%i", regExMatches);
    if (regExMatches == 0) {
        return NO;
    }
    else
        return YES;
}


#pragma mark - Send Request

#pragma mark load productbeforeAdd

-(void) defaultDataParsing
{
    [self performSelectorOnMainThread:@selector(startLoading) withObject:nil waitUntilDone:YES];
    
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@productbeforeadd",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&lang_type=%@",restAuth,[delegate gettingLanguageCode]];
    NSLog(@"productbeforeaddapi %@",url);
    NSLog(@"productbeforeaddparam %@",userUpdate);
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
                NSLog(@"productbeforeaddres %@",responseDictionary);
                dispatch_async(dispatch_get_main_queue(), ^{
                    [delegate.addcategoryFilterDict removeAllObjects];
                    [delegate.addcategoryFilterDict addEntriesFromDictionary:[responseDictionary objectForKey:@"result"]];
                    if([[[responseDictionary objectForKey:@"result"] objectForKey:@"giving_away"]isEqualToString:@"enable"])
                    {
                        adminFree = YES;
                        
                        if (delegate.editFlag){
                            
                            NSString * selected_price = [NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"price"]];
                           
                           
                            if ([selected_price isEqual:@"0"]) {
                                freeProduct = YES;
                            }
                            else {
                                freeProduct = NO;
                            }
                        }
                    }
                    else
                    {
                        adminFree = NO;
                    }
                    [addproductTableView reloadData];
                    
                    NSMutableArray * countryListArray = [[NSMutableArray alloc]initWithCapacity:0];
                    [countryListArray addObjectsFromArray:[delegate.addcategoryFilterDict objectForKey:@"country"]];
                    for (int i=0;i<[[delegate.addcategoryFilterDict objectForKey:@"country"]count]; i++)
                    {
                        if ([[[[countryListArray objectAtIndex:i]objectForKey:@"country_name"]uppercaseString]isEqualToString:@"OTHERS"]){
                            [countryListArray removeObjectAtIndex:i];
                            [delegate.addcategoryFilterDict setObject:countryListArray forKey:@"country"];
                            break;
                        }
                    }
                    [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                });
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                [HSUtility adminDisable];
            }else{
                [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
            }
        }
    }];
    [dataTask resume];
}

#pragma mark CallingApiModal
-(void) apiCallingFunction:(NSString*)api_username api_password:(NSString*)api_password type:(NSString *)typesearch price:(NSString *)price search_key:(NSString *)search_key category_id:(NSString *)category_id subcategory_id:(NSString *)subcategory_id user_id:(NSString *)user_id item_id:(NSString *)itemid seller_id:(NSString *)seller_id sorting_id:(NSString *)sorting_id offset:(NSString *)offset limit:(NSString *)limit lat:(NSString *)lat lon:(NSString *)lon posted_within:(NSString *)posted_within distance:(NSString*)distance distance_type:(NSString *)distance_type lang_type:(NSString*)lang_type
{
    
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@getItems",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&type=%@&price=%@&search_key=%@&category_id=%@&subcategory_id=%@&user_id=%@&item_id=%@&seller_id=%@&sorting_id=%@&offset=%@&limit=%@&lat=%@&lon=%@&posted_within=%@&distance=%@&distance_type=%@&lang_type=%@",restAuth,typesearch,price,search_key,category_id,subcategory_id,user_id,itemid,seller_id,sorting_id,offset,limit,lat,lon,posted_within,distance,distance_type,lang_type];
    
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
                    delegate.fromAddproduct=@"YES";
                    NSMutableDictionary *defaultDict = [[NSMutableDictionary alloc]init];
                    [defaultDict addEntriesFromDictionary:responseDictionary];
                    [defaultDict addEntriesFromDictionary:[delegate.defensiveClassObj testingHomePageData:defaultDict type:@""]];
                    
                    [self performSelectorOnMainThread:@selector(poptoitemDetailPage:) withObject:defaultDict waitUntilDone:YES];
                });
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                [HSUtility adminDisable];
            }
            else
            {
                dispatch_async(dispatch_get_main_queue(), ^{
                    [self.navigationController popViewControllerAnimated:YES];
                });
            }
        }
    }];
    [dataTask resume];
}

#pragma mark submit product
-(void)addproduct:(NSString *)api_username api_password:(NSString *)api_password user_id:(NSString *)user_id item_id:(NSString *)edititem_id item_name:(NSString *)item_name item_des:(NSString *)item_des price:(NSString *)price size:(NSString *)size category:(NSString *)category subcategory:(NSString *)subcategory chat_to_buy:(NSString *)chat_to_buy exchange_to_buy:(NSString *)exchange_to_buy currency:(NSString *)currency lat:(NSString *)lat lon:(NSString *)lon address:(NSString *)address shipping_time:(NSString *)shipping_time remove_img:(NSString *)remove_img product_img:(NSString *)product_img shipping_detail:(NSString *)shipping_detail item_condition:(NSString *)item_condition make_offer:(NSString *)make_offer instant_buy:(NSString *)instant_buy paypal_id:(NSString *)paypal_id shipping_cost:(NSString *)shipping_cost country_id:(NSString *)country_id filters:(NSString *)filters youtube_link:(NSString *)youtube_link show_location:(NSString *)show_location child_id:(NSString *)child_id BucketId:(NSString *)BucketID remove_bucketId:(NSString *)remove_bucketId{
    
    //    NSAttributedString * nameAttributedText = [[NSAttributedString alloc] initWithString:item_name];
    NSString *nameAttributedText =[item_name stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLHostAllowedCharacterSet]];
    item_des = [item_des stringByReplacingOccurrencesOfString:@"&nbsp;" withString:@" "];
    
    if([show_location isEqualToString:@""]){
        NSArray * seperateArray = [address componentsSeparatedByString:@","];
        if([seperateArray count]!=0){
            if(seperateArray.count>=3){
                NSMutableArray * tempLocation = [[NSMutableArray alloc] init];
                int countt = (int)seperateArray.count;
                [tempLocation addObject:[NSString stringWithFormat:@"%@",[seperateArray objectAtIndex:countt-3]]];
                [tempLocation addObject:[NSString stringWithFormat:@"%@",[seperateArray objectAtIndex:countt-2]]];
                [tempLocation addObject:[NSString stringWithFormat:@"%@",[seperateArray objectAtIndex:countt-1]]];
                show_location = [NSString stringWithFormat:@"%@,%@,%@",[tempLocation objectAtIndex:0] ,[tempLocation objectAtIndex:1],[tempLocation objectAtIndex:2]];
            }
        }
        
    }
    
    price = [[NSString stringWithFormat:@"%@",price] stringByReplacingOccurrencesOfString:@"," withString:@""];
    NSLog(@"price withoutcommas ==> %@",price);
    
    NSLog(@"api_username :%@ api_password:%@  user_id:%@   item_name:%@  item_des:%@  price:%@  size:%@  category:%@  subcategory:%@  chat_to_buy:%@  exchange_to_buy:%@  instant_buy:%@  paypal_id:%@  currency:%@  lat:%@  lon:%@  address:%@  shipping_time:%@  remove_img:%@  product_img:%@  shipping_detail:%@  item_condition:%@  make_offer:%@ shipping_cost:%@ country_id:%@ youtube_link:%@ filters:%@ remove_bucketId:%@" ,api_username ,api_password ,user_id  ,nameAttributedText ,item_des ,price ,size ,category ,subcategory ,chat_to_buy ,exchange_to_buy ,instant_buy ,paypal_id ,currency ,lat ,lon ,address ,shipping_time ,remove_img ,product_img ,shipping_detail ,item_condition ,make_offer ,shipping_cost ,country_id,youtube_link,filters,remove_bucketId);
    
    
    
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }else{
        
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@addproduct",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate ;
        if (delegate.editFlag){
            if(freeProduct){
                //&remove_bucketId=%@
                userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&item_id=%@&item_name=%@&item_des=%@&price=%@&size=%@&category=%@&subcategory=%@&chat_to_buy=%@&exchange_to_buy=%@&currency=%@&lat=%@&lon=%@&address=%@&shipping_time=%@&remove_img=%@&product_img=%@&shipping_detail=%@&item_condition=%@&make_offer=%@&instant_buy=%@&paypal_id=%@&shipping_cost=%@&country_id=%@&giving_away=yes&sold=false&filters=%@&youtube_link=%@&show_location=%@&childcategory=%@&BucketId=%@&remove_bucketId=%@",restAuth,user_id,edititem_id,nameAttributedText,item_des,price,size,category,subcategory,chat_to_buy,exchange_to_buy,currency,lat,lon,address,shipping_time,remove_img,product_img,shipping_detail,item_condition,make_offer,instant_buy,paypal_id,shipping_cost,country_id,filters,youtube_link,show_location,child_id,BucketID,remove_bucketId];
            }else{
                userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&item_id=%@&item_name=%@&item_des=%@&price=%@&size=%@&category=%@&subcategory=%@&chat_to_buy=%@&exchange_to_buy=%@&currency=%@&lat=%@&lon=%@&address=%@&shipping_time=%@&remove_img=%@&product_img=%@&shipping_detail=%@&item_condition=%@&make_offer=%@&instant_buy=%@&paypal_id=%@&shipping_cost=%@&country_id=%@&giving_away=no&sold=false&filters=%@&youtube_link=%@&show_location=%@&childcategory=%@&BucketId=%@&remove_bucketId=%@",restAuth,user_id,edititem_id,nameAttributedText,item_des,price,size,category,subcategory,chat_to_buy,exchange_to_buy,currency,lat,lon,address,shipping_time,remove_img,product_img,shipping_detail,item_condition,make_offer,instant_buy,paypal_id,shipping_cost,country_id,filters,youtube_link,show_location,child_id,BucketID,remove_bucketId];
            }
        }else{
            userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&item_id=&item_name=%@&item_des=%@&price=%@&size=%@&category=%@&subcategory=%@&chat_to_buy=%@&exchange_to_buy=%@&currency=%@&lat=%@&lon=%@&address=%@&shipping_time=%@&remove_img=%@&product_img=%@&shipping_detail=%@&item_condition=%@&make_offer=%@&instant_buy=%@&paypal_id=%@&shipping_cost=%@&country_id=%@&filters=%@&youtube_link=%@&show_location=%@&childcategory=%@&BucketId=%@&remove_bucketId=%@",restAuth,user_id,nameAttributedText,item_des,price,size,category,subcategory,chat_to_buy,exchange_to_buy,currency,lat,lon,address,shipping_time,remove_img,product_img,shipping_detail,item_condition,make_offer,instant_buy,paypal_id,shipping_cost,country_id,filters,youtube_link,show_location,child_id,BucketID,remove_bucketId];
        }
        //create the Method "GET" or "POST"
        [urlRequest setHTTPMethod:@"POST"];
        [urlRequest setURL:url];
        
        NSLog(@"Addproduct url==>%@",url);
        //Convert the String to Data
        
        NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
        
        //Apply the data to the body
        NSLog(@"Addproduct userupdate==>%@",userUpdate);
        [urlRequest setHTTPBody:data1];
        
        NSURLSession *session = [NSURLSession sharedSession];
        NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
            NSLog(@"Raw Response: %@", response);
            if (error) {
                    NSLog(@"Network Error: %@", error.localizedDescription);
                    return;
                }
            if (data) {
                    NSString *responseString = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
                    NSLog(@"Raw response string: %@", responseString);

                    NSError *parseError = nil;
                    NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];

                    if (parseError) {
                        NSLog(@"JSON Parse Error: %@", parseError.localizedDescription);
                    } else {
                        NSLog(@"Parsed JSON: %@", responseDictionary);
                    }
                }
            if(data!=nil){
                
                dispatch_async(dispatch_get_main_queue(), ^{
                    
                    NSError *parseError = nil;
                    NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                    if (parseError) {
                        NSLog(@"JSON Parse Error: %@", parseError.localizedDescription);
                        return;
                    }
                    
                    NSLog(@"Addproduct response==>%@",responseDictionary);
                    if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                    {
                        [[NSUserDefaults standardUserDefaults] setValue:@"" forKey:@"view_from"];
                        item_id=[[responseDictionary objectForKey:@"item_id"] intValue];
                        if([[[responseDictionary objectForKey:@"promotion_type"] uppercaseString] isEqualToString:@"NORMAL"]&&delegate.promotionModuleFlag){
                            if (delegate.editFlag)
                            {
                                //                                if([[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"item_status"]  uppercaseString] isEqualToString:@"SALE"])
                                //                                { //Sathish
                                if (delegate.promotionModuleFlag){
                                    //                                        if([[responseDictionary objectForKey:@"message"] isEqualToString:@"Product Posted Successfully"]){ //Sathish
                                    //                                            [self showSuccessPopup:YES];
                                    NSMutableArray * productDetailArray = [[[NSMutableArray alloc] init] autorelease];
                                    [productDetailArray addObject:[NSString stringWithFormat:@"%d",item_id]];
                                    [productDetailArray addObject:[delegate.postProductArray objectAtIndex:2]];
                                    delegate.fromAddproduct = @"YES";
                                    createPromotion * createPromotionPageObj = [[createPromotion alloc]initWithNibName:@"createPromotion" bundle:nil];
                                    [createPromotionPageObj loadproductHeaderValues:productDetailArray];
                                    [self.navigationController pushViewController:createPromotionPageObj animated:false];
                                    [createPromotionPageObj release];
                                    /*  //Sathish
                                     }else{
                                     [self showSuccessPopup:NO];
                                     }
                                     */
                                }
                                /* //Sathish
                                 }else{
                                 NSString * message =[responseDictionary objectForKey:@"message"];
                                 if([[[responseDictionary objectForKey:@"message"]uppercaseString ] isEqualToString:@"PRODUCT POSTED SUCCESSFULLY"]){
                                 
                                 message = [delegate.languageDict objectForKey:@"Product Posted Successfully"];
                                 }
                                 else if([[[responseDictionary objectForKey:@"message"]uppercaseString] isEqualToString:@"PRODUCT WAITING FOR ADMIN APPROVAL"]){
                                 message = [delegate.languageDict objectForKey:@"Product waiting for admin approval"];
                                 }else{
                                 message = [delegate.languageDict objectForKey:[responseDictionary objectForKey:@"message"]];
                                 }
                                 //Product Posted Successfully
                                 
                                 UIAlertController * alert = [UIAlertController
                                 alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                 message:message
                                 preferredStyle:UIAlertControllerStyleAlert];
                                 
                                 UIAlertAction* yesButton = [UIAlertAction
                                 actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                 style:UIAlertActionStyleDefault
                                 handler:^(UIAlertAction * action) {
                                 if(item_id==0)
                                 {
                                 dispatch_async(dispatch_get_main_queue(), ^{
                                 [self.navigationController popViewControllerAnimated:YES];
                                 });
                                 }
                                 else
                                 {
                                 [self apiCallingFunction:apiusername api_password:apipassword type:@"search" price:@"" search_key:[delegate.postProductArray objectAtIndex:2] category_id:[delegate.postProductArray objectAtIndex:0] subcategory_id:[delegate.postProductArray objectAtIndex:1] user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] item_id:[NSString stringWithFormat:@"%d",item_id] seller_id:@"" sorting_id:[NSString stringWithFormat:@"%d",1] offset:@"0" limit:@"1" lat:@"" lon:@"" posted_within:@"" distance:@"" distance_type:delegate.distancestring lang_type:[delegate languageSelected]];
                                 }
                                 }];
                                 [alert addAction:yesButton];
                                 [self presentViewController:alert animated:YES completion:nil];
                                 
                                 
                                 }
                                 */
                            }else{
                                if (delegate.promotionModuleFlag)
                                {
                                    //                                    if([[responseDictionary objectForKey:@"message"] isEqualToString:@"Product Posted Successfully"]){ //Sathish
                                    
                                    
                                    //                                        [self showSuccessPopup:YES];
                                    NSMutableArray * productDetailArray = [[[NSMutableArray alloc] init] autorelease];
                                    [productDetailArray addObject:[NSString stringWithFormat:@"%d",item_id]];
                                    [productDetailArray addObject:[delegate.postProductArray objectAtIndex:2]];
                                    delegate.fromAddproduct = @"YES";
                                    createPromotion * createPromotionPageObj = [[createPromotion alloc]initWithNibName:@"createPromotion" bundle:nil];
                                    [createPromotionPageObj loadproductHeaderValues:productDetailArray];
                                    [self.navigationController pushViewController:createPromotionPageObj animated:false];
                                    [createPromotionPageObj release];
                                    /* //Sathish
                                     }
                                     else
                                     {
                                     [self showSuccessPopup:NO];
                                     
                                     }
                                     */
                                }
                            }
                        }else{
                            NSString * message =[responseDictionary objectForKey:@"message"];
                            if([[[responseDictionary objectForKey:@"message"]uppercaseString ] isEqualToString:@"PRODUCT POSTED SUCCESSFULLY"]){
                                message = [delegate.languageDict objectForKey:@"Product Posted Successfully"];
                            }
                            else if([[[responseDictionary objectForKey:@"message"]uppercaseString] isEqualToString:@"PRODUCT WAITING FOR ADMIN APPROVAL"]){
                                message = [delegate.languageDict objectForKey:@"Product waiting for admin approval"];
                            }
                            
                            else
                            {
                                message = [delegate.languageDict objectForKey:[responseDictionary objectForKey:@"message"]];
                            }
                            
                            [self showAlertconroll:message tag:1];
                        }
                        
                    }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                        [HSUtility adminDisable];
                    }
                    else
                    {
                        [self showAlertconroll:[responseDictionary objectForKey:@"message"] tag:2];
                    }
                    
                });
            }
        }];
        [dataTask resume];
        
    }
}

- (NSString *)stringByStrippingHTML:(NSString *)inputString
{
    NSMutableString *outString = nil;
    
    if (inputString)
    {
        outString = [[NSMutableString alloc] initWithString:inputString];
        
        if ([inputString length] > 0)
        {
            NSRange r;
            
            while ((r = [outString rangeOfString:@"<[^>]+>" options:NSRegularExpressionSearch]).location != NSNotFound)
            {
                [outString deleteCharactersInRange:r];
            }
        }
    }
    
    return outString;
}
//- (NSString *)stringByStrippingHTML {
//    NSRange r;
//    NSString *s = [[self copy] autorelease];
//    while ((r = [s rangeOfString:@"<[^>]+>" options:NSRegularExpressionSearch]).location != NSNotFound)
//        s = [s stringByReplacingCharactersInRange:r withString:@""];
//    return s;
//}

#pragma mark - upload image and Submission

-(void) imageUplaodAndProductUploadFunction:(int) productIndex
{
    [self performSelectorOnMainThread:@selector(startLoading) withObject:nil waitUntilDone:YES];
    //Upload Photos for product
    if (productIndex<[delegate.addProductPhotos count])
    {
        if (![[delegate.addProductPhotos objectAtIndex:ImageIndex]isKindOfClass:[UIImage class]])
        {
            [responseStr addObject:[delegate.addProductPhotos objectAtIndex:ImageIndex]];
            ImageIndex = ImageIndex+1;
            [self imageUplaodAndProductUploadFunction:ImageIndex];
        }
        else
        {
            [self uploadfunction];
        }
    }
    else
    {
        //Once upload all photos submit data
        int ExchangeBuy=0;
        int InstantBuy=0;
        NSString * FixedPrice=[NSString stringWithFormat:@"0"];
        
        if([[delegate.postProductArray objectAtIndex:8] isEqualToString:@"Yes"]){
            ExchangeBuy=1;
        }
        
        for(int i=0;i<[[delegate.addcategoryFilterDict objectForKey:@"category"] count];i++){
            if ([[NSString stringWithFormat:@"%@",[delegate.postProductArray objectAtIndex:0]] isEqualToString:[[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"category_id"]]) {
                if([[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"make_offer"] != [NSNull null]){
                    if([[[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"make_offer"] isEqualToString:@"enable"]){
                        if([[delegate.postProductArray objectAtIndex:9] isEqualToString:@"Yes"])
                        {
                            FixedPrice=[NSString stringWithFormat:@"1"];
                        }
                    }else{
                        FixedPrice=[NSString stringWithFormat:@"2"];
                    }
                }
                if (freeProduct)
                {
                    FixedPrice = [NSString stringWithFormat:@"2"];
                }
                if([[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"instant_buy"] != [NSNull null]){
                    if([[[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"instant_buy"] isEqualToString:@"enable"]){
                        if([[delegate.postProductArray objectAtIndex:12] isEqualToString:@"Yes"]){
                            InstantBuy=1;
                        }
                    }else{
                        InstantBuy=2;
                        [delegate.postProductArray replaceObjectAtIndex:13 withObject:@""];
                        [delegate.postProductArray replaceObjectAtIndex:14 withObject:@""];
                    }
                }
                if([[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"product_condition"] != [NSNull null]){
                    if(![[[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"product_condition"] isEqualToString:@"enable"]){
                        [delegate.postProductArray replaceObjectAtIndex:6 withObject:@"0"];
                    }
                }
                if([[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"exchange_buy"] != [NSNull null]){
                    if([[[[delegate.addcategoryFilterDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"exchange_buy"] isEqualToString:@"enable"]){
                        if([[delegate.postProductArray objectAtIndex:8] isEqualToString:@"Yes"]){
                            ExchangeBuy=1;
                        }
                    }else{
                        ExchangeBuy=2;
                    }
                }
                
            }
        }
        
        
        
        NSString *itemcondition = @"0";
        
        
        if(![[delegate.postProductArray objectAtIndex:6] isEqualToString:@""]){
            itemcondition=[delegate.postProductArray objectAtIndex:6];
        }
        
        NSString * countryid=[delegate.postProductArray objectAtIndex:15];
        NSArray * currency= [[delegate.postProductArray objectAtIndex:5] componentsSeparatedByString:@"-"];
        NSString * currencyformat = [NSString stringWithFormat:@"%@-%@",[currency objectAtIndex:1],[currency objectAtIndex:0]];
        
        if (delegate.editFlag)
        {
            NSString * removedStr = @"";
            if ([delegate.removedItemArray count]!=0)
            {
                for(int i=0;i<[delegate.removedItemArray count];i++){
                    if ([[delegate.removedItemArray objectAtIndex:i] isKindOfClass:[UIImage class]]){
                    }else{
                        NSArray *listItems = [[[delegate.removedItemArray objectAtIndex:i] objectForKey:@"item_url_main_350"] componentsSeparatedByString:@"/"];
                        if(i==0){
                            
                            removedStr=[listItems objectAtIndex:[listItems count]-1];
                        }else{
                            removedStr=[removedStr stringByAppendingString:[NSString stringWithFormat:@",%@",[listItems objectAtIndex:[listItems count]-1]]];
                        }
                    }
                }
            }
            if(![[delegate.postProductArray objectAtIndex:7] isEqualToString:@""])
            {
                //                NSString * address =  locationVal;
                //
                //                address = [[NSString stringWithFormat:@"%@",locationVal] stringByReplacingOccurrencesOfString:@", "
                //                                                                                                                                   withString:@","];
                
                //    NSArray* location = [address componentsSeparatedByString: @","];
                
                NSArray* location = [[delegate.postProductArray objectAtIndex:7] componentsSeparatedByString: @","];
                
                NSLog(@"location:%@",location);
                NSLog(@"location count:%lu",(unsigned long)[location count]);
                
                NSString* country =@"";
                if([location count]!=0){
                    country = [location objectAtIndex: [location count]-1];
                }else{
                    country = [delegate.postProductArray objectAtIndex:7];
                }
                if([[delegate.addcategoryFilterDict objectForKey:@"country"] count]){
                    for(int i=0;i<[[delegate.addcategoryFilterDict objectForKey:@"country"] count];i++){
                        if([[[[[delegate.addcategoryFilterDict objectForKey:@"country"] objectAtIndex:i] objectForKey:@"country_name"] uppercaseString] isEqualToString:[country uppercaseString]]){
                            NSLog(@"country:%@",[[delegate.addcategoryFilterDict objectForKey:@"country"] objectAtIndex:i]);
                            NSLog(@"country_id:%@",[[[delegate.addcategoryFilterDict objectForKey:@"country"] objectAtIndex:i] objectForKey:@"country_id"]);
                            countryid = [[[delegate.addcategoryFilterDict objectForKey:@"country"] objectAtIndex:i] objectForKey:@"country_id"];
                        }
                    }
                }
            }
            //            }
            else{
                countryid = [delegate.postProductArray objectAtIndex:15];
            }
            
            
            NSString *string = [self convertHTML:[delegate.postProductArray objectAtIndex:3]];
            
            NSRange range = NSMakeRange(0, string.length);
            
            [string enumerateSubstringsInRange:range
             
                                       options:NSStringEnumerationByParagraphs
             
                                    usingBlock:^(NSString * _Nullable paragraph, NSRange paragraphRange, NSRange enclosingRange, BOOL * _Nonnull stop) {             // ... }];
            }];
            
            
            NSLog(@"%@",delegate.postProductArray);
            
            NSLog(@"%@",[delegate.postProductArray objectAtIndex:[delegate.postProductArray count]-4]);

            
            NSString * encodedString = [delegate.postProductArray objectAtIndex:3];
            NSString *show_location = [delegate.postProductArray objectAtIndex:7];
            if(![show_location isEqualToString:@""]){
                NSArray * seperateArray = [show_location componentsSeparatedByString:@","];
                if([seperateArray count]!=0){
                    if(seperateArray.count>=4){
                        NSMutableArray * tempLocation = [[NSMutableArray alloc] init];
                        int countt = (int)seperateArray.count;
                        [tempLocation addObject:[NSString stringWithFormat:@"%@",[seperateArray objectAtIndex:countt-4]]];
                        [tempLocation addObject:[NSString stringWithFormat:@"%@",[seperateArray objectAtIndex:countt-3]]];
                        [tempLocation addObject:[NSString stringWithFormat:@"%@",[seperateArray objectAtIndex:countt-2]]];
                        [tempLocation addObject:[NSString stringWithFormat:@"%@",[seperateArray objectAtIndex:countt-1]]];
                        show_location = [NSString stringWithFormat:@"%@,%@,%@,%@",[tempLocation objectAtIndex:0] ,[tempLocation objectAtIndex:1],[tempLocation objectAtIndex:2],[tempLocation objectAtIndex:3]];
                    }else if(seperateArray.count<=3){
                        show_location = [delegate.postProductArray objectAtIndex:7];
                    }
                }
            }
            
            show_location = [delegate.postProductArray objectAtIndex:([delegate.postProductArray count]-4)];
            
            /*  //By Sathish changing the value of show_location with location
             [self addproduct:apiusername api_password:apipassword user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] item_id:[NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"id"]] item_name:[delegate.postProductArray objectAtIndex:2] item_des:encodedString price:[delegate.postProductArray objectAtIndex:4] size:[NSString stringWithFormat:@"%d",0] category:[delegate.postProductArray objectAtIndex:0] subcategory:[delegate.postProductArray objectAtIndex:1] chat_to_buy:[NSString stringWithFormat:@"%d",0] exchange_to_buy:[NSString stringWithFormat:@"%d",ExchangeBuy] currency:currencyformat lat:[NSString stringWithFormat:@"%@",[delegate.postProductArray objectAtIndex:10]] lon:[NSString stringWithFormat:@"%@",[delegate.postProductArray objectAtIndex:11]] addresssub] shipping_time:@"" remove_img:removedStr  product_img:[responseStr componentsJoinedByString:@","] shipping_detail:@"" item_condition:itemcondition make_offer:[NSString stringWithFormat:@"%@", FixedPrice] instant_buy:[NSString stringWithFormat:@"%d",InstantBuy] paypal_id:[delegate.postProductArray objectAtIndex:13] shipping_cost:[delegate.postProductArray objectAtIndex:14] country_id:countryid filters:[self getFilter] youtube_link:[delegate.postProductArray objectAtIndex:18] show_location:[delegate.postProductArray objectAtIndex:20] child_id:[delegate.postProductArray objectAtIndex:21]];
             */
            [self addproduct:apiusername api_password:apipassword user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] item_id:[NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"id"]] item_name:[delegate.postProductArray objectAtIndex:2] item_des:encodedString price:[delegate.postProductArray objectAtIndex:4] size:[NSString stringWithFormat:@"%d",0] category:[delegate.postProductArray objectAtIndex:0] subcategory:[delegate.postProductArray objectAtIndex:1] chat_to_buy:[NSString stringWithFormat:@"%d",0] exchange_to_buy:[NSString stringWithFormat:@"%d",ExchangeBuy] currency:currencyformat lat:[NSString stringWithFormat:@"%@",[delegate.postProductArray objectAtIndex:10]] lon:[NSString stringWithFormat:@"%@",[delegate.postProductArray objectAtIndex:11]] address:[delegate.postProductArray objectAtIndex:7] shipping_time:@"" remove_img:removedStr  product_img:[responseStr componentsJoinedByString:@","] shipping_detail:@"" item_condition:itemcondition make_offer:[NSString stringWithFormat:@"%@", FixedPrice] instant_buy:[NSString stringWithFormat:@"%d",InstantBuy] paypal_id:[delegate.postProductArray objectAtIndex:13] shipping_cost:[delegate.postProductArray objectAtIndex:14] country_id:countryid filters:[self getFilter] youtube_link:[delegate.postProductArray objectAtIndex:18] show_location: show_location child_id:[delegate.postProductArray objectAtIndex:21]BucketId:[responsebucketStr componentsJoinedByString:@","]remove_bucketId:[delegate.removedBucketArray componentsJoinedByString:@","]];
            
        }
        else
        {
            NSLog(@"postproductarray %@",delegate.postProductArray);
            if(![[delegate.postProductArray objectAtIndex:7] isEqualToString:@""]){
                NSArray* location = [[delegate.postProductArray objectAtIndex:7] componentsSeparatedByString: @","];
                //                NSString * address ;
                //             //   NSLog(@"locationVal%@",[NSString stringWithFormat:@"%@",locationVal]);
                //                address = [locationVal stringByReplacingOccurrencesOfString:@", " withString:@""];
                //
                //                address = [address stringByReplacingOccurrencesOfString:@", " withString:@""];
                //                NSArray* location = [address componentsSeparatedByString: @","];
                NSLog(@"location:%@",location);
                NSLog(@"location count:%lu",(unsigned long)[location count]);
                NSString* country =@"";
                if([location count]!=0){
                    country = [location objectAtIndex: [location count]-1];
                    NSLog(@"country:%@",country);
                }else{
                    country = [delegate.postProductArray objectAtIndex:7];
                    NSLog(@"country else:%@",country);
                }
                NSLog(@"%@",[delegate.addcategoryFilterDict objectForKey:@"country"]);
                NSLog(@"%@",[country uppercaseString]);
                if([[delegate.addcategoryFilterDict objectForKey:@"country"] count]){
                    for(int i=0;i<[[delegate.addcategoryFilterDict objectForKey:@"country"] count];i++){
                        if([[[[[delegate.addcategoryFilterDict objectForKey:@"country"] objectAtIndex:i] objectForKey:@"country_name"] uppercaseString] isEqualToString:[country uppercaseString]])
                        {
                            NSLog(@"country:%@",[[delegate.addcategoryFilterDict objectForKey:@"country"] objectAtIndex:i]);
                            NSLog(@"country_id:%@",[[[delegate.addcategoryFilterDict objectForKey:@"country"] objectAtIndex:i] objectForKey:@"country_id"]);
                            countryid = [[[delegate.addcategoryFilterDict objectForKey:@"country"] objectAtIndex:i] objectForKey:@"country_id"];
                            
                        }
                    }
                }
            }
            
            //            NSString * encodedString = [self textToHtml:[delegate.postProductArray objectAtIndex:3]];
            //            NSAttributedString * attributedText = [[NSAttributedString alloc] initWithString:[delegate.postProductArray objectAtIndex:3]];
            //            //Dictionary to hold all the attributes of NSAttributed String
            //            NSDictionary *documentAttributes = @{NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType};
            //            //Saving the NSAttributedString with all its attributes as a NSData Entity
            //            NSData *htmlData = [attributedText dataFromRange:NSMakeRange(0, attributedText.length) documentAttributes:documentAttributes error:NULL];
            //            //Convert the NSData into HTML String with UTF-8 Encoding
            //            NSString *htmlString = [[NSString alloc] initWithData:htmlData encoding:NSUTF8StringEncoding];
            NSString * encodedString = [delegate.postProductArray objectAtIndex:3];
            NSString *show_location = [delegate.postProductArray objectAtIndex:7];
            if(![show_location isEqualToString:@""]){
                NSArray * seperateArray = [show_location componentsSeparatedByString:@","];
                if([seperateArray count]!=0){
                    if(seperateArray.count>=4){
                        NSMutableArray * tempLocation = [[NSMutableArray alloc] init];
                        int countt = (int)seperateArray.count;
                        [tempLocation addObject:[NSString stringWithFormat:@"%@",[seperateArray objectAtIndex:countt-4]]];
                        [tempLocation addObject:[NSString stringWithFormat:@"%@",[seperateArray objectAtIndex:countt-3]]];
                        [tempLocation addObject:[NSString stringWithFormat:@"%@",[seperateArray objectAtIndex:countt-2]]];
                        [tempLocation addObject:[NSString stringWithFormat:@"%@",[seperateArray objectAtIndex:countt-1]]];
                        show_location = [NSString stringWithFormat:@"%@,%@,%@,%@",[tempLocation objectAtIndex:0] ,[tempLocation objectAtIndex:1],[tempLocation objectAtIndex:2],[tempLocation objectAtIndex:3]];
                    }else if(seperateArray.count<=3){
                        show_location = [delegate.postProductArray objectAtIndex:7];
                    }
                }
            }
            
            show_location = [delegate.postProductArray objectAtIndex:([delegate.postProductArray count]-4)];

            
            /* //Sathish - Currently the value of location & show_locations are same
             //            [self addproduct:apiusername api_password:apipassword user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] item_id:@"0" item_name:[delegate.postProductArray objectAtIndex:2] item_des:encodedString price:[delegate.postProductArray objectAtIndex:4] size:[NSString stringWithFormat:@"%d",0] category:[delegate.postProductArray objectAtIndex:0] subcategory:[delegate.postProductArray objectAtIndex:1] chat_to_buy:[NSString stringWithFormat:@"%d",0] exchange_to_buy:[NSString stringWithFormat:@"%d",ExchangeBuy] currency:currencyformat lat:[NSString stringWithFormat:@"%@",[delegate.postProductArray objectAtIndex:10]] lon:[NSString stringWithFormat:@"%@",[delegate.postProductArray objectAtIndex:11]] address:[delegate.postProductArray objectAtIndex:7] shipping_time:@"" remove_img:@""  product_img:[responseStr componentsJoinedByString:@","] shipping_detail:@"" item_condition:itemcondition make_offer:FixedPrice instant_buy:[NSString stringWithFormat:@"%d",InstantBuy] paypal_id:[delegate.postProductArray objectAtIndex:13] shipping_cost:[delegate.postProductArray objectAtIndex:14] country_id:countryid filters:[self getFilter] youtube_link:[delegate.postProductArray objectAtIndex:18] show_location:[delegate.postProductArray objectAtIndex:20] child_id:[delegate.postProductArray objectAtIndex:21]];
             */
            [self addproduct:apiusername api_password:apipassword user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] item_id:@"0" item_name:[delegate.postProductArray objectAtIndex:2] item_des:encodedString price:[delegate.postProductArray objectAtIndex:4] size:[NSString stringWithFormat:@"%d",0] category:[delegate.postProductArray objectAtIndex:0] subcategory:[delegate.postProductArray objectAtIndex:1] chat_to_buy:[NSString stringWithFormat:@"%d",0] exchange_to_buy:[NSString stringWithFormat:@"%d",ExchangeBuy] currency:currencyformat lat:[NSString stringWithFormat:@"%@",[delegate.postProductArray objectAtIndex:10]] lon:[NSString stringWithFormat:@"%@",[delegate.postProductArray objectAtIndex:11]] address:[delegate.postProductArray objectAtIndex:7] shipping_time:@"" remove_img:@""  product_img:[responseStr componentsJoinedByString:@","] shipping_detail:@"" item_condition:itemcondition make_offer:FixedPrice instant_buy:[NSString stringWithFormat:@"%d",InstantBuy] paypal_id:[delegate.postProductArray objectAtIndex:13] shipping_cost:[delegate.postProductArray objectAtIndex:14] country_id:countryid filters:[self getFilter] youtube_link:[delegate.postProductArray objectAtIndex:18] show_location:show_location child_id:[delegate.postProductArray objectAtIndex:21] BucketId:[responsebucketStr componentsJoinedByString:@","]remove_bucketId:[delegate.removedBucketArray componentsJoinedByString:@","]];
            
        }
    }
}

- (NSString *)flattenHTML:(NSString *)html trimWhiteSpace:(BOOL)trim {
    
    NSScanner *theScanner;
    NSString *text = nil;
    
    theScanner = [NSScanner scannerWithString:html];
    
    while ([theScanner isAtEnd] == NO) {
        
        // find start of tag
        [theScanner scanUpToString:@"<" intoString:NULL] ;
        // find end of tag
        [theScanner scanUpToString:@">" intoString:&text] ;
        
        // replace the found tag with a space
        //(you can filter multi-spaces out later if you wish)
        html = [html stringByReplacingOccurrencesOfString:
                [ NSString stringWithFormat:@"%@>", text]
                                               withString:@""];
    }
    
    // trim off whitespace
    return trim ? [html stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]] : html;
}

- (NSString*)textToHtml:(NSString*)htmlString {
    
    htmlString = [htmlString stringByReplacingOccurrencesOfString:@"  " withString:@""];
    
    htmlString = [htmlString stringByReplacingOccurrencesOfString:@"&"  withString:@"&amp;"];
    htmlString = [htmlString stringByReplacingOccurrencesOfString:@"<"  withString:@"&lt;"];
    htmlString = [htmlString stringByReplacingOccurrencesOfString:@">"  withString:@"&gt;"];
    htmlString = [htmlString stringByReplacingOccurrencesOfString:@"\"" withString:@"&quot;"];
    htmlString = [htmlString stringByReplacingOccurrencesOfString:@"'"  withString:@"&#039;"];
    htmlString = [htmlString stringByReplacingOccurrencesOfString:@"strong"  withString:@"b"];
    htmlString = [htmlString stringByReplacingOccurrencesOfString:@"em"  withString:@"i"];
    htmlString = [htmlString stringByReplacingOccurrencesOfString:@"&lt;div&gt;&nbsp;&nbsp;&lt;br /&gt; &lt;/div&gt;"  withString:@"&lt;br /&gt;"];
    
    
    
    while ([htmlString rangeOfString:@"  "].length > 0) {
        htmlString = [htmlString stringByReplacingOccurrencesOfString:@"  " withString:@"&nbsp;"];
    }
    return htmlString;
}

-(NSString *)convertHTML:(NSString *)html
{
    NSScanner *myScanner;
    NSString *text = nil;
    myScanner = [NSScanner scannerWithString:html];
    while ([myScanner isAtEnd] == NO) {
        [myScanner scanUpToString:@"<" intoString:NULL] ;
        [myScanner scanUpToString:@">" intoString:&text] ;
        html = [html stringByReplacingOccurrencesOfString:[NSString stringWithFormat:@"%@>", text] withString:@" "];
    }
    html = [html stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    NSString *decodedString = [html stringByDecodingHTMLEntities];
    return decodedString;
}

- (NSString *)getFilter {
    NSMutableArray *finalArray = [NSMutableArray array];
    
    NSArray *originalArray = [delegate.postProductArray objectAtIndex:16];
    
    for (NSDictionary *dict in originalArray) {
        NSMutableDictionary *finalDict = [NSMutableDictionary dictionary];
        
        NSArray *result = dict[@"result"];
        NSMutableArray *cleanedResult = [NSMutableArray array];
        NSMutableArray *childLabels = [NSMutableArray array];
        NSMutableArray *childIds = [NSMutableArray array];
        
        for (NSDictionary *child in result) {
            NSString *childLabel = [child[@"child_label"] stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
            NSString *childId = [child[@"child_id"] stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
            
            [cleanedResult addObject:@{@"child_label": [NSString stringWithFormat:@" %@ ", childLabel],
                                       @"child_id": childId}];
            
            [childLabels addObject:[NSString stringWithFormat:@" %@ ", childLabel]];
            [childIds addObject:childId];
        }

        finalDict[@"result"] = cleanedResult;
        finalDict[@"subparent_label"] = dict[@"subparent_label"] ?: @"";
        finalDict[@"child_label"] = [childLabels componentsJoinedByString:@","];
        finalDict[@"parent_label"] = dict[@"parent_label"] ?: @"";
        finalDict[@"parent_id"] = dict[@"parent_id"] ?: @"";
        finalDict[@"type"] = dict[@"type"] ?: @"";
        finalDict[@"child_id"] = [childIds componentsJoinedByString:@","];
        finalDict[@"subparent_id"] = dict[@"subparent_id"] ?: @"";

        [finalArray addObject:finalDict];
    }

    NSError *error;
    NSData *jsonData = [NSJSONSerialization dataWithJSONObject:finalArray options:NSJSONWritingPrettyPrinted error:&error];

//    if (error) {
//        NSLog(@"Error creating JSON: %@", error);
//        return @"";
//    }

    NSString *jsonString = [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];
    return jsonString;
}

//-(NSString *)getFilter{
//    NSError * error;
//    NSData *jsonData = [NSJSONSerialization dataWithJSONObject:[delegate.postProductArray objectAtIndex:16] options:NSJSONWritingPrettyPrinted error:&error];
//    NSString *jsonString = [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];
//    return jsonString;
//}

#pragma mark - ImageUploadFunction

-(void)uploadfunction
{
    if ([delegate.addProductPhotos count]!=0)
    {
        [self performSelectorInBackground:@selector(encodePhotoInBackground:) withObject:[self scaleAndRotateImage:[delegate.addProductPhotos objectAtIndex:ImageIndex]]];
    }
}

#pragma mark  Upload Img Data

- (void)encodePhotoInBackground:(UIImage*)image {
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    CGFloat compression = 0.9f;
    CGFloat maxCompression = 0.1f;
    int maxFileSize = 250*500;
    NSData *imageData = UIImageJPEGRepresentation(image, compression);
    while ([imageData length] > maxFileSize && compression > maxCompression)
    {
        compression -= 0.1;
        imageData = UIImageJPEGRepresentation(image, compression);
    }
    [self performSelectorOnMainThread:@selector(saveImageData:) withObject:imageData waitUntilDone:NO];
    [pool release];
}

- (void)saveImageData:(NSData*)imageData
{
    UIImage * image = [UIImage imageWithData:imageData];
    [self uploadProfileImages:image];
}

#pragma mark uploadphoto
- (void)image:(UIImage *)image didFinishSavingWithError:(NSError *)error contextInfo:(void *)contextInfo {
    if (error)
    {
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"error"]
                                     message:[error localizedDescription]
                                     preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
            
        }];
        [alert addAction:yesButton];
        [self presentViewController:alert animated:YES completion:nil];
        
    }
}

- (void)imagePickerControllerDidCancel:(UIImagePickerController *)picker {
    [picker dismissViewControllerAnimated:YES completion:Nil];
}

- (void) uploadProfileImages:(UIImage *)img
{
    NSMutableDictionary* _params = [[NSMutableDictionary alloc] init];
    [_params setObject:@"item" forKey:@"type"];
    [_params setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] forKey:@"user_id"];
    NSLog(@"%@",_params);
    
    // the boundary string : a random string, that will not repeat in post data, to separate post data fields.
    NSString *BoundaryConstant = @"----------V2ymHFg03ehbqgZCaKO6jy";
    
    // string constant for the post parameter 'file'. My server uses this name: `file`. Your's may differ
    NSString* FileParamConstant = @"images";
    
    // the server url to which the image (or the media) is uploaded. Use your server url here
    NSURL* requestURL = [NSURL URLWithString:uploadImageURL];
    
    // create request
    NSMutableURLRequest *request = [[NSMutableURLRequest alloc] init];
    [request setCachePolicy:NSURLRequestReloadIgnoringLocalCacheData];
    [request setHTTPShouldHandleCookies:NO];
    [request setTimeoutInterval:30];
    [request setHTTPMethod:@"POST"];
    
    // set Content-Type in HTTP header
    NSString *contentType = [NSString stringWithFormat:@"multipart/form-data; boundary=%@", BoundaryConstant];
    [request setValue:contentType forHTTPHeaderField: @"Content-Type"];
    
    // post body
    NSMutableData *body = [NSMutableData data];
    
    // add params (all params are strings)
    for (NSString *param in _params) {
        [body appendData:[[NSString stringWithFormat:@"--%@\r\n", BoundaryConstant] dataUsingEncoding:NSUTF8StringEncoding]];
        [body appendData:[[NSString stringWithFormat:@"Content-Disposition: form-data; name=\"%@\"\r\n\r\n", param] dataUsingEncoding:NSUTF8StringEncoding]];
        [body appendData:[[NSString stringWithFormat:@"%@\r\n", [_params objectForKey:param]] dataUsingEncoding:NSUTF8StringEncoding]];
    }
    
    // add image data
    NSData *imageData = UIImageJPEGRepresentation(img, 1.0);
    if (imageData) {
        [body appendData:[[NSString stringWithFormat:@"--%@\r\n", BoundaryConstant] dataUsingEncoding:NSUTF8StringEncoding]];
        [body appendData:[[NSString stringWithFormat:@"Content-Disposition: form-data; name=\"%@\"; filename=\"image.jpg\"\r\n", FileParamConstant] dataUsingEncoding:NSUTF8StringEncoding]];
        [body appendData:[@"Content-Type: image/jpeg\r\n\r\n" dataUsingEncoding:NSUTF8StringEncoding]];
        [body appendData:imageData];
        [body appendData:[[NSString stringWithFormat:@"\r\n"] dataUsingEncoding:NSUTF8StringEncoding]];
    }
    
    [body appendData:[[NSString stringWithFormat:@"--%@--\r\n", BoundaryConstant] dataUsingEncoding:NSUTF8StringEncoding]];
    
    // setting the body of the post to the reqeust
    [request setHTTPBody:body];
    
    // set the content-length
    NSString *postLength = [NSString stringWithFormat:@"%lu", (unsigned long)[body length]];
    [request setValue:postLength forHTTPHeaderField:@"Content-Length"];
    
    // set URL
    [request setURL:requestURL];
    NSURLSession *session = [NSURLSession sharedSession];
    NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:request completionHandler:^(NSData *data, NSURLResponse *response, NSError *error)
                                      {
        if(data!=nil){
            dispatch_async(dispatch_get_main_queue(), ^{
                
                NSError *parseError = nil;
                NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                NSLog(@"%@",responseDictionary);
                [responseStr addObject:[[responseDictionary objectForKey:@"Image"]objectForKey:@"Name"]];
                [responsebucketStr addObject:[[responseDictionary objectForKey:@"Image"]objectForKey:@"BucketId"]];
                
                ImageIndex = ImageIndex+1;
                [self imageUplaodAndProductUploadFunction:ImageIndex];
                
            });
        }
    }];
    [dataTask resume];
}

// percentage of upload
-(void)connection:(NSURLConnection *)connection didSendBodyData:(NSInteger)bytesWritten totalBytesWritten:(NSInteger)totalBytesWritten totalBytesExpectedToWrite:(NSInteger)totalBytesExpectedToWrite{
    //        float num = totalBytesWritten;
    //        float total = totalBytesExpectedToWrite;
    //        float percent = num/total;
    //     NSLog(@"%f",percent);
}

-(void)connection:(NSURLConnection *)connection didReceiveData:(NSData *)data{
    NSString *returnString = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
    NSMutableDictionary * dict = [[NSMutableDictionary alloc]init];
    dict = [returnString JSONValue];
    [responseStr addObject:[[dict objectForKey:@"Image"]objectForKey:@"Name"]];
    [responsebucketStr addObject:[[dict objectForKey:@"Image"]objectForKey:@"BucketId"]];
}

-(void)connectionDidFinishLoading:(NSURLConnection *)connection
{
    ImageIndex = ImageIndex+1;
    [self imageUplaodAndProductUploadFunction:ImageIndex];
}

-(void)connection:(NSURLConnection *)connection didFailWithError:(NSError *)error
{
    [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
    
    UIAlertController * alert = [UIAlertController
                                 alertControllerWithTitle:[delegate.languageDict objectForKey:@"failed"]
                                 message:@"Image uploading failed"
                                 preferredStyle:UIAlertControllerStyleAlert];
    UIAlertAction* yesButton = [UIAlertAction
                                actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                style:UIAlertActionStyleDefault
                                handler:^(UIAlertAction * action) {
        
    }];
    [alert addAction:yesButton];
    [self presentViewController:alert animated:YES completion:nil];
    
    
    
}

#pragma mark Rotate
- (UIImage *)scaleAndRotateImage:(UIImage *)image
{
    int kMaxResolution = 640; // Or whatever
    CGImageRef imgRef = image.CGImage;
    CGFloat width = CGImageGetWidth(imgRef);
    CGFloat height = CGImageGetHeight(imgRef);
    CGAffineTransform transform = CGAffineTransformIdentity;
    CGRect bounds = CGRectMake(0, 0, width, height);
    if (width > kMaxResolution || height > kMaxResolution)
    {
        CGFloat ratio = width/height;
        if (ratio > 1)
        {
            bounds.size.width = kMaxResolution;
            bounds.size.height = roundf(bounds.size.width / ratio);
        }
        else
        {
            bounds.size.height = kMaxResolution;
            bounds.size.width = roundf(bounds.size.height * ratio);
        }
    }
    CGFloat scaleRatio = bounds.size.width / width;
    CGSize imageSize = CGSizeMake(CGImageGetWidth(imgRef), CGImageGetHeight(imgRef));
    CGFloat boundHeight;
    UIImageOrientation orient = image.imageOrientation;
    switch(orient) {
            
        case UIImageOrientationUp: //EXIF = 1
            transform = CGAffineTransformIdentity;
            break;
            
        case UIImageOrientationUpMirrored: //EXIF = 2
            transform = CGAffineTransformMakeTranslation(imageSize.width, 0.0);
            transform = CGAffineTransformScale(transform, -1.0, 1.0);
            break;
            
        case UIImageOrientationDown: //EXIF = 3
            transform = CGAffineTransformMakeTranslation(imageSize.width, imageSize.height);
            transform = CGAffineTransformRotate(transform, M_PI);
            break;
            
        case UIImageOrientationDownMirrored: //EXIF = 4
            transform = CGAffineTransformMakeTranslation(0.0, imageSize.height);
            transform = CGAffineTransformScale(transform, 1.0, -1.0);
            break;
            
        case UIImageOrientationLeftMirrored: //EXIF = 5
            boundHeight = bounds.size.height;
            bounds.size.height = bounds.size.width;
            bounds.size.width = boundHeight;
            transform = CGAffineTransformMakeTranslation(imageSize.height, imageSize.width);
            transform = CGAffineTransformScale(transform, -1.0, 1.0);
            transform = CGAffineTransformRotate(transform, 3.0 * M_PI / 2.0);
            break;
            
        case UIImageOrientationLeft: //EXIF = 6
            boundHeight = bounds.size.height;
            bounds.size.height = bounds.size.width;
            bounds.size.width = boundHeight;
            transform = CGAffineTransformMakeTranslation(0.0, imageSize.width);
            transform = CGAffineTransformRotate(transform, 3.0 * M_PI / 2.0);
            break;
            
        case UIImageOrientationRightMirrored: //EXIF = 7
            boundHeight = bounds.size.height;
            bounds.size.height = bounds.size.width;
            bounds.size.width = boundHeight;
            transform = CGAffineTransformMakeScale(-1.0, 1.0);
            transform = CGAffineTransformRotate(transform, M_PI / 2.0);
            break;
            
        case UIImageOrientationRight: //EXIF = 8
            boundHeight = bounds.size.height;
            bounds.size.height = bounds.size.width;
            bounds.size.width = boundHeight;
            transform = CGAffineTransformMakeTranslation(imageSize.height, 0.0);
            transform = CGAffineTransformRotate(transform, M_PI / 2.0);
            break;
        default:
            [NSException raise:NSInternalInconsistencyException format:@"Invalid image orientation"];
    }
    UIGraphicsBeginImageContext(bounds.size);
    CGContextRef context = UIGraphicsGetCurrentContext();
    if (orient == UIImageOrientationRight || orient == UIImageOrientationLeft) {
        CGContextScaleCTM(context, -scaleRatio, scaleRatio);
        CGContextTranslateCTM(context, -height, 0);
    }
    else {
        CGContextScaleCTM(context, scaleRatio, -scaleRatio);
        CGContextTranslateCTM(context, 0, -height);
    }
    
    CGContextConcatCTM(context, transform);
    
    CGContextDrawImage(UIGraphicsGetCurrentContext(), CGRectMake(0, 0, width, height), imgRef);
    UIImage *imageCopy = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return imageCopy;
}


-(void) poptoitemDetailPage:(NSMutableDictionary*)defaultDict
{
    ItemDetailPage * itemDetailPageObj = [[ItemDetailPage alloc]initWithNibName:@"ItemDetailPage" bundle:nil];
    [itemDetailPageObj detailPageArray:[[defaultDict objectForKey:@"result"]objectForKey:@"items"] selectedIndex:0];
    [self.navigationController pushViewController:itemDetailPageObj animated:YES];
    [itemDetailPageObj release];
    
}
#pragma mark - alertView

#pragma mark  Show Sucessful popup

-(void) showSuccessPopup:(BOOL) approveflag
{
    delegate.promoteProduct = @"YES";
    
    SucessView = [[[UIView alloc] init] autorelease];
    [SucessView setFrame:CGRectMake(0, delegate.windowHeight, delegate.windowWidth, delegate.windowHeight)];
    [SucessView setBackgroundColor:[UIColor colorWithRed:0/255.0f green:0/255.0f blue:0/255.0f alpha:0.9f]];
    //    self.popup = [KOPopupView popupView];
    ////    [self.popup.handleView addSubview:SucessView];
    //    SucessView.center = CGPointMake(self.popup.handleView.frame.size.width/2.0,
    //                                    self.popup.handleView.frame.size.height/2.0);
    
    UIImageView * tickIcon = [[[UIImageView alloc] init] autorelease];
    [tickIcon setFrame:CGRectMake((delegate.windowWidth/2)-30, (SucessView.frame.size.height/2)-80, 60, 60)];
    [tickIcon setImage:[UIImage imageNamed:@"Sucesstick.png"]];
    [SucessView addSubview:tickIcon];
    
    UIButton *CloseBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [CloseBtn setBackgroundColor:clearcolor];
    [CloseBtn setTag:1000];
    if (is_iPhoneX) {
        [CloseBtn setFrame:CGRectMake(delegate.windowWidth-60,35,50,50)];
    }else{
        [CloseBtn setFrame:CGRectMake(delegate.windowWidth-60,20,50,50)];
    }
    CloseBtn.imageEdgeInsets = UIEdgeInsetsMake(12, 0, 12, 0);
    [CloseBtn setImage:[UIImage imageNamed:@"takeclose.png"] forState:UIControlStateNormal];
    [CloseBtn setImage:[UIImage imageNamed:@"takeclose.png"] forState:UIControlStateHighlighted];
    [CloseBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [CloseBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [CloseBtn addTarget:self action:@selector(closePopup) forControlEvents:UIControlEventTouchUpInside];
    [SucessView addSubview:CloseBtn];
    
    UILabel * Sucesslabel = [[[UILabel alloc] init] autorelease];
    
    if(approveflag)
    {
        [Sucesslabel setText:[delegate.languageDict objectForKey:@"successfully_posted"]];
    }
    else
    {
        [Sucesslabel setText:[delegate.languageDict objectForKey:@"successfully_postedadmin"]];
    }
    
    
    [Sucesslabel setTextAlignment:NSTextAlignmentCenter];
    [Sucesslabel setTextColor:whitecolor];
    [Sucesslabel setNumberOfLines:2];
    [Sucesslabel setFrame:CGRectMake((delegate.windowWidth-280)/2, (SucessView.frame.size.height/2)-20, 280,60)];
    [Sucesslabel setFont:[UIFont fontWithName:appFontRegular size:20]];
    [Sucesslabel setAdjustsFontSizeToFitWidth:YES];
    [SucessView addSubview:Sucesslabel];
    
    UIButton * promoteBtn = [[[UIButton alloc] init]autorelease];
    [promoteBtn setFrame:CGRectMake((delegate.windowWidth/2)-120, (SucessView.frame.size.height/2)+60,240,45)];
    [promoteBtn setBackgroundColor:GreenAppColor];
    [promoteBtn setTitle:[delegate.languageDict objectForKey:@"promote_listing"] forState:UIControlStateNormal];
    promoteBtn.titleLabel.font = ButtonFont;
    [promoteBtn setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
    promoteBtn.layer.masksToBounds=YES;
    promoteBtn.layer.cornerRadius=4;
    [promoteBtn addTarget:self action:@selector(redirectPromotionPage) forControlEvents:UIControlEventTouchUpInside];
    [SucessView addSubview:promoteBtn];
    //    [self.popup show];
    //   [self.view addSubview:SucessView];
    UIWindow *currentWindow = [UIApplication sharedApplication].keyWindow;
    [currentWindow addSubview:SucessView];
    [currentWindow bringSubviewToFront:SucessView];
    [self stopLoading];
    [UIView animateWithDuration:0.3
                          delay:0.1
                        options: UIViewAnimationOptionCurveEaseIn
                     animations:^{
        [SucessView setFrame:CGRectMake(0,0, delegate.windowWidth, delegate.windowHeight)];
    }
                     completion:^(BOOL finished){
    }];
}

-(void)showAlertconroll:(NSString *)message tag:(int)tag
{
    NSString * subject = @"";
    if (tag==1)
    {
        subject = [delegate.languageDict objectForKey:@"success"];
    }
    else
    {
        subject = @"Error!";
    }
    UIAlertController *controller = [UIAlertController alertControllerWithTitle: subject
                                                                        message: message
                                                                 preferredStyle: UIAlertControllerStyleAlert];
    UIAlertAction *alertAction = [UIAlertAction actionWithTitle: @"Ok"
                                                          style: UIAlertActionStyleDestructive
                                                        handler: ^(UIAlertAction *action) {
        if (tag==1)
        {
            
            [delegate.tabViewControllerObj.tabBarController selectTab:0];
            
        }
    }];
    [controller addAction: alertAction];
    [self.view.window.rootViewController presentViewController: controller animated: YES completion: nil];
}
- (BOOL)canPerformAction:(SEL)action withSender:(id)sender
{
    if (action == @selector(copy:) ||
        action == @selector(paste:)||
        action == @selector(cut:))
    {
        return NO;
    }
    return [super canPerformAction:action withSender:sender];
}



- (void)touchesBegan:(NSSet *)touches withEvent:(UIEvent *)event {
    UITouch *touch = [[event allTouches] anyObject];
    if ([[touch.view class] isSubclassOfClass:[UITableView class]])
    {
        [self.view endEditing:YES];
    }
}

#pragma  mark - Dealloc and memory Warning

- (void)dealloc {
    [super dealloc];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
}
@end



/*
 userUpdate:
 api_username=joySale&api_password=0RWK9XM8&user_id=120&item_id=1514&item_name=Shshshs&item_des=Dhdhdh&price=2000&size=0&category=2&subcategory=17&chat_to_buy=0&exchange_to_buy=2&currency=₹-INR&lat=9.925201&lon=78.119774&address=Madurai, Tamil Nadu, India&shipping_time=&remove_img=&product_img={
     BucketId = 8;
     height = 350;
     "item_url_main_350" = "https://locker-0-u5.s3.ap-south-1.amazonaws.com/Products/671743765525.jpg";
     "item_url_main_original" = "https://locker-0-u5.s3.ap-south-1.amazonaws.com/Products/671743765525.jpg";
     width = 350;
 }&shipping_detail=&item_condition=Open Box&make_offer=0&instant_buy=2&paypal_id=&shipping_cost=&country_id=&giving_away=no&sold=false&filters=[
   {
     "result" : [
       {
         "child_label" : "3 BHK",
         "child_id" : "1098"
       }
     ],
     "subparent_label" : "",
     "child_label" : "3 BHK",
     "parent_label" : "BHK type",
     "parent_id" : "11",
     "type" : "dropdown",
     "child_id" : "1098",
     "subparent_id" : ""
   },
   {
     "result" : [
       {
         "child_label" : "Gas Pipeline ",
         "child_id" : "1584"
       },
       {
         "child_label" : " Gym ",
         "child_id" : "1586"
       },
       {
         "child_label" : " Gated Community ",
         "child_id" : "1588"
       },
       {
         "child_label" : " Pets Allowed ",
         "child_id" : "1590"
       },
       {
         "child_label" : " Fridge ",
         "child_id" : "1592"
       },
       {
         "child_label" : "Free WiFi",
         "child_id" : "1594"
       }
     ],
     "subparent_label" : "",
     "child_label" : "Gas Pipeline , Gym , Gated Community , Pets Allowed , Fridge ,Free WiFi",
     "parent_label" : "Amenities",
     "parent_id" : "13",
     "type" : "dropdown",
     "child_id" : "1584,1586,1588,1590,1592,1594",
     "subparent_id" : ""
   }
 ]&youtube_link=&show_location=Madurai, Tamil Nadu, India&childcategory=&BucketId=&remove_bucketId=(null)
 
 
 <OS_dispatch_data: data[0x12a9894a0] = { composite, size = 81751, num_records = 14 , flatbuf = 0x12ac84000 record[0] = { from = 9, length = 8192, data_object = 0x28076fd40 }, record[1] = { from = 9, length = 8192, data_object = 0x28076ff00 }, record[2] = { from = 8210, length = 8174, data_object = 0x28076ff00 }, record[3] = { from = 0, length = 12, data_object = 0x28076ecc0 }, record[4] = { from = 9, length = 8192, data_object = 0x280769cc0 }, record[5] = { from = 8210, length = 8057, data_object = 0x280769cc0 }, record[6] = { from = 9, length = 3900, data_object = 0x280768980 }, record[7] = { from = 9, length = 7322, data_object = 0x280768c40 }, record[8] = { from = 9, length = 8192, data_object = 0x280768900 }, record[9] = { from = 8210, length = 8174, data_object = 0x280768900 }, record[10] = { from = 0, length = 18, data_object = 0x280768380 }, record[11] = { from = 27, length = 8192, data_object = 0x280768380 }, record[12] = { from = 8228, length = 5129, data_object = 0x280768380 }, record[13] = { from = 9, length = 5, data_object = 0x2807688c0 }, }>

 */



