//
//  ConnectionManager.m
//  HSJoysale
//
//  Created by MacBook on 19/07/24.
//  Copyright © 2024 Hitasoft. All rights reserved.
//

#import "ConnectionManager.h"
#import "Reachability.h"

@implementation ConnectionManager

+ (instancetype)sharedManager {
    static ConnectionManager *sharedManager = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedManager = [[self alloc] init];
    });
    return sharedManager;
}

- (void)startMonitoring {
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(networkStatusChanged:) name:kReachabilityChangedNotification object:nil];
    
    Reachability *reachability = [Reachability reachabilityForInternetConnection];
    [reachability startNotifier];
    
    [self updateInterfaceWithReachability:reachability];
}

- (void)stopMonitoring {
    [[NSNotificationCenter defaultCenter] removeObserver:self name:kReachabilityChangedNotification object:nil];
}

- (void)networkStatusChanged:(NSNotification *)notification {
    Reachability *reachability = (Reachability *)notification.object;
    [self updateInterfaceWithReachability:reachability];
}

- (void)updateInterfaceWithReachability:(Reachability *)reachability {
    NetworkStatus netStatus = [reachability currentReachabilityStatus];
    
    switch (netStatus) {
        case NotReachable: {
            [self showAlert];
            break;
        }
        case ReachableViaWiFi:{
            [self dismissAlert];
            break;
        }
        case ReachableViaWWAN: {
            [self dismissAlert];
            break;
        }
    }
}

- (void)showAlert {
    if (!self.alertController) {
        self.alertController = [UIAlertController alertControllerWithTitle:@"No Internet Connection"
                                                                    message:@"Please check your internet connection."
                                                             preferredStyle:UIAlertControllerStyleAlert];
        
        UIViewController *topController = [UIApplication sharedApplication].windows.firstObject.rootViewController;
        while (topController.presentedViewController) {
            topController = topController.presentedViewController;
        }
        
        [topController presentViewController:self.alertController animated:YES completion:nil];
    }
}

- (void)dismissAlert {
    if (self.alertController) {
        [self.alertController dismissViewControllerAnimated:YES completion:nil];
        self.alertController = nil;
    }
}

@end
