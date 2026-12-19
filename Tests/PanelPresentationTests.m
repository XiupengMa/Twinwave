#import "../Sources/PanelPresentation.h"
#include <assert.h>

static NSDictionary *window(CGRect rect, int pid, int layer, double alpha) {
    return @{(__bridge NSString *)kCGWindowBounds:CFBridgingRelease(CGRectCreateDictionaryRepresentation(rect)),
             (__bridge NSString *)kCGWindowOwnerPID:@(pid), (__bridge NSString *)kCGWindowLayer:@(layer),
             (__bridge NSString *)kCGWindowAlpha:@(alpha)};
}

int main(void) {
    @autoreleasepool {
        CGRect primary = CGRectMake(0,0,1728,1117);
        CGRect secondary = CGRectMake(-1920,-100,1920,1080);
        NSArray *other = @[window(secondary,42,0,1)];
        assert(!TWHasFullScreenWindow(other, primary, 7));
        assert(TWHasFullScreenWindow(other, secondary, 7));
        assert(!TWHasFullScreenWindow(other, secondary, 42));
        assert(!TWHasFullScreenWindow(@[window(primary,30,-1,1), window(primary,30,0,0),
                                       window(primary,30,20,1),window(primary,30,23,1),
                                       window(primary,30,NSMainMenuWindowLevel,1)], primary, 7));
        assert(!TWHasFullScreenWindow(@[window(CGRectMake(0,24,1728,1093),42,0,1)], primary, 7));
        assert(!TWHasFullScreenWindow(@[window(CGRectMake(0,0,1728,1040),42,0,1)], primary, 7));
        assert(TWHasFullScreenWindow(@[window(CGRectMake(3,4,300,75),2,3,1),
                                      window(primary,42,0,1)], primary, 7));
        assert(!TWHasFullScreenWindow(@[@{}], primary, 7));
        assert(!TWHasFullScreenWindow(@[], CGRectZero, 7));
        NSRect display = NSMakeRect(-1920,137,1920,1080);
        NSRect visible = NSMakeRect(-1920,217,1920,976); // 80 pt Dock and 24 pt menu bar
        NSRect launch = TWPlacementBounds(display,visible,NO,YES,NO);
        assert(TWPanelY(display,launch,12,62)==NSMinY(visible));
        assert(NSEqualRects(TWPlacementBounds(display,visible,NO,NO,NO),display));
        for (int raised=0; raised<2; ++raised) {
            NSRect dragged = TWPlacementBounds(display,visible,YES,raised,NO);
            assert(TWPanelY(display,dragged,-25,62)==NSMinY(display));
            assert(TWPanelY(display,dragged,1200,62)==NSMaxY(display)-62);
            for (int offset=0; offset<=80; ++offset) {
                CGFloat y = NSMinY(display)+offset;
                assert(TWPanelY(display,dragged,offset,62)==y);
                TWFullScreenState state = {0};
                TWTuck(&state,display,NSMakeRect(-1900,y,338,62));
                assert(NSMinY(TWTabFrame(state,display,62))==y);
                NSRect revealed = TWPlacementBounds(display,visible,YES,YES,YES);
                assert(TWPanelY(display,revealed,state.bottom,62)==y);
            }
        }
        assert(!TWNearRight(NSMakeRect(-1800,700,350,62),display));
        assert(TWNearRight(NSMakeRect(-450,250,250,62),display));
        for (int side=0; side<2; ++side) {
            NSRect panel = NSMakeRect(side ? -440 : -1812,526,335,62);
            NSRect opposite = NSMakeRect(side ? -1812 : -440,640,205,62);
            TWFullScreenState edge = {0};
            TWTuck(&edge,display,panel);
            NSRect tab = TWTabFrame(edge,display,NSHeight(panel));
            assert(NSContainsRect(display,tab) && NSMinY(tab)==NSMinY(panel));
            assert(side ? NSMaxX(tab)==NSMaxX(display) : NSMinX(tab)==NSMinX(display));
            assert(tab.size.width==14 && tab.size.height==NSHeight(panel));
            assert(NSEqualRects(TWSlideFrame(panel,tab,0), panel));
            assert(NSEqualRects(TWSlideFrame(panel,tab,1), tab));
            CGFloat lastWidth = NSWidth(panel);
            for (int step=1; step<=20; step++) {
                NSRect frame = TWSlideFrame(panel,tab,step/20.);
                assert(NSMinY(frame)==NSMinY(panel) && NSHeight(frame)==62);
                assert(NSWidth(frame)<lastWidth && NSContainsRect(display,frame));
                lastWidth = NSWidth(frame);
                NSRect reveal = TWSlideFrame(tab,panel,step/20.);
                assert(NSMinY(reveal)==NSMinY(panel) && NSHeight(reveal)==62);
            }
            NSRect shorter = NSMakeRect(220,-400,1200,400);
            NSRect clamped = TWTabFrame(edge,shorter,62);
            assert(NSContainsRect(shorter,clamped) && NSMaxY(clamped)==NSMaxY(shorter));
            for (int names=0; names<2; ++names) for (int floatPanel=0; floatPanel<2; ++floatPanel) {
                TWFullScreenState state = {0};
                BOOL expanded = names, raised = floatPanel;
                assert(TWTransition(&state, YES, display, panel, &expanded, &raised));
                assert(state.tucked && state.active && state.right==side);
                assert(!TWTransition(&state, YES, display, opposite, &expanded, &raised));
                assert(state.right==side && state.tucked && NSEqualRects(TWTabFrame(state,display,62),tab));
                // Temporary reveal and name toggling must not overwrite either saved flag.
                state.tucked = NO; expanded = !names; raised = !floatPanel;
                assert(!TWTransition(&state, YES, display, panel, &expanded, &raised));
                assert(!state.tucked);
                assert(TWTransition(&state, NO, display, panel, &expanded, &raised));
                assert(expanded==names && raised==floatPanel && !state.tucked && !state.active);
                assert(!TWTransition(&state, NO, display, panel, &expanded, &raised));
                assert(TWTransition(&state, YES, display, opposite, &expanded, &raised));
                assert(state.tucked && state.right!=side);
            }
        }
        puts("Panel presentation tests passed.");
    }
    return 0;
}
