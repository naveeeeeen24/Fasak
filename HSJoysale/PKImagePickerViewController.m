//
//  MyImagePickerViewController.m
//  cameratestapp
//
//  Created by BTMani on 6/24/14.
//  Copyright (c) 2014 pavan krishnamurthy. All rights reserved.
//

#import "PKImagePickerViewController.h"
#import <AVFoundation/AVFoundation.h>
#import "AppDelegate.h"
#import "AddProductDetails.h"
#import <MobileCoreServices/UTCoreTypes.h>
#import <CTAssetsPickerController/CTAssetsPickerController.h>
#import <AssetsLibrary/AssetsLibrary.h>





@interface PKImagePickerViewController ()<CTAssetsPickerControllerDelegate,AVCapturePhotoCaptureDelegate>

@property(nonatomic,strong) AVCaptureSession *captureSession;
@property(nonatomic,strong) AVCapturePhotoOutput *stillPhotoOutput;
@property(nonatomic,strong) AVCapturePhotoSettings * avSettings;

@property(nonatomic,strong) AVCaptureDevice *captureDevice;
@property(nonatomic,strong) AVCaptureVideoPreviewLayer *captureVideoPreviewLayer;
@property(nonatomic,assign) BOOL isCapturingImage;
@property (nonatomic,strong) UIScrollView *imageScrollView;
@property(nonatomic,strong) UIView *imageSelectedView;
@property(nonatomic,strong) UIImage *selectedImage;
@property(nonatomic,assign) BOOL isBackCamera;

@end

@implementation PKImagePickerViewController

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
    }
    return self;
}

#pragma mark -Initialize View
-(void)loadView
{
    self.view = [[[UIView alloc]initWithFrame:[UIScreen mainScreen].bounds] autorelease];
}

-(BOOL)prefersStatusBarHidden
{
    return YES;
}


-(BOOL)shouldAutorotate
{
    return NO;
}


- (void)viewDidLoad
{
    //Appearance
    
//    [[NSNotificationCenter defaultCenter] addObserver:self
//                                             selector:@selector(becomeAppActive)
//                                                 name:UIApplicationDidBecomeActiveNotification object:nil];
    [self.view setBackgroundColor:BackGroundColor];
    [self.view setBackgroundColor:[UIColor blackColor]];
    
    //Initalization
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    self.captureSession = [[[AVCaptureSession alloc]init] autorelease];
    [self initialSetup];
    //Views
    UIView * headerView =[[[UIView alloc]init] autorelease];
    [headerView setBackgroundColor:clearcolor];
    [headerView setFrame:CGRectMake(0,0,delegate.windowWidth,64)];
    [self.view addSubview:headerView];
    
    self.imageScrollView = [[[UIScrollView alloc]init] autorelease];
    self.imageScrollView.frame = CGRectMake(0,delegate.windowHeight-180,delegate.windowWidth,80);
    self.imageScrollView.backgroundColor = TransparentBlack;
    self.imageScrollView.userInteractionEnabled = YES;
    [self.view addSubview:self.imageScrollView];
    
    
    UIButton *cancel = [[UIButton alloc]init];
    if (is_iPhoneX) {
        [cancel setFrame:CGRectMake(0,30,45,34)];
    }else{
        [cancel setFrame:CGRectMake(0,25,45,34)];
    }
    cancel.imageEdgeInsets = UIEdgeInsetsMake(5, 0, 8, 0);
    [cancel.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [cancel setImage:[UIImage imageNamed:@"takeclose.png"] forState:UIControlStateNormal];
    [cancel addTarget:self action:@selector(cancel:) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:cancel];
    
    frontcamera = [[UIButton alloc]init];
    if (is_iPhoneX) {
        [frontcamera setFrame:CGRectMake(delegate.windowWidth-105,27,45,40)];
    }else{
        [frontcamera setFrame:CGRectMake(delegate.windowWidth-105,22,45,40)];
    }
    frontcamera.imageEdgeInsets = UIEdgeInsetsMake(8, 0, 8, 0);
    [frontcamera setImage:[UIImage imageNamed:@"camChange.png"] forState:UIControlStateNormal];
    [frontcamera addTarget:self action:@selector(showFrontCamera:) forControlEvents:UIControlEventTouchUpInside];
    [frontcamera setBackgroundColor:[UIColor clearColor]];
    [frontcamera.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [self.view addSubview:frontcamera];
    
    flashbutton = [[UIButton alloc]init];
    if (is_iPhoneX) {
        [flashbutton setFrame:CGRectMake(delegate.windowWidth-55,27,45,40)];
    }else{
        [flashbutton setFrame:CGRectMake(delegate.windowWidth-55,22,45,40)];
    }
    flashbutton.imageEdgeInsets = UIEdgeInsetsMake(8, 0, 8, 0);
    [flashbutton setImage:[UIImage imageNamed:@"takeflash.png"] forState:UIControlStateNormal];
    flashbutton.tintColor = whitecolor;
    [flashbutton addTarget:self action:@selector(flash:) forControlEvents:UIControlEventTouchUpInside];
    [flashbutton setBackgroundColor:[UIColor clearColor]];
    [flashbutton.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [self.view addSubview:flashbutton];
    if (is_iPhoneX) {
        camerabutton = [[UIButton alloc]initWithFrame:CGRectMake(CGRectGetWidth(self.view.bounds)/2-40, delegate.windowHeight-105,80,80)];
    }else{
        camerabutton = [[UIButton alloc]initWithFrame:CGRectMake(CGRectGetWidth(self.view.bounds)/  2-40, delegate.windowHeight-95,80,80)];
    }
    [camerabutton setImage:[UIImage imageNamed:@"PKImageBundle.bundle/take-snap"] forState:UIControlStateNormal];
    [camerabutton addTarget:self action:@selector(capturePhoto:) forControlEvents:UIControlEventTouchUpInside];
    [camerabutton setTintColor:[UIColor blueColor]];
    [camerabutton.layer setCornerRadius:20.0];
    [self.view addSubview:camerabutton];
    
    UIButton *album = [[UIButton alloc]init];
    [album setFrame:CGRectMake(5,delegate.windowHeight-75,100,50)];
    [album setTitle:[delegate.languageDict objectForKey:@"gallery"] forState:UIControlStateNormal];
    [album setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [album.titleLabel setFont:[UIFont fontWithName:appFontRegular size:18]];
    [album addTarget:self action:@selector(showalbum:) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:album];
    
    
    nextButton = [[UIButton alloc]init];
    [nextButton setFrame:CGRectMake(delegate.windowWidth-100,delegate.windowHeight-75,95,50)];
    [nextButton setTitle:[delegate.languageDict objectForKey:@"next"] forState:UIControlStateNormal];
    [nextButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [nextButton.titleLabel setFont:[UIFont fontWithName:appFontRegular size:18]];
    [nextButton addTarget:self action:@selector(nextButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
    [nextButton.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [self.view addSubview:nextButton];
    
    
    [super viewDidLoad];
}

-(void)initialSetup{
    _captureDevice = [AVCaptureDevice defaultDeviceWithDeviceType:AVCaptureDeviceTypeBuiltInWideAngleCamera mediaType:AVMediaTypeVideo position:AVCaptureDevicePositionBack];
    [_captureSession removeInput:_captureSession.inputs.firstObject];
    self.stillPhotoOutput = [[AVCapturePhotoOutput alloc]init];
    AVCaptureDeviceInput * input = [[AVCaptureDeviceInput alloc] initWithDevice:self.captureDevice error:nil];
    self.isBackCamera = true;
    
    if ([_captureSession canAddInput:input]) {
        [_captureSession addInput:input];
        
        if ([_captureSession canAddOutput:self.stillPhotoOutput]) {
            //            self.stillPhotoOutput.isHighResolutionCaptureEnabled = true;
            [self.captureSession addOutput:self.stillPhotoOutput];
            
            
            self.captureVideoPreviewLayer = [[AVCaptureVideoPreviewLayer alloc]initWithSession:self.captureSession];
            self.captureVideoPreviewLayer.videoGravity = AVLayerVideoGravityResize;
            if (is_iPhoneX) {
                self.captureVideoPreviewLayer.frame = CGRectMake(0,0,delegate.windowWidth+50,CGRectGetHeight(self.view.bounds)-190);
            }else{
                self.captureVideoPreviewLayer.frame = CGRectMake(0,0,delegate.windowWidth,CGRectGetHeight(self.view.bounds)-190);
            }
            [self.view.layer addSublayer:self.captureVideoPreviewLayer];
            
            self.captureSession.sessionPreset = AVCaptureSessionPresetPhoto;
            
//            [self.captureSession startRunning];
        }
    }
    
}

-(void)viewDidAppear:(BOOL)animated{
    NSLog(@"did appear camera");
}

-(void)viewWillAppear:(BOOL)animated
{
    NSLog(@"will appear camera");
    
    [self setNeedsStatusBarAppearanceUpdate];
    //Appearance
    [UIApplication sharedApplication].statusBarHidden = YES;
    delegate.postFlag = NO;

    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [self.navigationController setNavigationBarHidden:YES];
    
    AVAuthorizationStatus status = [AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeVideo];
    if(status == AVAuthorizationStatusAuthorized) {
        NSLog(@"Granted access1");
        //On Camera
#if TARGET_OS_SIMULATOR
#else
        [self.captureSession startRunning];
#endif
        [[self.imageScrollView subviews]makeObjectsPerformSelector:@selector(removeFromSuperview)];
        
        //If no data in image array remove all in selected photo array
        if([delegate.imageCapturedArray count]==0){
            [delegate.selectedImageArray removeAllObjects];
        }
        
        //Reload Image Views
        [self settingImageView:delegate.imageCapturedArray];
        
        // authorized
    } else if(status == AVAuthorizationStatusDenied){
        // denied
        NSLog(@"Granted access2");
        
        UIView *alertview = [[UIView alloc]init];
        [alertview setFrame:CGRectMake(40, (delegate.windowHeight/3)+30, delegate.windowWidth-80, 150)];
        [alertview.layer setCornerRadius:5];
        alertview.layer.masksToBounds=YES;
        [alertview setBackgroundColor:[UIColor whiteColor]];
        [self.view addSubview:alertview];
        
        UILabel *tittlelabel = [[UILabel alloc]init];
        [tittlelabel setText:[delegate.languageDict objectForKey:@"allow_access_camera"]];
        // [tittlelabel setTextColor:[UIColor grayColor]];
        [tittlelabel setTextAlignment:NSTextAlignmentCenter];
        [tittlelabel setFont:ButtonFont];
        [tittlelabel setFrame:CGRectMake(10,10,alertview.frame.size.width-20,20)];
        [alertview addSubview:tittlelabel];
        
        UILabel *contentLabel = [[UILabel alloc]init];
        [contentLabel setText:[delegate.languageDict objectForKey:@"Not have permission to access camera"]];
        contentLabel.lineBreakMode = NSLineBreakByWordWrapping;
        contentLabel.numberOfLines=0;
        // [contentLabel setTextColor:[UIColor greenColor]];
        [contentLabel setTextAlignment:NSTextAlignmentCenter];
        [contentLabel setFont:SmallButtonFont];
        [contentLabel setFrame:CGRectMake(10,tittlelabel.frame.size.height+tittlelabel.frame.origin.y+5,alertview.frame.size.width-20,40)];
        [alertview addSubview:contentLabel];
        
        UIView *lineview = [[UIView alloc]init];
        [lineview setFrame:CGRectMake(0, contentLabel.frame.size.height+contentLabel.frame.origin.y+25, alertview.frame.size.width, 1)];
        [lineview setBackgroundColor:[UIColor grayColor]];
        [alertview addSubview:lineview];
        
        UIButton *alertAction = [[UIButton alloc]init];
        [alertAction setFrame:CGRectMake(0, lineview.frame.origin.y+10, alertview.frame.size.width, 30)];
        [alertAction addTarget:self action:@selector(GoalertAction) forControlEvents:UIControlEventTouchUpInside];
        [alertAction.titleLabel setFont:ButtonFont];
        [alertAction setTitle:@"Allow" forState:UIControlStateNormal];
        [alertAction setTitleColor:[UIColor blueColor] forState:UIControlStateNormal];
        [alertview addSubview:alertAction];
        
        camerabutton.userInteractionEnabled=NO;
        frontcamera.userInteractionEnabled=NO;
        flashbutton.userInteractionEnabled=NO;
        [nextButton setHidden:YES];
        
        
        
    } else if(status == AVAuthorizationStatusRestricted){
        // restricted
        NSLog(@"Granted access3");
        
    } else if(status == AVAuthorizationStatusNotDetermined){
        // not determined
        NSLog(@"Granted access4");
        
        [AVCaptureDevice requestAccessForMediaType:AVMediaTypeVideo completionHandler:^(BOOL granted) {
            if(granted){
                NSLog(@"Granted access");
            } else {
                NSLog(@"Not granted access");
            }
        }];
    }
    
    [super viewWillAppear:YES];
}
-(void)becomeAppActive{
    NSLog(@"app active");
//    [self.captureSession startRunning];
}
-(void)viewWillDisappear:(BOOL)animated
{
    [self.captureSession stopRunning];
    [UIApplication sharedApplication].statusBarHidden = NO;
    [super viewWillDisappear:YES];
}



#pragma mark - set image in imagescroll

-(void) settingImageView:(NSMutableArray*) imagesArray
{
    [[self.imageScrollView subviews]makeObjectsPerformSelector:@selector(removeFromSuperview)];
    for (int i=0; i<[imagesArray count]; i++)
    {
        UIImageView * imagesView = [[[UIImageView alloc]init] autorelease];
        if (![[imagesArray objectAtIndex:i]isKindOfClass:[UIImage class]])
        {
            [imagesView sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[imagesArray objectAtIndex:i] objectForKey:@"item_url_main_350"]]]];
        }
        else
        {
            [imagesView setImage:[imagesArray objectAtIndex:i]];
        }
        [imagesView setFrame:CGRectMake((i*74)+5,5,70,70)];
        [imagesView setContentMode:UIViewContentModeScaleAspectFill];
        [imagesView.layer setCornerRadius:3];
        imagesView.layer.masksToBounds=YES;
        [imagesView.layer setBorderWidth:1];
        [imagesView.layer setBorderColor:[UIColor whiteColor].CGColor
         ];
        [self.imageScrollView addSubview:imagesView];
        
        UIButton * selectedImgBtn = [[[UIButton alloc] init] autorelease];
        [selectedImgBtn setFrame:CGRectMake((i*74)+5,5,70,70)];
        [selectedImgBtn setTag:i];
        [selectedImgBtn addTarget:self action:@selector(selectImage:) forControlEvents:UIControlEventTouchUpInside];
        [selectedImgBtn setBackgroundColor:[UIColor clearColor]];
        if (![[imagesArray objectAtIndex:i]isKindOfClass:[UIImage class]])
        {
            if([delegate.selectedImageArray containsObject:[imagesArray objectAtIndex:i]]){
                [selectedImgBtn setImage:[UIImage imageNamed:@"CheckBoxWhite.png"] forState:UIControlStateNormal];
                [selectedImgBtn setBackgroundColor:[UIColor colorWithRed:0 green:0 blue:0 alpha:0.5]];
            }
        }else{
            if([delegate.selectedImageArray containsObject:[imagesArray objectAtIndex:i]]){
                [selectedImgBtn setImage:[UIImage imageNamed:@"CheckBoxWhite.png"] forState:UIControlStateNormal];
                [[selectedImgBtn imageView] setContentMode: UIViewContentModeScaleAspectFit];
                selectedImgBtn.imageEdgeInsets = UIEdgeInsetsMake(10, 10, 10, 10);
                [selectedImgBtn setBackgroundColor:[UIColor colorWithRed:0 green:0 blue:0 alpha:0.5]];
            }
        }
        [self.imageScrollView addSubview:selectedImgBtn];
    }
    [self.imageScrollView setContentSize:CGSizeMake([imagesArray count]*74, 0)];
    [camerabutton setEnabled:YES];
}

-(void)addingNewImage:(NSMutableArray*)imagesArray
{
    UIImageView * imagesView = [[[UIImageView alloc]init] autorelease];
    if (![[imagesArray objectAtIndex:[imagesArray count]-1]isKindOfClass:[UIImage class]])
    {
        [imagesView sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[imagesArray objectAtIndex:[imagesArray count]-1] objectForKey:@"item_url_main_350"]]]];
    }
    else
    {
        [imagesView setImage:[imagesArray objectAtIndex:([imagesArray count]-1)]];
    }
    [imagesView setFrame:CGRectMake((([imagesArray count]-1)*74)+5,5,70,70)];
    [imagesView.layer setCornerRadius:3];
    imagesView.layer.masksToBounds=YES;
    [imagesView.layer setBorderWidth:1];
    [imagesView.layer setBorderColor:[UIColor whiteColor].CGColor
     ];
    
    [imagesView setContentMode:UIViewContentModeScaleAspectFill];
    imagesView.layer.masksToBounds=YES;
    
    UIButton * selectedImgBtn = [[[UIButton alloc] init] autorelease];
    [selectedImgBtn setFrame:CGRectMake((([imagesArray count]-1)*74)+5,5,70,70)];
    [selectedImgBtn setTag:([imagesArray count]-1)];
    [selectedImgBtn addTarget:self action:@selector(selectImage:) forControlEvents:UIControlEventTouchUpInside];
    
    [self.imageScrollView addSubview:selectedImgBtn];
    [self.imageScrollView addSubview:imagesView];
    [self.imageScrollView setContentSize:CGSizeMake([imagesArray count]*74, 0)];
    [camerabutton setEnabled:YES];
}

#pragma mark - Capture image via camera

-(IBAction)capturePhoto:(id)sender{
    self.avSettings = [[AVCapturePhotoSettings alloc] init];
    @try{
        [self.stillPhotoOutput capturePhotoWithSettings:self.avSettings delegate:self];
    }
    @catch(NSException *exception){
        
    }
    @finally{
        
    }
    
}
#pragma mark - AVCapturePhotoCaptureDelegate
/*-(void)captureOutput:(AVCapturePhotoOutput *)captureOutput didFinishProcessingPhotoSampleBuffer:(CMSampleBufferRef)photoSampleBuffer previewPhotoSampleBuffer:(CMSampleBufferRef)previewPhotoSampleBuffer resolvedSettings:(AVCaptureResolvedPhotoSettings *)resolvedSettings bracketSettings:(AVCaptureBracketedStillImageSettings *)bracketSettings error:(NSError *)error
 {
 if (error) {
 NSLog(@"error : %@", error.localizedDescription);
 }
 
 if (photoSampleBuffer) {
 NSData *data = [AVCapturePhotoOutput JPEGPhotoDataRepresentationForJPEGSampleBuffer:photoSampleBuffer previewPhotoSampleBuffer:previewPhotoSampleBuffer];
 UIImage *image = [UIImage imageWithData:data];
 NSLog(@"check 2");
 
 }
 } */
- (void)captureOutput:(AVCapturePhotoOutput *)output didFinishProcessingPhoto:(AVCapturePhoto *)photo error:(nullable NSError *)error
API_AVAILABLE(ios(11.0)){
    NSData *imageData = [photo fileDataRepresentation];
    UIImage *image = [UIImage imageWithData:imageData];
    if(image!=nil){
        self.isCapturingImage = NO;
        self.selectedImage = image;
        [delegate.imageCapturedArray addObject:image];
        [self addingNewImage:delegate.imageCapturedArray];
        
        [delegate.selectedImageArray addObject:image];
        [self settingImageView:delegate.imageCapturedArray];
        imageData = nil;
    }
    
}
#pragma mark - Flash button action
-(IBAction)flash:(UIButton*)sender
{
    
    
    if ([self.captureDevice hasFlash]) {
        if([self.captureDevice lockForConfiguration:nil]) {
            
            if ([self.captureDevice isTorchActive]) {
                [self.captureDevice setTorchMode:AVCaptureTorchModeOff];
                [sender setTintColor:[UIColor grayColor]];
                flashbutton.tintColor = whitecolor;
                [sender setSelected:NO];
            }else{
                [self.captureDevice setTorchMode:AVCaptureTorchModeOn];
                [sender setTintColor:[UIColor blueColor]];
                [flashbutton setImage:[UIImage imageNamed:@"takeflash.png"] forState:UIControlStateNormal];
                flashbutton.tintColor = AppThemeColor;
                [sender setSelected:YES];
            }
        }
        [self.captureDevice unlockForConfiguration];
    }
    
    
}

#pragma mark - Front camera button action

-(IBAction)showFrontCamera:(id)sender
{
    
    if (self.isCapturingImage != YES) {
        if (self.isBackCamera) {
            _captureDevice = [AVCaptureDevice defaultDeviceWithDeviceType:AVCaptureDeviceTypeBuiltInWideAngleCamera mediaType:AVMediaTypeVideo position:AVCaptureDevicePositionFront];
            self.isBackCamera = false;
            [flashbutton setHidden:YES];
        }else{
            _captureDevice = [AVCaptureDevice defaultDeviceWithDeviceType:AVCaptureDeviceTypeBuiltInWideAngleCamera mediaType:AVMediaTypeVideo position:AVCaptureDevicePositionBack];
            self.isBackCamera = true;
            [flashbutton setHidden:NO];
        }
        
        AVCaptureDeviceInput * newInput = [AVCaptureDeviceInput deviceInputWithDevice:self.captureDevice error:nil];
        for (AVCaptureInput * oldInput in self.captureSession.inputs) {
            [self.captureSession removeInput:oldInput];
        }
        [self.captureSession addInput:newInput];
        [self.captureSession commitConfiguration];
    }
    
}

#pragma mark - Gallery button action

-(IBAction)showalbum:(id)sender
{
    
    
    [PHPhotoLibrary requestAuthorization:^(PHAuthorizationStatus status){
        dispatch_async(dispatch_get_main_queue(), ^{
            
            // init picker
            CTAssetsPickerController *picker = [[CTAssetsPickerController alloc] init];
            // set delegate
            picker.delegate = self;
            picker.showsSelectionIndex = YES;
            picker.showsEmptyAlbums = NO;
            NSPredicate *galleryPredicate = [NSPredicate predicateWithFormat:@"mediaType == %d", PHAssetMediaTypeImage];
            PHFetchOptions * fetchOption = [[PHFetchOptions alloc] init];
            fetchOption.predicate = galleryPredicate;
            picker.assetsFetchOptions = fetchOption;
            // Optionally present picker as a form sheet on iPad
            if (UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad)
                picker.modalPresentationStyle = UIModalPresentationFullScreen;
            picker.modalPresentationStyle = UIModalPresentationOverFullScreen;
            
            // present picker
            [self presentViewController: picker animated: YES completion: nil];
            
        });
    }];
    
    
}

#pragma mark - close view

-(IBAction)cancel:(id)sender
{
    delegate.camFlag = YES;
//    [[NSNotificationCenter defaultCenter] removeObserver:self
//                                                    name:UIApplicationDidBecomeActiveNotification
//                                                  object:nil];
    if ([self.pkdelegate respondsToSelector:@selector(imageSelectionCancelled)]) {
        [self.pkdelegate imageSelectionCancelled];
    }
    if(delegate.editFlag || delegate.editImageFlag)
    {
        [self.navigationController popViewControllerAnimated:NO];
    }
    else
    {
        /*if ([delegate.tabPostFrom isEqualToString:@"tab"]){
         [delegate.tabViewControllerObj.tabBarController selectTab:0];
         }else{
         [self.navigationController popToRootViewControllerAnimated:NO];
         } */
        [self.navigationController popToRootViewControllerAnimated:NO];
        
    }
}

#pragma mark - select Image

-(void) selectImage:(UIButton *) sender
{
    if(![delegate.selectedImageArray containsObject:[delegate.imageCapturedArray objectAtIndex:(int) [sender tag]]]){
        [delegate.selectedImageArray addObject:[delegate.imageCapturedArray objectAtIndex:(int) [sender tag]]];
        if([delegate.removedItemArray containsObject:[delegate.imageCapturedArray objectAtIndex:(int) [sender tag]]]){
            [delegate.removedItemArray removeObject:[delegate.imageCapturedArray objectAtIndex:(int) [sender tag]]];
        }
    }else{
        for(int i=0;i<[delegate.selectedImageArray count];i++){
            if([[delegate.selectedImageArray objectAtIndex:i] isEqual: [delegate.imageCapturedArray objectAtIndex:(int) [sender tag]]]){
                [delegate.removedItemArray addObject:[delegate.selectedImageArray objectAtIndex:i]];
                [delegate.selectedImageArray removeObjectAtIndex:i];
            }
        }
    }
    if([delegate.imageCapturedArray count]>1){
        [self addingNewImage:delegate.imageCapturedArray];
    }
    [self settingImageView:delegate.imageCapturedArray];
}

#pragma mark - Move to Add product Page

-(void) nextButtonTapped:(id) sender
{
    if (!delegate.editFlag) {
        [delegate.addProductPhotos removeAllObjects];
    }
    
    NSLog(@"add prodct %lu selected %lu", (unsigned long)[delegate.addProductPhotos count],(unsigned long)[delegate.selectedImageArray count]);
//    if ([delegate.addProductPhotos count]+[delegate.selectedImageArray count]<=5)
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
//    if ([delegate.addProductPhotos count]+[delegate.selectedImageArray count]<=post)
        if ([delegate.selectedImageArray count]<=post)
    {
        if([delegate.imageCapturedArray count]!=0)
        {
            if([delegate.imageCapturedArray count]==1){
                if([delegate.selectedImageArray count]==0){
                    [delegate.selectedImageArray addObject:[delegate.imageCapturedArray objectAtIndex:0]];
                }
            }
            if([delegate.selectedImageArray count]!=0){
                
                
                UINavigationController * vc = [delegate.tabViewControllerObj.tabBarController.viewControllers objectAtIndex:delegate.tabID];
                [delegate.addProductPhotos addObjectsFromArray:delegate.selectedImageArray];
                if (!delegate.editImageFlag)
                {
//                    [[NSNotificationCenter defaultCenter] removeObserver:self
//                                                                    name:UIApplicationDidBecomeActiveNotification
//                                                                  object:nil];
                    AddProductDetails * addProductObj = [[AddProductDetails alloc]initWithNibName:@"AddProductDetails" bundle:nil];
                    if ([delegate.tabPostFrom isEqualToString:@"tab"]) {
                        [addProductObj viewDidLoad];
                        [self.navigationController pushViewController:addProductObj animated:true];
                    }else{
                        [vc pushViewController:addProductObj animated:YES];
                        [addProductObj release];
                    }
                    
                }
                else if(delegate.editImageFlag)
                {
                    [delegate.addProductPhotos removeAllObjects];
                    [delegate.addProductPhotos addObjectsFromArray:delegate.selectedImageArray];

                    [self.navigationController popViewControllerAnimated:NO];
                }
            }else
            {
                UIAlertController *controller = [UIAlertController alertControllerWithTitle: [delegate.languageDict objectForKey:@"alert"] message:[delegate.languageDict objectForKey:@"Please Select images to continue"] preferredStyle: UIAlertControllerStyleAlert];
                UIAlertAction *alertAction = [UIAlertAction actionWithTitle: [delegate.languageDict objectForKey:@"ok"] style: UIAlertActionStyleDestructive handler: ^(UIAlertAction *action) {
                }];
                [controller addAction: alertAction];
                [self presentViewController: controller animated: YES completion: nil];
            }
        }
        else
        {
            UIAlertController *controller = [UIAlertController alertControllerWithTitle:[delegate.languageDict objectForKey:@"error"]
                                                                                message:[delegate.languageDict objectForKey:@"Please add some images to continue"]
                                                                         preferredStyle: UIAlertControllerStyleAlert];
            UIAlertAction *alertAction = [UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                                  style: UIAlertActionStyleDestructive
                                                                handler: ^(UIAlertAction *action) {
                
            }];
            [controller addAction: alertAction];
            [self presentViewController: controller animated: YES completion: nil];
        }
    }
    else
    {
//        int eligible = 5-(int)[delegate.addProductPhotos count];
//        int eligible = [delegate.free_post_limit intValue];
        int post;
        NSString * message = @"";
        if ([[[NSUserDefaults standardUserDefaults] valueForKey:@"view_from"] isEqualToString:@"edit"]){
            if ([delegate.posted_type isEqualToString:@"free"]){
                post = [delegate.free_post_limit intValue];
                message = @"for Free post";
            }else{
                post = [delegate.paid_post_limit intValue];
                message = @"for Paid post";
            }
        }else{
            if ([[[NSUserDefaults standardUserDefaults]valueForKey:@"remaining_paid_post"] intValue] != 0){
                post = [delegate.paid_post_limit intValue];
                message = @"for Paid post";
            }else{
                post = [delegate.free_post_limit intValue];
                message = @"for Free post";
            }
        }
        int eligible = post-(int)[delegate.addProductPhotos count];
        UIAlertController *controller = [UIAlertController alertControllerWithTitle:[delegate.languageDict objectForKey:@"error"] message:[NSString stringWithFormat:@"%@ %d %@ %@",@"You can upload ",post,@"Images only ",message]  preferredStyle: UIAlertControllerStyleAlert];
        UIAlertAction *alertAction = [UIAlertAction actionWithTitle: @"Ok" style: UIAlertActionStyleDestructive handler: ^(UIAlertAction *action) {
        }];
        [controller addAction: alertAction];
        [self presentViewController: controller animated: YES completion: nil];
    }
}

//#pragma mark - add image via Gallery
//- (void)imagePickerController:(UIImagePickerController *)picker didFinishPickingMediaWithInfo:(NSDictionary *)info
//{
//    self.selectedImage = [info objectForKey:UIImagePickerControllerOriginalImage];
//
//    [self dismissViewControllerAnimated:YES completion:^{
//        [delegate.imageCapturedArray addObject:self.selectedImage];
//        [self addingNewImage:delegate.imageCapturedArray];
//    }];
//
//}
//
//- (void)imagePickerControllerDidCancel:(UIImagePickerController *)picker
//{
//    [self dismissViewControllerAnimated:YES completion:nil];
//}

-(void)GoalertAction
{
    [[UIApplication sharedApplication] openURL:[NSURL  URLWithString:UIApplicationOpenSettingsURLString] options:@{} completionHandler:nil];
    
    //    [[UIApplication sharedApplication] openURL:[NSURL  URLWithString:UIApplicationOpenSettingsURLString]];
}
/*
 #pragma mark ELCImagePickerControllerDelegate Methods
 
 - (void)elcImagePickerController:(ELCImagePickerController *)picker didFinishPickingMediaWithInfo:(NSArray *)info
 {
 [self dismissViewControllerAnimated:YES completion:nil];
 //  NSMutableArray *images = [NSMutableArray arrayWithCapacity:[info count]];
 for (NSDictionary *dict in info) {
 if ([dict objectForKey:UIImagePickerControllerMediaType] == ALAssetTypePhoto){
 if ([dict objectForKey:UIImagePickerControllerOriginalImage]){
 self.selectedImage =[dict objectForKey:UIImagePickerControllerOriginalImage];
 [delegate.imageCapturedArray addObject:self.selectedImage];
 [self addingNewImage:delegate.imageCapturedArray];
 
 }
 }
 }
 }
 
 - (void)elcImagePickerControllerDidCancel:(ELCImagePickerController *)picker
 {
 [self dismissViewControllerAnimated:YES completion:nil];
 }
 */
- (void)assetsPickerController:(CTAssetsPickerController *)picker didFinishPickingAssets:(NSArray *)assets
{
    [picker dismissViewControllerAnimated:YES completion:nil];
    //  "<PHAsset: 0x1017dcfa0> C26271DF-382D-402F-95A8-91D90912ACBD/L0/001 mediaType=1/4, sourceType=1, (750x1334), creationDate=2017-10-12 11:13:42 +0000, location=0, hidden=0, favorite=0 ",
    
    
    // assets contains PHAsset objects.
    //    for (NSDictionary *dict in assets) {
    //        if ([dict objectForKey:UIImagePickerControllerMediaType] == ALAssetTypePhoto){
    //            if ([dict objectForKey:UIImagePickerControllerOriginalImage]){
    //                self.selectedImage =[dict objectForKey:UIImagePickerControllerOriginalImage];
    //                [delegate.imageCapturedArray addObject:self.selectedImage];
    //                [self addingNewImage:delegate.imageCapturedArray];
    //
    //            }
    //        }
    //    }
    
    
    
    
    PHImageRequestOptions * requestOptions = [[PHImageRequestOptions alloc] init];
    requestOptions.resizeMode   = PHImageRequestOptionsResizeModeExact;
    requestOptions.deliveryMode = PHImageRequestOptionsDeliveryModeHighQualityFormat;
    
    // this one is key
    requestOptions.synchronous = true;
    
    //  self.assets = [NSMutableArray arrayWithArray:assets];
    PHImageManager *manager = [PHImageManager defaultManager];
    // Albumimages = [NSMutableArray arrayWithCapacity:[assets count]];
    
    // assets contains PHAsset objects.
    __block UIImage *ima;
    
    for (PHAsset *asset in assets) {
        // Do something with the asset
        
        [manager requestImageForAsset:asset
                           targetSize:PHImageManagerMaximumSize
                          contentMode:PHImageContentModeDefault
                              options:requestOptions
                        resultHandler:^void(UIImage *image, NSDictionary *info) {
            //retrive all  images
            ima = image;
            self.selectedImage =image;
            [delegate.imageCapturedArray addObject:self.selectedImage];
            [self addingNewImage:delegate.imageCapturedArray];
            [delegate.selectedImageArray addObject:self.selectedImage];
            [self settingImageView:delegate.imageCapturedArray];
        }];
    }
    
    NSLog(@"assest %@",assets);
}
- (void)assetsPickerController:(CTAssetsPickerController *)picker didSelectAsset:(PHAsset *)asset;
{
    NSLog(@"%lu",(unsigned long)[picker.selectedAssets count]);
    
}


#pragma  mark - Dealloc and memory Warning

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
}

@end

