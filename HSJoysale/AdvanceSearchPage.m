//
//  AdvanceSearchPage.m
//  HSJoysale
//
//  Created by BTMANI on 17/12/14.
//  Copyright © 2016 Hitasoft. All rights reserved.
//
/*
 * Home page filter
 */

#import "AdvanceSearchPage.h"
#import "AppDelegate.h"
#import "NYSliderPopover.h"
#import "FilterSubcategory.h"
#import "PickLocation.h"
#import "AddproductCategory.h"
#import "ParentFilterPage.h"
#import "AddproductCondition.h"


@interface AdvanceSearchPage () <TTRangeSliderDelegate,locationDelegate>


@property (nonatomic, strong) IBOutlet NYSliderPopover *slider;
- (IBAction)sliderValueChanged:(id)sender;

@end

@implementation AdvanceSearchPage
@synthesize slider;

- (void)viewDidLoad {
    
    [super viewDidLoad];
    [self setNeedsStatusBarAppearanceUpdate];
    //initialization
    delegate.sortbyFlag = true;
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    subcategoryArray =  [[NSMutableArray alloc]initWithCapacity:0];
    nearby_change = false;
    //appearance
    [[NSUserDefaults standardUserDefaults] setObject:delegate.search_address forKey:@"search_temp_address"];
    
    [[NSUserDefaults standardUserDefaults] setObject:[NSString stringWithFormat:@"%f",delegate.search_lat] forKey:@"search_temp_lat"];
    [[NSUserDefaults standardUserDefaults] setObject:[NSString stringWithFormat:@"%f",delegate.search_lng] forKey:@"search_temp_lng"];
    [[NSUserDefaults standardUserDefaults] synchronize];
    [self.view.layer setMasksToBounds:YES];
    if (isAboveiOSVersion7)
    {
        self.edgesForExtendedLayout = UIRectEdgeNone;
    }
    [self.view setBackgroundColor:BackGroundColor];

    //UI frame
    homeimg = [[UIImageView alloc] init];
    designimg = [[UIImageView alloc] init];
    mileimg = [[UIImageView alloc] init];
    milelable = [[UILabel alloc] init];
    minPrice = [[UILabel alloc]init];
    maxPrice = [[UILabel alloc]init];
    if (is_iPhoneX) {
        FilterView = [[UIView alloc] initWithFrame:CGRectMake(0, delegate.windowHeight-160,delegate.windowWidth, 80)];
        SaveFilter.frame =  CGRectMake(10, 10, delegate.windowWidth-20, 40);

    }else{
        FilterView = [[UIView alloc] initWithFrame:CGRectMake(0, delegate.windowHeight-125,delegate.windowWidth, 60)];
    }
    //functionality
    NSLog(@"%@",delegate.HomeSearchArray);
    
    //Copy Main data to temp array
    [delegate.HomeSearchtempArray replaceObjectAtIndex:0 withObject:[delegate.HomeSearchArray objectAtIndex:0]];//latitude
    [delegate.HomeSearchtempArray replaceObjectAtIndex:1 withObject:[delegate.HomeSearchArray objectAtIndex:1]];//longitude
//    [delegate.HomeSearchtempArray replaceObjectAtIndex:2 withObject:[delegate.HomeSearchArray objectAtIndex:2]];//address //Sathish
//    [delegate.HomeSearchtempArray replaceObjectAtIndex:2 withObject:delegate.search_address];//address //Sathish
    [delegate.HomeSearchtempArray replaceObjectAtIndex:2 withObject:delegate.home_address];//address //Sathish

    if([[delegate.HomeSearchArray objectAtIndex:3] containsString:@"0 -"]){
        NSString * distanceStr = [delegate.HomeSearchArray objectAtIndex:3];
        distanceStr = [distanceStr stringByReplacingOccurrencesOfString:@"0 - " withString:@""];
        NSArray *DistanceArr = [distanceStr componentsSeparatedByString:@" "];
       
            [delegate.HomeSearchtempArray replaceObjectAtIndex:3 withObject:[DistanceArr objectAtIndex:0]];
    }
    //distance
    [delegate.HomeSearchtempArray replaceObjectAtIndex:4 withObject:[delegate.HomeSearchArray objectAtIndex:4]];//postwithin
    [delegate.HomeSearchtempArray replaceObjectAtIndex:5 withObject:[delegate.HomeSearchArray objectAtIndex:5]];//sortby
    [delegate.HomeSearchtempArray replaceObjectAtIndex:6 withObject:[delegate.HomeSearchArray objectAtIndex:9]];
    [delegate.HomeDictForCatIDtemp removeAllObjects];
    delegate.HomeDictForCatIDtemp = [delegate.HomeDictForCatID mutableCopy];
    
    //properties
    
    [delegate.HomeSearchtempArray replaceObjectAtIndex:7 withObject:[delegate.HomeSearchArray objectAtIndex:6]];//cat id
    [delegate.HomeSearchtempArray replaceObjectAtIndex:8 withObject:[delegate.HomeSearchArray objectAtIndex:13]];//cat name
    [delegate.HomeSearchtempArray replaceObjectAtIndex:9 withObject:[delegate.HomeSearchArray objectAtIndex:7]];//sub id
    [delegate.HomeSearchtempArray replaceObjectAtIndex:10 withObject:[delegate.HomeSearchArray objectAtIndex:14]];//sub name
    [delegate.HomeSearchtempArray replaceObjectAtIndex:11 withObject:[delegate.HomeSearchArray objectAtIndex:24]];//child id
    [delegate.HomeSearchtempArray replaceObjectAtIndex:12 withObject:[delegate.HomeSearchArray objectAtIndex:25]];//child name
    [delegate.HomeSearchtempArray replaceObjectAtIndex:13 withObject:[delegate.HomeSearchArray objectAtIndex:10]];//filter params
    [delegate.HomeSearchtempArray replaceObjectAtIndex:14 withObject:[delegate.HomeSearchArray objectAtIndex:11]];//filter array
    [delegate.HomeSearchtempArray replaceObjectAtIndex:15 withObject:[delegate.HomeSearchArray objectAtIndex:12]];//filter params id
    [delegate.HomeSearchtempArray replaceObjectAtIndex:16 withObject:[delegate.HomeSearchArray objectAtIndex:15]];//product condition enable
    [delegate.HomeSearchtempArray replaceObjectAtIndex:17 withObject:[delegate.HomeSearchArray objectAtIndex:16]];//product condition name
    [delegate.HomeSearchtempArray replaceObjectAtIndex:18 withObject:[delegate.HomeSearchArray objectAtIndex:17]];//filter scroll array home
    [delegate.HomeSearchtempArray replaceObjectAtIndex:19 withObject:[delegate.HomeSearchArray objectAtIndex:18]];//filter min value
    [delegate.HomeSearchtempArray replaceObjectAtIndex:20 withObject:[delegate.HomeSearchArray objectAtIndex:19]];//filter max value
    [delegate.HomeSearchtempArray replaceObjectAtIndex:21 withObject:[delegate.HomeSearchArray objectAtIndex:20]];//filter min val placeholder
    [delegate.HomeSearchtempArray replaceObjectAtIndex:22 withObject:[delegate.HomeSearchArray objectAtIndex:21]];//filter max val ph
    [delegate.HomeSearchtempArray replaceObjectAtIndex:23 withObject:[delegate.HomeSearchArray objectAtIndex:22]];//edit min val ph
    [delegate.HomeSearchtempArray replaceObjectAtIndex:24 withObject:[delegate.HomeSearchArray objectAtIndex:23]];//edit max val ph

    
    [advanceSearchPageTabel setBackgroundColor:BackGroundColor];
    if (is_iPhoneX) {
        [advanceSearchPageTabel setFrame:CGRectMake(0,0,delegate.windowWidth,delegate.windowHeight-155)];
    }else{
        [advanceSearchPageTabel setFrame:CGRectMake(0,0,delegate.windowWidth,delegate.windowHeight-120)];
    }    [advanceSearchPageTabel setTag:101];
    
    postwithinArray = [[NSMutableArray alloc] init];
    [postwithinArray addObject:[delegate.languageDict objectForKey:@"last24h"]];
    [postwithinArray addObject:[delegate.languageDict objectForKey:@"last7d"]];
    [postwithinArray addObject:[delegate.languageDict objectForKey:@"last30d"]];
    [postwithinArray addObject:[delegate.languageDict objectForKey:@"allproducts"]];
    
    shortbyArray = [[NSMutableArray alloc] init];
    [shortbyArray addObject:[delegate.languageDict objectForKey:@"near_me"]];
    [shortbyArray addObject:[delegate.languageDict objectForKey:@"recent"]];
    [shortbyArray addObject:[delegate.languageDict objectForKey:@"popular"]];
    if (delegate.promotionModuleFlag) {
        [shortbyArray addObject:[delegate.languageDict objectForKey:@"urgent"]];
    }
    [shortbyArray addObject:[delegate.languageDict objectForKey:@"hightolow"]];
    [shortbyArray addObject:[delegate.languageDict objectForKey:@"lowtohigh"]];
    
    [SaveFilter setFrame:CGRectMake(5, 10, (delegate.windowWidth)-10, 40)];
    SaveFilter.layer.cornerRadius=4;
    SaveFilter.layer.masksToBounds=YES;
    [SaveFilter setTitle:[delegate.languageDict objectForKey:@"save"] forState:UIControlStateNormal];
    [SaveFilter.titleLabel setAdjustsFontSizeToFitWidth:YES];

    [SaveFilter setBackgroundColor:AppThemeColor];
    [SaveFilter setTitleColor:whitecolor forState:UIControlStateNormal];
    [FilterView setBackgroundColor:whitecolor];
    [SaveFilter.titleLabel setFont:ButtonFont];
    [FilterView.layer setBorderWidth:1];
    [FilterView.layer setBorderColor:BackGroundColor.CGColor];
    FilterView.layer.masksToBounds = NO;
    [FilterView addSubview:SaveFilter];
    [self.view addSubview:FilterView];
    if ([[delegate.HomeSearchtempArray objectAtIndex:6]isEqualToString:@""])
    {

        minimumPrice = 0;
        maximumPrice = 999999999999;
        
        updateZero = true;

    }
    else
    {
        NSArray *arr = [[delegate.HomeSearchtempArray objectAtIndex:6] componentsSeparatedByString:@"-"];
        minimumPrice = [[arr objectAtIndex:0]longLongValue];
        maximumPrice = [[arr objectAtIndex:1]longLongValue];
        updateZero = true;
    }
    
    //Function call
    [self barButtonFunction];
    dispatch_async(dispatch_get_main_queue(), ^{
    [self categoryDataParing];
    });
}
#pragma mark - for backNavigation
//- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldBeRequiredToFailByGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer
//{
//    return YES;
//}
#pragma  mark viewwillappear

-(void)viewWillAppear:(BOOL)animated{


    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }else{
        
    [self setNeedsStatusBarAppearanceUpdate];
        self.navigationController.view.backgroundColor = AppThemeColor;
        if (@available(iOS 13.0, *)) {
            self.navigationController.navigationBar.standardAppearance.backgroundColor = AppThemeColor;
        } else {
            // Fallback on earlier versions
        }
        [self.navigationController.navigationBar setBarTintColor:AppThemeColor];
        [self.navigationController.navigationBar setTranslucent:NO];
        [self.view.layer setMasksToBounds:YES];
       //100
      /*  NSString *homeAddress = delegate.home_address;
        
        // Split the string by ","
        NSArray *components = [homeAddress componentsSeparatedByString:@","];

        // Check if the count is exactly 4
        if (components.count == 5) {
            // condition added by munish
        }else{
            NSString * distanceStr = [delegate.HomeSearchArray objectAtIndex:3];
            distanceStr = [distanceStr stringByReplacingOccurrencesOfString:@"0 - " withString:@""];
            if (![distanceStr isEqualToString:[NSString stringWithFormat:@"%@",[delegate.addcategoryFilterDict objectForKey:@"distance"]]] && ![[[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_address"] isEqualToString:@"WorldWide"] && ![[delegate.HomeSearchArray objectAtIndex:3]isEqualToString:[NSString stringWithFormat:@"%@",@""]])
            {
                //[delegate.HomeSearchArray objectAtIndex:3]
                NSArray *DistanceArr = [distanceStr componentsSeparatedByString:@" "];
                if([[delegate.HomeSearchtempArray objectAtIndex:3] isEqual:@""]){
                    
                }else{
                    [delegate.HomeSearchtempArray replaceObjectAtIndex:3 withObject:[DistanceArr objectAtIndex:0]];
                }
            }
            else
            {
                //            if (![[[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_address"] isEqualToString:@"WorldWide"]) {
                if (![[delegate.HomeSearchtempArray objectAtIndex:2] isEqualToString:@"WorldWide"]){
                    //100
                    [delegate.HomeSearchtempArray replaceObjectAtIndex:3 withObject:[NSString stringWithFormat:@"%@",[delegate.addcategoryFilterDict objectForKey:@"distance"]]];
                    NSLog(@"Distance value: %@", [delegate.addcategoryFilterDict objectForKey:@"distance"]);

                }else{
                    [delegate.HomeSearchtempArray replaceObjectAtIndex:3 withObject:@""];
                }
            }
        }*/
      /*
        NSString *search_locationAddress = [delegate.HomeSearchtempArray objectAtIndex:2];
        NSArray *search_locationAddress_components = [search_locationAddress componentsSeparatedByString:@","];
        if (!([[search_locationAddress uppercaseString] isEqualToString: @"WORLDWIDE"])){
            slider.userInteractionEnabled = YES;
            if ((search_locationAddress_components.count == 1) || (search_locationAddress_components.count == 2) || (search_locationAddress_components == nil)){
                [delegate.HomeSearchtempArray replaceObjectAtIndex:5 withObject: [delegate.languageDict objectForKey:@"recent"]];
            }else if (search_locationAddress_components.count == 3){
                [delegate.HomeSearchtempArray replaceObjectAtIndex:5 withObject: [delegate.languageDict objectForKey:@"near_me"]];
            }else if (search_locationAddress_components.count > 3){
                if([[delegate.adminDict objectForKey:@"location_sort"] isEqualToString:@"1"]){
                    [delegate.HomeSearchtempArray replaceObjectAtIndex:5 withObject: [delegate.languageDict objectForKey:@"near_me"]];
                }else if (([[delegate.adminDict objectForKey:@"location_sort"] isEqualToString:@"2"]) || ([[delegate.adminDict objectForKey:@"location_sort"] isEqualToString:@"3"])){
                    [delegate.HomeSearchtempArray replaceObjectAtIndex:5 withObject: [delegate.languageDict objectForKey:@"recent"]];
                }else{
                    NSString *replacementValue = [delegate.languageDict objectForKey:@"no_recent_nearby"];
                    if (replacementValue) {
                        [delegate.HomeSearchtempArray replaceObjectAtIndex:5 withObject:replacementValue];
                    } else {
                        NSLog(@"Value for key 'no_recent_nearby' is nil. Cannot update HomeSearchtempArray.");
                    }
                }
            }
       
//            if(!([[delegate.HomeSearchArray objectAtIndex:5] isEqualToString:[delegate.languageDict objectForKey:@"recent"]] || [[delegate.HomeSearchArray objectAtIndex:5] isEqualToString:[delegate.languageDict objectForKey:@"near_me"]])){
//                [delegate.HomeSearchtempArray replaceObjectAtIndex:5 withObject:[delegate.HomeSearchArray objectAtIndex:5]];//sortby
//            }
        }else{
            slider.userInteractionEnabled = NO;
        }
        */
        NSString *currentValue = delegate.HomeSearchtempArray[5];
        NSString *recent = delegate.languageDict[@"recent"];
        NSString *nearMe = delegate.languageDict[@"near_me"];

        if (!([currentValue isEqualToString:recent] || [currentValue isEqualToString:nearMe] || [currentValue isEqualToString:@""])) {
                        [delegate.HomeSearchtempArray replaceObjectAtIndex:5 withObject:[delegate.HomeSearchArray objectAtIndex:5]];//sortby
        }else{
            NSString *searchLocation = delegate.HomeSearchtempArray[2];
            NSArray *locationComponents = [searchLocation componentsSeparatedByString:@","];
            
            if (![[searchLocation uppercaseString] isEqualToString:@"WORLDWIDE"]) {
                slider.userInteractionEnabled = YES;
                
                NSString *replacementValue = nil;
                
                if (locationComponents.count <= 2 || locationComponents == nil) {
                        replacementValue = delegate.languageDict[@"recent"];
                } else if (locationComponents.count == 3) {
                    if([[delegate.HomeSearchArray objectAtIndex:5] isEqualToString:@""]){
                        replacementValue = delegate.languageDict[@"near_me"];
                    }else{
                        delegate.HomeSearchtempArray[5] = delegate.HomeSearchArray[5];
                    }
                } else {
                    NSString *locationSort = delegate.adminDict[@"location_sort"];
                    
                    if ([locationSort isEqualToString:@"1"]) {
                        if([[delegate.HomeSearchtempArray objectAtIndex:5] isEqualToString:@""]){
                            replacementValue = delegate.languageDict[@"near_me"];
                        }else{
                            delegate.HomeSearchtempArray[5] = delegate.HomeSearchArray[5];
                        }
                    } else if ([locationSort isEqualToString:@"2"] || [locationSort isEqualToString:@"3"]) {
                        if([[delegate.HomeSearchArray objectAtIndex:5] isEqualToString:@""]){
                            replacementValue = delegate.languageDict[@"recent"];}
                        else{
                            delegate.HomeSearchtempArray[5] = delegate.HomeSearchArray[5];
                        }
                    } else {
                        replacementValue = delegate.languageDict[@"no_recent_nearby"] ?: nil;
                        if (!replacementValue) {
                            NSLog(@"Value for key 'no_recent_nearby' is nil. Cannot update HomeSearchtempArray.");
                        }
                    }
                }
                
                if (replacementValue) {
                    delegate.HomeSearchtempArray[5] = replacementValue;
                }
            } else {
                slider.userInteractionEnabled = NO;
            }
        }
        if ([self.navigationController respondsToSelector:@selector(interactivePopGestureRecognizer)]) {
                    self.navigationController.interactivePopGestureRecognizer.enabled = NO;
                }
    [self viewAppearance];
dispatch_async(dispatch_get_main_queue(), ^{
    [self defaultDataParsing];
        });
    self.edgesForExtendedLayout = UIRectEdgeBottom;

            
    if (([maxPrice.text isEqualToString:@"999999999999"]) || ([maxPrice.text isEqualToString:@"999999995904"])) {
           [maxPrice setText:@"999999999999"];

       }

//Add
        if((([[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:19]]  isEqual: @"0"]) || ([[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:19]]  isEqual: @""])) && [[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:21]]  isEqual: @""]){
            minimumPrice = 0;
            
        }
        else {
            updateZero = true;

        minimumPrice = [[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:19]] longLongValue];

        }

        if((([[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:20]]  isEqual: @"0"]) || ([[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:20]]  isEqual: @""])) && [[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:22]]  isEqual: @""]){
            maximumPrice = 999999999999;
        }
        else {
            maximumPrice = [[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:20]] longLongValue];
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            [advanceSearchPageTabel reloadData];
        });

        if (delegate.sortbyFlag){
            dispatch_async(dispatch_get_main_queue(), ^{
            [self scrolltobottom];
            });
                
        }
    [super viewWillAppear:YES];
    }

    
}

-(void)scrolltobottom{
    
    
    if (advanceSearchPageTabel.contentSize.height > advanceSearchPageTabel.frame.size.height)
        {
            CGPoint offset = CGPointMake(0, advanceSearchPageTabel.contentSize.height - advanceSearchPageTabel.frame.size.height);
            [advanceSearchPageTabel setContentOffset:offset animated:YES];
        }
}
- (UIStatusBarStyle)preferredStatusBarStyle
{
    return UIStatusBarStyleLightContent;
}

-(void)textFieldDidBeginEditing:(UITextField *)textField {
    if(textField.tag == 405){
         NSString *minprice = [NSString stringWithFormat:@"%@",minPriceTextField.text];
         minimumPrice = [minprice longLongValue];
        
        if([textField.text length]==1 && [textField.text isEqualToString:@"0"])
        {
            //textField.text = @"";
            
        }
        
     }else if(textField.tag == 406){
         NSString *maxprice = [NSString stringWithFormat:@"%@",maxPriceTextField.text];
         maximumPrice = [maxprice longLongValue];
     }
    
    
   NSLog(@"Text field did begin editing");
}

- (BOOL)textFieldShouldClear:(UITextField *)textField{
    
    if(textField.tag==405 || textField.tag == 406){
        if(minPriceTextField.text.length >0 && maxPriceTextField.text.length >0){
            updateZero = true;
        }else{
            updateZero = false;

        }
        
    }
    
    
    return YES;
}

// This method is called once we complete editing
-(void)textFieldDidEndEditing:(UITextField *)textField {
    
   NSLog(@"Text field ended editing");

    
        if(textField.tag == 405){
            NSString *immutableminString = [[NSString stringWithFormat:@"%@",minPriceTextField.text] stringByReplacingOccurrencesOfString:@"," withString:@""];
            
            [delegate.HomeSearchtempArray replaceObjectAtIndex:19 withObject:immutableminString];
//            [delegate.HomeSearchtempArray replaceObjectAtIndex:21 withObject:immutableminString];

            if([[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:19]] isEqualToString:[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:21]]]){
                          [delegate.HomeSearchtempArray replaceObjectAtIndex:23 withObject:@"yes"];

                      }
            
//        [delegate.HomeSearchtempArray replaceObjectAtIndex:19 withObject:[NSString stringWithFormat:@"%@",minPriceTextField.text]];

        NSString *minpriceVal = [NSString stringWithFormat:@"%@",minPriceTextField.text];
        NSString *minprice = [minpriceVal stringByReplacingOccurrencesOfString:@"," withString:@""];
            minimumPrice = [minprice longLongValue];
            
            NSString  * rangeMin = [NSString stringWithFormat:@"%lld",minimumPrice];

            if(minimumPrice==0) {
    
                      [minPrice setText:@"Zero"];
    
                  }

            
            else if(rangeMin.length<3) {

                 [minPrice setText:@""];

             }


            else if(rangeMin.length==3) {

                [minPrice setText:@"Hundred"];

            }
           else if(rangeMin.length==4 || rangeMin.length==5) {

                [minPrice setText:@"Thousand"];

            }
           else if(rangeMin.length==6 || rangeMin.length==7) {
               [minPrice setText:@"Lakh"];

           }
           else if(rangeMin.length>7) {
               [minPrice setText:@"Crore"];
           }
            [advanceSearchPageTabel reloadData];
            
        }else if(textField.tag == 406){
            
            NSString *immutableminString = [[NSString stringWithFormat:@"%@",maxPriceTextField.text] stringByReplacingOccurrencesOfString:@"," withString:@""];
            
            [delegate.HomeSearchtempArray replaceObjectAtIndex:20 withObject:immutableminString];
//            [delegate.HomeSearchtempArray replaceObjectAtIndex:22 withObject:immutableminString];

            if([[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:20]] isEqualToString:[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:22]]]){
                          [delegate.HomeSearchtempArray replaceObjectAtIndex:24 withObject:@"yes"];

                      }

            //

        NSString *maxpriceVal = [NSString stringWithFormat:@"%@",maxPriceTextField.text];
        NSString *maxprice = [maxpriceVal stringByReplacingOccurrencesOfString:@"," withString:@""];
//            [[delegate.HomeSearchtempArray objectAtIndex:3] floatValue]
            maximumPrice = [maxprice longLongValue];
            
            NSString * rangeMax = [NSString stringWithFormat:@"%lld",maximumPrice];

            
        if(maximumPrice==0) {
      
                       [maxPrice setText:@"Zero"];
      
                   }

            
          else  if(rangeMax.length<3) {

                 [maxPrice setText:@""];

             }

           else if(rangeMax.length==3) {

               [maxPrice setText:@"Hundred"];

           }
          else if(rangeMax.length==4 || rangeMax.length==5) {

               [maxPrice setText:@"Thousand"];

           }
          else if(rangeMax.length==6 || rangeMax.length==7) {
              [maxPrice setText:@"Lakh"];

          }
          else if(rangeMax.length>7) {
              [maxPrice setText:@"Crore"];
          }

            
            
//            [delegate.HomeSearchtempArray replaceObjectAtIndex:3 withObject:maxprice];
//            [delegate.HomeSearchtempArray replaceObjectAtIndex:3 withObject:[NSString stringWithFormat:@"%.0f", [maxprice floatValue]]];

//            slider.value=[maxprice longLongValue];
//           [self updatePopoverFrame:slider.value];
            [advanceSearchPageTabel reloadData];
        }
    
    if(textField.tag == 405){
        if([minPriceTextField.text isEqualToString:@"1"]){
            minimumPrice = 001;
        } else if([minPriceTextField.text isEqualToString:@"2"]){
            minimumPrice = 002;
        }else if([minPriceTextField.text isEqualToString:@"3"]){
            minimumPrice = 003;
        }else if([minPriceTextField.text isEqualToString:@"4"]){
            minimumPrice = 004;
        }else if([minPriceTextField.text isEqualToString:@"5"]){
            minimumPrice = 005;
        }else if([minPriceTextField.text isEqualToString:@"6"]){
            minimumPrice = 006;
        }else if([minPriceTextField.text isEqualToString:@"7"]){
            minimumPrice = 007;
        }else if([minPriceTextField.text isEqualToString:@"8"]){
            minimumPrice = 8;
        }else if([minPriceTextField.text isEqualToString:@"9"]){
            minimumPrice = 9;
        }else if([minPriceTextField.text isEqualToString:@"10"]){
            minimumPrice = 10;
        }
    }
    
    if(textField.tag == 406){
        if([maxPriceTextField.text isEqualToString:@"1"]){
            maximumPrice = 001;
        } else if([maxPriceTextField.text isEqualToString:@"2"]){
            maximumPrice = 002;
        } if([maxPriceTextField.text isEqualToString:@"3"]){
            maximumPrice = 003;
        } if([maxPriceTextField.text isEqualToString:@"4"]){
            maximumPrice = 004;
        } if([maxPriceTextField.text isEqualToString:@"5"]){
            maximumPrice = 005;
        } if([maxPriceTextField.text isEqualToString:@"6"]){
            maximumPrice = 006;
        } if([maxPriceTextField.text isEqualToString:@"7"]){
            maximumPrice = 7;
        } if([maxPriceTextField.text isEqualToString:@"8"]){
            maximumPrice = 8;
        } if([maxPriceTextField.text isEqualToString:@"9"]){
            maximumPrice = 9;
        } if([maxPriceTextField.text isEqualToString:@"10"]){
            maximumPrice = 10;
        }
    }


    
    NSLog(@"%@",minPriceTextField.text);

}

//

-(BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string {
    
  //  max - 406 min -405
    if((!([maxPriceTextField.text isEqualToString:@""])) && (!([minPriceTextField.text isEqualToString:@""]))){
        updateZero = true;
    }else{
        updateZero = false;

    }

    NSString *resultText = nil;
    
        if(textField.tag == 406)
        {
            resultText = [maxPriceTextField.text stringByReplacingCharactersInRange:range withString:string];
       
        
        if (resultText.length < 14){
            if (([string isEqualToString:@"0"] || [string isEqualToString:@""]) && [textField.text rangeOfString:@"."].location < range.location) {
                return YES;
        }

        
        NSCharacterSet *cs = [[NSCharacterSet characterSetWithCharactersInString:@"0123456789"] invertedSet];
        NSString *filtered = [[string componentsSeparatedByCharactersInSet:cs] componentsJoinedByString:@""];
        bool isNumeric = [string isEqualToString:filtered];

        if (isNumeric ||
            [string isEqualToString:@""] ||
            ([string isEqualToString:@"."] &&
             [textField.text rangeOfString:@"."].location == NSNotFound)) {

            // Create the decimal style formatter
            NSNumberFormatter *formatter = [[NSNumberFormatter alloc] init];
            [formatter setNumberStyle:NSNumberFormatterDecimalStyle];
            [formatter setMaximumFractionDigits:10];
            // Combine the new text with the old; then remove any
            // commas from the textField before formatting
            NSString *combinedText = [textField.text stringByReplacingCharactersInRange:range withString:string];
            NSLog(@"combine =>%@",combinedText);
            //remove commas
            NSString *numberWithoutCommas = [combinedText stringByReplacingOccurrencesOfString:@"," withString:@""];
            NSLog(@"withoutcommased=>%@",numberWithoutCommas);
            
            NSNumber *number = [formatter numberFromString:numberWithoutCommas];
            NSLog(@"number=> %@", number);
            
            
            
            NSString * rangeMax = [NSString stringWithFormat:@"%@",number];
            
            if([[NSString stringWithFormat:@"%@",rangeMax] isEqualToString:@"(null)"]){
                rangeMax = @"";
            }
              if(maxPriceTextField.text==0) {
                   [maxPrice setText:@"Zero"];
                 }

            
          else  if(rangeMax.length<3) {
                 
                 [maxPrice setText:@""];
                 
             }

           else if(rangeMax.length==3) {
               
               [maxPrice setText:@"Hundred"];
               
           }
          else if(rangeMax.length==4 || rangeMax.length==5) {
               [maxPrice setText:@"Thousand"];
           }
          else if(rangeMax.length==6 || rangeMax.length==7) {
              [maxPrice setText:@"Lakh"];
           
          }
          else if(rangeMax.length>7) {
              [maxPrice setText:@"Crore"];
          }
            //format by commas
            NSString *formattedString = [formatter stringFromNumber:number];
            NSLog(@"formattedstr=>%@", formattedString);
            
            if ([string isEqualToString:@"."] &&
                range.location == textField.text.length) {
                formattedString = [formattedString stringByAppendingString:@"."];
            }
            NSMutableString *maxformatted = [NSMutableString stringWithString:numberWithoutCommas];
            NSUInteger charactermaxCount = [numberWithoutCommas length];
            NSLog(@"Count=> %lu",(unsigned long)charactermaxCount);
            if(charactermaxCount==4){
                [maxformatted insertString:@"," atIndex:1];
                NSLog(@"4 digit = %@",maxformatted);
            }else if (charactermaxCount ==5){
                [maxformatted insertString:@"," atIndex:2];
                NSLog(@"5 digit = %@",maxformatted);
            }else if (charactermaxCount ==6){
                [maxformatted insertString:@"," atIndex:1];
                [maxformatted insertString:@"," atIndex:4];
                NSLog(@"6 digit = %@",maxformatted);
            }else if (charactermaxCount ==7){
                [maxformatted insertString:@"," atIndex:2];
                [maxformatted insertString:@"," atIndex:5];
                NSLog(@"7 digit = %@",maxformatted);

            }else if (charactermaxCount ==8){
                [maxformatted insertString:@"," atIndex:1];
                [maxformatted insertString:@"," atIndex:4];
                [maxformatted insertString:@"," atIndex:7];
                NSLog(@"8 digit = %@",maxformatted);

            }else if (charactermaxCount ==9){
                [maxformatted insertString:@"," atIndex:2];
                [maxformatted insertString:@"," atIndex:5];
                [maxformatted insertString:@"," atIndex:8];
                NSLog(@"9 digit = %@",maxformatted);
            }
               if (charactermaxCount ==10){
                
                    [maxformatted insertString:@"," atIndex:3];
                   [maxformatted insertString:@"," atIndex:6];
                    [maxformatted insertString:@"," atIndex:9];
                    NSLog(@"10 digit = %@",maxformatted);

                }else if (charactermaxCount ==11){
                    [maxformatted insertString:@"," atIndex:4];
                    [maxformatted insertString:@"," atIndex:7];
                    [maxformatted insertString:@"," atIndex:10];
                    NSLog(@"11 digit = %@",maxformatted);

                }else if (charactermaxCount ==12){
                    [maxformatted insertString:@"," atIndex:5];
                    [maxformatted insertString:@"," atIndex:8];
                    [maxformatted insertString:@"," atIndex:11];
                    NSLog(@"12 digit = %@",maxformatted);
                }
          
            
            maxPriceTextField.text = maxformatted;
            return NO;
            
            }
        } else {
            return  NO;
        }
          
    }
    else{
//       if( [textField.text isEqualToString:@"0"])
//       {
//           [textField setText:@""];
//       }
//        NSInteger txtLen;
//        txtLen = [textField.text length];
//
//        NSInteger strLen = [string length];
//
//        NSInteger   resultTxt = txtLen + strLen;
//        if([minPriceTextField.text isEqualToString:@"0"] && [minPriceTextField.text length] == 1)
//        {
//            textField.text =@".";
//        }
        
        
        
        resultText = [textField.text stringByReplacingCharactersInRange:range withString:string];
       // resultText = [textField.text length ];
    
//    if ([resultText length] < 16){
        if ([resultText length] < 14){
        if (([string isEqualToString:@"0"] || [string isEqualToString:@""]) && [textField.text rangeOfString:@"."].location < range.location) {
            return YES;
    }

    
    NSCharacterSet *cs = [[NSCharacterSet characterSetWithCharactersInString:@"0123456789"] invertedSet];
    NSString *filtered = [[string componentsSeparatedByCharactersInSet:cs] componentsJoinedByString:@""];
    bool isNumeric = [string isEqualToString:filtered];

    if (isNumeric ||
        [string isEqualToString:@""] ||
        ([string isEqualToString:@"."] &&
         [textField.text rangeOfString:@"."].location == NSNotFound)) {

        // Create the decimal style formatter
        NSNumberFormatter *formatter = [[NSNumberFormatter alloc] init];
        [formatter setNumberStyle:NSNumberFormatterDecimalStyle];
        [formatter setMaximumFractionDigits:10];
        // Combine the new text with the old; then remove any
        // commas from the textField before formatting
        NSString *combinedText = [textField.text stringByReplacingCharactersInRange:range withString:string];
        NSLog(@"combine =>%@",combinedText);
        //remove commas
        NSString *numberWithoutCommas = [combinedText stringByReplacingOccurrencesOfString:@"," withString:@""];
        NSLog(@"withoutcommas=>%@",numberWithoutCommas);
        
        NSNumber *number = [formatter numberFromString:numberWithoutCommas];
        NSLog(@"number=> %@", number);
//        if([[NSString stringWithFormat:@"%@",numberWithoutCommas] isEqualToString:@""]){
//            number = 0;
//        }
        NSString  * rangeMin = [NSString stringWithFormat:@"%@",number];
        if([[NSString stringWithFormat:@"%@",rangeMin] isEqualToString:@"(null)"]){
            rangeMin = @"";
        }
        
        if(minPriceTextField.text==0) {

             [minPrice setText:@"Zero"];

         }

      else  if(rangeMin.length<3) {
             
             [minPrice setText:@""];
             
         }

        else if(rangeMin.length==3) {
            
            [minPrice setText:@"Hundred"];
            
        }
       else if(rangeMin.length==4 || rangeMin.length==5) {
            
            [minPrice setText:@"Thousand"];
            
        }
       else if(rangeMin.length==6 || rangeMin.length==7) {
           [minPrice setText:@"Lakh"];
        
       }
       else if(rangeMin.length>7) {
           [minPrice setText:@"Crore"];
       }
        
        //format by commas
        NSString *formattedString = [formatter stringFromNumber:number];
        NSLog(@"formattedstr=>%@", formattedString);
        
        

        
        if ([string isEqualToString:@"."] &&
            range.location == textField.text.length) {
            formattedString = [formattedString stringByAppendingString:@"."];
        }

        NSMutableString *maxformatted = [NSMutableString stringWithString:numberWithoutCommas];
        NSUInteger charactermaxCount = [numberWithoutCommas length];
        NSLog(@"Count=> %lu",(unsigned long)charactermaxCount);
        
        if(charactermaxCount==4){
            [maxformatted insertString:@"," atIndex:1];
            NSLog(@"4 digit = %@",maxformatted);
        }else if (charactermaxCount ==5){
            [maxformatted insertString:@"," atIndex:2];
            NSLog(@"5 digit = %@",maxformatted);
        }else if (charactermaxCount ==6){
            [maxformatted insertString:@"," atIndex:1];
            [maxformatted insertString:@"," atIndex:4];
            NSLog(@"6 digit = %@",maxformatted);
        }else if (charactermaxCount ==7){
            [maxformatted insertString:@"," atIndex:2];
            [maxformatted insertString:@"," atIndex:5];
            NSLog(@"7 digit = %@",maxformatted);

        }else if (charactermaxCount ==8){
            [maxformatted insertString:@"," atIndex:1];
            [maxformatted insertString:@"," atIndex:4];
            [maxformatted insertString:@"," atIndex:7];
            NSLog(@"8 digit = %@",maxformatted);

        }else if (charactermaxCount ==9){
            [maxformatted insertString:@"," atIndex:2];
            [maxformatted insertString:@"," atIndex:5];
            [maxformatted insertString:@"," atIndex:8];
            NSLog(@"9 digit = %@",maxformatted);
        }
           if (charactermaxCount ==10){
            
                [maxformatted insertString:@"," atIndex:3];
               [maxformatted insertString:@"," atIndex:6];
                [maxformatted insertString:@"," atIndex:9];
                NSLog(@"10 digit = %@",maxformatted);

            }else if (charactermaxCount ==11){
                [maxformatted insertString:@"," atIndex:4];
                [maxformatted insertString:@"," atIndex:7];
                [maxformatted insertString:@"," atIndex:10];
                NSLog(@"11 digit = %@",maxformatted);

            }else if (charactermaxCount ==12){
                [maxformatted insertString:@"," atIndex:5];
                [maxformatted insertString:@"," atIndex:8];
                [maxformatted insertString:@"," atIndex:11];
                NSLog(@"12 digit = %@",maxformatted);
            }
        
        if (charactermaxCount==2) //Add this code to remove "0" form textfield
        {
            minPriceTextField.text = [NSString stringWithFormat:@"%d",[maxformatted intValue]];

        }
        else
        {
            minPriceTextField.text = maxformatted;

        }
        return NO;
        
        }
    } else {
        return  NO;
    }
      
}
    
   return YES;
    
    //limit the size :
   
}


// This method enables or disables the processing of return key
-(BOOL) textFieldShouldReturn:(UITextField *)textField {
   [textField resignFirstResponder];
   return YES;
}
//- (BOOL)textFieldShouldBeginEditing:(UITextField *)textField{
////    textField.text=@"";
//    return YES;
//}
//
//- (void)textFieldDidEndEditing:(UITextField *)textField
//{
//    if(textField.tag == 405){
//        NSString *minprice = [NSString stringWithFormat:@"%@",minPriceTextField.text];
//        minimumPrice = [minprice intValue];
//    }else if(textField.tag == 406){
//        NSString *maxprice = [NSString stringWithFormat:@"%@",minPriceTextField.text];
//        maximumPrice = [maxprice intValue];
//    }
//    textfield1.text = [NSString stringWithFormat:@"%@ miles",textField.text];
//}

#pragma mark  appearance

- (void) viewAppearance
{
    
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [self.navigationController setNavigationBarHidden:NO];
//    self.tabBarController.tabBar.layer.zPosition = -1;

    [self.view setFrame:CGRectMake(0,0,delegate.windowWidth,delegate.windowHeight+100)];
}

#pragma  mark - Navigation bar button function

-(void) barButtonFunction
{
    UIView * leftNaviNaviButtonView = [[UIView alloc] initWithFrame:CGRectMake(0, 0,delegate.windowWidth, 44)];
    [leftNaviNaviButtonView setBackgroundColor:AppThemeColor];
    
    UIBarButtonItem * negativeSpacer = [[[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFixedSpace target:nil action:nil]autorelease];
    if (isAboveiOSVersion7)
    {
        negativeSpacer.width = -20;
    }
    else
    {
        negativeSpacer.width = -10;
    }
    
    self.navigationController.view.backgroundColor = AppThemeColor;

    UIButton *closeBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [closeBtn setBackgroundColor:[UIColor clearColor]];
    [closeBtn setTag:1000];
    [closeBtn setFrame:CGRectMake(10+[HSUtility adjustablePadding],2,60,40)];
    closeBtn.contentHorizontalAlignment = UIControlContentHorizontalAlignmentLeft;
    closeBtn.imageEdgeInsets = UIEdgeInsetsMake(8, 0, 8, 0);
    [closeBtn setTitle:[delegate.languageDict objectForKey:@"cancel"] forState:UIControlStateNormal];
    [closeBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    closeBtn.titleLabel.font=[UIFont fontWithName:appFontRegular size:16];
    [closeBtn addTarget:self action:@selector(addcloseBtnClicked) forControlEvents:UIControlEventTouchUpInside];
    [leftNaviNaviButtonView addSubview:closeBtn];
    
    UILabel * titleLabel = [[[UILabel alloc]init]autorelease];
    [titleLabel setText:[delegate.languageDict objectForKey:@"filter"]];
    [titleLabel setTextColor:[UIColor whiteColor]];
    [titleLabel setFont:[UIFont fontWithName:appFontBold size:20]];
    [titleLabel setFrame:CGRectMake(50+[HSUtility adjustablePadding],7,delegate.windowWidth-100,30)];
    [leftNaviNaviButtonView addSubview:titleLabel];
    [titleLabel setTextAlignment:NSTextAlignmentCenter];
    
    UIButton *doneButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [doneButton setBackgroundColor:[UIColor clearColor]];
    [doneButton setTag:1000];
    [doneButton setFrame:CGRectMake(delegate.windowWidth-70+[HSUtility adjustablePadding],2,60,40)];
    doneButton.imageEdgeInsets = UIEdgeInsetsMake(8, 0, 8, 0);
    [doneButton setTitle:[delegate.languageDict objectForKey:@"reset"] forState:UIControlStateNormal];
    [doneButton.titleLabel setAdjustsFontSizeToFitWidth:YES];

    [doneButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    doneButton.titleLabel.font=[UIFont fontWithName:appFontRegular size:16];
    doneButton.contentHorizontalAlignment = UIControlContentHorizontalAlignmentRight;
    [doneButton addTarget:self action:@selector(adddoneBtnClicked) forControlEvents:UIControlEventTouchUpInside];
    [leftNaviNaviButtonView addSubview:doneButton];
    
    [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:leftNaviNaviButtonView]autorelease], nil]];
    [leftNaviNaviButtonView release];
}


#pragma mark - TableViewDataSource
-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    //101 for main table view
    if(tableView.tag==101){
        return 8;
    }
    else{ // AutoSuggesstion Tableview
        return 1;
    }
}


-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    
    
    if(indexPath.section==0){
        return 60; //Change LocationHeight
    }
    if(indexPath.section==1){
        if(delegate.distance_slider_enable){
            NSArray * tempArray = [[delegate.HomeSearchtempArray objectAtIndex:2] componentsSeparatedByString:@","];
            if (![[tempArray objectAtIndex:0] isEqualToString:@"WorldWide"]){
                if (tempArray.count <=2){
                    return 0;
                }
                else{
                    return 100;
                }
            }
            return 0; //Change Slider for Distance
        }else{
            return 0; //Change Slider for Distance
        }
    }
    if(indexPath.section==2){
        return 165; //Change Slider for Price
    }
    if(indexPath.section==3){
        return 60; //category Height with bottom Space

    }
    
    if (indexPath.section == 4) {
        if ([[delegate.HomeSearchtempArray objectAtIndex:13]count] != 0) {
            NSDictionary * filterDict = [[delegate.HomeSearchtempArray objectAtIndex:13]objectAtIndex:indexPath.row];
            NSString * filter_type = [filterDict valueForKey:@"type"];
            CGFloat height;
            if ([filter_type isEqualToString:@"range"]) {
                height = 120.0;
            }else{
                height = 55.0;
            }
            
            if([[delegate.HomeSearchtempArray objectAtIndex:13]count]-1==indexPath.row){
                  return height+5; //category Height with bottom Space
             }else{
                 return height; //category Height
             }
        }
        return 0;
    }
    if(indexPath.section==5){
        return 60; //product condition with bottom Space
        
    }
    if(indexPath.section==6){
        if([postwithinArray count]-1==indexPath.row){
            return 60; //postwithin Height with bottom Space
        }else{
            return 51; //postwithin Height
        }
    }
    if(indexPath.section==7){
        if([shortbyArray count]-1==indexPath.row){
            return 60; //shortby Height with bottom Space
        }else{
            if(indexPath.row==0){
                NSArray * tempArray = [[delegate.HomeSearchtempArray objectAtIndex:2] componentsSeparatedByString:@","];
                if (![[tempArray objectAtIndex:0] isEqualToString:@"WorldWide"]){
                    if (tempArray.count <=2){
                        return 0;
                    }
                    else{
                        return 51;
                    }
                }
            }
            return 51; //shortby Height
        }
    }
    else
    {
        return 0;
    }
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    if(section==0){
        return 1;
    }
    if(section==1){
        if(delegate.distance_slider_enable){
            NSArray * tempArray = [[delegate.HomeSearchtempArray objectAtIndex:2] componentsSeparatedByString:@","];
            if (![[tempArray objectAtIndex:0] isEqualToString:@"WorldWide"]){
                if (tempArray.count <=2){
                    return 0;
                }
                else{
                    return 1;
                }
            }
            return 1;
        }else{
            return 0;
        }
    }
    if(section==2){
        return 1;
    }
    if(section==3){
//        return [[delegate.getcategoryDict objectForKey:@"category"] count];
        return 1;

    }
    if(section==5){
        if ([[delegate.HomeSearchtempArray objectAtIndex:16]isEqualToString:@"true"]) {
            return 1;
        }
        return 0;
    }
    if(section==4){
        if ([[delegate.HomeSearchtempArray objectAtIndex:13]count] != 0) {
            NSLog(@"Return count:%d",[[delegate.HomeSearchtempArray objectAtIndex:13]count]);
            return [[delegate.HomeSearchtempArray objectAtIndex:13]count];
        }
        return 0;
    }
    if(section==6){
        return [postwithinArray count];
    }
    if(section==7){
        return [shortbyArray count];
    }
    return 0;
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
    cell.selectionStyle = UITableViewCellEditingStyleNone;
    {
        UIView * contentview = [[[UIView alloc]init]autorelease];
        [contentview setBackgroundColor:whitecolor];
        [contentview setFrame:CGRectMake(0,0,delegate.windowWidth-0,50)];
        UIView * lineviewbottom = [[[UIView alloc]init]autorelease];
        [lineviewbottom setBackgroundColor:BackGroundColor];
        if(indexPath.section==0){
            if (indexPath.row==0)
            {
                [contentview setFrame:CGRectMake(0,0,delegate.windowWidth-0,60)];
                UILabel * changelocationLbl = [[[UILabel alloc]init]autorelease];
               
                
                                if ( [delegate.search_address isEqualToString:@""])
                                {
                                    [changelocationLbl setText:[delegate.languageDict objectForKey:@"change_location"]];
                                }
                                else if ([ delegate.search_address isEqualToString:@"WorldWide"]){
                                    
                                    [changelocationLbl setText:[delegate.languageDict valueForKey:@"WorldWide"]];
                                }else{
//                                    [changelocationLbl setText:delegate.search_address];
                                    [changelocationLbl setText:[delegate.HomeSearchtempArray objectAtIndex:2]];
                                  //  [changelocationLbl setText:[[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_address"]];
                                }
                [changelocationLbl setText:[delegate.HomeSearchtempArray objectAtIndex:2]];

//                if ([[[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_address"] isEqualToString:@""])
//                {
//                    [changelocationLbl setText:[delegate.languageDict objectForKey:@"change_location"]];
//                }
//                else if ([[[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_address"] isEqualToString:@"WorldWide"]){
//                    [changelocationLbl setText:[delegate.languageDict valueForKey:@"WorldWide"]];
//                }else{
//                    [changelocationLbl setText:[[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_address"]];
//                }
                [changelocationLbl setFrame:CGRectMake(10,0,delegate.windowWidth-50,50)];
                [changelocationLbl setTextColor:headercolor];
                [changelocationLbl setFont:[UIFont fontWithName:appFontRegular size:16]];
                [contentview addSubview:changelocationLbl];
                [lineviewbottom setFrame:CGRectMake(0,50,delegate.windowWidth,10)];
                [contentview addSubview:lineviewbottom];
                UIImageView *arrowImg = [[[UIImageView alloc] init] autorelease];
                [arrowImg setImage:[UIImage imageNamed:@"InArrowImg.png"]];
                [arrowImg setContentMode:UIViewContentModeScaleAspectFit];
                [arrowImg setFrame:CGRectMake(delegate.windowWidth-30, 15, 20, 20)];
                [contentview addSubview:arrowImg];
                if([delegate.languageSelected isEqualToString:@"Arabic"]){
                    //[milelable setFrame:CGRectMake(25, 10, 60, 20)];
                    [changelocationLbl setFrame:CGRectMake(50,0,delegate.windowWidth-60,50)];
                    [changelocationLbl setTextAlignment:NSTextAlignmentRight];
                    [arrowImg setFrame:CGRectMake(10, 15, 15, 20)];
                    [arrowImg setImage:[UIImage imageNamed:@"OutArrowImg.png"]];
                }
            }
        }
        else if(indexPath.section==1){
            if(indexPath.row==0){
                NSArray * tempArray = [[delegate.HomeSearchtempArray objectAtIndex:2] componentsSeparatedByString:@","];
                if ([[tempArray objectAtIndex:0] isEqualToString:@"WorldWide"]) {
                    cell.hidden = YES;
                } else {
                    cell.hidden = NO;
                    cell.accessoryType = UITableViewCellAccessoryNone;
                    
                    [contentview setFrame:CGRectMake(0,0,delegate.windowWidth-0,100)];
                    mileimg.layer.cornerRadius=12.5;
                    mileimg.layer.masksToBounds=YES;
                    if([delegate.languageSelected isEqualToString:@"Arabic"]){
                        [mileimg setFrame:CGRectMake(50,20, 65, 25)];
                    }else{
                        [mileimg setFrame:CGRectMake(50,20, 47, 25)];
                        
                    }
                    [contentview addSubview:mileimg];
                    
                    milelable.layer.cornerRadius=10;
                    milelable.layer.masksToBounds=YES;
                    if([delegate.languageSelected isEqualToString:@"Arabic"]){
                        [milelable setFrame:CGRectMake(25, 10, 65, 20)];
                    }else{
                        [milelable setFrame:CGRectMake(25, 10, 50, 20)];
                    }
                    [milelable setTextAlignment:NSTextAlignmentCenter];
                    [milelable setBackgroundColor:headercolor];
                    [milelable setTextColor:whitecolor];
                    [milelable setFont:[UIFont fontWithName:appFontRegular size:12]];
                    [contentview addSubview:milelable];
                    
                    [homeimg setFrame:CGRectMake(10, 40, 30, 30)];
                    [contentview addSubview:homeimg];
                    
                    
                    slider.minimumValue = 0.0;
                    NSArray * tempArray = [[delegate.HomeSearchtempArray objectAtIndex:2] componentsSeparatedByString:@","];
                    if (![[tempArray objectAtIndex:0] isEqualToString:@"WorldWide"]){
                        
                        if (tempArray.count == 2){
                            slider.maximumValue = delegate.stateDistance.floatValue;
                            [slider setUserInteractionEnabled:NO];
                        }else if (tempArray.count == 1){
                            slider.maximumValue = delegate.countryDistance.floatValue;
                            [slider setUserInteractionEnabled:YES];
                        }
                        else{
                            slider.maximumValue = [[delegate.addcategoryFilterDict objectForKey:@"distance"] floatValue];
                            [slider setUserInteractionEnabled:YES];
                        }
                        //                    if([[delegate.HomeSearchtempArray objectAtIndex:5] isEqualToString:[delegate.languageDict objectForKey:@"near_me"]]){
                        //                        slider.maximumValue = 50;
                        //                    }
                    }else{
                        slider.maximumValue = [[delegate.addcategoryFilterDict objectForKey:@"distance"] floatValue];
                    }
                    slider.continuous = YES;
                    //                if([[delegate.HomeSearchtempArray objectAtIndex:3] isEqual:NAN]){
                    //
                    //                }else{
                    //                NSArray * tempArray = [[delegate.HomeSearchtempArray objectAtIndex:2] componentsSeparatedByString:@","];
                    @try {
                        if (![[tempArray objectAtIndex:0] isEqualToString:@"WorldWide"]){
                            if (tempArray.count == 2){
                                if(delegate.sliderChange){
                                    slider.value = [[delegate.HomeSearchtempArray objectAtIndex:3] floatValue];
                                }else{
                                    slider.value = delegate.stateDistance.floatValue;
                                    [delegate.HomeSearchtempArray replaceObjectAtIndex:3 withObject:delegate.stateDistance];
                                }
                            }else if (tempArray.count == 1){
                                if(delegate.sliderChange){
                                    slider.value = [[delegate.HomeSearchtempArray objectAtIndex:3] floatValue];
                                }else{
                                    slider.value = delegate.countryDistance.floatValue;
                                    [delegate.HomeSearchtempArray replaceObjectAtIndex:3 withObject:delegate.countryDistance];
                                }
                            }
                            else{
                                if(delegate.sliderChange){
                                    slider.value = [[delegate.HomeSearchtempArray objectAtIndex:3] floatValue];
                                }else{
                                    slider.value = [delegate.admin_filterdistance floatValue];
                                    [delegate.HomeSearchtempArray replaceObjectAtIndex:3 withObject:delegate.admin_filterdistance];
                                }
                                
                                //slider.value=[[delegate.HomeSearchtempArray objectAtIndex:3] floatValue];
                            }
                            //                    if([[delegate.HomeSearchtempArray objectAtIndex:5] isEqualToString:[delegate.languageDict objectForKey:@"near_me"]]){
                            //                        if(delegate.sliderChange){
                            //                            slider.value = [[delegate.HomeSearchtempArray objectAtIndex:3] floatValue];
                            //                        }else{
                            //                            slider.value = 50;
                            //                        }
                            //                    }
                        }else{
                            slider.value=[[delegate.HomeSearchtempArray objectAtIndex:3] floatValue];
                        }
                    } @catch (NSException *exception) {
                        
                    } @finally {
                        
                    }
                    //                }
                    slider.thumbTintColor = JoysaleColor;
                    [slider setFrame:CGRectMake(50, 30, delegate.windowWidth-100, 50)];
                    [slider setMinimumTrackTintColor:JoysaleColor];
                    [slider addTarget:self action:@selector(sliderValueChanged:) forControlEvents:UIControlEventValueChanged];
                    [contentview addSubview:slider];
                    
                    if([[[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_address"] isEqualToString:@"WorldWide"]){
                        //                    [slider setEnabled:false];
                    }else{
                        //                    [slider setEnabled:true];
                        
                    }
                    
                    [designimg setFrame:CGRectMake(delegate.windowWidth-40, 40, 30, 30)];
                    [contentview addSubview:designimg];
                    
                    if(slider.value<1){
                        [mileimg setImage:[UIImage imageNamed:@"mileimgDisable.png"]];
                        [milelable setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"Not set"]]];
                        [milelable setBackgroundColor:graycolor];
                        [milelable setAdjustsFontSizeToFitWidth:YES];
                        
                        [homeimg setImage:[UIImage imageNamed:@"filterHomeDisable.png"]];
                        
                        [designimg setImage:[UIImage imageNamed:@"filterdesignationDisable.png"]];
                    }
                    else{
                        [mileimg setImage:[UIImage imageNamed:@"mileimg.png"]];
                        [milelable setBackgroundColor:headercolor];
                        [milelable setText:[NSString stringWithFormat:@"%.0f %@",slider.value,[delegate.addcategoryFilterDict objectForKey:@"search_type"]]];
                        
                        [homeimg setImage:[UIImage imageNamed:@"filterHome.png"]];
                        [designimg setImage:[UIImage imageNamed:@"filterdesignation.png"]];
                    }
                    
                    [self updatePopoverFrame:slider.value];
                    
                    [lineviewbottom setFrame:CGRectMake(0,90,delegate.windowWidth,10)];
                    [contentview addSubview:lineviewbottom];
                    if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
                        [contentview  setTransform:CGAffineTransformMakeScale(-1, 1)];
                        [milelable  setTransform:CGAffineTransformMakeScale(-1, 1)];
                        [homeimg  setTransform:CGAffineTransformMakeScale(-1, 1)];
                        [mileimg  setTransform:CGAffineTransformMakeScale(-1, 1)];
                        [designimg  setTransform:CGAffineTransformMakeScale(-1, 1)];
                        //                    [slider  setTransform:CGAffineTransformMakeScale(-1, 1)];
                        
                        //                    [mileimg setTextAlignment:NSTextAlignmentLeft];
                        //                    [minPrice setTextAlignment:NSTextAlignmentRight];
                        
                    }
                }
            }
        }
        else if (indexPath.section==2)
        {
//            updateZero = true;
//
//            //Add
//            if(([[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:19]]  isEqual: @"0"]) || ([[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:19]]  isEqual: @""])){
//                minimumPrice = 0;
//            }
//            else {
//            minimumPrice = [[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:19]] longLongValue];
//            }
//
//            if(([[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:20]]  isEqual: @"0"]) || ([[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:20]]  isEqual: @""])){
//                maximumPrice = 999999999999;
//            }
//            else {
//                maximumPrice = [[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:20]] longLongValue];
//            }
//


            
            cell.accessoryType = UITableViewCellAccessoryNone;
            
            [contentview setFrame:CGRectMake(0,0,delegate.windowWidth-0,155)];
            
            UILabel *minLabel = [[UILabel alloc]init];
            [minLabel setFrame:CGRectMake(5, 5, (delegate.windowWidth/2)-10, 13)];
            [minLabel setTextAlignment:NSTextAlignmentCenter];
            [minLabel setTextColor:[UIColor redColor]];
            [minLabel setFont:[UIFont fontWithName:appFontBold size:16]];
            [minLabel setText:@"Minimum"];
            [contentview addSubview:minLabel];
            
            UILabel *maxLabel = [[UILabel alloc]init];
            [maxLabel setFrame:CGRectMake((delegate.windowWidth/2)+5, 5, (delegate.windowWidth/2)-10, 13)];
            [maxLabel setTextAlignment:NSTextAlignmentCenter];
            [maxLabel setTextColor:[UIColor redColor]];
            [maxLabel setFont:[UIFont fontWithName:appFontBold size:16]];
            [maxLabel setText:@"Maximum"];
            [contentview addSubview:maxLabel];
            
            minPriceTextField = [[UITextField alloc]init];
            [minPriceTextField setFrame:CGRectMake(5, 23, (delegate.windowWidth/2)-10, 50)];
            
              //Add
            
            [minPriceTextField setText:@"0"];

//            [minPriceTextField setPlaceholder:@"0"];
            
            //place add
            
            //Add
                NSNumberFormatter *formatter = [[NSNumberFormatter alloc] init];
                [formatter setNumberStyle:NSNumberFormatterDecimalStyle];
                [formatter setMaximumFractionDigits:10];
                // Combine the new text with the old; then remove any
                // commas from the textField before formatting
                NSString *combinedText = [NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:19]];
                NSLog(@"combine =>%@",combinedText);
                //remove commas
                NSString *numberWithoutCommas = [combinedText stringByReplacingOccurrencesOfString:@"," withString:@""];
                NSLog(@"withoutcommas=>%@",numberWithoutCommas);

                NSNumber *number = [formatter numberFromString:numberWithoutCommas];
                NSLog(@"number=> %@", number);

                NSString *formattedString = [formatter stringFromNumber:number];
                NSLog(@"formattedstr=>%@", formattedString);

                    formattedString = [formattedString stringByAppendingString:@"."];


                NSMutableString *maxformatted = [NSMutableString stringWithString:numberWithoutCommas];
                NSUInteger charactermaxCount = [numberWithoutCommas length];
                NSLog(@"Count=> %lu",(unsigned long)charactermaxCount);


                if(charactermaxCount==4){
                    [maxformatted insertString:@"," atIndex:1];
                    NSLog(@"4 digit = %@",maxformatted);
                }else if (charactermaxCount ==5){
                    [maxformatted insertString:@"," atIndex:2];
                    NSLog(@"5 digit = %@",maxformatted);
                }else if (charactermaxCount ==6){
                    [maxformatted insertString:@"," atIndex:1];
                    [maxformatted insertString:@"," atIndex:4];
                    NSLog(@"6 digit = %@",maxformatted);
                }else if (charactermaxCount ==7){
                    [maxformatted insertString:@"," atIndex:2];
                    [maxformatted insertString:@"," atIndex:5];
                    NSLog(@"7 digit = %@",maxformatted);

                }else if (charactermaxCount ==8){
                    [maxformatted insertString:@"," atIndex:1];
                    [maxformatted insertString:@"," atIndex:4];
                    [maxformatted insertString:@"," atIndex:7];
                    NSLog(@"8 digit = %@",maxformatted);

                }else if (charactermaxCount ==9){
                    [maxformatted insertString:@"," atIndex:2];
                    [maxformatted insertString:@"," atIndex:5];
                    [maxformatted insertString:@"," atIndex:8];
                    NSLog(@"9 digit = %@",maxformatted);
                }
                   if (charactermaxCount ==10){

                        [maxformatted insertString:@"," atIndex:3];
                       [maxformatted insertString:@"," atIndex:6];
                        [maxformatted insertString:@"," atIndex:9];
                        NSLog(@"10 digit = %@",maxformatted);

                    }else if (charactermaxCount ==11){
                        [maxformatted insertString:@"," atIndex:4];
                        [maxformatted insertString:@"," atIndex:7];
                        [maxformatted insertString:@"," atIndex:10];
                        NSLog(@"11 digit = %@",maxformatted);

                    }else if (charactermaxCount ==12){
                        [maxformatted insertString:@"," atIndex:5];
                        [maxformatted insertString:@"," atIndex:8];
                        [maxformatted insertString:@"," atIndex:11];
                        NSLog(@"12 digit = %@",maxformatted);
                    }


            if([[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:19]] isEqualToString:[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:21]]] && ![[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:21]] isEqualToString:@""] && ![[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:23]] isEqualToString:@"yes"]){
                minPriceTextField.text = @"";

            }else{
                if ([maxformatted isEqualToString:@"<,nu,ll>"]){
                    minPriceTextField.text = @"";
                }else{
                minPriceTextField.text = maxformatted;
                }
            }
            if((([[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:19]]  isEqual: @"0"]) || ([[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:19]]  isEqual: @""]))&& [[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:21]]  isEqual: @""]){
                            [minPriceTextField setPlaceholder:@"0"];
                        }
                        else {
//                            minPriceTextField.placeholder = minPriceTextField.text;
                            if([[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:21]]isEqualToString:@"<null>"]){
                                [minPriceTextField setPlaceholder:@"0"];
                            }else{
        minPriceTextField.placeholder = [self formatPrice:[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:21]]];
                                
                                
                            }

                        }
//            [minPriceTextField setText:[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:19]]];
            
            if(updateZero){
//                NSNumberFormatter * formatter = [NSNumberFormatter new];
//                [formatter setNumberStyle:NSNumberFormatterDecimalStyle];
//                NSString * newString =  [formatter stringFromNumber:[NSNumber numberWithInteger:minimumPrice]];
//                [minPriceTextField setText:[NSString stringWithFormat:@"%@",newString]];
                
                NSString *immutableString = [[NSString stringWithFormat:@"%lld", minimumPrice] stringByReplacingOccurrencesOfString:@"," withString:@""];
                NSMutableString *maxformatted = [immutableString mutableCopy];
                NSUInteger charactermaxCount = [maxformatted length];
                NSLog(@"withoutcomma=>%@",maxformatted);
                NSLog(@"Count=> %lu",(unsigned long)charactermaxCount);
                
                    
                    if(charactermaxCount==4){
                        [maxformatted insertString:@"," atIndex:1];
                        NSLog(@"4 digit = %@",maxformatted);
                    }else if (charactermaxCount ==5){
                        [maxformatted insertString:@"," atIndex:2];
                        NSLog(@"5 digit = %@",maxformatted);
                    }else if (charactermaxCount ==6){
                        [maxformatted insertString:@"," atIndex:1];
                        [maxformatted insertString:@"," atIndex:4];
                        NSLog(@"6 digit = %@",maxformatted);
                    }else if (charactermaxCount ==7){
                        [maxformatted insertString:@"," atIndex:2];
                        [maxformatted insertString:@"," atIndex:5];
                        NSLog(@"7 digit = %@",maxformatted);

                    }else if (charactermaxCount ==8){
                        [maxformatted insertString:@"," atIndex:1];
                        [maxformatted insertString:@"," atIndex:4];
                        [maxformatted insertString:@"," atIndex:7];
                        NSLog(@"8 digit = %@",maxformatted);

                    }else if (charactermaxCount ==9){
                        [maxformatted insertString:@"," atIndex:2];
                        [maxformatted insertString:@"," atIndex:5];
                        [maxformatted insertString:@"," atIndex:8];
                        NSLog(@"9 digit = %@",maxformatted);
                    }
                       if (charactermaxCount ==10){
                        
                            [maxformatted insertString:@"," atIndex:3];
                           [maxformatted insertString:@"," atIndex:6];
                            [maxformatted insertString:@"," atIndex:9];
                            NSLog(@"10 digit = %@",maxformatted);

                        }else if (charactermaxCount ==11){
                            [maxformatted insertString:@"," atIndex:4];
                            [maxformatted insertString:@"," atIndex:7];
                            [maxformatted insertString:@"," atIndex:10];
                            NSLog(@"11 digit = %@",maxformatted);

                        }else if (charactermaxCount ==12){
                            [maxformatted insertString:@"," atIndex:5];
                            [maxformatted insertString:@"," atIndex:8];
                            [maxformatted insertString:@"," atIndex:11];
                            NSLog(@"12 digit = %@",maxformatted);
                        }
                  
                    
//                    minPriceTextField.text = maxformatted;
            }
            [minPriceTextField setTag:405];
            [minPriceTextField setTextAlignment:NSTextAlignmentCenter];
            minPriceTextField.layer.cornerRadius=3.0f;
            minPriceTextField.layer.masksToBounds=YES;
            minPriceTextField.keyboardType = UIKeyboardTypeNumberPad;
            minPriceTextField.layer.borderColor=[[UIColor redColor]CGColor];
            minPriceTextField.layer.borderWidth= 1.0f;
            minPriceTextField.delegate = self;
            [minPriceTextField setBorderStyle:UITextBorderStyleLine];
            [contentview addSubview:minPriceTextField];
            
            maxPriceTextField = [[UITextField alloc]init];
            [maxPriceTextField setFrame:CGRectMake((delegate.windowWidth/2)+5, 23, (delegate.windowWidth/2)-10, 50)];
//            modified-AR
//            [maxPriceTextField setPlaceholder:@"999999999999"];
            [maxPriceTextField setPlaceholder:@"999,99,99,999"];
            
            
            //place add
            
            //Add
                NSNumberFormatter *formattera = [[NSNumberFormatter alloc] init];
                [formattera setNumberStyle:NSNumberFormatterDecimalStyle];
                [formattera setMaximumFractionDigits:10];
                // Combine the new text with the old; then remove any
                // commas from the textField before formatting
                NSString *combinedTexta = [NSString stringWithFormat:@"%@",[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:20]]];
                NSLog(@"combine =>%@",combinedTexta);
                //remove commas
                NSString *numberWithoutCommasa = [combinedTexta stringByReplacingOccurrencesOfString:@"," withString:@""];
                NSLog(@"withoutcommas=>%@",numberWithoutCommasa);

                NSNumber *numbera = [formattera numberFromString:numberWithoutCommasa];
                NSLog(@"number=> %@", numbera);

                NSString *formattedStringa = [formattera stringFromNumber:numbera];
                NSLog(@"formattedstr=>%@", formattedStringa);

                    formattedStringa = [formattedStringa stringByAppendingString:@"."];


                NSMutableString *maxformatteda = [NSMutableString stringWithString:numberWithoutCommasa];
                NSUInteger charactermaxCounta = [numberWithoutCommasa length];
                NSLog(@"Count=> %lu",(unsigned long)charactermaxCounta);


                if(charactermaxCounta==4){
                    [maxformatteda insertString:@"," atIndex:1];
                    NSLog(@"4 digit = %@",maxformatteda);
                }else if (charactermaxCounta ==5){
                    [maxformatteda insertString:@"," atIndex:2];
                    NSLog(@"5 digit = %@",maxformatteda);
                }else if (charactermaxCounta ==6){
                    [maxformatteda insertString:@"," atIndex:1];
                    [maxformatteda insertString:@"," atIndex:4];
                    NSLog(@"6 digit = %@",maxformatteda);
                }else if (charactermaxCounta ==7){
                    [maxformatteda insertString:@"," atIndex:2];
                    [maxformatteda insertString:@"," atIndex:5];
                    NSLog(@"7 digit = %@",maxformatteda);

                }else if (charactermaxCounta ==8){
                    [maxformatteda insertString:@"," atIndex:1];
                    [maxformatteda insertString:@"," atIndex:4];
                    [maxformatteda insertString:@"," atIndex:7];
                    NSLog(@"8 digit = %@",maxformatteda);

                }else if (charactermaxCounta ==9){
                    [maxformatteda insertString:@"," atIndex:2];
                    [maxformatteda insertString:@"," atIndex:5];
                    [maxformatteda insertString:@"," atIndex:8];
                    NSLog(@"9 digit = %@",maxformatteda);
                }
                   if (charactermaxCounta ==10){

                        [maxformatteda insertString:@"," atIndex:3];
                       [maxformatteda insertString:@"," atIndex:6];
                        [maxformatteda insertString:@"," atIndex:9];
                        NSLog(@"10 digit = %@",maxformatteda);

                    }else if (charactermaxCounta ==11){
                        [maxformatteda insertString:@"," atIndex:4];
                        [maxformatteda insertString:@"," atIndex:7];
                        [maxformatteda insertString:@"," atIndex:10];
                        NSLog(@"11 digit = %@",maxformatteda);

                    }else if (charactermaxCounta ==12){
                        [maxformatteda insertString:@"," atIndex:5];
                        [maxformatteda insertString:@"," atIndex:8];
                        [maxformatteda insertString:@"," atIndex:11];
                        NSLog(@"12 digit = %@",maxformatteda);
                    }


            if([[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:20]] isEqualToString:[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:22]]] && ![[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:22]] isEqualToString:@""] && ![[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:24]] isEqualToString:@"yes"]){
                maxPriceTextField.text = @"";
            }else{
                if([maxformatteda isEqualToString:@"<,nu,ll>"]){
                    maxPriceTextField.text = @"";
                }else{
                maxPriceTextField.text = maxformatteda;
                }
            }


            
              if((([[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:20]]  isEqual: @"0"]) || ([[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:20]]  isEqual: @""])) && [[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:22]]  isEqual: @""]){
                            [maxPriceTextField setPlaceholder:@"999,99,99,999"];//@"99,99,99,999"

                        }
                        else {
//                            maxPriceTextField.placeholder = maxPriceTextField.text;
                            if([[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:22]]isEqualToString:@"<null>"]){
                                maxPriceTextField.placeholder = @"999,99,99,999";
                            }else{
                maxPriceTextField.placeholder = [self formatPrice:[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:22]]];
                                
                                NSLog(@"withoutcomma123=>%@",maxPriceTextField.placeholder);
                            }
                        }

           
            if(updateZero){
  
                NSString *immutableString = [[NSString stringWithFormat:@"%lld", maximumPrice] stringByReplacingOccurrencesOfString:@"," withString:@""];
                NSMutableString *maxformatted = [immutableString mutableCopy];
                NSUInteger charactermaxCount = [maxformatted length];
                NSLog(@"withoutcomma=>%@",maxformatted);
                NSLog(@"Count=> %lu",(unsigned long)charactermaxCount);
                
                    
                    if(charactermaxCount==4){
                        [maxformatted insertString:@"," atIndex:1];
                        NSLog(@"4 digit = %@",maxformatted);
                    }else if (charactermaxCount ==5){
                        [maxformatted insertString:@"," atIndex:2];
                        NSLog(@"5 digit = %@",maxformatted);
                    }else if (charactermaxCount ==6){
                        [maxformatted insertString:@"," atIndex:1];
                        [maxformatted insertString:@"," atIndex:4];
                        NSLog(@"6 digit = %@",maxformatted);
                    }else if (charactermaxCount ==7){
                        [maxformatted insertString:@"," atIndex:2];
                        [maxformatted insertString:@"," atIndex:5];
                        NSLog(@"7 digit = %@",maxformatted);

                    }else if (charactermaxCount ==8){
                        [maxformatted insertString:@"," atIndex:1];
                        [maxformatted insertString:@"," atIndex:4];
                        [maxformatted insertString:@"," atIndex:7];
                        NSLog(@"8 digit = %@",maxformatted);

                    }else if (charactermaxCount ==9){
                        [maxformatted insertString:@"," atIndex:2];
                        [maxformatted insertString:@"," atIndex:5];
                        [maxformatted insertString:@"," atIndex:8];
                        NSLog(@"9 digit = %@",maxformatted);
                    }
                       if (charactermaxCount ==10){
                        
                            [maxformatted insertString:@"," atIndex:3];
                           [maxformatted insertString:@"," atIndex:6];
                            [maxformatted insertString:@"," atIndex:9];
                            NSLog(@"10 digit = %@",maxformatted);

                        }else if (charactermaxCount ==11){
                            [maxformatted insertString:@"," atIndex:4];
                            [maxformatted insertString:@"," atIndex:7];
                            [maxformatted insertString:@"," atIndex:10];
                            NSLog(@"11 digit = %@",maxformatted);

                        }else if (charactermaxCount ==12){
                            [maxformatted insertString:@"," atIndex:5];
                            [maxformatted insertString:@"," atIndex:8];
                            [maxformatted insertString:@"," atIndex:11];
                            NSLog(@"12 digit = %@",maxformatted);
                        }
                  

//                    maxPriceTextField.text = maxformatted;
                 if(![[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:22]]  isEqual: @""] && [[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:20]]  isEqual: @""]) {
                               maxPriceTextField.text = @"";
                               }
            }
            
            [maxPriceTextField setTag:406];
            [maxPriceTextField setTextAlignment:NSTextAlignmentCenter];
            maxPriceTextField.layer.cornerRadius=3.0f;
            maxPriceTextField.layer.masksToBounds=YES;
            maxPriceTextField.keyboardType = UIKeyboardTypeNumberPad;
            maxPriceTextField.layer.borderColor=[[UIColor redColor]CGColor];
            maxPriceTextField.layer.borderWidth= 1.0f;
            maxPriceTextField.delegate = self;
            [maxPriceTextField setBorderStyle:UITextBorderStyleLine];
            [contentview addSubview:maxPriceTextField];
            //Add
            
            TTRangeSlider *priceSlider = [[TTRangeSlider alloc]init];
            [priceSlider setFrame:CGRectMake(5, 82, delegate.windowWidth-10, 40)];
          //  priceSlider.minValue = 0;
          //  priceSlider.maxValue = 999999999999;
            //add
            
            if((([[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:19]]  isEqual: @"0"]) || ([[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:19]]  isEqual: @""])) && [[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:21]]  isEqual: @""]){
                priceSlider.minValue = 0;

            }
            else {
                updateZero = true;
                
                if([[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:21]] isEqualToString:@""]){
                     priceSlider.minValue = 0;
;
                }
                else {
                priceSlider.minValue = [[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:21]] longLongValue];
                }
            }
            if((([[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:20]]  isEqual: @"0"]) || ([[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:20]]  isEqual: @""])) && [[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:22]]  isEqual: @""]){
                
                priceSlider.maxValue = 999999999999;

            }
            else {
                updateZero = true;

                if(![[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:22]]  isEqual: @""] && [[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:20]]  isEqual: @""]) {
                    priceSlider.maxValue = 0.0;
                }else{
                    if([[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:22]] isEqualToString:@""]){
                         priceSlider.maxValue = 999999999999;

                    }else{
                        priceSlider.maxValue = [[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:22]] longLongValue];
                    }
                }

            }


            priceSlider.handleDiameter=20;
            //    priceSlider.tintColorDidChange=Whitecolor;
            priceSlider.tintColor=chatBgColor;
            [priceSlider setLineHeight:2];
            priceSlider.tintColorBetweenHandles =JoysaleColor;
            priceSlider.handleBorderColor=[UIColor whiteColor];
            priceSlider.handleBorderWidth=0.2;
            priceSlider.handleColor=whitecolor;

            priceSlider.selectedMinimum = minimumPrice;
            priceSlider.selectedMaximum = maximumPrice;


            priceSlider.hideLabels = YES;
            //    priceSlider.tintColor = colorPrimary;
                priceSlider.handleColor = JoysaleColor;
            
            [priceSlider addTarget:self action:@selector(logControlEvent:) forControlEvents:UIControlEventValueChanged];

            [minPrice setFrame:CGRectMake(23, 122, 100, 15)];
//            [maxPrice setFrame:CGRectMake(delegate.windowWidth-120, 53, 100, 15)];
            [maxPrice setFrame:CGRectMake(delegate.windowWidth-135, 122, 110, 15)];
            [maxPrice setTextAlignment:NSTextAlignmentRight];
            [minPrice setFont:[UIFont fontWithName:appFontRegular size:15]];
            [maxPrice setFont:[UIFont fontWithName:appFontRegular size:15]];
            [minPrice setTextColor:JoysaleColor];
            [maxPrice setTextColor:JoysaleColor];
            
            
            
            [minPrice setText:[NSString stringWithFormat:@"%lld",minimumPrice]];
            [maxPrice setText:[NSString stringWithFormat:@"%lld",maximumPrice]];
            if ([maxPrice.text isEqualToString:@"999999999999"]) {
                [maxPrice setText:@"999999999999"];
            }
            
            NSString *immutableminString = [[NSString stringWithFormat:@"%lld", minimumPrice] stringByReplacingOccurrencesOfString:@"," withString:@""];

            NSString  * rangeMin = [NSString stringWithFormat:@"%@",immutableminString];
            
             if(minimumPrice==0) {

                  [minPrice setText:@"Zero"];

              }


            
           else if(rangeMin.length<3) {
                 
                 [minPrice setText:@""];
                 
             }
            
            

            else if(rangeMin.length==3) {
                
                [minPrice setText:@"Hundred"];
                
            }
           else if(rangeMin.length==4 || rangeMin.length==5) {
                
                [minPrice setText:@"Thousand"];
                
            }
           else if(rangeMin.length==6 || rangeMin.length==7) {
               [minPrice setText:@"Lakh"];
            
           }
           else if(rangeMin.length>7) {
               [minPrice setText:@"Crore"];
           }
            NSString *immutablemaxString = [[NSString stringWithFormat:@"%lld", maximumPrice] stringByReplacingOccurrencesOfString:@"," withString:@""];

            NSString  * rangeMax = [NSString stringWithFormat:@"%@",immutablemaxString];
            
             if(maximumPrice==0) {
 
                  [maxPrice setText:@"Zero"];
 
              }


          else  if(rangeMax.length<3) {
                 
                 [maxPrice setText:@""];
                 
             }


           else if(rangeMax.length==3) {
               
               [maxPrice setText:@"Hundred"];
               
           }
          else if(rangeMax.length==4 || rangeMax.length==5) {
               
               [maxPrice setText:@"Thousand"];
               
           }
          else if(rangeMax.length==6 || rangeMax.length==7) {
              [maxPrice setText:@"Lakh"];
           
          }
          else if(rangeMax.length>7) {
              [maxPrice setText:@"Crore"];
          }
            
            
            
            [contentview addSubview:minPrice];
            [contentview addSubview:maxPrice];

            [contentview addSubview:priceSlider];
            


            if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
                [contentview  setTransform:CGAffineTransformMakeScale(-1, 1)];
                [maxPrice  setTransform:CGAffineTransformMakeScale(-1, 1)];
                [minPrice  setTransform:CGAffineTransformMakeScale(-1, 1)];
                [maxPrice setTextAlignment:NSTextAlignmentLeft];
                [minPrice setTextAlignment:NSTextAlignmentRight];


            }
            
        }else if(indexPath.section==3){
            cell.accessoryType = UITableViewCellAccessoryNone;
            
            UILabel * categoryLbl = [[[UILabel alloc]init]autorelease];
            [categoryLbl setFrame:CGRectMake(10,0,delegate.windowWidth-50,50)];
            if ([[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:7]] isEqualToString:@""]) {
                [categoryLbl setText:[delegate.languageDict valueForKey:@"all_category"]];
            }else{
                /*for(int i=0;i<[[delegate.getcategoryDict objectForKey:@"category"] count];i++){
                    NSString * selectedCat = [NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:7]];
                    NSString * allCat = [NSString stringWithFormat:@"%@",[[[delegate.getcategoryDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"category_id"]];
                    if ([selectedCat isEqualToString:allCat]) {
                        [categoryLbl setText:[[[delegate.getcategoryDict objectForKey:@"category"]objectAtIndex:i]objectForKey:@"category_name"]];
                        break;
                    }
                } */
                if(![[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:11]] isEqualToString:@""]){
                    if(![[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:11]] isEqualToString:[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:9]]]){
                        [categoryLbl setText:[NSString stringWithFormat:@"%@ • %@ • %@",[delegate.HomeSearchtempArray objectAtIndex:8],[delegate.HomeSearchtempArray objectAtIndex:10],[delegate.HomeSearchtempArray objectAtIndex:12]]];
                    }else{
                        [categoryLbl setText:[NSString stringWithFormat:@"%@ • %@",[delegate.HomeSearchtempArray objectAtIndex:8],[delegate.HomeSearchtempArray objectAtIndex:10]]];
                    }
                }else if(![[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:9]] isEqualToString:@""]){//child empty
                    if(![[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:9]] isEqualToString:[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:7]]]){
                        [categoryLbl setText:[NSString stringWithFormat:@"%@ • %@",[delegate.HomeSearchtempArray objectAtIndex:8],[delegate.HomeSearchtempArray objectAtIndex:10]]];
                    }else{
                        [categoryLbl setText:[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:8]]];
                    }
                }else if(![[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:7]] isEqualToString:@""]){
                    [categoryLbl setText:[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:8]]];
                }else{
                    [categoryLbl setText:[delegate.languageDict valueForKey:@"all_category"]];
                }
//                if ([[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:9]] isEqualToString:@""]) {
//                    [categoryLbl setText:[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:8]]];
//                }else{
//                    if(![[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:9]] isEqualToString:[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:7]]]){
//                        [categoryLbl setText:[NSString stringWithFormat:@"%@ • %@",[delegate.HomeSearchtempArray objectAtIndex:8],[delegate.HomeSearchtempArray objectAtIndex:10]]];
//                    }
//                }
            }
            [categoryLbl setTextColor:headercolor];
            [categoryLbl setFont:[UIFont fontWithName:appFontRegular size:16]];
            [contentview addSubview:categoryLbl];
          
            UIImageView *checkiconimg = [[[UIImageView alloc] init] autorelease];
            [checkiconimg setFrame:CGRectMake(delegate.windowWidth-30, 15, 20, 20)];
            [checkiconimg setImage:[UIImage imageNamed:@"InArrowImg.png"]];
            [checkiconimg setContentMode:UIViewContentModeScaleAspectFit];
            [checkiconimg setFrame:CGRectMake(delegate.windowWidth-30, 15, 20, 20)];
            [contentview addSubview:checkiconimg];

            if([delegate.languageSelected isEqualToString:@"Arabic"]){
                [categoryLbl setFrame:CGRectMake(50,0,delegate.windowWidth-60,50)];
                [categoryLbl setTextAlignment:NSTextAlignmentRight];
                [checkiconimg setFrame:CGRectMake(10, 15, 15, 20)];
                    [checkiconimg setImage:[UIImage imageNamed:@"OutArrowImg.png"]];
                    [checkiconimg setContentMode:UIViewContentModeScaleAspectFit];
            }
        }
        else if(indexPath.section==4){
            
            NSDictionary * filterDict = [[delegate.HomeSearchtempArray objectAtIndex:13]objectAtIndex:indexPath.row];
            NSString * filter_type = [filterDict valueForKey:@"type"];
            
            if ([filter_type isEqualToString:@"range"]) {
                [contentview setFrame:CGRectMake(0,0,delegate.windowWidth-0,115)];

                UILabel * titleLbl = [[[UILabel alloc] init] autorelease];
                [titleLbl setFrame:CGRectMake(10, 5, delegate.windowWidth-20, 30)];
                [titleLbl setTextAlignment:NSTextAlignmentLeft];
                [titleLbl setText:[filterDict objectForKey:@"parent_label"]];
                [titleLbl setTextColor:headercolor];
                [titleLbl setFont:[UIFont fontWithName:appFontRegular size:18]];
                [contentview addSubview:titleLbl];
                
                cell.accessoryType = UITableViewCellAccessoryNone;
                
                int rangeMinValue = [[filterDict valueForKey:@"min_value"]intValue];
                int rangeMaxValue = [[filterDict valueForKey:@"max_value"]intValue];

                TTRangeSlider * rangeSlider = [[TTRangeSlider alloc]init];
                [rangeSlider setFrame:CGRectMake(20, 35, delegate.windowWidth-40, 40)];
                rangeSlider.minValue = rangeMinValue;
                rangeSlider.maxValue = rangeMaxValue;
                rangeSlider.handleDiameter=24;
                rangeSlider.tintColor=chatBgColor;
                [rangeSlider setLineHeight:2];
                rangeSlider.tintColorBetweenHandles =JoysaleColor;
                rangeSlider.handleBorderColor=LightTextColor;
                rangeSlider.handleBorderWidth=0.2;
                rangeSlider.handleColor=JoysaleColor;
                rangeSlider.selectedMinimum = [[filterDict valueForKey:@"sel_min_value"]intValue];
                rangeSlider.selectedMaximum = [[filterDict valueForKey:@"sel_max_value"]intValue];
                rangeSlider.tag = indexPath.row;
                rangeSlider.hideLabels = YES;
                rangeSlider.delegate = self;
                [rangeSlider addTarget:self action:@selector(rangeSliderEvent:) forControlEvents:UIControlEventValueChanged];
                
                UILabel * rangeMinLbl = [[UILabel alloc] init];
                UILabel * rangeMaxLbl = [[UILabel alloc] init];

                rangeMinLbl.tag = 10000+indexPath.row;
                rangeMaxLbl.tag = 20000+indexPath.row;

                [rangeMinLbl setFrame:CGRectMake(20, 83, 100, 15)];
                [rangeMaxLbl setFrame:CGRectMake(delegate.windowWidth-120, 83, 100, 15)];
                [rangeMaxLbl setTextAlignment:NSTextAlignmentRight];
                [rangeMinLbl setFont:[UIFont fontWithName:appFontRegular size:15]];
                [rangeMaxLbl setFont:[UIFont fontWithName:appFontRegular size:15]];
                [rangeMinLbl setTextColor:JoysaleColor];
                [rangeMaxLbl setTextColor:JoysaleColor];
                [rangeMinLbl setText:[NSString stringWithFormat:@"%@",[filterDict valueForKey:@"sel_min_value"]]];
                [rangeMaxLbl setText:[NSString stringWithFormat:@"%@",[filterDict valueForKey:@"sel_max_value"]]];
                [contentview addSubview:rangeMinLbl];
                [contentview addSubview:rangeMaxLbl];
                [contentview addSubview:rangeSlider];
                
                if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
                    [contentview  setTransform:CGAffineTransformMakeScale(-1, 1)];
                    [titleLbl  setTransform:CGAffineTransformMakeScale(-1, 1)];
                    [rangeMinLbl  setTransform:CGAffineTransformMakeScale(-1, 1)];
                    [rangeMaxLbl  setTransform:CGAffineTransformMakeScale(-1, 1)];
                    [rangeMaxLbl setTextAlignment:NSTextAlignmentLeft];
                    [rangeMinLbl setTextAlignment:NSTextAlignmentRight];
                    [titleLbl setTextAlignment:NSTextAlignmentRight];
                }
                
            }else{
                
                UILabel * titleLbl = [[[UILabel alloc] init] autorelease];
                [titleLbl setFrame:CGRectMake(10, 0, (delegate.windowWidth/2)-10, 50)];
                [titleLbl setText:[filterDict objectForKey:@"parent_label"]];
                [titleLbl setTextColor:headercolor];
                [titleLbl setFont:[UIFont fontWithName:appFontRegular size:18]];
                [contentview addSubview:titleLbl];
                
                
                UILabel * detailsLbl = [[[UILabel alloc] init] autorelease];
                [detailsLbl setFrame:CGRectMake((delegate.windowWidth/2)-50, titleLbl.frame.origin.y, (delegate.windowWidth/2) , 50)];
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
                    [detailsLbl setFont:[UIFont fontWithName:appFontRegular size:18]];
                }else{
                    [detailsLbl setText:[filterDict objectForKey:@"child_label"]];
                    [detailsLbl setTextColor:headercolor];
                    [detailsLbl setFont:[UIFont fontWithName:appFontRegular size:18]];
                }
                [detailsLbl setTextAlignment:NSTextAlignmentRight];
                [detailsLbl setBackgroundColor:clearcolor];
                [contentview addSubview:detailsLbl];
                
                UIImageView *dropdwnImg = [[[UIImageView alloc] init] autorelease];
                [dropdwnImg setFrame:CGRectMake(delegate.windowWidth-30, titleLbl.frame.origin.y+15, 20, 20)];
                [dropdwnImg setImage:[UIImage imageNamed:@"InArrowImg.png"]];
                [dropdwnImg setContentMode:UIViewContentModeScaleAspectFit];
                [contentview addSubview:dropdwnImg];
                
                if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
                    [detailsLbl setFrame:CGRectMake(35, titleLbl.frame.origin.y, (delegate.windowWidth/2) , 50)];
                    [titleLbl setTextAlignment:NSTextAlignmentRight];
                    [detailsLbl setTextAlignment:NSTextAlignmentLeft];
                    [titleLbl setFrame:CGRectMake((delegate.windowWidth/2)-10, 0, (delegate.windowWidth/2), 50)];
                    [dropdwnImg setImage:[UIImage imageNamed:@"OutArrowImg.png"]];
                    [dropdwnImg setFrame:CGRectMake(10, titleLbl.frame.origin.y+15, 15, 20)];

                }
                
                UIButton *filterBtn = [[[UIButton alloc] init] autorelease];
                [filterBtn setFrame:CGRectMake(0, titleLbl.frame.origin.y, delegate.windowWidth , 50)];
                filterBtn.tag = indexPath.row;
                [filterBtn addTarget:self action:@selector(redirectToFilter:) forControlEvents:UIControlEventTouchUpInside];
                [contentview addSubview:filterBtn];
            }
        }
        else if(indexPath.section==5){
       
            cell.accessoryType = UITableViewCellAccessoryNone;
            
            UILabel * categoryLbl = [[[UILabel alloc]init]autorelease];
            [categoryLbl setFrame:CGRectMake(10,0,delegate.windowWidth-20,50)];
            
//            if ([[[[delegate.addcategoryFilterDict objectForKey:@"category"] objectAtIndex:indexPath.row] objectForKey:@"product_condition"] isEqualToString:@"enable"]) {
//                [delegate.HomeSearchtempArray replaceObjectAtIndex:16 withObject:@"true"];
//            }else{
//                [delegate.HomeSearchtempArray replaceObjectAtIndex:16 withObject:@"false"];
//            }
            NSLog(@"Print cagl: %@",[delegate.HomeSearchtempArray objectAtIndex:16]);
            NSLog(@"Print cagl: %@",[delegate.HomeSearchtempArray objectAtIndex:17]);
            
            if ([[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:16]] isEqualToString:@"true"]) {
                if ([[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:17]] isEqualToString:@""]) {
                    [categoryLbl setText:[delegate.languageDict valueForKey:@"itemcondition"]];
                }else{
                    [categoryLbl setText:[delegate.HomeSearchtempArray objectAtIndex:17]];
                }
            }
           
            [categoryLbl setTextColor:headercolor];
            [categoryLbl setFont:[UIFont fontWithName:appFontRegular size:16]];
            [contentview addSubview:categoryLbl];
            
            UIImageView *checkiconimg = [[[UIImageView alloc] init] autorelease];
            [checkiconimg setFrame:CGRectMake(delegate.windowWidth-30, 15, 20, 20)];
            [checkiconimg setImage:[UIImage imageNamed:@"InArrowImg.png"]];
            [checkiconimg setContentMode:UIViewContentModeScaleAspectFit];
            [checkiconimg setFrame:CGRectMake(delegate.windowWidth-30, 15, 20, 20)];
            [contentview addSubview:checkiconimg];
            
            if([delegate.languageSelected isEqualToString:@"Arabic"]){
                [categoryLbl setFrame:CGRectMake(50,0,delegate.windowWidth-60,50)];
                [categoryLbl setTextAlignment:NSTextAlignmentRight];
                [checkiconimg setFrame:CGRectMake(10, 15, 15, 20)];
                [checkiconimg setImage:[UIImage imageNamed:@"OutArrowImg.png"]];
                [checkiconimg setContentMode:UIViewContentModeScaleAspectFit];
            }
            
      
        }
        
        
        
        
        else if(indexPath.section==6){
            cell.accessoryType = UITableViewCellAccessoryNone;
            
            UILabel * postwithinLbl = [[[UILabel alloc]init]autorelease];
            [postwithinLbl setFrame:CGRectMake(10,0,delegate.windowWidth-20,50)];
            [postwithinLbl setText:[postwithinArray objectAtIndex:indexPath.row]];
            [postwithinLbl setTextColor:headercolor];
            [postwithinLbl setFont:[UIFont fontWithName:appFontRegular size:16]];
            [contentview addSubview:postwithinLbl];
            
            UIImageView *checkiconimg = [[[UIImageView alloc] init] autorelease];
            [checkiconimg setFrame:CGRectMake(delegate.windowWidth-30, 15, 20, 20)];
            
            if([[delegate.HomeSearchtempArray objectAtIndex:4] isEqualToString:[postwithinArray objectAtIndex:indexPath.row]]){
                [postwithinLbl setTextColor:JoysaleColor];
                [checkiconimg setImage:[UIImage imageNamed:@"checkicon.png"]];
                [contentview addSubview:checkiconimg];
            }
            if([postwithinArray count]-1==indexPath.row){
                [contentview setFrame:CGRectMake(0,0,delegate.windowWidth-0,60)];
                [lineviewbottom setFrame:CGRectMake(0,50,delegate.windowWidth,10)];
                [contentview addSubview:lineviewbottom];
            }else{
                [contentview setFrame:CGRectMake(0,0,delegate.windowWidth-0,51)];
                [lineviewbottom setFrame:CGRectMake(10,50,delegate.windowWidth-20,1)];
                [contentview addSubview:lineviewbottom];
            }
            if([delegate.languageSelected isEqualToString:@"Arabic"]){
                [postwithinLbl setFrame:CGRectMake(50,0,delegate.windowWidth-60,50)];
                [postwithinLbl setTextAlignment:NSTextAlignmentRight];
                [checkiconimg setFrame:CGRectMake(10, 15, 20, 20)];
            }

        }
        else if(indexPath.section==7){
            if(indexPath.row==0){
                NSArray * tempArray = [[delegate.HomeSearchtempArray objectAtIndex:2] componentsSeparatedByString:@","];
                if (![[tempArray objectAtIndex:0] isEqualToString:@"WorldWide"]){
                    if (tempArray.count <=2){
 return cell;
                    }
                }
            }
            UILabel * postwithinLbl = [[[UILabel alloc]init]autorelease];
            [postwithinLbl setFrame:CGRectMake(10,0,delegate.windowWidth-20,50)];
            [postwithinLbl setText:[shortbyArray objectAtIndex:indexPath.row]];
            [postwithinLbl setTextColor:headercolor];
            [postwithinLbl setFont:[UIFont fontWithName:appFontRegular size:16]];
            [contentview addSubview:postwithinLbl];
            cell.accessoryType = UITableViewCellAccessoryNone;
            
            UIImageView *checkiconimg = [[[UIImageView alloc] init] autorelease];
            [checkiconimg setFrame:CGRectMake(delegate.windowWidth-30, 15, 20, 20)];
            
            if([[delegate.HomeSearchtempArray objectAtIndex:5] isEqualToString:[shortbyArray objectAtIndex:indexPath.row]]){
                NSLog(@"Passed Value: %@", self.sort_id);
                [postwithinLbl setTextColor:JoysaleColor];
                [checkiconimg setImage:[UIImage imageNamed:@"checkicon.png"]];
                [contentview addSubview:checkiconimg];
            }
            if([shortbyArray count]-1==indexPath.row){
                [contentview setFrame:CGRectMake(0,0,delegate.windowWidth-0,60)];
                [lineviewbottom setFrame:CGRectMake(0,50,delegate.windowWidth,10)];
                [contentview addSubview:lineviewbottom];
            }else{
                [contentview setFrame:CGRectMake(0,0,delegate.windowWidth-0,51)];
                [lineviewbottom setFrame:CGRectMake(10,50,delegate.windowWidth-20,1)];
                [contentview addSubview:lineviewbottom];
            }
            if([delegate.languageSelected isEqualToString:@"Arabic"]){
                [postwithinLbl setFrame:CGRectMake(50,0,delegate.windowWidth-60,50)];
                [postwithinLbl setTextAlignment:NSTextAlignmentRight];
                [checkiconimg setFrame:CGRectMake(10, 15, 20, 20)];
            }
        }
        
        [cell.contentView addSubview:contentview];
        [cell.contentView setBackgroundColor:[UIColor clearColor]];
        [cell setBackgroundColor:[UIColor clearColor]];
    }
    return cell;
}

#pragma mark TableViewDelegate
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    
    if(indexPath.section==0){
//        if(delegate.googlemapFlag)
//        {
//        CLAuthorizationStatus status = [CLLocationManager authorizationStatus];
//        // If the status is denied or only granted for when in use, display an alert
//        if (status == kCLAuthorizationStatusDenied) {
//            NSString *title;
//            title = [delegate.languageDict valueForKey:@"alert"];
//            NSString *message = [delegate.languageDict valueForKey:@"location_permission"];
//            UIAlertController * alert = [UIAlertController
//                                         alertControllerWithTitle:title
//                                         message:message
//                                         preferredStyle:UIAlertControllerStyleAlert];
//            UIAlertAction* yesButton = [UIAlertAction
//                                        actionWithTitle:@"Settings"
//                                        style:UIAlertActionStyleDefault
//                                        handler:^(UIAlertAction * action) {
//                                            [[UIApplication sharedApplication] openURL:[NSURL  URLWithString:UIApplicationOpenSettingsURLString] options:@{} completionHandler:nil];
//
//                                        }];
//            [alert addAction:yesButton];
//
//            UIAlertAction* noButton = [UIAlertAction
//                                       actionWithTitle:[delegate.languageDict objectForKey:@"cancel"]
//                                       style:UIAlertActionStyleDefault
//                                       handler:^(UIAlertAction * action) {
//                                           //Handle no, thanks button
//                                       }];
//            [alert addAction:noButton];
//
//            [self.navigationController presentViewController:alert animated:true completion:nil];
//
//        }
//            else
//            {
//                PickLocation * pageObj = [[PickLocation alloc]initWithNibName:@"PickLocation" bundle:nil];
//                delegate.signupEnable = NO;
//                pageObj.view_from = @"search";
//                pageObj.delegate = self;
//                [self.navigationController pushViewController:pageObj animated:YES];
//                [pageObj release];
//            }
//        }
//        else{
        PickLocation * pageObj = [[PickLocation alloc]initWithNibName:@"PickLocation" bundle:nil];
        delegate.signupEnable = NO;
        pageObj.view_from = @"search";
        pageObj.delegate = self;
        [self.navigationController pushViewController:pageObj animated:YES];
        [pageObj release];
      //  }
        
    }else if(indexPath.section==3){

        AddproductCategory * AddproductCategoryObj = [[AddproductCategory alloc] initWithNibName:@"AddproductCategory" bundle:nil];
        [AddproductCategoryObj setViewType:@"search"];
        [self.navigationController pushViewController:AddproductCategoryObj animated:NO];
    }else if(indexPath.section==5){
       
        [self.view endEditing:YES];
        AddproductCondition * AddproductConditionObj = [[AddproductCondition alloc] initWithNibName:@"AddproductCondition" bundle:nil];
        [AddproductConditionObj setViewType:@"filter"];
        [self.navigationController pushViewController:AddproductConditionObj animated:NO];
        [AddproductConditionObj release];
    }else if(indexPath.section==6){
        [delegate.HomeSearchtempArray replaceObjectAtIndex:4
                                                withObject:[postwithinArray objectAtIndex:indexPath.row]];
        [advanceSearchPageTabel reloadData];
    }else if(indexPath.section==7){
        if ([[shortbyArray objectAtIndex:indexPath.row] isEqualToString:[delegate.languageDict objectForKey:@"near_me"]]){
            if ([[delegate.HomeSearchtempArray objectAtIndex:2] isEqualToString:@"WorldWide"]){
                [self nearbyAlert];
            }else if ([delegate.search_address isEqualToString:@""]){
                [self nearbyAlert];
            }else{
                [delegate.HomeSearchtempArray replaceObjectAtIndex:5 withObject:[shortbyArray objectAtIndex:indexPath.row]];
                if (!delegate.sliderChange){
                    slider.maximumValue = 50;
                    [delegate.HomeSearchtempArray replaceObjectAtIndex:3 withObject:[NSString stringWithFormat:@"%@", @"50"]];
                    slider.value = 50;
                    [self updatePopoverFrame:slider.value];
                }
                
                [advanceSearchPageTabel reloadData];
            }
            
        }else{
            [delegate.HomeSearchtempArray replaceObjectAtIndex:5 withObject:[shortbyArray objectAtIndex:indexPath.row]];
        }
        [advanceSearchPageTabel reloadData];
    }
    if (indexPath.row==1)
    {
    }
}

-(UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section
{
    UIView * view = [[[UIView alloc]init]autorelease];
    [view setFrame:CGRectMake(0,0,320,0)];
    
    [view setBackgroundColor:whitecolor];
    if(tableView.tag==101){
        [view setFrame:CGRectMake(0,0,delegate.windowWidth,40)];
        UILabel * headerLabel = [[[UILabel alloc]init]autorelease];
        headerLabel.backgroundColor = whitecolor;
        [headerLabel setFont:[UIFont fontWithName:appFontBold size:17]];
        [headerLabel setFrame:CGRectMake(10,0,delegate.windowWidth-20,40)];
        [headerLabel setTextColor:filterHeadercolor];
        UIView * lineview = [[[UIView alloc]init]autorelease];
        [lineview setFrame:CGRectMake(10,39,delegate.windowWidth-20,0.7)];
        [lineview setBackgroundColor:lineviewColor];
        if(section==0){
            [headerLabel setText:[[delegate.languageDict objectForKey:@"location"] uppercaseString]];
        }if(section==1){
            [headerLabel setText:[delegate.languageDict objectForKey:@"Distance"]];
        }if(section==2){
            [headerLabel setText:[delegate.languageDict objectForKey:@"Price"]];
        }if(section==3){
            [headerLabel setText:[delegate.languageDict objectForKey:@"Categories"]];
        }if(section==5){
            [headerLabel setText:[[delegate.languageDict objectForKey:@"itemcondition"]uppercaseString]];
        }if(section==4){
            [headerLabel setText:[[delegate.languageDict objectForKey:@"advance_search"]uppercaseString]];
        }if(section==6){
            [headerLabel setText:[delegate.languageDict objectForKey:@"Posted_within"]];
        }if(section==7){
            [headerLabel setText:[delegate.languageDict objectForKey:@"Sort_by"]];
        }
        [view addSubview:headerLabel];
        [view addSubview:lineview];
        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [headerLabel setTextAlignment:NSTextAlignmentRight];
        }
    }
    return view;
}

-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section
{
    if(section ==1){
        if(delegate.distance_slider_enable){
            NSArray * tempArray = [[delegate.HomeSearchtempArray objectAtIndex:2] componentsSeparatedByString:@","];
            if (![[tempArray objectAtIndex:0] isEqualToString:@"WorldWide"]){
                if (tempArray.count <=2){
                    return 0;
                }
                else{
                    return 40;
                }
            }
            return 0;
        }else{
            return 0;
        }
    }
    if(section==5){
        if ([[delegate.HomeSearchtempArray objectAtIndex:16]isEqualToString:@"true"]) {
            return 40;
        }
        return 0;
    }
    if(section==4){
        if ([[delegate.HomeSearchtempArray objectAtIndex:13]count] != 0) {
            return 40;
        }
        return 0;
    }
    return 40;

}

- (void)dismissWithLocation:(NSString *)address lat:(CGFloat)lat lng:(CGFloat)lng{
    
    NSLog(@"dismiss address = %@",address);
    NSLog(@"dismiss lati =%f",lat);
    NSLog(@"dismiss longi =%f",lng);
    
        [advanceSearchPageTabel reloadData];
}

-(void) nearbyAlert
{
    UIAlertController *controller = [UIAlertController alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"] message:[delegate.languageDict objectForKey:@"nearme_alert"] preferredStyle: UIAlertControllerStyleAlert];
    UIAlertAction *alertAction = [UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                          style: UIAlertActionStyleDestructive
                                                        handler: ^(UIAlertAction *action) {

                                                        }];
    [controller addAction: alertAction];
    [self presentViewController: controller animated: YES completion: nil];
}

#pragma mark  redirect to filter
-(void) redirectToFilter:(id)sender
{
    [self.view endEditing:YES];
    int index = (int)[sender tag];
    NSDictionary * filterDict = [[delegate.HomeSearchtempArray objectAtIndex:14]objectAtIndex:index];
    NSLog(@"filter12345 %@",filterDict);
    ParentFilterPage * filterObj = [[ParentFilterPage alloc] initWithNibName:@"ParentFilterPage" bundle:nil];
    [filterObj setFilterDict:filterDict];
    [filterObj setSelectedIndex:index];
    [filterObj setViewType:@"search"];
    [self.navigationController pushViewController:filterObj animated:NO];
    
}

#pragma mark - ButtonAction
/**** To close the advance search page ****/
-(void)addcloseBtnClicked
{
    delegate.cancelAction = YES;

    delegate.searchtap = YES;
//    delegate.filter_distance_change = YES;
    updateZero= false;
    delegate.advancesearchFlag = YES;
    [self.tabBarController.tabBar setHidden:NO];
    [delegate.tabViewControllerObj.tabBarController showNewTabBar];
    [self.navigationController popViewControllerAnimated:YES];
}

/**** Add close to close the navigation  ****/

-(void)adddoneBtnClicked
{
    delegate.sliderChange = NO;
    //reset location
//    delegate.search_address = @"WorldWide";
//    delegate.search_lat = 0;
//    delegate.search_lng = 0;
    [delegate.HomeSearchArray replaceObjectAtIndex:8 withObject:@""];
//    [[NSUserDefaults standardUserDefaults] setObject:delegate.search_address forKey:@"search_temp_address"];
//    [[NSUserDefaults standardUserDefaults] setObject:[NSString stringWithFormat:@"%f",delegate.search_lat] forKey:@"search_temp_lat"];
//    [[NSUserDefaults standardUserDefaults] setObject:[NSString stringWithFormat:@"%f",delegate.search_lng] forKey:@"search_temp_lng"];
    
//
//    [delegate.HomeSearchtempArray replaceObjectAtIndex:0 withObject:@""];
//    [delegate.HomeSearchtempArray replaceObjectAtIndex:1 withObject:@""];
//    [delegate.HomeSearchtempArray replaceObjectAtIndex:2 withObject:@"WorldWide"];
//    [delegate.HomeSearchArray replaceObjectAtIndex:0 withObject:@""];
//    [delegate.HomeSearchArray replaceObjectAtIndex:1 withObject:@""];
//    [delegate.HomeSearchArray replaceObjectAtIndex:2 withObject:@"WorldWide"];

//    [[NSUserDefaults standardUserDefaults]setObject:delegate.HomeSearchtempArray forKey:@"choosedDataArray"];

    
    
//    [delegate.HomeSearchtempArray replaceObjectAtIndex:0 withObject:[delegate.HomeSearchArray objectAtIndex:0]];//latitude
//    [delegate.HomeSearchtempArray replaceObjectAtIndex:1 withObject:[delegate.HomeSearchArray objectAtIndex:1]];//longitude
//    [delegate.HomeSearchtempArray replaceObjectAtIndex:2 withObject:[delegate.HomeSearchArray objectAtIndex:2]];//address
    
    [delegate.HomeSearchArray replaceObjectAtIndex:6 withObject:@""];
    [delegate.HomeSearchArray replaceObjectAtIndex:7 withObject:@""];
    [delegate.HomeSearchArray replaceObjectAtIndex:13 withObject:@""];
    [delegate.HomeSearchArray replaceObjectAtIndex:14 withObject:@""];
    [delegate.HomeSearchArray replaceObjectAtIndex:9 withObject:@""];
    [delegate.HomeSearchtempArray replaceObjectAtIndex:16 withObject:@"false"];

    [delegate.HomeSearchtempArray replaceObjectAtIndex:3 withObject:@""];//distance
    [delegate.HomeSearchtempArray replaceObjectAtIndex:4 withObject:@""];//postwithin
    [delegate.HomeSearchtempArray replaceObjectAtIndex:5 withObject:@""];//sortby
    [delegate.HomeSearchtempArray replaceObjectAtIndex:6 withObject:@""];
    NSMutableArray * emptyArray = [[NSMutableArray alloc] init];
    [delegate.HomeSearchtempArray replaceObjectAtIndex:13 withObject:emptyArray];
    [delegate.HomeSearchtempArray replaceObjectAtIndex:14 withObject:emptyArray];
    [delegate.HomeSearchtempArray replaceObjectAtIndex:7 withObject:@""];
    [delegate.HomeSearchtempArray replaceObjectAtIndex:8 withObject:@""];
    [delegate.HomeSearchtempArray replaceObjectAtIndex:9 withObject:@""];
    [delegate.HomeSearchtempArray replaceObjectAtIndex:10 withObject:@""];

    [delegate.HomeSearchtempArray replaceObjectAtIndex:11 withObject:@""];
    [delegate.HomeSearchtempArray replaceObjectAtIndex:12 withObject:@""];
    [delegate.HomeSearchtempArray replaceObjectAtIndex:17 withObject:@""];
    [delegate.HomeSearchtempArray replaceObjectAtIndex:19 withObject:@""];
    [delegate.HomeSearchtempArray replaceObjectAtIndex:20 withObject:@""];
    [delegate.HomeSearchtempArray replaceObjectAtIndex:21 withObject:@""];
    [delegate.HomeSearchtempArray replaceObjectAtIndex:22 withObject:@""];
    [delegate.HomeSearchtempArray replaceObjectAtIndex:23 withObject:@""];
    [delegate.HomeSearchtempArray replaceObjectAtIndex:24 withObject:@""];

    [delegate.HomeDictForCatIDtemp removeAllObjects];
    minimumPrice = 0;
    maximumPrice = 999999999999;
    
    
    [advanceSearchPageTabel reloadData];
    
    updateZero = false;

    [self saveBtnAction:@"reset"];
    
    

}
//Save button Tapped
- (IBAction)saveBtnTapped:(id)sender
{
    dispatch_async(dispatch_get_main_queue(), ^{
        alertPrice = false;
        if ([minPriceTextField.text isEqualToString:@""] && ![maxPriceTextField.text isEqualToString:@""]){
            minPriceTextField.text = @"0";
        }
       else if ([maxPriceTextField.text isEqualToString:@""] && ![minPriceTextField.text isEqualToString:@""]){
           maxPriceTextField.text = @"999,99,99,999";
        }
    if ([minPriceTextField.text isEqualToString:@"" ] && (![maxPriceTextField.text isEqualToString:@"" ])){
            alertPrice = true;
            UIAlertController *controller = [UIAlertController alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"] message:@"Enter the Minimum price" preferredStyle: UIAlertControllerStyleAlert];
            UIAlertAction *alertAction = [UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                                  style: UIAlertActionStyleDestructive
                                                                handler: ^(UIAlertAction *action) {

                                                                }];
            [controller addAction: alertAction];
            [self presentViewController: controller animated: YES completion: nil];
        }

       else if((![minPriceTextField.text isEqualToString:@"" ]) && [maxPriceTextField.text isEqualToString:@"" ]){
            alertPrice = true;
            UIAlertController *controller = [UIAlertController alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"] message:@"Enter the Maximum price" preferredStyle: UIAlertControllerStyleAlert];
            UIAlertAction *alertAction = [UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                                  style: UIAlertActionStyleDestructive
                                                                handler: ^(UIAlertAction *action) {

                                                                }];
            [controller addAction: alertAction];
            [self presentViewController: controller animated: YES completion: nil];
        }
      else if(maximumPrice<minimumPrice){
          alertPrice = YES;
            UIAlertController *controller = [UIAlertController alertControllerWithTitle:[delegate.languageDict objectForKey:@"error"] message:@"Maximum price should greater than Minimum price" preferredStyle: UIAlertControllerStyleAlert];
                UIAlertAction *alertAction = [UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                                      style: UIAlertActionStyleDestructive
                                                                    handler: ^(UIAlertAction *action) {
                                                                        
                                                                    }];
                [controller addAction: alertAction];
                [self presentViewController: controller animated: YES completion: nil];
        }
      else{
          [self saveBtnAction:@"submit"];
      }
        
    if([minPriceTextField.text isEqualToString:@"0"] && [maxPriceTextField.text isEqualToString:@"0"]){
        updateZero = true;
        minimumPrice = 0;
        maximumPrice = 0;
//        [delegate.HomeSearchArray replaceObjectAtIndex:9 withObject:[NSString stringWithFormat:@"%ld-%ld",minimumPrice,maximumPrice]];
        }
        
            if([minPriceTextField.text isEqualToString:@"1"]){
                minimumPrice = 001;
            } else if([minPriceTextField.text isEqualToString:@"2"]){
                minimumPrice = 002;
            }else if([minPriceTextField.text isEqualToString:@"3"]){
                minimumPrice = 003;
            }else if([minPriceTextField.text isEqualToString:@"4"]){
                minimumPrice = 004;
            }else if([minPriceTextField.text isEqualToString:@"5"]){
                minimumPrice = 005;
            }else if([minPriceTextField.text isEqualToString:@"6"]){
                minimumPrice = 006;
            }else if([minPriceTextField.text isEqualToString:@"7"]){
                minimumPrice = 007;
            }else if([minPriceTextField.text isEqualToString:@"8"]){
                minimumPrice = 8;
            }else if([minPriceTextField.text isEqualToString:@"9"]){
                minimumPrice = 9;
            }else if([minPriceTextField.text isEqualToString:@"10"]){
                minimumPrice = 10;
            }
        
            if([maxPriceTextField.text isEqualToString:@"1"]){
                maximumPrice = 001;
            } else if([maxPriceTextField.text isEqualToString:@"2"]){
                maximumPrice = 002;
            } else if([maxPriceTextField.text isEqualToString:@"3"]){
                maximumPrice = 003;
            }else if([maxPriceTextField.text isEqualToString:@"4"]){
                maximumPrice = 004;
            } else if([maxPriceTextField.text isEqualToString:@"5"]){
                maximumPrice = 005;
            } else if([maxPriceTextField.text isEqualToString:@"6"]){
                maximumPrice = 006;
            }else if([maxPriceTextField.text isEqualToString:@"7"]){
                maximumPrice = 007;
            }else if([maxPriceTextField.text isEqualToString:@"8"]){
                maximumPrice = 8;
            }else if([maxPriceTextField.text isEqualToString:@"9"]){
                maximumPrice = 9;
            }else if([maxPriceTextField.text isEqualToString:@"10"]){
                maximumPrice = 10;
        }

        if((minPriceTextField.text.length > 0) && (maxPriceTextField.text.length > 0)){
            updateZero = true;

        }else{
            updateZero = false;
            [delegate.HomeSearchArray replaceObjectAtIndex:9 withObject:@""];

        }
        
 
    

    if(!([[delegate.HomeSearchArray objectAtIndex:9]isEqualToString:@""])){
        if(maximumPrice<minimumPrice){
            UIAlertController *controller = [UIAlertController alertControllerWithTitle:[delegate.languageDict objectForKey:@"error"] message:@"Maximum price should greater than Minmum price" preferredStyle: UIAlertControllerStyleAlert];
                UIAlertAction *alertAction = [UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                                      style: UIAlertActionStyleDestructive
                                                                    handler: ^(UIAlertAction *action) {

                                                                    }];
                [controller addAction: alertAction];
                [self presentViewController: controller animated: YES completion: nil];
        }

        else{
            if(!alertPrice){

                [self saveBtnAction:@"submit"];
            }
        }
    }else{
       
        if(!alertPrice){
            [self saveBtnAction:@"submit"];
            }
    }
//        [delegate.HomeSearchtempArray replaceObjectAtIndex:19 withObject:[NSString stringWithFormat:@"%@",minPriceTextField.text]];
//        [delegate.HomeSearchtempArray replaceObjectAtIndex:20 withObject:[NSString stringWithFormat:@"%@",maxPriceTextField.text]];
//
        });


}

-(void)saveBtnAction:(NSString * )type{
    [self.view endEditing:YES];
    NSLog(@"%@",[delegate.HomeSearchArray objectAtIndex:4]);
    if ([type isEqualToString:@"submit"]) {
    delegate.filter_distance_change = YES;
    [delegate.HomeSearchArray replaceObjectAtIndex:0 withObject:[delegate.HomeSearchtempArray objectAtIndex:0]];
    [delegate.HomeSearchArray replaceObjectAtIndex:1 withObject:[delegate.HomeSearchtempArray objectAtIndex:1]];
    [delegate.HomeSearchArray replaceObjectAtIndex:2 withObject:[delegate.HomeSearchtempArray objectAtIndex:2]];
        delegate.home_lat = [[delegate.HomeSearchtempArray objectAtIndex:0] doubleValue];
        delegate.home_lng = [[delegate.HomeSearchtempArray objectAtIndex:1] doubleValue];
        delegate.home_address = [delegate.HomeSearchtempArray objectAtIndex:2];
        dispatch_async(dispatch_get_main_queue(), ^{
            
            [[NSUserDefaults standardUserDefaults]setObject:[delegate.HomeSearchtempArray objectAtIndex:0] forKey:@"home_lat"];
            [[NSUserDefaults standardUserDefaults]setObject:[delegate.HomeSearchtempArray objectAtIndex:1] forKey:@"home_lng"];
            [[NSUserDefaults standardUserDefaults]setObject:[delegate.HomeSearchtempArray objectAtIndex:2] forKey:@"home_address"];
            [[NSUserDefaults standardUserDefaults] synchronize];

        });
        delegate.search_address = [delegate.HomeSearchtempArray objectAtIndex:2];
        delegate.search_lat = [[delegate.HomeSearchtempArray objectAtIndex:0] doubleValue];
        delegate.search_lng = [[delegate.HomeSearchtempArray objectAtIndex:1] doubleValue];

    }

    
    if (![[delegate.HomeSearchtempArray objectAtIndex:3]isEqualToString:@""]&&[[delegate.HomeSearchtempArray objectAtIndex:3]intValue]!=0){
//        NSString *distanceStr = [NSString stringWithFormat:@"within %@ %@",[delegate.HomeSearchtempArray objectAtIndex:3],[delegate.addcategoryFilterDict objectForKey:@"search_type"]] ;
        NSString *distanceStr = [NSString stringWithFormat:@"0 - %@ %@",[delegate.HomeSearchtempArray objectAtIndex:3],[delegate.addcategoryFilterDict objectForKey:@"search_type"]] ;
        [delegate.HomeSearchArray replaceObjectAtIndex:3 withObject:distanceStr];
    }else{
        [delegate.HomeSearchArray replaceObjectAtIndex:3 withObject:@""];
    }
    
    
    
    if(updateZero){
        updateZero = false;
        [delegate.HomeSearchArray replaceObjectAtIndex:9 withObject:[NSString stringWithFormat:@"%lld-%lld",minimumPrice,maximumPrice]];
    }
    //Solai kumar
    // [self formatPrice:[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:21]]];
    // [self formatPrice:[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:22]]];
    NSLog(@"print the min amount==> %@", [self formatPrice:[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:21]]]);
    NSLog(@"print the max amount==> %@", [self formatPrice:[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:22]]]);
    
    
//    if([minPriceTextField.text isEqualToString:@""] && [maxPriceTextField.text isEqualToString:@""]) {
//
//
//        NSString *minprice = [self formatPrice:[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:21]]];
//        NSString *cleanedString = [minprice stringByReplacingOccurrencesOfString:@"," withString:@""];
//        minimumPrice = [cleanedString longLongValue];
////        minimumPrice = [minprice longLongValue];
//        NSString *maxprice = [self formatPrice:[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:22]]];
//        NSString *cleanedString1 = [maxprice stringByReplacingOccurrencesOfString:@"," withString:@""];
//        maximumPrice = [cleanedString1 longLongValue];
////        maximumPrice = [maxprice longLongValue];
//        NSLog(@"print the min 1 amount==> %lld", minimumPrice);
//        NSLog(@"print the max 1 amount==> %lld", maximumPrice);
//        [delegate.HomeSearchArray replaceObjectAtIndex:9 withObject:[NSString stringWithFormat:@"%lld-%lld",minimumPrice,maximumPrice]];
//    }
    
//    if((([[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:20]]  isEqual: @"0"]) || ([[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:20]]  isEqual: @""])) && [[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:22]]  isEqual: @""]){
//        NSString *minprices = @"0";
//        NSString *cleanedString1 = [minprices stringByReplacingOccurrencesOfString:@"," withString:@""];
//        minimumPricess = [cleanedString1 longLongValue];
//        NSString *maxprices = @"99,99,99,999";
//        NSString *cleanedString2 = [maxprices stringByReplacingOccurrencesOfString:@"," withString:@""];
//        maximumPricess = [cleanedString2 longLongValue];
//        [delegate.HomeSearchArray replaceObjectAtIndex:9 withObject:[NSString stringWithFormat:@"%lld-%lld",minimumPricess,maximumPricess]];
//    }
    
    
    if([minPriceTextField.text isEqualToString:@"0"] && [maxPriceTextField.text isEqualToString:@"0"]) {
        
        NSString *minprices = @"0";
        NSString *cleanedString1 = [minprices stringByReplacingOccurrencesOfString:@"," withString:@""];
        minimumPricetwo = [cleanedString1 longLongValue];
        
        NSString *maxprices = @"0";
        NSString *cleanedString2 = [maxprices stringByReplacingOccurrencesOfString:@"," withString:@""];
        maximumPricetwo = [cleanedString2 longLongValue];
        
        [delegate.HomeSearchArray replaceObjectAtIndex:9 withObject:[NSString stringWithFormat:@"%lld-%lld",minimumPricetwo,maximumPricetwo]];
        
    }
    
    
    
    
////    //add
//    if (minimumPrice!=0||maximumPrice!=999999999999)
//    {
//        [delegate.HomeSearchArray replaceObjectAtIndex:9 withObject:[NSString stringWithFormat:@"%lld-%lld",minimumPrice,maximumPrice]];
//    }
    
//    else{
//        [delegate.HomeSearchArray replaceObjectAtIndex:9 withObject:@""];
//    }
//
    
    

    
    // [delegate.HomeSearchArray replaceObjectAtIndex:3 withObject:[delegate.HomeSearchtempArray objectAtIndex:3]];
    [delegate.HomeSearchArray replaceObjectAtIndex:4 withObject:[delegate.HomeSearchtempArray objectAtIndex:4]];
    [delegate.HomeSearchArray replaceObjectAtIndex:5 withObject:[delegate.HomeSearchtempArray objectAtIndex:5]];
    [delegate.HomeDictForCatID removeAllObjects];
    delegate.HomeDictForCatID = [delegate.HomeDictForCatIDtemp mutableCopy];
    NSLog(@"final");
    [delegate.HomeSearchArray replaceObjectAtIndex:6 withObject:[delegate.HomeSearchtempArray objectAtIndex:7]];
    [delegate.HomeSearchArray replaceObjectAtIndex:7 withObject:[delegate.HomeSearchtempArray objectAtIndex:9]];
    [delegate.HomeSearchArray replaceObjectAtIndex:13 withObject:[delegate.HomeSearchtempArray objectAtIndex:8]];
    [delegate.HomeSearchArray replaceObjectAtIndex:14 withObject:[delegate.HomeSearchtempArray objectAtIndex:10]];
    [delegate.HomeSearchArray replaceObjectAtIndex:24 withObject:[delegate.HomeSearchtempArray objectAtIndex:11]];
    [delegate.HomeSearchArray replaceObjectAtIndex:25 withObject:[delegate.HomeSearchtempArray objectAtIndex:12]];
    [delegate.HomeSearchArray replaceObjectAtIndex:10 withObject:[delegate.HomeSearchtempArray objectAtIndex:13]];
    [delegate.HomeSearchArray replaceObjectAtIndex:11 withObject:[delegate.HomeSearchtempArray objectAtIndex:14]];
    [delegate.HomeSearchArray replaceObjectAtIndex:12 withObject:[delegate.HomeSearchtempArray objectAtIndex:15]];
    [delegate.HomeSearchArray replaceObjectAtIndex:15 withObject:[delegate.HomeSearchtempArray objectAtIndex:16]];
    [delegate.HomeSearchArray replaceObjectAtIndex:16 withObject:[delegate.HomeSearchtempArray objectAtIndex:17]];
    [delegate.HomeSearchArray replaceObjectAtIndex:17 withObject:[delegate.HomeSearchtempArray objectAtIndex:18]];
    [delegate.HomeSearchArray replaceObjectAtIndex:18 withObject:[delegate.HomeSearchtempArray objectAtIndex:19]];
    [delegate.HomeSearchArray replaceObjectAtIndex:19 withObject:[delegate.HomeSearchtempArray objectAtIndex:20]];
    [delegate.HomeSearchArray replaceObjectAtIndex:20 withObject:[delegate.HomeSearchtempArray objectAtIndex:21]];
    [delegate.HomeSearchArray replaceObjectAtIndex:21 withObject:[delegate.HomeSearchtempArray objectAtIndex:22]];
    [delegate.HomeSearchArray replaceObjectAtIndex:22 withObject:[delegate.HomeSearchtempArray objectAtIndex:23]];
    [delegate.HomeSearchArray replaceObjectAtIndex:23 withObject:[delegate.HomeSearchtempArray objectAtIndex:24]];
    [HSUtility processFilterArray];

    [self.tabBarController.tabBar setHidden:NO];
    [delegate.tabViewControllerObj.tabBarController showNewTabBar];
    [self.navigationController popViewControllerAnimated:YES];
}



#pragma mark - slider distance trigger to display values

- (IBAction)sliderValueChanged:(id)sender
{
    NSLog(@"tragged");
//    if ([[[NSUserDefaults standardUserDefaults] valueForKey:@"search_temp_address"] isEqualToString:@"WorldWide"])
    if ([[delegate.HomeSearchtempArray objectAtIndex:2] isEqualToString:@"WorldWide"])
        {
            UIAlertController * alert = [UIAlertController
                                         alertControllerWithTitle:[delegate.languageDict objectForKey:@"error"]
                                         message:@"Please Select Location"
                                         preferredStyle:UIAlertControllerStyleAlert];
            
            UIAlertAction* yesButton = [UIAlertAction
                                        actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                        style:UIAlertActionStyleDefault
                                        handler:^(UIAlertAction * action) {
                                        }];
            
            [alert addAction:yesButton];
            [self presentViewController:alert animated:YES completion:nil];
            
            [slider setValue:0];
            return;
        }
    [self updateSliderPopoverText];
    if(slider.value<1){
        [mileimg setImage:[UIImage imageNamed:@"mileimgDisable.png"]];
        [milelable setBackgroundColor:graycolor];
        [milelable setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"Not set"]]];

        [homeimg setImage:[UIImage imageNamed:@"filterHomeDisable.png"]];
        [designimg setImage:[UIImage imageNamed:@"filterdesignationDisable.png"]];
    }
    else{
        [mileimg setImage:[UIImage imageNamed:@"mileimg.png"]];
        [milelable setBackgroundColor:headercolor];
        [milelable setText:[NSString stringWithFormat:@"%.0f %@",slider.value,[delegate.addcategoryFilterDict objectForKey:@"search_type"]]];

        [homeimg setImage:[UIImage imageNamed:@"filterHome.png"]];
        [designimg setImage:[UIImage imageNamed:@"filterdesignation.png"]];
    }
    [self updatePopoverFrame:slider.value];
}

- (void)updatePopoverFrame:(float) values
{
    //Inspired in Collin Ruffenach's ELCSlider https://github.com/elc/ELCSlider/blob/master/ELCSlider/ELCSlider.m#L53
    
    CGFloat minimum =  0;
    CGFloat maximum = 0;
    NSArray * tempArray = [[delegate.HomeSearchtempArray objectAtIndex:2] componentsSeparatedByString:@","];
    if (tempArray.count == 2){
        maximum = delegate.stateDistance.floatValue;
    }else if (tempArray.count == 1){
        maximum = delegate.countryDistance.floatValue;
    }
    else{
        maximum = [[delegate.addcategoryFilterDict objectForKey:@"distance"] floatValue];
    }
//    if([[delegate.HomeSearchtempArray objectAtIndex:5] isEqualToString:[delegate.languageDict objectForKey:@"near_me"]]){
//        maximum = 50;
//    }
    CGFloat value = values;
    
    if (minimum < 0.0) {
        
        value = values - minimum;
        maximum = maximum - minimum;
        minimum = 0.0;
    }
    
    CGFloat x = slider.frame.origin.x;
    CGFloat maxMin = (maximum + minimum) / 2.0;
    
    x += (((value - minimum) / (maximum - minimum)) * slider.frame.size.width) - (mileimg.frame.size.width / 2.0);
    
    if (value > maxMin) {
        
        value = (value - maxMin) + (minimum * 1.0);
        value = value / maxMin;
        value = value * 15.0;
        
        
        x = x - value;
        
    } else {
        
        value = (maxMin - value) + (minimum * 1.0);
        value = value / maxMin;
        value = value * 15.0;

        x = x + value;
    }
    
    CGRect popoverRect = mileimg.frame;
    popoverRect.origin.x = x;
    popoverRect.origin.y = slider.frame.origin.y -20;
    
    mileimg.frame = popoverRect;
    
//    if([delegate.languageSelected isEqualToString:@"Arabic"]){
//        [milelable setFrame:CGRectMake(popoverRect.origin.x,popoverRect.origin.y,milelable.intrinsicContentSize.width+10,20)];
//    }else{
        [milelable setFrame:CGRectMake(popoverRect.origin.x,popoverRect.origin.y,milelable.intrinsicContentSize.width+10,20)];
//    }
}

- (void)updateSliderPopoverText
{
    self.slider.popover.textLabel.text = [NSString stringWithFormat:@"  %.0f KM %@", self.slider.value,@"  "];
    [self.view bringSubviewToFront:self.slider.popover.textLabel];
    [delegate.HomeSearchtempArray replaceObjectAtIndex:3 withObject:[NSString stringWithFormat:@"%.0f", self.slider.value]];
    delegate.sliderChange = YES;
//    [[NSUserDefaults standardUserDefaults] removeObjectForKey:@"distance_value"];
//    [[NSUserDefaults standardUserDefaults]setObject:[NSString stringWithFormat:@"%.0f", self.slider.value] forKey:@"distance_value"];
    
    

}

-(void) defaultDataParsing
{

    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }else
    {
            NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
            NSString *urlString = [NSString stringWithFormat:@"%@admindatas",restSiteURL];
            NSURL *url = [NSURL URLWithString:urlString];
            NSString *userUpdate =[NSString stringWithFormat:@"%@&lang_type=%@",restAuth,[delegate gettingLanguageCode]];
            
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
                        delegate.distancestring = [[responseDictionary objectForKey:@"result"] objectForKey:@"distance_type"];
                        [delegate.addcategoryFilterDict setObject:delegate.distancestring forKey:@"search_type"];
                        dispatch_async(dispatch_get_main_queue(), ^{
                            [advanceSearchPageTabel reloadData];
                        });
                    }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                        [HSUtility adminDisable];
                    }
                }
            }];
            [dataTask resume];
    }
}

-(void) categoryDataParing
{
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }else
    {
        
            NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
            NSString *urlString = [NSString stringWithFormat:@"%@getcategory",restSiteURL];
            NSURL *url = [NSURL URLWithString:urlString];
            NSString *userUpdate =[NSString stringWithFormat:@"%@&lang_type=%@",restAuth,[delegate gettingLanguageCode]];
            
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
                        [delegate.getcategoryDict removeAllObjects];
                        [delegate.getcategoryDict addEntriesFromDictionary:[responseDictionary objectForKey:@"result"]];
                        dispatch_async(dispatch_get_main_queue(), ^{
                            [advanceSearchPageTabel reloadData];
                        });
                        NSMutableArray * countryListArray = [[NSMutableArray alloc]initWithCapacity:0];
                        [countryListArray addObjectsFromArray:[delegate.getcategoryDict objectForKey:@"country"]];
                        for (int i=0;i<[[delegate.getcategoryDict objectForKey:@"country"]count]; i++)
                        {
                            if ([[[[countryListArray objectAtIndex:i]objectForKey:@"country_name"]uppercaseString]isEqualToString:@"OTHERS"])
                            {
                                [countryListArray removeObjectAtIndex:i];
                                [delegate.getcategoryDict setObject:countryListArray forKey:@"country"];
                                break;
                            }
                        }
                    }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                        [HSUtility adminDisable];
                    }
                }
            }];
            [dataTask resume];
    }
}



- (void)logControlEvent:(TTRangeSlider *)sender
{
       
    
    
        minimumPrice = sender.selectedMinimum;
        maximumPrice = sender.selectedMaximum;
    
    
    if([[NSString stringWithFormat:@"%@",maxPriceTextField.text] isEqualToString:@""]&&(([[NSString stringWithFormat:@"%lld",maximumPrice] isEqualToString:@"999999999999"]) || ([[NSString stringWithFormat:@"%lld",maximumPrice] isEqualToString:@"999999995904"]))){
        
    }
    if([[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:20]] isEqualToString:[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:22]]]){
                  [delegate.HomeSearchtempArray replaceObjectAtIndex:24 withObject:@"yes"];

              }
    
    if([[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:19]] isEqualToString:[NSString stringWithFormat:@"%@",[delegate.HomeSearchtempArray objectAtIndex:21]]]){
                      [delegate.HomeSearchtempArray replaceObjectAtIndex:23 withObject:@"yes"];

                  }
    
//    [minPrice setText:[NSString stringWithFormat:@"%.0f",sender.selectedMinimum]];
//
//    [maxPrice setText:[NSString stringWithFormat:@"%.0f",sender.selectedMaximum]];
    
    [minPriceTextField setText:[NSString stringWithFormat:@"%.0f",sender.selectedMinimum]];
    [maxPriceTextField setText:[NSString stringWithFormat:@"%.0f",sender.selectedMaximum]];
    
    NSString *immutableminString = [[NSString stringWithFormat:@"%@",maxPriceTextField.text] stringByReplacingOccurrencesOfString:@"," withString:@""];
        [delegate.HomeSearchtempArray replaceObjectAtIndex:20 withObject:immutableminString];
    
    if (([maxPriceTextField.text isEqualToString:@"999999999999"]) || ([maxPriceTextField.text isEqualToString:@"999999995904"])) {

        
        [maxPriceTextField setText:@"999999999999"];
    }
    
    NSString *immutableminStrings = [[NSString stringWithFormat:@"%@",minPriceTextField.text] stringByReplacingOccurrencesOfString:@"," withString:@""];
        [delegate.HomeSearchtempArray replaceObjectAtIndex:19 withObject:immutableminStrings];

    
//    //Add
    NSNumberFormatter *formatter = [[NSNumberFormatter alloc] init];
    [formatter setNumberStyle:NSNumberFormatterDecimalStyle];
    [formatter setMaximumFractionDigits:10];
    // Combine the new text with the old; then remove any
    // commas from the textField before formatting
    NSString *combinedText = minPriceTextField.text;
    NSLog(@"combine =>%@",combinedText);
    //remove commas
    NSString *numberWithoutCommas = [combinedText stringByReplacingOccurrencesOfString:@"," withString:@""];
    NSLog(@"withoutcommas=>%@",numberWithoutCommas);

    NSNumber *number = [formatter numberFromString:numberWithoutCommas];
    NSLog(@"number=> %@", number);

    NSString *formattedString = [formatter stringFromNumber:number];
    NSLog(@"formattedstr=>%@", formattedString);

        formattedString = [formattedString stringByAppendingString:@"."];


    NSMutableString *maxformatted = [NSMutableString stringWithString:numberWithoutCommas];
    NSUInteger charactermaxCount = [numberWithoutCommas length];
    NSLog(@"Count=> %lu",(unsigned long)charactermaxCount);


    if(charactermaxCount==4){
        [maxformatted insertString:@"," atIndex:1];
        NSLog(@"4 digit = %@",maxformatted);
    }else if (charactermaxCount ==5){
        [maxformatted insertString:@"," atIndex:2];
        NSLog(@"5 digit = %@",maxformatted);
    }else if (charactermaxCount ==6){
        [maxformatted insertString:@"," atIndex:1];
        [maxformatted insertString:@"," atIndex:4];
        NSLog(@"6 digit = %@",maxformatted);
    }else if (charactermaxCount ==7){
        [maxformatted insertString:@"," atIndex:2];
        [maxformatted insertString:@"," atIndex:5];
        NSLog(@"7 digit = %@",maxformatted);

    }else if (charactermaxCount ==8){
        [maxformatted insertString:@"," atIndex:1];
        [maxformatted insertString:@"," atIndex:4];
        [maxformatted insertString:@"," atIndex:7];
        NSLog(@"8 digit = %@",maxformatted);

    }else if (charactermaxCount ==9){
        [maxformatted insertString:@"," atIndex:2];
        [maxformatted insertString:@"," atIndex:5];
        [maxformatted insertString:@"," atIndex:8];
        NSLog(@"9 digit = %@",maxformatted);
    }
       if (charactermaxCount ==10){

            [maxformatted insertString:@"," atIndex:3];
           [maxformatted insertString:@"," atIndex:6];
            [maxformatted insertString:@"," atIndex:9];
            NSLog(@"10 digit = %@",maxformatted);

        }else if (charactermaxCount ==11){
            [maxformatted insertString:@"," atIndex:4];
            [maxformatted insertString:@"," atIndex:7];
            [maxformatted insertString:@"," atIndex:10];
            NSLog(@"11 digit = %@",maxformatted);

        }else if (charactermaxCount ==12){
            [maxformatted insertString:@"," atIndex:5];
            [maxformatted insertString:@"," atIndex:8];
            [maxformatted insertString:@"," atIndex:11];
            NSLog(@"12 digit = %@",maxformatted);
        }


    minPriceTextField.text = maxformatted;

//    //Add
    NSNumberFormatter *formatters = [[NSNumberFormatter alloc] init];
    [formatters setNumberStyle:NSNumberFormatterDecimalStyle];
    [formatters setMaximumFractionDigits:10];
    // Combine the new text with the old; then remove any
    // commas from the textField before formatting
    NSString *combinedTexts = maxPriceTextField.text;
    NSLog(@"combine =>%@",combinedTexts);
    //remove commas
    NSString *numberWithoutCommass = [combinedTexts stringByReplacingOccurrencesOfString:@"," withString:@""];
    NSLog(@"withoutcommass=>%@",numberWithoutCommass);

    NSNumber *numbers = [formatters numberFromString:numberWithoutCommass];
    NSLog(@"number=> %@", numbers);

    NSString *formattedStrings = [formatters stringFromNumber:numbers];
    NSLog(@"formattedstr=>%@", formattedStrings);

        formattedStrings = [formattedStrings stringByAppendingString:@"."];


    NSMutableString *maxformatteds = [NSMutableString stringWithString:numberWithoutCommass];
    NSUInteger charactermaxCounts = [numberWithoutCommass length];
    NSLog(@"Count=> %lu",(unsigned long)charactermaxCounts);


    if(charactermaxCounts==4){
        [maxformatteds insertString:@"," atIndex:1];
        NSLog(@"4 digit = %@",maxformatteds);
    }else if (charactermaxCounts ==5){
        [maxformatteds insertString:@"," atIndex:2];
        NSLog(@"5 digit = %@",maxformatteds);
    }else if (charactermaxCounts ==6){
        [maxformatteds insertString:@"," atIndex:1];
        [maxformatteds insertString:@"," atIndex:4];
        NSLog(@"6 digit = %@",maxformatteds);
    }else if (charactermaxCounts ==7){
        [maxformatteds insertString:@"," atIndex:2];
        [maxformatteds insertString:@"," atIndex:5];
        NSLog(@"7 digit = %@",maxformatteds);

    }else if (charactermaxCounts ==8){
        [maxformatteds insertString:@"," atIndex:1];
        [maxformatteds insertString:@"," atIndex:4];
        [maxformatteds insertString:@"," atIndex:7];
        NSLog(@"8 digit = %@",maxformatteds);

    }else if (charactermaxCounts ==9){
        [maxformatteds insertString:@"," atIndex:2];
        [maxformatteds insertString:@"," atIndex:5];
        [maxformatteds insertString:@"," atIndex:8];
        NSLog(@"9 digit = %@",maxformatteds);
    }
       if (charactermaxCounts ==10){

            [maxformatteds insertString:@"," atIndex:3];
           [maxformatteds insertString:@"," atIndex:6];
            [maxformatteds insertString:@"," atIndex:9];
            NSLog(@"10 digit = %@",maxformatteds);

        }else if (charactermaxCounts ==11){
            [maxformatteds insertString:@"," atIndex:4];
            [maxformatteds insertString:@"," atIndex:7];
            [maxformatteds insertString:@"," atIndex:10];
            NSLog(@"11 digit = %@",maxformatteds);

        }else if (charactermaxCounts ==12){
            [maxformatteds insertString:@"," atIndex:5];
            [maxformatteds insertString:@"," atIndex:8];
            [maxformatteds insertString:@"," atIndex:11];
            NSLog(@"12 digit = %@",maxformatteds);
        }


    maxPriceTextField.text = maxformatteds;


    
    NSString  * rangeMin = [NSString stringWithFormat:@"%.0f",sender.selectedMinimum];
    
          if(sender.selectedMinimum==0) {
     
               [minPrice setText:@"Zero"];
     
           }

   else if(rangeMin.length<3) {
         
         [minPrice setText:@""];
         
     }


    else if(rangeMin.length==3) {
        
        [minPrice setText:@"Hundred"];
        
    }
   else if(rangeMin.length==4 || rangeMin.length==5) {
        
        [minPrice setText:@"Thousand"];
        
    }
   else if(rangeMin.length==6 || rangeMin.length==7) {
       [minPrice setText:@"Lakh"];
    
   }
   else if(rangeMin.length>7) {
       [minPrice setText:@"Crore"];
   }
    NSString * rangeMax = [NSString stringWithFormat:@"%.0f",sender.selectedMaximum];

    
    if(sender.selectedMaximum==0) {

         [maxPrice setText:@"Zero"];

     }

   else if(rangeMax.length<3) {
         
         [maxPrice setText:@""];
         
     }

   else if(rangeMax.length==3) {
       
       [maxPrice setText:@"Hundred"];
       
   }
  else if(rangeMax.length==4 || rangeMax.length==5) {
       
       [maxPrice setText:@"Thousand"];
       
   }
  else if(rangeMax.length==6 || rangeMax.length==7) {
      [maxPrice setText:@"Lakh"];
   
  }
  else if(rangeMax.length>7) {
      [maxPrice setText:@"Crore"];
  }
    
    

}

- (void)rangeSliderEvent:(TTRangeSlider *)sender
{
    int index =(int)[sender tag];
    NSLog(@"index %d",index);
//    NSMutableDictionary * filterParams;
//    NSDictionary * filterDict = [[delegate.HomeSearchtempArray objectAtIndex:13] objectAtIndex:index];
//
//    filterParams = [[NSMutableDictionary alloc] initWithDictionary:filterDict];
//    NSString * minimumRange = [NSString stringWithFormat:@"%.0f",sender.selectedMinimum];
//    NSString * maximumRange = [NSString stringWithFormat:@"%.0f",sender.selectedMaximum];
//
//        [filterParams removeObjectForKey:@"sel_max_value"];
//        [filterParams removeObjectForKey:@"sel_min_value"];
//        [filterParams setObject:maximumRange forKey:@"sel_max_value"];
//        [filterParams setObject:minimumRange forKey:@"sel_min_value"];
//        [[delegate.HomeSearchtempArray objectAtIndex:13] replaceObjectAtIndex:index withObject:filterParams];
//
    UILabel *minlabel = (UILabel *)[self.view viewWithTag:[sender tag]+10000];
    UILabel *maxlabel = (UILabel *)[self.view viewWithTag:[sender tag]+20000];

    NSString * minimumRange = [NSString stringWithFormat:@"%.0f",sender.selectedMinimum];
    NSString * maximumRange = [NSString stringWithFormat:@"%.0f",sender.selectedMaximum];
    [minlabel setText:minimumRange];
    [maxlabel setText:maximumRange];
    
//    [advanceSearchPageTabel reloadData];
}

- (void)didEndTouchesInRangeSlider:(TTRangeSlider *)sender{
    
    
    NSLog(@"end range slider");

    int index =(int)[sender tag];
    
    NSMutableDictionary * filterParams;
    NSDictionary * filterDict = [[delegate.HomeSearchtempArray objectAtIndex:13] objectAtIndex:index];
    
    filterParams = [[NSMutableDictionary alloc] initWithDictionary:filterDict];
    NSString * minimumRange = [NSString stringWithFormat:@"%.0f",sender.selectedMinimum];
    NSString * maximumRange = [NSString stringWithFormat:@"%.0f",sender.selectedMaximum];
    
    [filterParams removeObjectForKey:@"sel_max_value"];
    [filterParams removeObjectForKey:@"sel_min_value"];
    [filterParams setObject:maximumRange forKey:@"sel_max_value"];
    [filterParams setObject:minimumRange forKey:@"sel_min_value"];
    [[delegate.HomeSearchtempArray objectAtIndex:13] replaceObjectAtIndex:index withObject:filterParams];
    
    UILabel *minlabel = (UILabel *)[self.view viewWithTag:[sender tag]+10000];
    UILabel *maxlabel = (UILabel *)[self.view viewWithTag:[sender tag]+20000];
    
    [minlabel setText:maximumRange];
    [maxlabel setText:minimumRange];
    
    [advanceSearchPageTabel reloadData];
        
}
- (void)didStartTouchesInRangeSlider:(TTRangeSlider *)sender{
    NSLog(@"start range slider");
//    [advanceSearchPageTabel reloadData];

}

#pragma  mark - Dealloc and memory Warning

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
}
- (void)dealloc {
    [FilterView release];
    [SaveFilter release];
    [super dealloc];
}
-(NSMutableString *)formatPrice : (NSString*) priceStr {
    NSNumberFormatter *formatter = [[NSNumberFormatter alloc] init];
    [formatter setNumberStyle:NSNumberFormatterDecimalStyle];
    [formatter setMaximumFractionDigits:10];
    // Combine the new text with the old; then remove any
    // commas from the textField before formatting
    NSString *combinedText = [NSString stringWithFormat:@"%@",priceStr];
    NSLog(@"combine =>%@",combinedText);
    //remove commas
    NSString *numberWithoutCommas = [combinedText stringByReplacingOccurrencesOfString:@"," withString:@""];
    NSLog(@"withoutcommas=>%@",numberWithoutCommas);

    NSNumber *number = [formatter numberFromString:numberWithoutCommas];
    NSLog(@"number=> %@", number);

    NSString *formattedString = [formatter stringFromNumber:number];
    NSLog(@"formattedstr=>%@", formattedString);

        formattedString = [formattedString stringByAppendingString:@"."];


    NSMutableString *maxformatted = [NSMutableString stringWithString:numberWithoutCommas];
    NSUInteger charactermaxCount = [numberWithoutCommas length];
    NSLog(@"Count=> %lu",(unsigned long)charactermaxCount);


    if(charactermaxCount==4){
        [maxformatted insertString:@"," atIndex:1];
        NSLog(@"4 digit = %@",maxformatted);
    }else if (charactermaxCount ==5){
        [maxformatted insertString:@"," atIndex:2];
        NSLog(@"5 digit = %@",maxformatted);
    }else if (charactermaxCount ==6){
        [maxformatted insertString:@"," atIndex:1];
        [maxformatted insertString:@"," atIndex:4];
        NSLog(@"6 digit = %@",maxformatted);
    }else if (charactermaxCount ==7){
        [maxformatted insertString:@"," atIndex:2];
        [maxformatted insertString:@"," atIndex:5];
        NSLog(@"7 digit = %@",maxformatted);

    }else if (charactermaxCount ==8){
        [maxformatted insertString:@"," atIndex:1];
        [maxformatted insertString:@"," atIndex:4];
        [maxformatted insertString:@"," atIndex:7];
        NSLog(@"8 digit = %@",maxformatted);

    }else if (charactermaxCount ==9){
        [maxformatted insertString:@"," atIndex:2];
        [maxformatted insertString:@"," atIndex:5];
        [maxformatted insertString:@"," atIndex:8];
        NSLog(@"9 digit = %@",maxformatted);
    }
       if (charactermaxCount ==10){

            [maxformatted insertString:@"," atIndex:3];
           [maxformatted insertString:@"," atIndex:6];
            [maxformatted insertString:@"," atIndex:9];
            NSLog(@"10 digit = %@",maxformatted);

        }else if (charactermaxCount ==11){
            [maxformatted insertString:@"," atIndex:4];
            [maxformatted insertString:@"," atIndex:7];
            [maxformatted insertString:@"," atIndex:10];
            NSLog(@"11 digit = %@",maxformatted);

        }else if (charactermaxCount ==12){
            [maxformatted insertString:@"," atIndex:5];
            [maxformatted insertString:@"," atIndex:8];
            [maxformatted insertString:@"," atIndex:11];
            NSLog(@"12 digit = %@",maxformatted);
        }
    return maxformatted;

}

@end
