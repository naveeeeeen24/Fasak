//
//  configh.h
//  HSJoysale
//
//  Created by BTMani on 21/12/15.
//  Copyright © 2015 Hitasoft. All rights reserved.
//

#ifndef config_h
#define config_h

//app name
#define AppName @"Fasak"

//google api key for places
//#define GOOGLE_API_KEY @"YOUR_GOOGLE_API_KEY"
//#define BASE_URL @"YOUR_SITE_API_URL"
//#define chatURL @"YOUR_SITE_SOCKET_URL"
//API Service
#define apiusername @"joySale"
#define apipassword @"0RWK9XM8"

#define GOOGLE_API_KEY @"AIzaSyC8dhJFT2AiqlHnFpZZM19QQbIQjkHO8e0"
//"AIzaSyDQf4yDzuW_lcz1XnEumh7u9jrPJAXi6UQ"//AIzaSyCfPowQsELU5D-VFJi6XX4aYSE2H2SFyH4

//#define BASE_URL @"http://services.hitasoft.in/dev/fasak/"
//http://services.hitasoft.in/dev/fasak_phase3/

//#define BASE_URL @"http://139.59.61.58/dev/fasak_phase3/"
//http://services.hitasoft.in/dev/fasak_phase2/
//#define chatURL @"https://fasak.com:8081"
//#define chatURL @"http://services.hitasoft.in:8081"

//#define BASE_URL @"https://appservices.hitasoft.in/project724/"
//#define chatURL @"https://appservices.hitasoft.in:8431"
#define BASE_URL @"https://www.fasak.com/"
#define chatURL @"https://www.fasak.com:2053/"
//#define BASE_URL @"https://fasak.com/"
//#define chatURL @"https://fasak.com.in:8724"
#define kMerchantKey @"mdyCKV"
#define kMerchantID @"4914106"
#define kMerchantSalt @"Je7q3652"
#define bundleid @"fasak.com"
//API SERVICE
//#define siteurl [NSString stringWithFormat:@"%@api/",BASE_URL]
#define mediaurl [NSString stringWithFormat:@"%@media/user/",BASE_URL]
#define uploadImageURL [NSString stringWithFormat:@"%@api/uploadimage",BASE_URL]
#define appimageURL [NSString stringWithFormat:@"%@media/item",BASE_URL]
#define userURL [NSString stringWithFormat:@"%@media/user",BASE_URL]
#define webroot [NSString stringWithFormat:@"%@tos.html",BASE_URL]
#define resizemediaurl  [NSString stringWithFormat:@"%@user/resized/40/",BASE_URL]
#define profileURL  [NSString stringWithFormat:@"%@profile/",BASE_URL]
#define generalSite [NSString stringWithFormat:@"%@",BASE_URL]
#define InviteURL [NSString stringWithFormat:@"%@",BASE_URL]
#define restSiteURL [NSString stringWithFormat:@"%@api/",BASE_URL]
#define restAuth @"api_username=joySale&api_password=0RWK9XM8"
#define mapURL @"https://maps.google.com/maps/api/staticmap?center="
//PUSH NOTIFICATION
#define devicemodeValue @"1" // 0 development , 1 live

#endif /* configh_h */


