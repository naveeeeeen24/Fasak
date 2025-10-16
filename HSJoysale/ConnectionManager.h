//
//  ConnectionManager.h
//  HSJoysale
//
//  Created by MacBook on 19/07/24.
//  Copyright © 2024 Hitasoft. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <SystemConfiguration/SystemConfiguration.h>
#import <UIKit/UIKit.h>

@interface ConnectionManager : NSObject

@property (nonatomic, strong) UIAlertController *alertController;

+ (instancetype)sharedManager;
- (void)startMonitoring;
- (void)stopMonitoring;

@end

