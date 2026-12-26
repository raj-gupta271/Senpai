import SwiftUI
import AppKit

@MainActor final class Store: ObservableObject {
    @Published var items = (try? JSONDecoder().decode([Reminder].self, from: UserDefaults.standard.data(forKey:"items") ?? Data())) ?? [] {
        didSet { UserDefaults.standard.set(try? JSONEncoder().encode(items),forKey:"items") }
    }
    @Published var hero = Hero(rawValue:UserDefaults.standard.string(forKey:"hero") ?? "").flatMap { $0.available ? $0 : nil } ?? (UserDefaults.standard.data(forKey:"picture") == nil ? .pip : .custom) {
        didSet { UserDefaults.standard.set(hero.rawValue,forKey:"hero") }
    }
    @Published var picture = UserDefaults.standard.data(forKey:"picture") {
        didSet {UserDefaults.standard.set(picture,forKey:"picture")}
    }
    @Published var placement = Placement(rawValue:UserDefaults.standard.string(forKey:"placement") ?? "") ?? .bottomRight {
        didSet {UserDefaults.standard.set(placement.rawValue,forKey:"placement")}
    }
    @Published var animated = UserDefaults.standard.object(forKey:"animated") as? Bool ?? true {
        didSet {UserDefaults.standard.set(animated,forKey:"animated")}
    }
    @Published var opacity = UserDefaults.standard.object(forKey:"companionOpacity") as? Double ?? 0.65 {
        didSet {
            UserDefaults.standard.set(opacity,forKey:"companionOpacity")
            pip.setOpacity(opacity)
            panel?.alphaValue = opacity
        }
    }
    @Published var removeBackground = UserDefaults.standard.object(forKey:"removeBackground") as? Bool ?? true {
        didSet {UserDefaults.standard.set(removeBackground,forKey:"removeBackground")}
    }
    @Published var cutout = UserDefaults.standard.data(forKey:"cutout") {
        didSet {UserDefaults.standard.set(cutout,forKey:"cutout")}
    }
    @Published var processing = false
    func preparePicture() {
        guard let source = picture, removeBackground, cutout == nil, !processing else {return}
        processing = true
        Task {
            let result = await Task.detached(priority:.userInitiated) {isolate(source)}.value
            processing = false
            if picture == source {cutout = result}
            else {preparePicture()}
        }
    }
    var avatar:NSImage? { (removeBackground ? cutout ?? picture : picture).flatMap {NSImage(data:$0)} }
    @Published var quotes = UserDefaults.standard.string(forKey:"quotes") ?? "" {
        didSet {UserDefaults.standard.set(quotes,forKey:"quotes")}
    }
    func test() {
        items.insert(Reminder(title:"Time for a stretch!",time:Date()),at:0)
        tick()
    }
    let pip = Companion()
    var panel: NSPanel?
    var shown: UUID?
    init() {
        preparePicture()
        Timer.scheduledTimer(withTimeInterval:2,repeats:true) { [weak self] _ in
            Task { @MainActor in self?.tick() }
        }
        tick()
    }
    var responding = false
    func tick() {
        guard !responding else {return}
        let now = Date(), minute = Int(now.timeIntervalSince1970/60)
        for i in items.indices {
            var r = items[i]
            if r.last != minute && (r.schedule?.matches(now) ?? r.cron.flatMap {Cron($0)?.matches(now)} ?? false) {
                r.last = minute
                if r.time == nil { r.pending = true }
                items[i] = r
            } else if let t = r.time, t <= now, !r.pending {
                r.pending = true
                items[i] = r
            }
        }
        guard let r = items.first(where:{$0.pending}) else {
            panel?.orderOut(nil)
            pip.hide()
            shown = nil
            return
        }
        guard shown != r.id else {return}
        shown = r.id
        let p = panel ?? NSPanel(contentRect:NSRect(x:0,y:0,width:154,height:34),styleMask:[.borderless,.nonactivatingPanel],backing:.buffered,defer:false)
        let quote = lines(quotes).randomElement()
        let message = r.title + (quote.map { "\n“" + $0 + "”" } ?? "")
        panel = p
        p.alphaValue = opacity
        p.level = .floating
        p.hidesOnDeactivate = false
        p.collectionBehavior = [.canJoinAllSpaces,.fullScreenAuxiliary]
        p.backgroundColor = .clear
        p.isOpaque = false
        p.hasShadow = true
        p.isMovableByWindowBackground = false
        p.contentView = NSHostingView(rootView: HStack(spacing:6) {
            Button("Snooze") {self.finish(r,true)}.buttonStyle(ReminderButton(color:Color(red:1,green:0.71,blue:0.2))).help("Snooze for 10 minutes")
            Button("Done") {self.finish(r,false)}.buttonStyle(ReminderButton(color:Color(red:0.21,green:0.88,blue:0.73)))
        }.frame(width:154,height:34))
        if let screen = NSScreen.screens.first(where:{$0.frame.contains(NSEvent.mouseLocation)}) ?? NSScreen.main {
            let f = screen.visibleFrame
            let origin = placement.origin(f)
            p.setFrameOrigin(NSPoint(x:origin.x+73,y:origin.y+153))
        }
        p.orderOut(nil)
        pip.show(by:p,hero:hero,image:avatar,quote:message,opacity:opacity,placement:placement,animated:animated)
        NSSound(named:"Glass")?.play()
    }
    func finish(_ r:Reminder,_ snooze:Bool) {
        guard !responding, let i = items.firstIndex(where:{$0.id == r.id}) else {return}
        if !snooze && r.schedule == nil && r.cron == nil { items.remove(at:i) }
        else {
            items[i].time = snooze ? Date().addingTimeInterval(600) : nil
            items[i].pending = false
        }
        responding = true
        panel?.orderOut(nil)
        pip.respond(snooze) { [weak self] in
            self?.shown = nil
            self?.responding = false
            self?.tick()
        }
    }
}
