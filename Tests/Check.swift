import SwiftUI
import AppKit
@main struct Check {
 @MainActor static func main() throws {
    let app = NSApplication.shared
    let store = Store()
    assert(lines("  hey  \n \n there ") == ["hey","there"])
    let url = URL(fileURLWithPath:"sample.tiff")
    let sample = NSImage(size:NSSize(width:384,height:384))
    sample.lockFocus()
    NSColor.white.setFill()
    NSRect(x:0,y:0,width:384,height:384).fill()
    NSImage(named:NSImage.applicationIconName)!.draw(in:NSRect(x:52,y:52,width:280,height:280))
    sample.unlockFocus()
    try sample.tiffRepresentation!.write(to:url)
    store.picture = thumbnail(url)
    store.preparePicture()
    let limit = Date().addingTimeInterval(20)
    while store.processing && Date() < limit {RunLoop.main.run(until:Date().addingTimeInterval(0.1))}
    print("Cutout bytes",store.cutout?.count ?? 0)
    if let data = store.cutout, let bitmap = NSBitmapImageRep(data:data) {
        print("alpha",bitmap.hasAlpha, bitmap.colorAt(x:0,y:0)!.alphaComponent)
        store.removeBackground = false
        assert(store.avatar!.size == NSImage(data:store.picture!)!.size)
        store.removeBackground = true
    }
    precondition(store.avatar != nil)
    store.opacity = 0.65
    store.animated = true
    store.placement = .center
    store.hero = .ninja
    store.quotes = "  Hello!  "
    store.test()
    RunLoop.main.run(until:Date().addingTimeInterval(2.8))
    let robot = app.windows.first{$0.isVisible && $0.ignoresMouseEvents && $0.frame.width == 300}!
    precondition(abs(robot.alphaValue-0.65)<0.01)
    store.opacity = 0.4
    precondition(abs(robot.alphaValue-0.4)<0.01 && abs(store.panel!.alphaValue-0.4)<0.01)
    store.opacity = 0.65
    precondition(abs(robot.frame.midX-store.panel!.frame.midX)<2)
    precondition(store.panel!.frame.height == 34)
    store.finish(store.items[0],false)
    precondition(!store.panel!.isVisible && store.responding)
    RunLoop.main.run(until:Date().addingTimeInterval(2.4))
    precondition(!robot.isVisible && !store.responding)
    store.picture = nil; store.cutout = nil
    store.hero = .sun
    store.placement = .topLeft
    store.quotes = ""
    store.test()
    precondition(store.panel!.frame.height == 34 && store.avatar == nil)
    precondition(store.panel!.frame.width == 154)
    RunLoop.main.run(until:Date().addingTimeInterval(1.6))
    precondition(store.panel!.isVisible)
    store.finish(store.items[0],true)
    precondition(!store.items[0].pending && store.items[0].time!.timeIntervalSinceNow > 590)
    RunLoop.main.run(until:Date().addingTimeInterval(2.4))
    precondition(!store.responding && !store.panel!.isVisible)
    store.items = []
    store.placement = .bottomLeft
    store.hero = .sun
    store.test()
    RunLoop.main.run(until:Date().addingTimeInterval(1.6))
    precondition(store.panel!.isVisible)
    store.finish(store.items[0],false)
    RunLoop.main.run(until:Date().addingTimeInterval(2.4))
    store.animated = false
    for place in Placement.allCases {
        store.placement = place
        store.test()
        let p = store.panel!
        precondition(p.isVisible)
        let expected = place.origin(p.screen!.visibleFrame)
        precondition(abs(p.frame.minX-expected.x-73)<2 && abs(p.frame.minY-expected.y-153)<2)
        store.items = []
        store.tick()
    }
    print("passed")
 }
}
