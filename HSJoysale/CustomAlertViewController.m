// CustomAlertViewController.h
#import <UIKit/UIKit.h>

@interface CustomAlertViewController : UIViewController
@end

#import "CustomAlertViewController.h"

@implementation CustomAlertViewController

- (void)viewDidLoad {
    [super viewDidLoad];

    self.view.backgroundColor = [UIColor whiteColor];

    // Create a UIImageView with your desired image
    UIImage *image = [UIImage imageNamed:@"your_image_name"];
    UIImageView *imageView = [[UIImageView alloc] initWithImage:image];
    imageView.contentMode = UIViewContentModeScaleAspectFit;
    imageView.frame = CGRectMake(50, 50, 100, 100); // Adjust as needed

    // Create a label for the message
    UILabel *messageLabel = [[UILabel alloc] initWithFrame:CGRectMake(50, 170, 200, 50)];
    messageLabel.text = @"You have Reached Maximum Communication Limit, Try tomorrow.";

    // Add the image and label to the view controller's view
    [self.view addSubview:imageView];
    [self.view addSubview:messageLabel];

    // Create a close button
    UIButton *closeButton = [UIButton buttonWithType:UIButtonTypeSystem];
    closeButton.frame = CGRectMake(150, 240, 100, 50);
    [closeButton setTitle:@"Close" forState:UIControlStateNormal];
    [closeButton addTarget:self action:@selector(dismissView) forControlEvents:UIControlEventTouchUpInside];

    // Add the close button to the view
    [self.view addSubview:closeButton];
}

- (void)dismissView {
    [self dismissViewControllerAnimated:YES completion:nil];
}

@end

