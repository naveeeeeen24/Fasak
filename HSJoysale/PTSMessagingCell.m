/*
 PTSMessagingCell.m
 
 Copyright (C) 2012 pontius software GmbH
 
 This program is free software: you can redistribute and/or modify
 it under the terms of the Createive Commons (CC BY-SA 3.0) license
 */

#import "PTSMessagingCell.h"
#import "AppDelegate.h"
#import "SDWebImage/UIImageView+WebCache.h"
@implementation PTSMessagingCell

// space between text and image horizontal
static CGFloat textMarginHorizontal = 10.0f;
// space between text and image Veritical
static CGFloat textMarginVertical = 7.5f;
// Message Text Size
static CGFloat messageTextSize = 17.0;


@synthesize sent,type, messageLabel, messageView, timeLabel, avatarImageView, balloonView,backgroundImage,showimage,showTime,priceLabel,titleLabel,firstview,secondview,messagetimeLabel,ChatImageView,imageLoader,loadBG,offerStatus,acceptBtn,declineBtn,buttonView,declineView,declineImage,decline_proImage,declineTimeLbl,declinePriceLbl,declineTitleLbl,acceptView,acceptImage,acceptTimeLbl,acceptPriceLbl,acceptTitleLbl,accept_proImage,offerBuyNowBtn,offer_type,buyNow_Status,item_status,deletProLbl,deleteProImage,securityAlertView,alertImage,headingLbl,alertmessageLbl,security_alert,popimageview;


#pragma mark -
#pragma mark Static methods

+(CGFloat)textMarginHorizontal {
    return textMarginHorizontal;
}

+(CGFloat)textMarginVertical {
    return textMarginVertical;
}

+(CGFloat)maxTextWidth {
    //Maximum width of message label
    AppDelegate * delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    return delegate.windowWidth-100;
}

+(CGFloat)maxTitleTextWidth {
    //Maximum width of message label
    AppDelegate * delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    return delegate.windowWidth-20;
}

+(CGFloat)maxTypeMsgTextWidth {
    //Maximum width of message label
    AppDelegate * delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    return delegate.windowWidth-120;
}

//message label text width and height returned
+(CGSize)messageSize:(NSString*)message {
    
    AppDelegate * delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    return [delegate.sizeMakeClass lableSuggetionSize:message font:[UIFont fontWithName:appFontRegular size:messageTextSize] lableWidth:[PTSMessagingCell maxTextWidth] lableHeight:CGFLOAT_MAX];
}

+(CGSize)tilteSize:(NSString*)message {
    
    AppDelegate * delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    return [delegate.sizeMakeClass lableSuggetionSize:message font:[UIFont fontWithName:appFontRegular size:messageTextSize] lableWidth:[PTSMessagingCell maxTypeMsgTextWidth ] lableHeight:CGFLOAT_MAX];
    
}

+(CGSize)typeMsgSize:(NSString*)message {
    
    AppDelegate * delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    return [delegate.sizeMakeClass lableSuggetionSize:message font:[UIFont fontWithName:appFontRegular size:messageTextSize] lableWidth:[PTSMessagingCell maxTypeMsgTextWidth] lableHeight:CGFLOAT_MAX];
}

+(UIImage*)balloonImage:(BOOL)sent isSelected:(BOOL)selected {
    if (sent == YES && selected == YES) {
        return [UIImage imageNamed:@"balloon_right"];
        
        //        return [[UIImage imageNamed:@"balloon_right"] stretchableImageWithLeftCapWidth:24 topCapHeight:15];
    } else if (sent == YES && selected == NO) {
        return [UIImage imageNamed:@"balloon_right"];
        
        //        return [[UIImage imageNamed:@"balloon_right"] stretchableImageWithLeftCapWidth:24 topCapHeight:15];
    } else if (sent == NO && selected == YES) {
        return [UIImage imageNamed:@"balloon_left"];
        
        //        return [[UIImage imageNamed:@"balloon_left"] stretchableImageWithLeftCapWidth:24 topCapHeight:15];
    } else {
        return [UIImage imageNamed:@"balloon_left"];
        
        //        return [[UIImage imageNamed:@"balloon_left"] stretchableImageWithLeftCapWidth:24 topCapHeight:15];
    }
}

#pragma mark -
#pragma mark Object-Lifecycle/Memory management

-(id)initMessagingCellWithReuseIdentifier:(NSString*)reuseIdentifier {
    if (self = [super initWithStyle:UITableViewCellStyleDefault reuseIdentifier:reuseIdentifier]) {
        /*Selection-Style of the TableViewCell will be 'None' as it implements its own selection-style.*/
        [[self.contentView subviews]makeObjectsPerformSelector:@selector(removeFromSuperview)];
        
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        tempSecurityKey = [[NSMutableArray alloc] init];
        tempSecurityValue = [[NSMutableArray alloc] init];
        
        /*Now the basic view-lements are initialized...*/
        
        messageView = [[UIView alloc] initWithFrame:CGRectZero];
        messageView.autoresizingMask = UIViewAutoresizingFlexibleHeight;
        firstview = [[UIView alloc] initWithFrame:CGRectZero];
        secondview = [[UIView alloc] initWithFrame:CGRectZero];
        
        balloonView = [[UIImageView alloc] initWithFrame:CGRectZero];
        backgroundImage = [[UIImageView alloc] initWithFrame:CGRectZero];
        
        deleteProImage = [[UIImageView alloc]init];
        deletProLbl = [[UILabel alloc]init];
        
        AppDelegate * delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
        
        buttonView = [[UIView alloc]initWithFrame:CGRectZero];
        [buttonView setBackgroundColor:BackGroundColor];
        
        acceptBtn  = [[UIButton alloc]initWithFrame:CGRectZero];
        acceptBtn.titleLabel.font = [UIFont systemFontOfSize:messageTextSize];
        [acceptBtn setTitle:[delegate.languageDict objectForKey:@"accept"] forState:UIControlStateNormal];
        [acceptBtn setBackgroundColor:whitecolor];
        [acceptBtn setTitleColor:msgsendbtnColor forState:UIControlStateNormal];
        
        
        
        
        declineBtn  = [[UIButton alloc]initWithFrame:CGRectZero];
        declineBtn.titleLabel.font = [UIFont systemFontOfSize:messageTextSize];
        [declineBtn setTitle:[delegate.languageDict objectForKey:@"decline"] forState:UIControlStateNormal];
        [declineBtn setBackgroundColor:whitecolor];
        [declineBtn setTitleColor:LightTextColor forState:UIControlStateNormal];
        [self.buttonView addSubview:acceptBtn];
        [self.buttonView addSubview:declineBtn];
        
        
        
        
        
        messageLabel = [[UILabel alloc] initWithFrame:CGRectZero];
        titleLabel = [[UILabel alloc] initWithFrame:CGRectZero];
        priceLabel = [[UILabel alloc] initWithFrame:CGRectZero];
        timeLabel = [[UILabel alloc] initWithFrame:CGRectZero];
        loadBG = [[UIView alloc] initWithFrame:CGRectZero];
        [loadBG setBackgroundColor:LightBlackBGcolor];
        
        avatarImageView = [[UIImageView alloc] initWithImage:nil];
        avatarImageView.contentMode = UIViewContentModeScaleAspectFill;
        messagetimeLabel = [[UILabel alloc]initWithFrame:CGRectZero];
        imageLoader = [[BLMultiColorLoader alloc]initWithFrame:CGRectZero];
        imageLoader.lineWidth = 2.0;
        imageLoader.colorArray = [NSArray arrayWithObjects:whitecolor, nil];
        
        
        declineView = [[UIView alloc]initWithFrame:CGRectZero];
        declineImage = [[UIImageView alloc]initWithFrame:CGRectZero];
        declineTitleLbl = [[UILabel alloc]initWithFrame:CGRectZero];
        declinePriceLbl = [[UILabel alloc]initWithFrame:CGRectZero];
        decline_proImage = [[UIImageView alloc]initWithFrame:CGRectZero];
        decline_proImage.contentMode = UIViewContentModeScaleAspectFill;
        declineTimeLbl = [[UILabel alloc]initWithFrame:CGRectZero];
        
        
        acceptView = [[UIView alloc]initWithFrame:CGRectZero];
        acceptImage = [[UIImageView alloc]initWithFrame:CGRectZero];
        acceptTitleLbl = [[UILabel alloc]initWithFrame:CGRectZero];
        acceptPriceLbl = [[UILabel alloc]initWithFrame:CGRectZero];
        accept_proImage = [[UIImageView alloc]initWithFrame:CGRectZero];
        accept_proImage.contentMode = UIViewContentModeScaleAspectFill;
        
        acceptTimeLbl = [[UILabel alloc]initWithFrame:CGRectZero];
        offerBuyNowBtn = [[UIButton alloc]initWithFrame:CGRectZero];
        
        //Add security alert
        
        
        securityAlertView = [[UIView alloc]initWithFrame:CGRectZero];
        alertImage = [[UIImageView alloc]initWithFrame:CGRectZero];
        headingLbl = [[UILabel alloc]initWithFrame:CGRectZero];
        alertmessageLbl = [[UILabel alloc]initWithFrame:CGRectZero];
        popimageview = [[UIImageView alloc]initWithFrame:CGRectZero];
        
        
        offerBuyNowBtn.titleLabel.font = [UIFont systemFontOfSize:14];
        [offerBuyNowBtn setTitle:[delegate.languageDict objectForKey:@"buynow"] forState:UIControlStateNormal];
        [offerBuyNowBtn setBackgroundColor:chattextcolor];
        [offerBuyNowBtn setTitleColor:whitecolor forState:UIControlStateNormal];
        [offerBuyNowBtn.layer setCornerRadius:3.0];
        
        
        ChatImageView = [[UIImageView alloc] initWithImage:nil];
        ChatImageView.contentMode = UIViewContentModeScaleAspectFill;
        
        
        
        /*Message-Label*/
        self.messageLabel.backgroundColor = clearcolor;
        self.messageLabel.font = [UIFont systemFontOfSize:messageTextSize];
        self.messageLabel.lineBreakMode = NSLineBreakByWordWrapping;
        self.messageLabel.numberOfLines = 0;
        [self.messageLabel setTextColor:filterHeadercolor];
        
        self.callButton = [UIButton buttonWithType:UIButtonTypeCustom];
        
        //messagetimeLabel
        self.messagetimeLabel.backgroundColor = clearcolor;
        self.messagetimeLabel.font = [UIFont systemFontOfSize:13];
        self.messagetimeLabel.lineBreakMode = NSLineBreakByWordWrapping;
        self.messagetimeLabel.numberOfLines = 0;
        [self.messagetimeLabel setTextColor:CommentDaysTextColor];
        
        /*titleLabel-Label*/
        self.titleLabel.backgroundColor = clearcolor;
        self.titleLabel.font = [UIFont systemFontOfSize:messageTextSize];
        self.titleLabel.lineBreakMode = NSLineBreakByWordWrapping;
        self.titleLabel.numberOfLines = 0;
        [self.titleLabel setTextColor:filterHeadercolor];
        
        self.deletProLbl.backgroundColor = clearcolor;
        self.deletProLbl.font = [UIFont systemFontOfSize:messageTextSize];
        self.deletProLbl.lineBreakMode = NSLineBreakByWordWrapping;
        self.deletProLbl.numberOfLines = 0;
        [self.deletProLbl setTextColor:whitecolor];
        
        
        
        
        /*PriceLable */
        
        self.priceLabel.backgroundColor = AppThemeColor;
        self.priceLabel.font = [UIFont systemFontOfSize:13];
        [self.priceLabel setTextColor:BlackTextColor];
        [self.priceLabel setTextAlignment:NSTextAlignmentCenter];
        self.priceLabel.layer.cornerRadius=3;
        self.priceLabel.layer.masksToBounds=YES;
        
        self.acceptTitleLbl.font = [UIFont systemFontOfSize:14];
        [self.acceptTitleLbl setTextColor:msgsendbtnColor];
        self.acceptPriceLbl.font = [UIFont boldSystemFontOfSize:12.0f];
        [self.acceptPriceLbl setTextColor:filterHeadercolor];
        self.acceptTimeLbl.font = [UIFont systemFontOfSize:12.0f];
        [self.acceptTimeLbl setTextColor:CommentDaysTextColor];
        
        self.declineTitleLbl.font = [UIFont systemFontOfSize:14];
        [self.declineTitleLbl setTextColor:msgsendbtnColor];
        self.declinePriceLbl.font = [UIFont boldSystemFontOfSize:12.0f];
        [self.declinePriceLbl setTextColor:filterHeadercolor];
        self.declineTimeLbl.font = [UIFont systemFontOfSize:12.0f];
        [self.declineTimeLbl setTextColor:CommentDaysTextColor];
        
        /*Time-Label*/
        self.timeLabel.font = [UIFont boldSystemFontOfSize:12.0f];
        self.timeLabel.textColor = CommentDaysTextColor;
        self.timeLabel.backgroundColor = [UIColor clearColor];
        
        /*...and adds them to the view.*/
        [self.messageView addSubview: self.backgroundImage];
        
        [self.messageView addSubview: self.balloonView];
        
        [self.messageView addSubview: self.messageLabel];

        [self.messageView addSubview: self.priceLabel];
        
        
        
        [self.contentView addSubview: self.messageView];

        if(![self.type isEqualToString:@"message"]){
            [self.contentView addSubview: self.avatarImageView];
            [self.contentView addSubview: self.titleLabel];
            NSLog(@"self.type:%@",self.type);
            //..            if(![self.type isEqualToString:@"about"]){
            //                [self.contentView addSubview: self.priceLabel];
            //            }
        }
        [self.contentView addSubview: self.callButton];

        //
        [self.messageView setBackgroundColor:[UIColor redColor]];
        [self.contentView addSubview: self.timeLabel];
        [self.contentView addSubview: self.messagetimeLabel];
        [self.contentView addSubview: self.buttonView];
        [self.contentView addSubview: self.acceptView];
        [self.contentView addSubview:self.declineView];
        //add security alert
        [self.contentView addSubview:self.securityAlertView];
        [self.contentView addSubview:self.popimageview];
        
        
        [self.contentView setBackgroundColor:[UIColor clearColor]];
        
        //[self.contentView setBackgroundColor:[UIColor clearColor]];
        
        
        
        /*...and a gesture-recognizer, for LongPressure is added to the view.*/
        UILongPressGestureRecognizer *recognizer = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(handleLongPress:)];
        [recognizer setMinimumPressDuration:1.0f];
        [self addGestureRecognizer:recognizer];
    }
    
    return self;
}


#pragma mark -
#pragma mark Layouting

- (void)layoutSubviews
{
    /*This method layouts the TableViewCell. It calculates the frame for the different subviews, to set the layout according to size and orientation.*/
    
    /*Calculates the size of the message. */
    AppDelegate * delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    
    CGSize textSize = [PTSMessagingCell messageSize:self.messageLabel.text];
    CGSize titleSize = [PTSMessagingCell tilteSize:self.titleLabel.text];
    CGSize typMsgSize = [PTSMessagingCell typeMsgSize:self.messageLabel.text];
    
    
    
    firstview.frame = CGRectMake(12, 7, (delegate.windowWidth/2)-55, 1);
    firstview.backgroundColor= clearcolor;;
    
    secondview.frame = CGRectMake((delegate.windowWidth/2)+45, 7, (delegate.windowWidth/2)-55, 1);
    secondview.backgroundColor= clearcolor;;
    
    
    /*Calculates the size of the timestamp.*/
    //    CGSize dateSize = [self.timeLabel.text sizeWithFont:self.timeLabel.font forWidth:[PTSMessagingCell maxTextWidth] lineBreakMode:NSLineBreakByClipping];
    
    
    /*Initializes the different frames , that need to be calculated.*/
    CGRect ballonViewFrame = CGRectZero;
    CGRect titlelabelFrame = CGRectZero;
    CGRect priceLabelFrame = CGRectZero;
    CGRect messageLabelFrame = CGRectZero;
    CGRect messagetimeLabelframe = CGRectZero;
    CGRect timeLabelFrame = CGRectZero;
    CGRect avatarImageFrame = CGRectZero;
    CGRect topview = CGRectZero;
    CGRect ChatImageFrame = CGRectZero;
    CGRect loaderFrame = CGRectZero;
    CGRect buttonViewFrame = CGRectZero;
    CGRect acceptBtnFrame = CGRectZero;
    CGRect declineBtnFrame = CGRectZero;
    CGRect acceptViewFrame = CGRectZero;
    CGRect acceptImageFrame = CGRectZero;
    CGRect acceptTitleFrame = CGRectZero;
    CGRect acceptPriceFrame = CGRectZero;
    CGRect acceptProductImageFrame = CGRectZero;
    CGRect acceptTimeFrame = CGRectZero;
    CGRect buynowBtnFrame = CGRectZero;
    CGRect declineViewFrame = CGRectZero;
    CGRect declineImageFrame = CGRectZero;
    CGRect declineTitleFrame = CGRectZero;
    CGRect declinePriceFrame = CGRectZero;
    CGRect declineProductImageFrame = CGRectZero;
    CGRect declineTimeFrame = CGRectZero;
    CGRect deleteLblFrame = CGRectZero;
    CGRect deleteImageFrame = CGRectZero;
    
    //Add security Alert
    
    //securityAlertView,alertImage,headingLbl,messageLbl
    
    CGRect securityAlertViewFrame = CGRectZero;
    CGRect alertImageFrame = CGRectZero;
    CGRect headingLblFrame = CGRectZero;
    CGRect alertmessageLblFrame = CGRectZero;
    CGRect popImageFrame = CGRectZero;
    
    
    [self.messagetimeLabel setHidden:NO];
    
    
    [self.messagetimeLabel setTextColor:CommentDaysTextColor];
    self.messagetimeLabel.backgroundColor = [UIColor clearColor];
    
    float dateHeight = 15;
    [self.priceLabel setTextAlignment:NSTextAlignmentCenter];
    
    if([self.type isEqual:@"message"])
    {
        float minimumMessageWidth = 100;
        if (self.sent == YES) {
            
            avatarImageFrame = CGRectMake(0.0f, timeLabelFrame.size.height,0.0f,0.0f);
            if (self.showTime)
            {
                ballonViewFrame = CGRectMake((self.frame.size.width - (textSize.width + 2*textMarginHorizontal))-20,25, textSize.width + 2*textMarginHorizontal, textSize.height + 2*textMarginVertical);
                timeLabelFrame = CGRectMake(0,5,delegate.windowWidth, dateHeight);
                topview = CGRectMake(ballonViewFrame.origin.x+ballonViewFrame.size.width-3,25, 10, 14);
                [self.timeLabel setHidden:NO];
            }
            else
            {
                ballonViewFrame = CGRectMake((self.frame.size.width - (textSize.width + 2*textMarginHorizontal))-20,5, textSize.width + 2*textMarginHorizontal, textSize.height + 2*textMarginVertical);
                topview = CGRectMake(ballonViewFrame.origin.x+ballonViewFrame.size.width-3,5, 10, 14);
                [self.timeLabel setHidden:YES];
            }
            messageLabelFrame = CGRectMake((self.frame.size.width - (textSize.width + textMarginHorizontal))-20,  ballonViewFrame.origin.y + textMarginVertical, textSize.width, textSize.height);
            
            if (ballonViewFrame.size.width<minimumMessageWidth)
            {
                ballonViewFrame.origin.x =self.frame.size.width -minimumMessageWidth-20;
                ballonViewFrame.size.width =minimumMessageWidth;
            }
            ballonViewFrame.size.height = ballonViewFrame.size.height+20;
            messagetimeLabelframe = CGRectMake(ballonViewFrame.origin.x+ballonViewFrame.size.width-65,  ballonViewFrame.origin.y + ballonViewFrame.size.height-25, 65, 20);
            
            [self.messagetimeLabel setTextAlignment:NSTextAlignmentLeft];
            
            [self.timeLabel setTextAlignment:NSTextAlignmentCenter];
            self.backgroundImage.image = [[UIImage imageNamed:@"balloontopblue.png"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
            // [backgroundImage setImage:[[UIImage imageNamed:@"balloontopblue.png"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate] forState:UIControlStateNormal];
            [self.backgroundImage setTintColor:declineColor];
            [self.balloonView setBackgroundColor:declineColor];//chatBGBlue
            [self.messageLabel setTextColor:filterHeadercolor];
            
            
        }
        else
        {
            avatarImageFrame = CGRectMake(5.0f, timeLabelFrame.size.height,0.0f, 0.0f);
            if (self.showTime)
            {
                ballonViewFrame = CGRectMake(20,25, textSize.width + 2*textMarginHorizontal, textSize.height + 2*textMarginVertical);
                timeLabelFrame = CGRectMake(0,5,delegate.windowWidth, dateHeight);
                topview = CGRectMake(12,25, 10, 14);
                [self.timeLabel setHidden:NO];
            }
            else
            {
                ballonViewFrame = CGRectMake(20,5, textSize.width + 2*textMarginHorizontal, textSize.height + 2*textMarginVertical);
                timeLabelFrame = CGRectMake(0,ballonViewFrame.origin.y+ballonViewFrame.size.height+4,delegate.windowWidth, dateHeight);
                topview = CGRectMake(12,5, 10, 14);
                [self.timeLabel setHidden:YES];
            }
            
            messageLabelFrame = CGRectMake(textMarginHorizontal+20.0f, ballonViewFrame.origin.y + textMarginVertical, textSize.width, textSize.height);
            //        timeLabelFrame = CGRectMake(25, (textSize.height + 2*textMarginVertical),self.cellwindowWidth, dateHeight);
            if (ballonViewFrame.size.width<minimumMessageWidth)
            {
                ballonViewFrame.size.width = minimumMessageWidth;
            }
            ballonViewFrame.size.height = ballonViewFrame.size.height+20;
            messagetimeLabelframe = CGRectMake(textMarginHorizontal+10.0f, ballonViewFrame.origin.y + ballonViewFrame.size.height-25, ballonViewFrame.size.width-5, 20);
            
            [self.messagetimeLabel setTextAlignment:NSTextAlignmentRight];
            [self.timeLabel addSubview:firstview];
            [self.timeLabel addSubview:secondview];
            
            self.backgroundImage.image = [UIImage imageNamed:@"balloontopwhite.png"];
            [self.balloonView setBackgroundColor:whitecolor];
            [self.messageLabel setTextColor:filterHeadercolor];
            [self.timeLabel setTextAlignment:NSTextAlignmentCenter];
        }
        
        //Add security alert
        
        // float Viewwidth = 300;
        
        //        (chatTableView.frame.origin.x+20, 10, chatTableView.frame.size.width-45, 130)
        
        //        if([[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"security_alert"] isEqualToString:@"false"]){
        //
        //            //            securityalertHeight = 140;
        //// security alertview frame 0000
        //
        //            [securityAlertView setHidden:YES];
        //
        //        }
        //        else{
        //            securityalertHeight = 140;
        
        
        
        
        
        
        alertImage.image = [UIImage imageNamed:@"security_alert.png"];
        popimageview.image = [UIImage imageNamed:@"triangle.png"];
        
        
        securityAlertView.clipsToBounds = true;
        securityAlertView.layer.borderWidth = 1.0f;
        securityAlertView.layer.borderColor = JoysaleColor.CGColor;
        
        
        
        
        //        [self.headingLbl setTextAlignment:NSTextAlignmentCenter];
        //        [self.messageLbl setTextAlignment:NSTextAlignmentCenter];
        
        
        [self.headingLbl setText:@"Alert Notice"];
        [alertmessageLbl setNumberOfLines:0];
        [alertmessageLbl setLineBreakMode:NSLineBreakByWordWrapping];
        [alertmessageLbl setFont:[UIFont fontWithName:appFontRegular size:14]];
        [alertmessageLbl setTextAlignment:NSTextAlignmentLeft];
//        [self.alertmessageLbl setText:@"We Strongly suggest not to make Payments or send product in Advance."];
        
        //((delegate.windowWidth-60)/2)-(self.headingLbl.intrinsicContentSize.width/2)+33
        CGSize securitySize = [delegate.sizeMakeClass lableSuggetionSize:alertmessageLbl.text font:[UIFont fontWithName:appFontRegular size:14] lableWidth:delegate.windowWidth-70 lableHeight:MAXFLOAT];
        headingLblFrame = CGRectMake(((delegate.windowWidth-60)/2)-(self.headingLbl.intrinsicContentSize.width/2)+16 ,10, self.headingLbl.intrinsicContentSize.width, 30);
        alertImageFrame = CGRectMake(headingLblFrame.origin.x-33, 10, 28, 30);

        alertmessageLblFrame = CGRectMake(40 ,50, 255, 40);
        
//        headingLblFrame = CGRectMake(((delegate.windowWidth-40+40)/2)-(headingLbl.intrinsicContentSize.width+10)/2,10,(headingLbl.intrinsicContentSize.width+10),30);
//        alertImageFrame = CGRectMake(headingLblFrame.origin.x-40,10,28,30);
        alertmessageLblFrame = CGRectMake(10,40,delegate.windowWidth-70,securitySize.height);
        
        
        [self.headingLbl setTextColor:BlackTextColor];
        [self.alertmessageLbl setTextColor:BlackTextColor];
        [headingLbl setFont:[UIFont fontWithName:appFontBold size:14]];
//        [alertmessageLbl setNumberOfLines:2];
//        [alertmessageLbl setLineBreakMode:NSLineBreakByWordWrapping];
//        [alertmessageLbl setFont:[UIFont fontWithName:appFontRegular size:14]];
//        [alertmessageLbl setTextAlignment:NSTextAlignmentLeft];
        
        [self.securityAlertView setBackgroundColor:whitecolor];
        [self.securityAlertView addSubview:self.alertImage];
        [self.securityAlertView addSubview:self.headingLbl];
        [self.securityAlertView addSubview:self.alertmessageLbl];
        
        if([self.security_alert isEqualToString:@"true"]){
            
            if (self.sent == YES) {
                securityAlertViewFrame = CGRectMake(40,messagetimeLabelframe.origin.y+35, delegate.windowWidth-60,45+securitySize.height);
                popImageFrame = CGRectMake(delegate.windowWidth-60, securityAlertViewFrame.origin.y-14, 15, 15);

            }else{
                securityAlertViewFrame = CGRectMake(20,messagetimeLabelframe.origin.y+35, delegate.windowWidth-60,45+securitySize.height);
                popImageFrame = CGRectMake(60,securityAlertViewFrame.origin.y-14, 15, 15);
            }
            
            //add
            //            ballonViewFrame = CGRectMake(20,5, delegate.windowWidth-95, 10);
            //            self.backgroundImage.image = [UIImage imageNamed:@"balloontopwhite.png"];
            //            [self.backgroundImage setTintColor:JoysaleColor];
            //            [self.balloonView setBackgroundColor:JoysaleColor];
            
        }else{
            
            //add
            //            ballonViewFrame = CGRectMake(20,5, delegate.windowWidth-95, 10);
            //            self.backgroundImage.image = [UIImage imageNamed:@"balloontopwhite.png"];
            //            [self.backgroundImage setTintColor:JoysaleColor];
            //            [self.balloonView setBackgroundColor:JoysaleColor];
            
            
            securityAlertViewFrame = CGRectMake(20,messagetimeLabelframe.origin.y+35, delegate.windowWidth-40, 0);
            popImageFrame = CGRectMake(60, securityAlertViewFrame.origin.y-14, 0, 0);
            
        }
        
        //        [self.contentView addSubview:self.securityAlertView];
        
        // }
        
    }
    else if([self.type isEqual:@"about"]){
        //maxTypeMsgTextWidth
        //         titleSize = [PTSMessagingCell tilteSize:self.titleLabel.text];
        
                                UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleCallTap:)];
        messageLabel.tag = 13433;
                                [messageLabel setUserInteractionEnabled:YES];
                                [messageLabel addGestureRecognizer:tapGesture];

        if(typMsgSize.height+dateHeight+10>60)
        {
            ballonViewFrame = CGRectMake(0,5, delegate.windowWidth, titleSize.height + (2*textMarginVertical)+typMsgSize.height+dateHeight+10+30);
        }else{
            ballonViewFrame = CGRectMake(0,5, delegate.windowWidth, titleSize.height + (2*textMarginVertical)+80);
        }
        avatarImageFrame = CGRectMake(10, ballonViewFrame.origin.y + 10, 70.0f, 70.0f);
        
        titlelabelFrame = CGRectMake(90, ballonViewFrame.origin.y + textMarginVertical, delegate.windowWidth-20-90, titleSize.height);
        
        /* // Sathish(client change)
        messageLabelFrame = CGRectMake(90, ballonViewFrame.origin.y + textMarginVertical+titleSize.height+5, typMsgSize.width, typMsgSize.height);
        priceLabelFrame= CGRectMake(90,ballonViewFrame.origin.y + textMarginVertical+titleSize.height+typMsgSize.height+10,self.cellwindowWidth, dateHeight);
        
        
        timeLabelFrame = CGRectMake(90,priceLabelFrame.origin.y + priceLabelFrame.size.height+10,self.cellwindowWidth, dateHeight);
        
        */
//        messageLabelFrame = CGRectMake(90,ballonViewFrame.origin.y + textMarginVertical+titleSize.height+typMsgSize.height+30, typMsgSize.width, typMsgSize.height);
        messageLabelFrame = CGRectMake(90,ballonViewFrame.origin.y + textMarginVertical+titleSize.height+30+20, typMsgSize.width, typMsgSize.height);
         priceLabelFrame= CGRectMake(90,ballonViewFrame.origin.y + textMarginVertical+titleSize.height+5,self.cellwindowWidth, dateHeight);
         
         
//         timeLabelFrame = CGRectMake(90,ballonViewFrame.origin.y + textMarginVertical+titleSize.height+typMsgSize.height+10,self.cellwindowWidth, dateHeight);
        timeLabelFrame = CGRectMake(90,ballonViewFrame.origin.y + textMarginVertical+titleSize.height+30,self.cellwindowWidth, dateHeight);
//        messagetimeLabelframe = CGRectMake(10, timeLabelFrame.origin.y + timeLabelFrame.size.height+5, 65, 20);

        messagetimeLabelframe = CGRectMake(10, ballonViewFrame.origin.y + ballonViewFrame.size.height+5, 65, 20);
        self.priceLabel.font = [UIFont fontWithName:appFontRegular size:14];
        
        //        [self.timeLabel addSubview:firstview];
        //        [self.timeLabel addSubview:secondview];
        
        popImageFrame = CGRectMake(20, -20, 20, 20);
        
        [firstview setHidden:YES];
        [secondview setHidden:YES];
        [self.priceLabel setBackgroundColor:whitecolor];
        [self.priceLabel setTextColor:filterHeadercolor];
        [self.priceLabel setTextAlignment:NSTextAlignmentLeft];
        [self.contentView addSubview: self.priceLabel];
        
        [self.titleLabel setTextAlignment:NSTextAlignmentLeft];
        [self.timeLabel setTextAlignment:NSTextAlignmentLeft];
        
        [self.balloonView setBackgroundColor:whitecolor];
        [self.timeLabel setHidden:NO];
        
//        if([self.security_alert isEqualToString:@"true"]){
//
//            alertImageFrame = CGRectMake(45, 20, 28, 30);
//            headingLblFrame = CGRectMake(80 ,20, 190, 30);
//            alertmessageLblFrame = CGRectMake(40 ,50, 255, 40);
//
//            alertImage.image = [UIImage imageNamed:@"security_alert.png"];
//
//            securityAlertView.clipsToBounds = true;
//            securityAlertView.layer.borderWidth = 1.0f;
//            securityAlertView.layer.borderColor = JoysaleColor.CGColor;
//            [self.headingLbl setText:@"Wants  you to pay attention!"];
//
//            [self.alertmessageLbl setText:@"We Strongly suggest not to make Payments or send product in Advance."];
//
//
//            headingLblFrame = CGRectMake(((delegate.windowWidth-40+40)/2)-(headingLbl.intrinsicContentSize.width+10)/2 ,20, (headingLbl.intrinsicContentSize.width+10), 30);
//            alertImageFrame = CGRectMake(headingLblFrame.origin.x-40, 20, 28, 30);
//            alertmessageLblFrame = CGRectMake( 15,60, delegate.windowWidth-70, 40);
//
//
//            [self.headingLbl setTextColor:BlackTextColor];
//            [self.alertmessageLbl setTextColor:BlackTextColor];
//            [headingLbl setFont:[UIFont fontWithName:appFontBold size:14]];
//            [alertmessageLbl setNumberOfLines:3];
//            [alertmessageLbl setLineBreakMode:NSLineBreakByWordWrapping];
//            [alertmessageLbl setFont:[UIFont fontWithName:appFontRegular size:14]];
//            [alertmessageLbl setTextAlignment:NSTextAlignmentCenter];
//
//            [self.securityAlertView setBackgroundColor:whitecolor];
//            [self.securityAlertView addSubview:self.alertImage];
//            [self.securityAlertView addSubview:self.headingLbl];
//            [self.securityAlertView addSubview:self.alertmessageLbl];
//
//            securityAlertViewFrame = CGRectMake(20,messagetimeLabelframe.origin.y+35, delegate.windowWidth-40, 130);
//        }else{
//            securityAlertViewFrame = CGRectMake(20,messagetimeLabelframe.origin.y+35, delegate.windowWidth-40, 0);
//
//        }
        
    }
    
    
    else if([self.type isEqual:@"offer"])
    {
        self.acceptPriceLbl.font = [UIFont fontWithName:appFontBold size:14];
        self.declinePriceLbl.font = [UIFont fontWithName:appFontBold size:14];
        self.priceLabel.font = [UIFont fontWithName:appFontBold size:14];
        
        
        [self.messagetimeLabel setHidden:YES];
        if (self.sent == YES)
        {//send by me
            if(typMsgSize.height+dateHeight+40>80)
            {
                if ([self.offerStatus isEqualToString:@"sendreceive"])
                {
                    ballonViewFrame = CGRectMake(55,5, delegate.windowWidth-75, titleSize.height + (2*textMarginVertical)+typMsgSize.height+dateHeight+30);
                    topview = CGRectMake(ballonViewFrame.origin.x+ballonViewFrame.size.width-3,5, 10, 14);
                }
                
            }
            else
            {
                if ([self.offerStatus isEqualToString:@"sendreceive"])
                {
                    ballonViewFrame = CGRectMake(55,5, delegate.windowWidth-75, titleSize.height + (2*textMarginVertical)+80);
                    topview = CGRectMake(ballonViewFrame.origin.x+ballonViewFrame.size.width-3,5, 10, 14);
                }
                
                
            }
            self.backgroundImage.image = [[UIImage imageNamed:@"balloontopblue.png"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
            [self.backgroundImage setTintColor:chattextcolor];
            if (self.item_status==0)
            {//Product available
                ballonViewFrame = CGRectMake(75,5, delegate.windowWidth-95, 70);
                topview = CGRectMake(ballonViewFrame.origin.x+ballonViewFrame.size.width-3,5, 10, 14);
                
                deleteImageFrame = CGRectMake(10, 15, 40, 40) ;
                deleteLblFrame = CGRectMake(60, 20, delegate.windowWidth-120, 30);
                
                self.backgroundImage.image = [[UIImage imageNamed:@"balloontopblue.png"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
                [self.backgroundImage setTintColor:declineColor];
                [self.balloonView setBackgroundColor:declineColor];
            }
            else
            {
                [self.balloonView setBackgroundColor:chattextcolor];         }
        }
        else
        {
            if(typMsgSize.height+dateHeight+40>80)
            {
                if ([self.offerStatus isEqualToString:@"sendreceive"])
                {
                    ballonViewFrame = CGRectMake(20,5, delegate.windowWidth-34, titleSize.height + (2*textMarginVertical)+typMsgSize.height+dateHeight+35);
                    topview = CGRectMake(12,5, 10, 14);
                }
            }
            else
            {
                if ([self.offerStatus isEqualToString:@"sendreceive"])
                {
                    topview = CGRectMake(12,5, 10, 14);
                    ballonViewFrame = CGRectMake(20,5, delegate.windowWidth-75, titleSize.height + (2*textMarginVertical)+80);
                }
            }
            self.backgroundImage.image = [[UIImage imageNamed:@"balloontopwhite.png"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
            [self.backgroundImage setTintColor:chattextcolor];
            
            if (self.item_status==0)
            {
                topview = CGRectMake(12,5, 10, 14);
                ballonViewFrame = CGRectMake(20,5, delegate.windowWidth-95, 70);
                self.backgroundImage.image = [UIImage imageNamed:@"balloontopwhite.png"];
                deleteImageFrame = CGRectMake(10, 15, 40, 40) ;
                deleteLblFrame = CGRectMake(60, 20, delegate.windowWidth-120, 30);
                
                [self.balloonView setBackgroundColor:whitecolor];
                [self.messageLabel setTextColor:filterHeadercolor];       }
            else
            {
                [self.balloonView setBackgroundColor:chattextcolor];
            }
            
        }
        
        if ([self.offerStatus isEqualToString:@"sendreceive"]&&self.offer_type==0&&self.item_status==1)
        {
            if(self.sent == NO)
            {
                buttonViewFrame = CGRectMake(ballonViewFrame.origin.x, ballonViewFrame.size.height+ballonViewFrame.origin.y, ballonViewFrame.size.width, 40);
                acceptBtnFrame = CGRectMake(0, 0, (buttonViewFrame.size.width/2)-2, 40);
                declineBtnFrame = CGRectMake(acceptBtnFrame.size.width+2, 0, (buttonViewFrame.size.width/2), 40);
            }
        }
        if ([self.offerStatus isEqualToString:@"accept"]&&offer_type==1&&self.item_status==1)
        {
            float Viewwidth = 230;
            if (self.sent==YES&&self.buyNow_Status==1)
            {
                acceptViewFrame = CGRectMake((delegate.windowWidth-Viewwidth)/2, 10, Viewwidth, 125);
            }
            else
            {
                acceptViewFrame = CGRectMake((delegate.windowWidth-Viewwidth)/2, 10, Viewwidth, 80);
            }
            
            
            if (self.sent==YES&&self.buyNow_Status==1)
            {
                if(delegate.buynowModuleFlag){
                    buynowBtnFrame = CGRectMake(70, 75, 100, 40);
                    [self.acceptView addSubview:self.offerBuyNowBtn];
                }
                
            }
            acceptProductImageFrame = CGRectMake(30, 10, 50, 50);
            acceptImageFrame = CGRectMake(110, 10, 15, 15);
            acceptTitleFrame = CGRectMake(130, 10, 120, 15);
            acceptPriceFrame = CGRectMake(120, acceptTitleFrame.origin.y+acceptTitleFrame.size.height+10, 120, 15);
            acceptTimeFrame = CGRectMake(110, acceptPriceFrame.origin.y+acceptPriceFrame.size.height+5, 120, 10);
            [self.acceptTitleLbl setTextAlignment:NSTextAlignmentLeft];
            [self.acceptTitleLbl setTextAlignment:NSTextAlignmentLeft];
            [self.acceptTitleLbl setTextAlignment:NSTextAlignmentLeft];
            
            
            [self.acceptView setBackgroundColor:whitecolor];
            [self.acceptView addSubview:self.accept_proImage];
            [self.acceptView addSubview:self.acceptTitleLbl];
            [self.acceptView addSubview:self.acceptImage];
            [self.acceptView addSubview:self.acceptPriceLbl];
            [self.acceptView addSubview:self.acceptTimeLbl];
        }
        if ([self.offerStatus isEqualToString:@"decline"]&&offer_type==2&&self.item_status==1)
        {
            float Viewwidth = 230;
            declineViewFrame = CGRectMake((delegate.windowWidth-Viewwidth)/2, 10, Viewwidth, 80);
            
            declineProductImageFrame = CGRectMake(30, 10, 50, 50);
            declineImageFrame = CGRectMake(110, 10, 15, 15);
            declineTitleFrame = CGRectMake(130, 10, 120, 15);
            declinePriceFrame = CGRectMake(120, declineTitleFrame.origin.y+declineTitleFrame.size.height+10, 120, 15);
            
            declineTimeFrame = CGRectMake(110, declinePriceFrame.origin.y+declinePriceFrame.size.height+5, 120, 10);
            [self.declineTimeLbl setTextAlignment:NSTextAlignmentLeft];
            [self.declinePriceLbl setTextAlignment:NSTextAlignmentLeft];
            [self.declineTitleLbl setTextAlignment:NSTextAlignmentLeft];
            
            [self.declineView setBackgroundColor:whitecolor];
            [self.declineView addSubview:self.decline_proImage];
            [self.declineView addSubview:self.declineTitleLbl];
            [self.declineView addSubview:self.declineImage];
            [self.declineView addSubview:self.declinePriceLbl];
            [self.declineView addSubview:self.declineTimeLbl];
        }
        
        
        
        if ([self.offerStatus isEqualToString:@"sendreceive"]&&self.item_status==1)
        {//My request
            
            avatarImageFrame = CGRectMake(ballonViewFrame.origin.x+10, ballonViewFrame.origin.y+10, 70.0f, 80.0f);
            
            NSLog(@"TEST--");
            titlelabelFrame = CGRectMake(avatarImageFrame.origin.x+avatarImageFrame.size.width+20, ballonViewFrame.origin.y + textMarginVertical, ballonViewFrame.size.width-avatarImageFrame.size.width-2, titleSize.height);
            //            [titleLabel setBackgroundColor:BackGroundWhiteColor];
            
            
            priceLabelFrame= CGRectMake(avatarImageFrame.origin.x+avatarImageFrame.size.width+20, ballonViewFrame.origin.y + textMarginVertical+titleSize.height+5, priceLabel.intrinsicContentSize.width+20, 20);
            
            messageLabelFrame = CGRectMake(avatarImageFrame.origin.x+avatarImageFrame.size.width+20,  ballonViewFrame.origin.y + textMarginVertical+titleSize.height+30, typMsgSize.width, typMsgSize.height);
            
            timeLabelFrame = CGRectMake(avatarImageFrame.origin.x+avatarImageFrame.size.width+20,ballonViewFrame.origin.y + textMarginVertical+titleSize.height+typMsgSize.height+35,self.cellwindowWidth, dateHeight);
            [self.titleLabel setTextAlignment:NSTextAlignmentLeft];
            [self.messageLabel setTextAlignment:NSTextAlignmentLeft];
            [self.timeLabel setTextAlignment:NSTextAlignmentLeft];
            messagetimeLabelframe = CGRectMake(10,  messageLabelFrame.origin.y + typMsgSize.height+40, 65, 20);
            
        }
        
        if (self.item_status==0)
        {
            [self.deleteProImage setBackgroundColor:clearcolor];
            [self.deletProLbl setText:@"Product is removed"];
            [self.balloonView addSubview:self.deletProLbl];
            [self.balloonView addSubview:self.deleteProImage];
            if (!sent)
            {
                [self.deletProLbl setTextColor:filterHeadercolor];
                [self.deleteProImage setImage:[UIImage imageNamed:@"delete_dark.png"]];
            }
            else
            {
                [self.deletProLbl setTextColor:whitecolor];
                [self.deleteProImage setImage:[UIImage imageNamed:@"delete_white.png"]];
            }
        }
        
        
        
        
        
        //        [self.timeLabel addSubview:firstview];
        //        [self.timeLabel addSubview:secondview];
        
        
        messageLabelFrame = CGRectMake(priceLabelFrame.origin.x, priceLabelFrame.origin.y, messageLabel.intrinsicContentSize.width+10, 20) ;
        priceLabelFrame = CGRectMake(priceLabelFrame.origin.x, messageLabelFrame.origin.y+25, priceLabelFrame.size.width, 20) ;
        [messageLabel setHidden:NO];
        [firstview setHidden:YES];
        [secondview setHidden:YES];
        
        [self.priceLabel setBackgroundColor:whitecolor];
        [self.priceLabel setTextColor:msgsendbtnColor];
        [self.messageLabel setTextColor:BlackTextColor];
        [self.titleLabel setTextColor:BlackTextColor];
        // [self.timeLabel setTextAlignment:NSTextAlignmentLeft];
        [self.timeLabel setTextColor:BlackTextColor];
        [self.timeLabel setHidden:NO];
    }
    else if([self.type isEqual:@"image"] || [self.type isEqual:@"share_location"])
    {
        [self.messagetimeLabel setTextColor:whitecolor];
        [self.messagetimeLabel setTextAlignment:NSTextAlignmentCenter];
        self.messagetimeLabel.shadowColor = [UIColor grayColor];
        self.messagetimeLabel.shadowOffset = CGSizeMake(0,1);
        
        
        if (self.sent == YES)
        {
            
            if (self.showTime)
            {
                ballonViewFrame = CGRectMake(55,25, delegate.windowWidth-75, 170);
                timeLabelFrame = CGRectMake(0,5,delegate.windowWidth, dateHeight);
                topview = CGRectMake(ballonViewFrame.origin.x+ballonViewFrame.size.width-3,25, 10, 14);
                messagetimeLabelframe = CGRectMake(65, ballonViewFrame.size.height, 65, 20);
                
                [self.timeLabel setHidden:NO];
            }
            else
            {
                ballonViewFrame = CGRectMake(55,5, delegate.windowWidth-75, 170);
                topview = CGRectMake(ballonViewFrame.origin.x+ballonViewFrame.size.width-3,5, 10, 14);
                messagetimeLabelframe = CGRectMake(65, ballonViewFrame.size.height-20, 65, 20);
                
                
                [self.timeLabel setHidden:YES];
            }
            ChatImageFrame = CGRectMake(5,  5, ballonViewFrame.size.width-10, ballonViewFrame.size.height-10);
            
            [firstview setHidden:YES];
            [secondview setHidden:YES];
            
            self.backgroundImage.image = [[UIImage imageNamed:@"balloontopblue.png"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
            [self.backgroundImage setTintColor:declineColor];
            [self.balloonView setBackgroundColor:declineColor];//chatBGBlue
            [self.timeLabel setTextAlignment:NSTextAlignmentCenter];
        }
        else
        {
            if (self.showTime)
            {
                ballonViewFrame = CGRectMake(20,25, delegate.windowWidth-75, 170);
                timeLabelFrame = CGRectMake(0,5,delegate.windowWidth, dateHeight);
                topview = CGRectMake(12,25, 10, 14);
                messagetimeLabelframe = CGRectMake(ballonViewFrame.size.width-50, ballonViewFrame.size.height, 65, 20);
                
                [self.timeLabel setHidden:NO];
            }
            else
            {
                ballonViewFrame = CGRectMake(20,5, delegate.windowWidth-75, 170);
                timeLabelFrame = CGRectMake(0,ballonViewFrame.origin.y+ballonViewFrame.size.height+4,delegate.windowWidth, dateHeight);
                topview = CGRectMake(12,5, 10, 14);
                messagetimeLabelframe = CGRectMake(ballonViewFrame.size.width-50, ballonViewFrame.size.height-20, 65, 20);
                [self.timeLabel setHidden:YES];
            }
            
            ChatImageFrame = CGRectMake(5, 5, ballonViewFrame.size.width-10, ballonViewFrame.size.height-10);
            
            //        timeLabelFrame = CGRectMake(25, (textSize.height + 2*textMarginVertical),self.cellwindowWidth, dateHeight);
            [self.messageLabel setHighlighted:YES];
            [self.timeLabel addSubview:firstview];
            [self.timeLabel addSubview:secondview];
            self.backgroundImage.image = [UIImage imageNamed:@"balloontopwhite.png"];
            [self.balloonView setBackgroundColor:whitecolor];
            [self.messageLabel setTextColor:filterHeadercolor];
            [self.timeLabel setTextAlignment:NSTextAlignmentCenter];
        }
        
        [self.balloonView addSubview:self.ChatImageView];
        [self.balloonView addSubview:self.loadBG];
        [self.balloonView addSubview:self.imageLoader];
        
    }
    
    
    /*Sets the pre-initialized frames  for the balloonView and messageView.*/
    self.balloonView.frame = ballonViewFrame;
    self.backgroundImage.frame = topview;
    [balloonView setContentMode:UIViewContentModeScaleAspectFill];
    balloonView.layer.cornerRadius=3;
    balloonView.layer.masksToBounds=YES;
    self.messageLabel.frame = messageLabelFrame;
//    self.callButton.frame = messagetimeLabelframe;

    self.messagetimeLabel.frame = messagetimeLabelframe;
    self.titleLabel.frame = titlelabelFrame;
    self.priceLabel.frame = priceLabelFrame;
    self.ChatImageView.frame = ChatImageFrame;
    self.loadBG.frame = ChatImageFrame;
    loaderFrame = CGRectMake((ChatImageFrame.size
                              .width-10)/2, (ChatImageView.frame.size.height-10)/2, 20, 20);
    self.acceptTimeLbl.frame = acceptTimeFrame;
    self.acceptTitleLbl.frame = acceptTitleFrame;
    self.acceptPriceLbl.frame = acceptPriceFrame;
    self.acceptImage.frame = acceptImageFrame;
    self.accept_proImage.frame = acceptProductImageFrame;
    self.offerBuyNowBtn.frame = buynowBtnFrame;
    
    self.declineView.frame = declineViewFrame;
    self.declineTitleLbl.frame = declineTitleFrame;
    self.declineImage.frame = declineImageFrame;
    self.declinePriceLbl.frame = declinePriceFrame;
    self.declineTimeLbl.frame = declineTimeFrame;
    self.decline_proImage.frame = declineProductImageFrame;
    
    self.imageLoader.frame = loaderFrame;
    self.buttonView.frame = buttonViewFrame;
    self.acceptBtn.frame = acceptBtnFrame;
    self.declineBtn.frame = declineBtnFrame;
    self.deleteProImage.frame = deleteImageFrame;
    self.popimageview.frame = popImageFrame;
    
    self.deletProLbl.frame = deleteLblFrame;
    /*If shown (and loaded), sets the frame for the avatarImageView*/
    //    if (!self.sent) {
    self.avatarImageView.frame = avatarImageFrame;
    self.callButton.frame = messageLabelFrame;
    //    }
    [self.ChatImageView.layer setCornerRadius:3.0f];
    [self.ChatImageView.layer setMasksToBounds:YES];
    [self.avatarImageView.layer setCornerRadius:3.0f];
    [self.accept_proImage.layer setCornerRadius:3.0f];
    [self.decline_proImage.layer setCornerRadius:3.0f];
    [self.avatarImageView.layer setMasksToBounds:YES];
    self.popimageview.frame = popImageFrame;
    
    self.acceptView.frame = acceptViewFrame;
    if(securityAlertViewFrame.size.height!=0){
        self.securityAlertView.hidden = NO;
    }
    self.securityAlertView.frame = securityAlertViewFrame;
    self.alertImage.frame = alertImageFrame;
    self.headingLbl.frame = headingLblFrame;
    self.messageLabel.frame = messageLabelFrame;
    self.alertmessageLbl.frame = alertmessageLblFrame;
    
    
    /*If there is next for the timeLabel, sets the frame of the timeLabel.*/
    if (self.timeLabel.text != nil) {
        self.timeLabel.frame = timeLabelFrame;
    }
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    /*Selecting a UIMessagingCell will cause its subviews to be re-layouted. This process will not be animated! So handing animated = YES to this method will do nothing.*/
    [super setSelected:selected animated:NO];
    
    [self setNeedsLayout];
    
    /*Furthermore, the cell becomes first responder when selected.*/
    if (selected == YES) {
        [self becomeFirstResponder];
    } else {
        [self resignFirstResponder];
    }
}

-(void)setHighlighted:(BOOL)highlighted animated:(BOOL)animated {
    
}

-(void)setEditing:(BOOL)editing animated:(BOOL)animated {
    
}

#pragma mark -
#pragma mark UIGestureRecognizer-Handling

- (void)handleLongPress:(UILongPressGestureRecognizer *)longPressRecognizer {
    /*When a LongPress is recognized, the copy-menu will be displayed.*/
    if (longPressRecognizer.state != UIGestureRecognizerStateBegan) {
        return;
    }
    
    if ([self becomeFirstResponder] == NO) {
        return;
    }
    
    UIMenuController * menu = [UIMenuController sharedMenuController];
    [menu setTargetRect:self.backgroundImage.frame inView:self];
    [menu setTargetRect:self.balloonView.frame inView:self];
    
    [menu setMenuVisible:YES animated:YES];
}

-(BOOL)canBecomeFirstResponder {
    /*This cell can become first-responder*/
    return YES;
}

-(BOOL)canPerformAction:(SEL)action withSender:(id)sender{
    /*Allows the copy-Action on this cell.*/
    if (action == @selector(copy:)) {
        return YES;
    } else {
        return [super canPerformAction:action withSender:sender];
    }
}

-(void)copy:(id)sender {
    /**Copys the messageString to the clipboard.*/
    UIPasteboard *pasteboard = [UIPasteboard generalPasteboard];
    [pasteboard setString:self.messageLabel.text];
}


- (void)handleCallTap:(UITapGestureRecognizer *)gestureRecognizer {
    NSString *phoneNumber = [NSString stringWithFormat:@"tel:%lld", 963747238648];
    NSURL *phoneURL = [NSURL URLWithString:phoneNumber];
    
    if ([[UIApplication sharedApplication] canOpenURL:phoneURL]) {
        [[UIApplication sharedApplication] openURL:phoneURL options:@{} completionHandler:nil];
    }
}


@end


