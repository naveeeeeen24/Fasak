//
//  LanchPage.m
//  HSJoysale
//
//  Created by HTS on 03/02/20.
//  Copyright © 2020 Hitasoft. All rights reserved.
//

#import "LanchPage.h"
#import "AppDelegate.h"
#import "UIImage+animatedGIF.h"
#import <AVFoundation/AVFoundation.h>

@interface LanchPage ()

@end

@implementation LanchPage
@synthesize imageview;
@synthesize animatedimageview;

- (void)viewDidLoad
{
    
    [super viewDidLoad];
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    [self.view setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight)];
    
    if ([delegate.versionhigher isEqualToString:@"ios_12"]){
        [self splashScreenDisplay];
    }else{
        [self splashDisplay];
    }
}

-(void)splashDisplay{
    
    [self.view setBackgroundColor:AppThemeColor];
    [self.imageview setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight)];

    NSURL *url = [[NSBundle mainBundle] URLForResource:@"Splash2" withExtension:@"gif"];
    UIImage *image = [UIImage animatedImageWithAnimatedGIFData:[NSData dataWithContentsOfURL:url]];
    self.imageview.animationImages = image.images;
    self.imageview.animationDuration = 2.0;
    self.imageview.animationRepeatCount = 1;
    self.imageview.image = image.images.lastObject;
    [self.imageview startAnimating];
    [self.view addSubview:imageview];
    [self.view bringSubviewToFront:imageview];
    double delayInSeconds = 3.0; //seconds to wait
    dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayInSeconds * NSEC_PER_SEC));
    dispatch_after(popTime, dispatch_get_main_queue(), ^(void){
        [delegate goToHomePage];
    });

}

-(void)splashScreenDisplay{
    
//    [self.view setBackgroundColor:UIColor.orangeColor];
//    NSURL *basEURL = [[NSBundle mainBundle] URLForResource:@"splash" withExtension:@"mp4"];
//    self.avPlayer = [AVPlayer playerWithURL:basEURL];
//    self.avPlayer.actionAtItemEnd = AVPlayerActionAtItemEndNone;
//
//
//    AVPlayerLayer *videoLayer = [AVPlayerLayer playerLayerWithPlayer:self.avPlayer];
//    videoLayer.frame = self.view.bounds;
//    videoLayer.videoGravity = AVLayerVideoGravityResizeAspectFill;
//    [self.view.layer addSublayer:videoLayer];
//
//    [self.avPlayer play];
//
//    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(itemDidFinishPlaying:) name:AVPlayerItemDidPlayToEndTimeNotification object:[self.avPlayer currentItem]];

    [self.view setBackgroundColor:[UIColor colorWithRed:250.0/255.0 green:250.0/255.0 blue:0.0/255.0 alpha:1.0]];

    

    animatedimageview = [[UIImageView alloc] init];
    [animatedimageview setFrame:CGRectMake(20, (delegate.windowHeight/2)-170, delegate.windowWidth-40, 340)];

    animatedimageview.animationImages = [NSArray arrayWithObjects:
                                               [UIImage imageNamed:@"splash-1.gif"],
                                               [UIImage imageNamed:@"splash-2.gif"],
                                               [UIImage imageNamed:@"splash-3.gif"],
                                               [UIImage imageNamed:@"splash-4.gif"],
                                               [UIImage imageNamed:@"splash-5.gif"],
                                               [UIImage imageNamed:@"splash-6.gif"],
                                               [UIImage imageNamed:@"splash-7.gif"],
                                               [UIImage imageNamed:@"splash-8.gif"],
                                               [UIImage imageNamed:@"splash-9.gif"],
                                               [UIImage imageNamed:@"splash-10.gif"],
                                               [UIImage imageNamed:@"splash-11.gif"],
                                               [UIImage imageNamed:@"splash-12.gif"],
                                               [UIImage imageNamed:@"splash-13.gif"],
                                               [UIImage imageNamed:@"splash-14.gif"],
                                               [UIImage imageNamed:@"splash-15.gif"],
                                               [UIImage imageNamed:@"splash-16.gif"],
                                               [UIImage imageNamed:@"splash-17.gif"],
                                               [UIImage imageNamed:@"splash-18.gif"],
                                               [UIImage imageNamed:@"splash-19.gif"],
                                               [UIImage imageNamed:@"splash-20.gif"],
                                               [UIImage imageNamed:@"splash-21.gif"],
                                               [UIImage imageNamed:@"splash-22.gif"],
                                               [UIImage imageNamed:@"splash-23.gif"],
                                               [UIImage imageNamed:@"splash-24.gif"],
                                               [UIImage imageNamed:@"splash-25.gif"],
                                               [UIImage imageNamed:@"splash-26.gif"],
                                               [UIImage imageNamed:@"splash-27.gif"],
                                               [UIImage imageNamed:@"splash-28.gif"],
                                               [UIImage imageNamed:@"splash-29.gif"],
                                               [UIImage imageNamed:@"splash-30.gif"],
                                               [UIImage imageNamed:@"splash-31.gif"],
                                               [UIImage imageNamed:@"splash-32.gif"],
                                               [UIImage imageNamed:@"splash-33.gif"],
                                               [UIImage imageNamed:@"splash-34.gif"],
                                               [UIImage imageNamed:@"splash-35.gif"],
                                               [UIImage imageNamed:@"splash-36.gif"],
                                               [UIImage imageNamed:@"splash-37.gif"],
                                               [UIImage imageNamed:@"splash-38.gif"],
                                               [UIImage imageNamed:@"splash-39.gif"],
                                               [UIImage imageNamed:@"splash-40.gif"],
                                               [UIImage imageNamed:@"splash-41.gif"],
                                               [UIImage imageNamed:@"splash-42.gif"],
                                               [UIImage imageNamed:@"splash-43.gif"],
                                               [UIImage imageNamed:@"splash-44.gif"],
                                               [UIImage imageNamed:@"splash-45.gif"],
                                               [UIImage imageNamed:@"splash-46.gif"],
                                               [UIImage imageNamed:@"splash-47.gif"],
                                               [UIImage imageNamed:@"splash-48.gif"],
                                               [UIImage imageNamed:@"splash-49.gif"],
                                               [UIImage imageNamed:@"splash-50.gif"],
                                               [UIImage imageNamed:@"splash-51.gif"],
                                               [UIImage imageNamed:@"splash-52.gif"],
                                               [UIImage imageNamed:@"splash-53.gif"],
                                               [UIImage imageNamed:@"splash-54.gif"],
                                               [UIImage imageNamed:@"splash-55.gif"],
                                               [UIImage imageNamed:@"splash-56.gif"],
                                               [UIImage imageNamed:@"splash-57.gif"],
                                               [UIImage imageNamed:@"splash-58.gif"],
                                               [UIImage imageNamed:@"splash-59.gif"],
                                               [UIImage imageNamed:@"splash-60.gif"],
                                               [UIImage imageNamed:@"splash-61.gif"],
                                               [UIImage imageNamed:@"splash-62.gif"],
                                               [UIImage imageNamed:@"splash-63.gif"],
                                               [UIImage imageNamed:@"splash-64.gif"],
                                               [UIImage imageNamed:@"splash-65.gif"],
                                               [UIImage imageNamed:@"splash-66.gif"],
                                               [UIImage imageNamed:@"splash-67.gif"],
                                               [UIImage imageNamed:@"splash-68.gif"],
                                               [UIImage imageNamed:@"splash-69.gif"],
                                               [UIImage imageNamed:@"splash-70.gif"],
                                               [UIImage imageNamed:@"splash-71.gif"],
                                               [UIImage imageNamed:@"splash-72.gif"],

                                                nil];
    animatedimageview.animationDuration = 2.0f;
    animatedimageview.animationRepeatCount = 1;
    [animatedimageview startAnimating];
    [animatedimageview setContentMode:UIViewContentModeScaleAspectFit];
    [self.view addSubview:animatedimageview];
    [self.view bringSubviewToFront:animatedimageview];
    
    double delayInSeconds = 0; //seconds to wait
    dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayInSeconds * NSEC_PER_SEC));
    dispatch_after(popTime, dispatch_get_main_queue(), ^(void){
        [delegate goToHomePage];
    });

}

- (void)dealloc {
    [imageview release];
    [animatedimageview release];
    [super dealloc];
}
@end
