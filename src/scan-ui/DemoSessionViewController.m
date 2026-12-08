#import "DemoSessionViewController.h"
#import "DemoDeviceQRCode.h"
#import "ScanQRCode.h"
#include "../scan-demo/ScanLocalControllerIdentity.h"
#import <QuartzCore/QuartzCore.h>
#include <stdlib.h>

@implementation DemoSessionViewController {
    UILabel *_statusLabel;
    UIImageView *_qrView;
    UIButton *_sessionButton;
    NSString *_sessionPIN;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.systemBackgroundColor;

    UILabel *title = [UILabel new];
    title.text = @"OpenHC Demo";
    title.font = [UIFont preferredFontForTextStyle:UIFontTextStyleTitle1];
    title.adjustsFontForContentSizeCategory = YES;
    title.numberOfLines = 0;

    _statusLabel = [UILabel new];
    _statusLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleBody];
    _statusLabel.adjustsFontForContentSizeCategory = YES;
    _statusLabel.numberOfLines = 0;
    _statusLabel.accessibilityIdentifier = @"demo.status";

    _qrView = [UIImageView new];
    _qrView.backgroundColor = UIColor.secondarySystemBackgroundColor;
    _qrView.contentMode = UIViewContentModeScaleAspectFit;
    _qrView.layer.minificationFilter = kCAFilterNearest;
    _qrView.layer.magnificationFilter = kCAFilterNearest;
    _qrView.isAccessibilityElement = YES;
    _qrView.accessibilityIdentifier = @"demo.qr";
    [_qrView.widthAnchor constraintEqualToConstant:192].active = YES;
    [_qrView.heightAnchor constraintEqualToAnchor:_qrView.widthAnchor].active = YES;

    _sessionButton = [UIButton buttonWithType:UIButtonTypeSystem];
    _sessionButton.configuration = [UIButtonConfiguration filledButtonConfiguration];
    _sessionButton.accessibilityIdentifier = @"demo.session";
    [_sessionButton.heightAnchor constraintGreaterThanOrEqualToConstant:44].active = YES;
    [_sessionButton addTarget:self action:@selector(sessionTapped) forControlEvents:UIControlEventTouchUpInside];

    UIStackView *stack = [[UIStackView alloc] initWithArrangedSubviews:@[title, _statusLabel, _qrView, _sessionButton]];
    stack.axis = UILayoutConstraintAxisVertical;
    stack.alignment = UIStackViewAlignmentCenter;
    stack.spacing = 16;
    stack.translatesAutoresizingMaskIntoConstraints = NO;

    UIScrollView *scrollView = [UIScrollView new];
    scrollView.translatesAutoresizingMaskIntoConstraints = NO;
    [scrollView addSubview:stack];
    [self.view addSubview:scrollView];
    UILayoutGuide *safe = self.view.safeAreaLayoutGuide;
    UILayoutGuide *content = scrollView.contentLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[
        [scrollView.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor],
        [scrollView.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor],
        [scrollView.topAnchor constraintEqualToAnchor:safe.topAnchor],
        [scrollView.bottomAnchor constraintEqualToAnchor:safe.bottomAnchor],
        [stack.leadingAnchor constraintEqualToAnchor:content.leadingAnchor constant:24],
        [stack.trailingAnchor constraintEqualToAnchor:content.trailingAnchor constant:-24],
        [stack.topAnchor constraintEqualToAnchor:content.topAnchor constant:24],
        [stack.bottomAnchor constraintEqualToAnchor:content.bottomAnchor constant:-24],
        [stack.widthAnchor constraintEqualToAnchor:scrollView.frameLayoutGuide.widthAnchor constant:-48],
    ]];
    [self showIdle];
}

- (void)showIdle {
    _sessionPIN = nil;
    _qrView.image = nil;
    _qrView.accessibilityLabel = @"二维码区域为空";
    _statusLabel.text = @"点击 Start 读取本机信息并生成二维码。";
    UIButtonConfiguration *configuration = _sessionButton.configuration;
    configuration.title = @"Start";
    _sessionButton.configuration = configuration;
}

- (NSString *)startSession {
    NSURL *documents = [NSFileManager.defaultManager URLsForDirectory:NSDocumentDirectory
        inDomains:NSUserDomainMask].firstObject;
    NSURL *identityURL = [documents URLByAppendingPathComponent:@"openhc-identity.json"];
    NSFileHandle *file = identityURL ? [NSFileHandle fileHandleForReadingFromURL:identityURL error:NULL] : nil;
    if (!file) return @"请在文件 App 的 OpenHC Demo 文件夹中放入身份配置。";
    NSData *data = [file readDataUpToLength:4097 error:NULL];
    [file closeFile];
    NSDictionary<NSString *, NSString *> *host = OHCParseDemoHost(data);
    if (!host) return @"身份配置无效，请检查设备名称、车型和版本。";

    uint8_t address[6];
    if (!ohc_owner_read_local_bd_addr(address)) return @"当前 App 无法读取本机蓝牙地址。";

    NSString *pin = [NSString stringWithFormat:@"%06u", (unsigned)arc4random_uniform(1000000)];
    NSString *payload = OHCDemoDevicePayload(host, address, pin);
    UIImage *image = payload ? OHCScanQRCode(payload, 5, NULL) : nil;
    if (!image) return @"生成二维码失败，请检查身份配置。";

    _sessionPIN = pin;
    _qrView.image = image;
    _qrView.accessibilityLabel = @"设备二维码";
    UIButtonConfiguration *configuration = _sessionButton.configuration;
    configuration.title = @"Stop";
    _sessionButton.configuration = configuration;
    return @"设备二维码已生成，供界面验证。";
}

- (void)sessionTapped {
    if (_sessionPIN) {
        [self showIdle];
    } else {
        _statusLabel.text = [self startSession];
    }
    UIAccessibilityPostNotification(UIAccessibilityAnnouncementNotification, _statusLabel.text);
}
@end
