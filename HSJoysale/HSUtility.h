//
//  HSUtility.h
//  HSJoysale
//
//  Created by HiatsoftMac1 on 09/11/17.
//  Copyright © 2017 Hitasoft. All rights reserved.
//

#import <Foundation/Foundation.h>


@interface HSUtility : NSObject
+(CGFloat)adjustablePadding;
+(void)adminDisable;
+(void)DeletedAccount;
+ (BOOL)validateUrl:(NSString *)candidate;
+(void)processFilterArray;

@end
