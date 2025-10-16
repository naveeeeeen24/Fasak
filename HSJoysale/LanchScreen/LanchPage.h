//
//  LanchPage.h
//  HSJoysale
//
//  Created by HTS on 03/02/20.
//  Copyright © 2020 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "AppDelegate.h"
#import <AVFoundation/AVFoundation.h>


NS_ASSUME_NONNULL_BEGIN

@interface LanchPage : UIViewController
{
    AppDelegate * delegate;
}

@property (retain, nonatomic) IBOutlet UIImageView *imageview;
@property (retain, nonatomic) IBOutlet UIImageView *animatedimageview;

//@property (nonatomic) AVPlayer *avPlayer;



@end

NS_ASSUME_NONNULL_END
