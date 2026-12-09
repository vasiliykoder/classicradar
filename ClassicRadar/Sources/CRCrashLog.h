#import <Foundation/Foundation.h>

// Лёгкий crash-репортёр для старых iOS: пишет причину падения (исключение или сигнал + стек)
// и «хлебные крошки» запуска в Documents/. При следующем старте приложение показывает отчёт,
// который можно скопировать и отправить разработчику.
void CRCrumb(NSString *step);          // отметка «дошли до этого шага»

@interface CRCrashLog : NSObject
+ (void)install;                       // вызвать первой строкой в didFinishLaunching
+ (void)breadcrumb:(NSString *)step;   // отметка «дошли до этого шага»
+ (void)launchCompleted;               // запуск успешно завершён
+ (NSString *)pendingReport;           // отчёт о прошлом запуске или nil
@end
