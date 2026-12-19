#pragma once

#import <AppKit/AppKit.h>
#import <CoreGraphics/CoreGraphics.h>

// Screen bounds and window bounds here are both in Quartz global coordinates.
// Only inspect on-screen window geometry, never titles or pixels.
static inline BOOL TWHasFullScreenWindow(NSArray<NSDictionary *> *windows, CGRect display, pid_t ourPID) {
    if (CGRectIsEmpty(display)) return NO;
    for (NSDictionary *window in windows) {
        NSInteger layer = [window[(__bridge NSString *)kCGWindowLayer] integerValue];
        // System overlays can match the entire display even on a normal desktop.
        if (layer != NSNormalWindowLevel ||
            [window[(__bridge NSString *)kCGWindowOwnerPID] intValue] == ourPID) continue;
        NSNumber *alpha = window[(__bridge NSString *)kCGWindowAlpha];
        if (alpha && alpha.doubleValue <= 0.01) continue;
        NSDictionary *bounds = window[(__bridge NSString *)kCGWindowBounds];
        CGRect rect;
        if (!bounds || !CGRectMakeWithDictionaryRepresentation((__bridge CFDictionaryRef)bounds, &rect)) continue;
        // A maximized window below the menu bar or beside the Dock is not full screen.
        if (fabs(CGRectGetMinX(rect)-CGRectGetMinX(display)) <= 1 &&
            fabs(CGRectGetMinY(rect)-CGRectGetMinY(display)) <= 1 &&
            fabs(CGRectGetMaxX(rect)-CGRectGetMaxX(display)) <= 1 &&
            fabs(CGRectGetMaxY(rect)-CGRectGetMaxY(display)) <= 1) return YES;
    }
    return NO;
}

typedef struct {
    BOOL active;
    BOOL tucked;
    BOOL right;
    BOOL wasExpanded;
    BOOL wasRaised;
    CGFloat bottom;
} TWFullScreenState;

static inline BOOL TWNearRight(NSRect panel, NSRect screen) {
    return NSMidX(panel) >= NSMidX(screen);
}

// Keep the default launch position clear of the Dock. A dragged or pinned
// panel may use the entire display, including the space beside the Dock.
static inline NSRect TWPlacementBounds(NSRect screen, NSRect visible, BOOL manual, BOOL raised, BOOL fullScreen) {
    return raised && !manual && !fullScreen ? visible : screen;
}

static inline CGFloat TWPanelY(NSRect screen, NSRect bounds, CGFloat bottom, CGFloat height) {
    CGFloat y = NSMinY(screen) + bottom;
    return MAX(NSMinY(bounds), MIN(y, NSMaxY(bounds)-height));
}

static inline void TWTuck(TWFullScreenState *state, NSRect screen, NSRect panel) {
    state->tucked = YES;
    state->right = TWNearRight(panel,screen);
    state->bottom = NSMinY(panel)-NSMinY(screen);
}

static inline NSRect TWTabFrame(TWFullScreenState state, NSRect screen, CGFloat height) {
    const CGFloat width = 14;
    CGFloat y = TWPanelY(screen,screen,state.bottom,height);
    return NSMakeRect(state.right ? NSMaxX(screen)-width : NSMinX(screen), y, width, height);
}

static inline NSRect TWSlideFrame(NSRect from, NSRect to, CGFloat t) {
    if (t <= 0) return from;
    if (t >= 1) return to;
    CGFloat eased = 1-(1-t)*(1-t)*(1-t);
    return NSMakeRect(NSMinX(from)+(NSMinX(to)-NSMinX(from))*eased, NSMinY(to),
                      NSWidth(from)+(NSWidth(to)-NSWidth(from))*eased, NSHeight(to));
}

// Only transitions change presentation. Repeated observations must not undo a
// click on the tab or overwrite the pre-full-screen device-name selection.
static inline BOOL TWTransition(TWFullScreenState *state, BOOL active, NSRect screen, NSRect panel,
                                BOOL *expanded, BOOL *raised) {
    if (active == state->active) return NO;
    if (active) {
        state->active = YES;
        state->wasExpanded = *expanded;
        state->wasRaised = *raised;
        TWTuck(state,screen,panel);
    } else {
        *expanded = state->wasExpanded;
        *raised = state->wasRaised;
        *state = (TWFullScreenState){0};
    }
    return YES;
}
