import SwiftUI
import AppKit

#if !TESTING
@main struct Senpai: App {
    @NSApplicationDelegateAdaptor(SingleInstance.self) private var delegate
    let store: Store
    init() {
        SingleInstance.acquire()
        store = Store()
    }
    var body: some Scene {
        Window("Customize Senpai",id:"customize") {Customize(store:store)}
            .windowResizability(.contentSize).defaultLaunchBehavior(.suppressed).restorationBehavior(.disabled)
        MenuBarExtra {Editor(store:store)} label: {Image(nsImage:Brand.menu).accessibilityLabel("Senpai")}.menuBarExtraStyle(.window)
    }
}
#endif
