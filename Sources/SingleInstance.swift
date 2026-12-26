import SwiftUI
import AppKit

// All copies for this user share one inode. Never unlink it: the kernel
// releases the lock on process exit, including after a crash.
@MainActor final class SingleInstance: NSObject, NSApplicationDelegate {
    private static let reopen = Notification.Name("local.deskchime.mac.activateExisting")
    private static var descriptor: Int32 = -1
    private static var observer: NSObjectProtocol?

    static func acquire() {
        let center = DistributedNotificationCenter.default()
        observer = center.addObserver(forName:reopen, object:nil, queue:.main) { _ in
            Task { @MainActor in activateExisting() }
        }
        do {
            let directory = try FileManager.default.url(for:.applicationSupportDirectory,
                in:.userDomainMask, appropriateFor:nil, create:true).appendingPathComponent("Senpai")
            try FileManager.default.createDirectory(at:directory, withIntermediateDirectories:true,
                attributes:[.posixPermissions:0o700])
            let path = directory.appendingPathComponent("instance.lock").path
            descriptor = Darwin.open(path, O_CREAT | O_RDWR | O_CLOEXEC | O_NOFOLLOW, 0o600)
            guard descriptor >= 0 else {throw NSError(domain:NSPOSIXErrorDomain,code:Int(errno))}
            while flock(descriptor, LOCK_EX | LOCK_NB) != 0 {
                let code = errno
                if code == EINTR {continue}
                guard code == EWOULDBLOCK else {throw NSError(domain:NSPOSIXErrorDomain,code:Int(code))}
                if let observer {center.removeObserver(observer)}
                var owner:pid_t = 0
                let size = MemoryLayout<pid_t>.size
                if pread(descriptor,&owner,size,0) == size, owner > 0, owner != getpid(),
                   let app = NSRunningApplication(processIdentifier:owner),
                   app.bundleIdentifier == Bundle.main.bundleIdentifier {
                    _ = app.activate(options:[])
                }
                center.postNotificationName(reopen, object:nil, userInfo:nil, deliverImmediately:true)
                exit(EXIT_SUCCESS)
            }
            // PID is only an activation hint. flock alone determines ownership.
            var pid = getpid()
            _ = pwrite(descriptor,&pid,MemoryLayout<pid_t>.size,0)
        } catch {
            let alert = NSAlert()
            alert.messageText = "Senpai couldn’t start safely"
            alert.informativeText = "Unable to lock the app for this user. " + error.localizedDescription
            alert.runModal()
            exit(EXIT_FAILURE)
        }
    }

    private static func activateExisting() {
        NSApp.activate(ignoringOtherApps:true)
        if let window = NSApp.windows.first(where: { $0.canBecomeMain && ($0.isVisible || $0.isMiniaturized) }) {
            if window.isMiniaturized {window.deminiaturize(nil)}
            window.makeKeyAndOrderFront(nil)
        }
    }

    func applicationShouldHandleReopen(_ sender:NSApplication, hasVisibleWindows flag:Bool) -> Bool {
        Self.activateExisting()
        return false
    }
}
