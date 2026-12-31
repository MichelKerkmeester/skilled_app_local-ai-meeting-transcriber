// ───────────────────────────────────────────────────────────────
// MODULE: Headless Presentation Test Support
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// Keeps a test process from opening a browser, an application or a system settings page.
// Tests build real controllers and press real buttons, and a join or a link ends in
// NSWorkspace opening the person's own browser on the Mac the gate runs on. The window
// guard of HeadlessPresentation.m cannot see that: no window of this process is involved.
//
// This file is linked into the test bundle only. A load-time constructor replaces the
// opening methods of NSWorkspace, the login-items settings class method of SMAppService
// and the launch methods of Process before any test runs, so no test can forget to opt in
// and the running app never sees the change. Every ask is recorded with the selector, the
// address and the call stack, printed as one REAL OPEN STOPPED line, and answered as if it
// had succeeded; nothing is opened. SwiftUI's openURL and Link end in the same NSWorkspace
// calls, so they are covered too. A Process that would run /usr/bin/open, directly or
// inside a shell script, is recorded and never launched; any other process runs as it would.

#import "HeadlessPresentation.h"

#import <AppKit/AppKit.h>
#import <objc/runtime.h>
#import <ServiceManagement/ServiceManagement.h>

static BOOL openLockActive = NO;
static NSLock *openLockRecordLock;
static NSMutableArray<NSDictionary<NSString *, id> *> *openLockAsks;

/// The address as one line: scheme, host and path. The query and the fragment are left
/// out, because a signed link carries its token there and the line goes to a log.
static NSString *TranscriberOpenLockAddress(NSURL *url) {
    if (url == nil) {
        return @"(nil)";
    }
    NSString *scheme = url.scheme;
    NSString *host = url.host;
    if (scheme != nil && host != nil && host.length > 0) {
        return [NSString stringWithFormat:@"%@://%@%@", scheme, host, url.path ?: @""];
    }
    if (url.path.length > 0) {
        return url.path;
    }
    return url.absoluteString;
}

/// The suite and test name out of a mangled frame of this target, when the ask comes from
/// a test. The record keeps the whole stack; the printed line only needs the name. The
/// scan runs from the outermost frame in, because the test function stands below the
/// helpers it called, and the app frames of another module are skipped either way.
static NSString *TranscriberOpenLockTestHint(NSArray<NSString *> *stack) {
    for (NSString *frame in [stack reverseObjectEnumerator]) {
        NSRange range = [frame rangeOfString:@"$s"];
        if (range.location == NSNotFound) {
            continue;
        }
        const char *cursor = frame.UTF8String + range.location + 2;
        long moduleLength = 0;
        while (*cursor >= '0' && *cursor <= '9') {
            moduleLength = moduleLength * 10 + (*cursor - '0');
            cursor++;
        }
        if (moduleLength != 16 || strncmp(cursor, "TranscriberTests", 16) != 0) {
            continue;
        }
        cursor += moduleLength;
        long typeLength = 0;
        while (*cursor >= '0' && *cursor <= '9') {
            typeLength = typeLength * 10 + (*cursor - '0');
            cursor++;
        }
        if (typeLength <= 0 || typeLength > 120) {
            continue;
        }
        NSString *type = [[NSString alloc] initWithBytes:cursor length:typeLength encoding:NSUTF8StringEncoding];
        cursor += typeLength;
        // A struct wears V and a class C between its name and its function.
        if (*cursor != 'V' && *cursor != 'C') {
            continue;
        }
        cursor++;
        long functionLength = 0;
        while (*cursor >= '0' && *cursor <= '9') {
            functionLength = functionLength * 10 + (*cursor - '0');
            cursor++;
        }
        if (functionLength <= 0 || functionLength > 120) {
            continue;
        }
        NSString *function = [[NSString alloc] initWithBytes:cursor length:functionLength encoding:NSUTF8StringEncoding];
        if (type != nil && function != nil) {
            return [NSString stringWithFormat:@"%@.%@", type, function];
        }
    }
    return nil;
}

/// Records one ask and prints its line. The answer to the caller is decided by the
/// replacement itself; this only keeps the evidence.
static void TranscriberOpenLockRecord(NSString *selector, NSString *address, NSString *application) {
    NSArray<NSString *> *stack = [NSThread callStackSymbols];
    NSMutableDictionary<NSString *, id> *entry = [NSMutableDictionary dictionary];
    entry[@"selector"] = selector;
    entry[@"url"] = address;
    if (application != nil) {
        entry[@"application"] = application;
    }
    entry[@"stack"] = stack;
    [openLockRecordLock lock];
    [openLockAsks addObject:entry];
    [openLockRecordLock unlock];
    NSMutableString *line = [NSMutableString stringWithFormat:@"REAL OPEN STOPPED %s via %s",
                             address.UTF8String, selector.UTF8String];
    if (application != nil) {
        [line appendFormat:@" opening %s", application.UTF8String];
    }
    NSString *hint = TranscriberOpenLockTestHint(stack);
    if (hint != nil) {
        [line appendFormat:@" in %s", hint.UTF8String];
    }
    fprintf(stderr, "%s\n", line.UTF8String);
}

/// Answers a completion handler the way an open that opened nothing would: no application,
/// no error, on the main queue, so a caller waiting for it neither hangs nor sees a lie.
static void TranscriberOpenLockAnswer(void (^handler)(NSRunningApplication *app, NSError *error)) {
    if (handler == nil) {
        return;
    }
    dispatch_async(dispatch_get_main_queue(), ^{
        handler(nil, nil);
    });
}

static void TranscriberOpenLockReplace(Class cls, SEL selector, id (^makeBlock)(IMP original), BOOL *complete) {
    Method method = class_getInstanceMethod(cls, selector);
    if (method == NULL) {
        fprintf(stderr, "[test host] Open lock incomplete: %s has no %s.\n",
                NSStringFromClass(cls).UTF8String, NSStringFromSelector(selector).UTF8String);
        *complete = NO;
        return;
    }
    IMP original = method_getImplementation(method);
    method_setImplementation(method, imp_implementationWithBlock(makeBlock(original)));
}

/// Class methods live on the metaclass, so they take their own lookup.
static void TranscriberOpenLockReplaceClassMethod(Class cls, SEL selector, id (^makeBlock)(IMP original), BOOL *complete) {
    Method method = class_getClassMethod(cls, selector);
    if (method == NULL) {
        fprintf(stderr, "[test host] Open lock incomplete: %s has no class method %s.\n",
                NSStringFromClass(cls).UTF8String, NSStringFromSelector(selector).UTF8String);
        *complete = NO;
        return;
    }
    IMP original = method_getImplementation(method);
    method_setImplementation(method, imp_implementationWithBlock(makeBlock(original)));
}

/// Whether the class carries its own copy of the selector. A subclass that only inherits
/// a method must not be replaced through the inherited Method, or the replacement would
/// wrap itself and a pass-through would recurse forever.
static BOOL TranscriberOpenLockOwnsSelector(Class cls, SEL selector) {
    unsigned int count = 0;
    Method *methods = class_copyMethodList(cls, &count);
    BOOL owns = NO;
    for (unsigned int index = 0; index < count && !owns; index++) {
        owns = method_getName(methods[index]) == selector;
    }
    free(methods);
    return owns;
}

/// Whether a process would open something: /usr/bin/open itself, or a shell script that
/// calls it, as the permission relaunch does. Any other process is none of this lock's business.
static NSString *TranscriberOpenLockProcessAsk(NSTask *task) {
    NSString *executable = task.executableURL.path;
    if (executable == nil) {
        executable = task.launchPath;
    }
    if (executable == nil) {
        return nil;
    }
    NSArray<NSString *> *arguments = task.arguments ?: @[];
    NSString *command = [NSString stringWithFormat:@"%@ %@", executable, [arguments componentsJoinedByString:@" "]];
    if ([executable isEqualToString:@"/usr/bin/open"]) {
        return command;
    }
    if ([@[@"sh", @"bash", @"zsh"] containsObject:executable.lastPathComponent]) {
        for (NSString *argument in arguments) {
            if ([argument rangeOfString:@"/usr/bin/open"].location != NSNotFound) {
                return command;
            }
        }
    }
    return nil;
}

__attribute__((constructor)) static void TranscriberInstallOpenLock(void) {
    @autoreleasepool {
        openLockRecordLock = [[NSLock alloc] init];
        openLockAsks = [[NSMutableArray alloc] init];
        BOOL complete = YES;
        Class workspace = [NSWorkspace class];
        TranscriberOpenLockReplace(workspace, @selector(openURL:), ^id(IMP original) {
            return ^BOOL(NSWorkspace *shared, NSURL *url) {
                TranscriberOpenLockRecord(@"openURL:", TranscriberOpenLockAddress(url), nil);
                return YES;
            };
        }, &complete);
        TranscriberOpenLockReplace(workspace, @selector(openURL:configuration:completionHandler:), ^id(IMP original) {
            return ^(NSWorkspace *shared, NSURL *url, NSWorkspaceOpenConfiguration *configuration,
                     void (^handler)(NSRunningApplication *app, NSError *error)) {
                TranscriberOpenLockRecord(@"openURL:configuration:completionHandler:",
                                          TranscriberOpenLockAddress(url), nil);
                TranscriberOpenLockAnswer(handler);
            };
        }, &complete);
        TranscriberOpenLockReplace(workspace, @selector(openURLs:withApplicationAtURL:configuration:completionHandler:), ^id(IMP original) {
            return ^(NSWorkspace *shared, NSArray<NSURL *> *urls, NSURL *applicationURL,
                     NSWorkspaceOpenConfiguration *configuration,
                     void (^handler)(NSRunningApplication *app, NSError *error)) {
                NSMutableArray<NSString *> *addresses = [NSMutableArray array];
                for (NSURL *url in urls) {
                    [addresses addObject:TranscriberOpenLockAddress(url)];
                }
                TranscriberOpenLockRecord(@"openURLs:withApplicationAtURL:configuration:completionHandler:",
                                          [addresses componentsJoinedByString:@", "],
                                          TranscriberOpenLockAddress(applicationURL));
                TranscriberOpenLockAnswer(handler);
            };
        }, &complete);
        TranscriberOpenLockReplace(workspace, @selector(openApplicationAtURL:configuration:completionHandler:), ^id(IMP original) {
            return ^(NSWorkspace *shared, NSURL *applicationURL, NSWorkspaceOpenConfiguration *configuration,
                     void (^handler)(NSRunningApplication *app, NSError *error)) {
                TranscriberOpenLockRecord(@"openApplicationAtURL:configuration:completionHandler:",
                                          TranscriberOpenLockAddress(applicationURL), nil);
                TranscriberOpenLockAnswer(handler);
            };
        }, &complete);
        // The Finder is an application too: revealing a file must not jump it forward on the
        // Mac the gate runs on. Swift names the method activateFileViewerSelecting(_:).
        TranscriberOpenLockReplace(workspace, @selector(activateFileViewerSelectingURLs:), ^id(IMP original) {
            return ^(NSWorkspace *shared, NSArray<NSURL *> *fileURLs) {
                NSMutableArray<NSString *> *paths = [NSMutableArray array];
                for (NSURL *url in fileURLs) {
                    [paths addObject:TranscriberOpenLockAddress(url)];
                }
                TranscriberOpenLockRecord(@"activateFileViewerSelectingURLs:",
                                          [paths componentsJoinedByString:@", "], nil);
            };
        }, &complete);
        Class task = [NSTask class];
        // A Process is a private concrete subclass of NSTask, and that subclass overrides
        // the launch methods, so the replacement on NSTask alone never fires. Each class
        // that owns a selector gets it, as NSPanel does for the window ordering guard.
        NSMutableArray<Class> *taskClasses = [NSMutableArray arrayWithObject:task];
        Class concrete = [[[NSTask alloc] init] class];
        if (concrete != Nil && concrete != task) {
            [taskClasses addObject:concrete];
        }
        BOOL launchReplaced = NO;
        for (Class cls in taskClasses) {
            // Only a class that carries its own copy takes the replacement; through an
            // inherited Method it would wrap the replacement and recurse on pass-through.
            if (TranscriberOpenLockOwnsSelector(cls, @selector(launchAndReturnError:))) {
                launchReplaced = YES;
                TranscriberOpenLockReplace(cls, @selector(launchAndReturnError:), ^id(IMP original) {
                    return ^BOOL(NSTask *process, NSError **error) {
                        NSString *ask = TranscriberOpenLockProcessAsk(process);
                        if (ask != nil) {
                            TranscriberOpenLockRecord(@"Process.launchAndReturnError:", ask, nil);
                            if (error != NULL) {
                                *error = nil;
                            }
                            return YES;
                        }
                        return ((BOOL (*)(id, SEL, NSError **))original)(process, @selector(launchAndReturnError:), error);
                    };
                }, &complete);
            }
            if (TranscriberOpenLockOwnsSelector(cls, @selector(launch))) {
                TranscriberOpenLockReplace(cls, @selector(launch), ^id(IMP original) {
                    return ^(NSTask *process) {
                        NSString *ask = TranscriberOpenLockProcessAsk(process);
                        if (ask != nil) {
                            TranscriberOpenLockRecord(@"Process.launch:", ask, nil);
                            return;
                        }
                        ((void (*)(id, SEL))original)(process, @selector(launch));
                    };
                }, &complete);
            }
        }
        if (!launchReplaced) {
            fprintf(stderr, "[test host] Open lock incomplete: no Process class took the launch replacement.\n");
            complete = NO;
        }
        // The login-items settings page opens past NSWorkspace, and the app reaches it
        // without a test guard, so this class method takes the same replacement.
        TranscriberOpenLockReplaceClassMethod([SMAppService class], @selector(openSystemSettingsLoginItems), ^id(IMP original) {
            return ^(id service) {
                TranscriberOpenLockRecord(@"SMAppService.openSystemSettingsLoginItems",
                                          @"System Settings (login items)", nil);
            };
        }, &complete);
        // An incomplete lock answers no proof test, so the planted asks never run without it.
        openLockActive = complete;
    }
}

BOOL TranscriberOpenLockIsActive(void) {
    return openLockActive;
}

NSInteger TranscriberOpenLockAskCount(void) {
    [openLockRecordLock lock];
    NSInteger count = (NSInteger)openLockAsks.count;
    [openLockRecordLock unlock];
    return count;
}

NSArray<NSDictionary<NSString *, id> *> *TranscriberOpenLockAsks(void) {
    [openLockRecordLock lock];
    NSArray<NSDictionary<NSString *, id> *> *asks = [openLockAsks copy];
    [openLockRecordLock unlock];
    return asks;
}
