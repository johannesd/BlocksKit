//
//  UIAlertView+BlocksKit.m
//  BlocksKit
//

#import "UIAlertView+BlocksKit.h"
#import "A2DynamicDelegate.h"
#import "NSObject+A2BlockDelegate.h"
#import "NSObject+A2DynamicDelegate.h"

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"

#pragma mark Presenter

/** The root view controller of the alert's window. Follows the app's window, so that showing an alert changes neither
 the orientation nor the status bar. */
@interface BKAlertRootViewController : UIViewController

@property (nonatomic, weak) UIViewController *appViewController;

@end

@implementation BKAlertRootViewController

- (UIInterfaceOrientationMask)supportedInterfaceOrientations
{
	return self.appViewController ? self.appViewController.supportedInterfaceOrientations : [super supportedInterfaceOrientations];
}

- (BOOL)prefersStatusBarHidden
{
	return self.view.window.windowScene.statusBarManager.statusBarHidden;
}

- (UIStatusBarStyle)preferredStatusBarStyle
{
	return self.view.window.windowScene.statusBarManager.statusBarStyle;
}

@end


/** Shows an alert controller in a window of its own. Like a UIAlertView, the alert does not depend on which view
 controllers are currently presented or being dismissed. If the app has no active scene yet, the alert appears as soon
 as there is one. */
@interface BKAlertPresenter : NSObject

@end

@implementation BKAlertPresenter
{
	UIAlertController *_alertController;
	UIWindow *_window;
	__weak UIWindow *_previousKeyWindow;
	id _observer;
}

- (instancetype)initWithAlertController:(UIAlertController *)alertController
{
	if ((self = [super init])) {
		_alertController = alertController;
	}
	return self;
}

- (void)addButtonWithTitle:(NSString *)title style:(UIAlertActionStyle)style index:(NSInteger)index handler:(void (^)(UIAlertView *alertView, NSInteger buttonIndex))block
{
	// The action keeps the presenter alive until the alert was dismissed
	[_alertController addAction:[UIAlertAction actionWithTitle:title style:style handler:^(UIAlertAction *action) {
		[self close];
		if (block) block(nil, index);
	}]];
}

- (UIWindowScene *)activeScene
{
	for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
		if ([scene isKindOfClass:[UIWindowScene class]] && scene.activationState == UISceneActivationStateForegroundActive) {
			return (UIWindowScene *)scene;
		}
	}
	return nil;
}

- (void)show
{
	UIWindowScene *scene = [self activeScene];
	if (scene) {
		[self showInScene:scene];
		return;
	}
	_observer = [[NSNotificationCenter defaultCenter] addObserverForName:UISceneDidActivateNotification object:nil queue:[NSOperationQueue mainQueue] usingBlock:^(NSNotification *notification) {
		if (![notification.object isKindOfClass:[UIWindowScene class]] || !self->_observer) return;
		[[NSNotificationCenter defaultCenter] removeObserver:self->_observer];
		self->_observer = nil;
		[self showInScene:notification.object];
	}];
}

- (void)showInScene:(UIWindowScene *)scene
{
	for (UIWindow *window in scene.windows) {
		if (window.isKeyWindow) _previousKeyWindow = window;
	}
	BKAlertRootViewController *rootViewController = [[BKAlertRootViewController alloc] init];
	rootViewController.appViewController = _previousKeyWindow.rootViewController;

	_window = [[UIWindow alloc] initWithWindowScene:scene];
	_window.windowLevel = UIWindowLevelAlert;
	_window.backgroundColor = [UIColor clearColor];
	_window.rootViewController = rootViewController;
	[_window makeKeyAndVisible];
	[rootViewController presentViewController:_alertController animated:YES completion:nil];
}

- (void)close
{
	_window.hidden = YES;
	_window.rootViewController = nil;
	_window = nil;
	_alertController = nil;
	[_previousKeyWindow makeKeyWindow];
}

@end

#pragma mark Delegate

@interface A2DynamicUIAlertViewDelegate : A2DynamicDelegate <UIAlertViewDelegate>

@end

@implementation A2DynamicUIAlertViewDelegate

- (BOOL)alertViewShouldEnableFirstOtherButton:(UIAlertView *)alertView
{
	BOOL should = YES;
	
	id realDelegate = self.realDelegate;
	if (realDelegate && [realDelegate respondsToSelector:@selector(alertViewShouldEnableFirstOtherButton:)])
		should &= [realDelegate alertViewShouldEnableFirstOtherButton:alertView];
	
	BOOL (^block)(UIAlertView *) = [self blockImplementationForMethod:_cmd];
	if (block)
		should &= block(alertView);
	
	return should;
}

- (void)alertViewCancel:(UIAlertView *)alertView
{
	id realDelegate = self.realDelegate;
	if (realDelegate && [realDelegate respondsToSelector:@selector(alertViewCancel:)])
		[realDelegate alertViewCancel:alertView];
	
	id key = @(alertView.cancelButtonIndex);
	void (^cancelBlock)(void) = (self.handlers)[key];
	if (cancelBlock)
		cancelBlock();
}

- (void)willPresentAlertView:(UIAlertView *)alertView
{
	id realDelegate = self.realDelegate;
	if (realDelegate && [realDelegate respondsToSelector:@selector(willPresentAlertView:)])
		[realDelegate willPresentAlertView:alertView];
	
	void (^block)(UIAlertView *) = [self blockImplementationForMethod:_cmd];
	if (block)
		block(alertView);
}

- (void)didPresentAlertView:(UIAlertView *)alertView
{
	id realDelegate = self.realDelegate;
	if (realDelegate && [realDelegate respondsToSelector:@selector(didPresentAlertView:)])
		[realDelegate didPresentAlertView:alertView];
	
	void (^block)(UIAlertView *) = [self blockImplementationForMethod:_cmd];
	if (block)
		block(alertView);
}

- (void)alertView:(UIAlertView *)alertView willDismissWithButtonIndex:(NSInteger)buttonIndex
{
	id realDelegate = self.realDelegate;
	if (realDelegate && [realDelegate respondsToSelector:@selector(alertView:willDismissWithButtonIndex:)])
		[realDelegate alertView:alertView willDismissWithButtonIndex:buttonIndex];
	
	void (^block)(UIAlertView *, NSInteger) = [self blockImplementationForMethod:_cmd];
	if (block)
		block(alertView, buttonIndex);
}

- (void)alertView:(UIAlertView *)alertView didDismissWithButtonIndex:(NSInteger)buttonIndex
{
	id realDelegate = self.realDelegate;
	if (realDelegate && [realDelegate respondsToSelector:@selector(alertView:didDismissWithButtonIndex:)])
		[realDelegate alertView:alertView didDismissWithButtonIndex:buttonIndex];
	
	void (^block)(UIAlertView *, NSInteger) = [self blockImplementationForMethod:_cmd];
	if (block)
		block(alertView, buttonIndex);
}

- (void)alertView:(UIAlertView *)alertView clickedButtonAtIndex:(NSInteger)buttonIndex
{
	id realDelegate = self.realDelegate;
	if (realDelegate && [realDelegate respondsToSelector:@selector(alertView:clickedButtonAtIndex:)])
		[realDelegate alertView:alertView clickedButtonAtIndex:buttonIndex];
	
	void (^block)(UIAlertView *, NSInteger) = [self blockImplementationForMethod:_cmd];
	if (block)
		block(alertView, buttonIndex);
	
	id key = @(buttonIndex);
	void (^buttonBlock)(void) = (self.handlers)[key];
	if (buttonBlock)
		buttonBlock();
}

@end

#pragma mark - Category

@implementation UIAlertView (BlocksKit)

@dynamic bk_willShowBlock, bk_didShowBlock, bk_willDismissBlock, bk_didDismissBlock, bk_shouldEnableFirstOtherButtonBlock;

+ (void)load
{
	@autoreleasepool {
		[self bk_registerDynamicDelegate];
		[self bk_linkDelegateMethods:@{
			@"bk_willShowBlock": @"willPresentAlertView:",
			@"bk_didShowBlock": @"didPresentAlertView:",
			@"bk_willDismissBlock": @"alertView:willDismissWithButtonIndex:",
			@"bk_didDismissBlock": @"alertView:didDismissWithButtonIndex:",
			@"bk_shouldEnableFirstOtherButtonBlock": @"alertViewShouldEnableFirstOtherButton:"
		}];
	}
}

#pragma mark Convenience

+ (void)bk_showAlertViewWithTitle:(NSString *)title message:(NSString *)message cancelButtonTitle:(NSString *)cancelButtonTitle otherButtonTitles:(NSArray *)otherButtonTitles handler:(void (^)(UIAlertView *alertView, NSInteger buttonIndex))block
{
	// If no buttons were specified, cancel button becomes "Dismiss"
	if (!cancelButtonTitle.length && !otherButtonTitles.count)
		cancelButtonTitle = NSLocalizedString(@"Dismiss", nil);
	
	// UIAlertView is not available in apps that use the scene life cycle, so a UIAlertController is shown instead.
	UIAlertController *alertController = [UIAlertController alertControllerWithTitle:title message:message preferredStyle:UIAlertControllerStyleAlert];
	BKAlertPresenter *presenter = [[BKAlertPresenter alloc] initWithAlertController:alertController];
	NSInteger buttonIndex = 0;

	// As in UIAlertView, the cancel button, if there is one, has index 0
	if (cancelButtonTitle.length) {
		[presenter addButtonWithTitle:cancelButtonTitle style:UIAlertActionStyleCancel index:buttonIndex++ handler:block];
	}
	for (NSString *button in otherButtonTitles) {
		[presenter addButtonWithTitle:button style:UIAlertActionStyleDefault index:buttonIndex++ handler:block];
	}

	[presenter show];
}

#pragma mark Initializers

+ (instancetype)bk_alertViewWithTitle:(NSString *)title
{
	return [self bk_alertViewWithTitle:title message:nil];
}

+ (instancetype)bk_alertViewWithTitle:(NSString *)title message:(NSString *)message
{
	return [[[self class] alloc] bk_initWithTitle:title message:message];
}

- (instancetype)bk_initWithTitle:(NSString *)title message:(NSString *)message
{
	self = [self initWithTitle:title message:message delegate:nil cancelButtonTitle:nil otherButtonTitles:nil];
	if (!self) return nil;

	self.delegate = self.bk_dynamicDelegate;

	return self;
}

#pragma Actions

- (NSInteger)bk_addButtonWithTitle:(NSString *)title handler:(void (^)(void))block
{
	NSAssert(title.length, @"A button without a title cannot be added to the alert view.");
	NSInteger index = [self addButtonWithTitle:title];
	[self bk_setHandler:block forButtonAtIndex:index];
	return index;
}

- (NSInteger)bk_setCancelButtonWithTitle:(NSString *)title handler:(void (^)(void))block
{
	if (!title.length)
		title = NSLocalizedString(@"Cancel", nil);
	NSInteger cancelButtonIndex = [self addButtonWithTitle:title];
	self.cancelButtonIndex = cancelButtonIndex;
	[self bk_setHandler:block forButtonAtIndex:cancelButtonIndex];
	return cancelButtonIndex;
}

#pragma mark Properties

- (void)bk_setHandler:(void (^)(void))block forButtonAtIndex:(NSInteger)index
{
	id key = @(index);
	if (block)
		[self.bk_dynamicDelegate handlers][key] = [block copy];
	else
		[[self.bk_dynamicDelegate handlers] removeObjectForKey:key];
}

- (void (^)(void))bk_handlerForButtonAtIndex:(NSInteger)index
{
	return [self.bk_dynamicDelegate handlers][@(index)];
}

- (void (^)(void))bk_cancelBlock
{
	return [self bk_handlerForButtonAtIndex:self.cancelButtonIndex];
}

- (void)bk_setCancelBlock:(void (^)(void))block
{
	if (block && self.cancelButtonIndex == -1) {
		[self bk_setCancelButtonWithTitle:nil handler:block];
		return;
	}
	
	[self bk_setHandler:block forButtonAtIndex:self.cancelButtonIndex];
}

@end

#pragma clang diagnostic pop
