#import "CRCrashLog.h"
#include <signal.h>
#include <execinfo.h>
#include <fcntl.h>
#include <unistd.h>
#include <stdio.h>

static char gCrashPath[1024];          // C-строки: в обработчике сигнала нельзя пользоваться Foundation
static NSMutableString *gCrumbs;
static NSString *gCrumbPath;
static NSString *gPending;

static NSString *CRDocsDir(void) {
    return NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES)[0];
}

static void CRSignalHandler(int sig) {
    int fd = open(gCrashPath, O_WRONLY | O_CREAT | O_TRUNC, 0644);
    if (fd >= 0) {
        char head[48];
        int n = snprintf(head, sizeof(head), "SIGNAL %d\n", sig);
        write(fd, head, n);
        void *frames[48];
        int cnt = backtrace(frames, 48);
        backtrace_symbols_fd(frames, cnt, fd);
        close(fd);
    }
    signal(sig, SIG_DFL);
    raise(sig);
}

static void CRExceptionHandler(NSException *e) {
    NSString *s = [NSString stringWithFormat:@"EXCEPTION %@\n%@\n%@\n", e.name, e.reason, [e.callStackSymbols componentsJoinedByString:@"\n"]];
    [s writeToFile:[NSString stringWithUTF8String:gCrashPath] atomically:NO encoding:NSUTF8StringEncoding error:NULL];
}

@implementation CRCrashLog

+ (void)install {
    NSString *docs = CRDocsDir();
    NSString *crashPath = [docs stringByAppendingPathComponent:@"crash.log"];
    gCrumbPath = [docs stringByAppendingPathComponent:@"launch.log"];
    strlcpy(gCrashPath, [crashPath fileSystemRepresentation], sizeof(gCrashPath));

    // Что осталось от прошлого запуска?
    NSString *crash = [NSString stringWithContentsOfFile:crashPath encoding:NSUTF8StringEncoding error:NULL];
    NSString *crumbs = [NSString stringWithContentsOfFile:gCrumbPath encoding:NSUTF8StringEncoding error:NULL];
    BOOL died = crumbs.length && [crumbs rangeOfString:@"LAUNCH_OK"].location == NSNotFound;
    BOOL hadError = crumbs && [crumbs rangeOfString:@"ERROR"].location != NSNotFound;
    if (crash.length || died || hadError) {
        NSString *head = crash.length ? crash : (died ? @"Прошлый запуск оборвался без исключения (убит системой или упал в системном коде)\n" : @"Были пойманные ошибки при запуске\n");
        gPending = [NSString stringWithFormat:@"%@\n--- шаги запуска ---\n%@", head, crumbs ?: @"(нет)"];
        [gPending writeToFile:[docs stringByAppendingPathComponent:@"last_crash_report.txt"] atomically:YES encoding:NSUTF8StringEncoding error:NULL];
    }
    [[NSFileManager defaultManager] removeItemAtPath:crashPath error:NULL];
    gCrumbs = [NSMutableString string];
    [gCrumbs writeToFile:gCrumbPath atomically:NO encoding:NSUTF8StringEncoding error:NULL];

    NSSetUncaughtExceptionHandler(&CRExceptionHandler);
    int sigs[] = {SIGSEGV, SIGABRT, SIGBUS, SIGILL, SIGFPE, SIGTRAP};
    for (size_t i = 0; i < sizeof(sigs) / sizeof(sigs[0]); i++) signal(sigs[i], CRSignalHandler);
}

+ (void)breadcrumb:(NSString *)step {
    if (!gCrumbs) return;
    [gCrumbs appendFormat:@"%@\n", step];
    [gCrumbs writeToFile:gCrumbPath atomically:NO encoding:NSUTF8StringEncoding error:NULL];
}

+ (void)launchCompleted { [self breadcrumb:@"LAUNCH_OK"]; }
+ (NSString *)pendingReport { return gPending; }
@end

void CRCrumb(NSString *step) { [CRCrashLog breadcrumb:step]; }
