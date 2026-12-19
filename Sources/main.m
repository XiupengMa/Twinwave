#import "Panel.h"

static NSString *const TWIntroduced = @"hasOpenedAudioPanel";

@interface AppDelegate : NSObject <NSApplicationDelegate, NSWindowDelegate>
@property TWAudio *audio;
@property TWPanelController *controller;
@property NSWindow *welcome;
@end

@implementation AppDelegate
- (void)applicationDidFinishLaunching:(NSNotification *)note {
    if ([NSUserDefaults.standardUserDefaults boolForKey:TWIntroduced]) {
        [self openPanel:nil];
    } else {
        [self showWelcome];
    }
}

- (void)showWelcome {
    if (!_welcome) {
        _welcome = [[NSWindow alloc] initWithContentRect:NSMakeRect(0, 0, 420, 300)
            styleMask:NSWindowStyleMaskTitled | NSWindowStyleMaskClosable
            backing:NSBackingStoreBuffered defer:NO];
        _welcome.delegate = self;
        _welcome.title = @"Twinwave";
        _welcome.releasedWhenClosed = NO;
        _welcome.restorable = NO;
        _welcome.level = NSFloatingWindowLevel;
        _welcome.collectionBehavior = NSWindowCollectionBehaviorMoveToActiveSpace |
                                      NSWindowCollectionBehaviorFullScreenAuxiliary;
        NSImageView *icon = [NSImageView imageViewWithImage:NSApp.applicationIconImage];
        icon.imageScaling = NSImageScaleProportionallyUpOrDown;
        [icon.widthAnchor constraintEqualToConstant:72].active = YES;
        [icon.heightAnchor constraintEqualToConstant:72].active = YES;

        NSTextField *title = [NSTextField labelWithString:@"Welcome to Twinwave"];
        title.font = [NSFont systemFontOfSize:22 weight:NSFontWeightBold];
        NSTextField *description = [NSTextField wrappingLabelWithString:
            @"Watch audio levels and switch devices in a floating panel. Drag it to move it. In full screen, click the arrow at the edge of the display to bring it back."];
        description.alignment = NSTextAlignmentCenter;
        description.preferredMaxLayoutWidth = 348;
        NSTextField *privacy = [NSTextField wrappingLabelWithString:
            @"Allow audio access when prompted. Twinwave measures levels without saving or uploading audio."];
        privacy.alignment = NSTextAlignmentCenter;
        privacy.font = [NSFont systemFontOfSize:NSFont.smallSystemFontSize];
        privacy.textColor = NSColor.secondaryLabelColor;
        privacy.preferredMaxLayoutWidth = 348;

        NSButton *start = [NSButton buttonWithTitle:@"Show Audio Panel" target:self action:@selector(openPanel:)];
        start.keyEquivalent = @"\r";
        start.controlSize = NSControlSizeLarge;
        NSStackView *stack = [NSStackView stackViewWithViews:@[icon, title, description, privacy, start]];
        stack.orientation = NSUserInterfaceLayoutOrientationVertical;
        stack.alignment = NSLayoutAttributeCenterX;
        stack.spacing = 12;
        stack.translatesAutoresizingMaskIntoConstraints = NO;
        NSView *content = _welcome.contentView;
        [content addSubview:stack];
        [NSLayoutConstraint activateConstraints:@[
            [description.widthAnchor constraintEqualToConstant:348],
            [privacy.widthAnchor constraintEqualToConstant:348],
            [stack.centerXAnchor constraintEqualToAnchor:content.centerXAnchor],
            [stack.topAnchor constraintEqualToAnchor:content.topAnchor constant:20],
            [content.bottomAnchor constraintEqualToAnchor:stack.bottomAnchor constant:24]
        ]];
        [_welcome setContentSize:NSMakeSize(420, ceil(content.fittingSize.height))];
    }
    [_welcome center];
    [NSApp activate];
    [_welcome makeKeyAndOrderFront:nil];
    [_welcome orderFrontRegardless];
}

- (void)openPanel:(id)sender {
    if (_controller) { [_controller reveal]; return; }
    self.audio = [TWAudio new];
    self.controller = [[TWPanelController alloc] initWithAudio:self.audio];
    [self.controller show];
    if (_welcome && self.controller) [self.controller reveal];
    [_welcome orderOut:nil];
    self.welcome = nil;
    [NSUserDefaults.standardUserDefaults setBool:YES forKey:TWIntroduced];
    [self.audio start];
}

- (BOOL)applicationShouldHandleReopen:(NSApplication *)app hasVisibleWindows:(BOOL)visible {
    if (_controller) [_controller reveal];
    else [self showWelcome];
    return NO;
}

- (void)windowWillClose:(NSNotification *)note {
    if (note.object == _welcome && !_controller) [NSApp terminate:nil];
}
- (void)applicationWillTerminate:(NSNotification *)note { [self.audio stop]; }
@end

int main(int argc, const char *argv[]) {
    @autoreleasepool {
        NSApplication *app = NSApplication.sharedApplication;
        [app setActivationPolicy:NSApplicationActivationPolicyAccessory];
        AppDelegate * __attribute__((objc_precise_lifetime)) delegate = [AppDelegate new];
        app.delegate = delegate;
        [app run];
    }
    return 0;
}
