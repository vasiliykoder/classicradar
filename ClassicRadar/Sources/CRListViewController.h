#import <UIKit/UIKit.h>
// Список самолётов. embedded=YES — когда встроен в экран карты
@interface CRListViewController : UIViewController <UITableViewDataSource, UITableViewDelegate>
@property (nonatomic, assign) BOOL embedded;
- (void)refreshTheme;
@end
