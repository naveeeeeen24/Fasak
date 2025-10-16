//
//  YoutubePlayPage.h
//  HSJoysale
//
//  Created by HTS-Product on 23/07/19.
//  Copyright © 2019 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>
//#import <youtube_ios_player_helper/YTPlayerView.h>
#import <YoutubePlayer_in_WKWebView/WKYTPlayerView.h>

NS_ASSUME_NONNULL_BEGIN

@interface YoutubePlayPage : UIViewController
{
    AppDelegate * delegate;
}
@property (nonatomic, assign) NSString * itemName;
@property (nonatomic, assign) NSString * video_link;
@property (retain, nonatomic) IBOutlet WKYTPlayerView *playerView;


@end

NS_ASSUME_NONNULL_END
