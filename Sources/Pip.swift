import SwiftUI
import AppKit

struct Pip: View {
    let start: TimeInterval
    let still: Bool
    let ink = Color(red:0.06,green:0.12,blue:0.23)
    let mint = Color(red:0.22,green:0.96,blue:0.82)
    var body: some View {
        TimelineView(.animation(minimumInterval:1/30, paused:still)) { context in
            let t = still ? 0 : context.date.timeIntervalSinceReferenceDate - start
            let bob = sin(t*4)
            let blink = t.truncatingRemainder(dividingBy:3.4) > 3.24
            ZStack {
                Ellipse().fill(mint.opacity(0.32)).frame(width:42,height:10).blur(radius:4).offset(y:53)
                Capsule().fill(mint.gradient).frame(width:14,height:18+5*bob).offset(y:38)
                Capsule().fill(.white.gradient).frame(width:44,height:34).offset(y:24)
                Image(systemName:"bolt.fill").foregroundStyle(ink).offset(y:29)
                ForEach([-1,1], id:\.self) { side in
                    Capsule().fill(mint.gradient).frame(width:14,height:24)
                        .rotationEffect(.degrees(side == 1 ? 145+24*sin(t*10) : 25+10*bob),anchor:.bottom)
                        .offset(x:CGFloat(side)*30,y:9)
                }
                Capsule().fill(.white).frame(width:4,height:17).offset(y:-42)
                Circle().fill(.orange.gradient).frame(width:13).shadow(color:.orange,radius:4).offset(y:-51)
                RoundedRectangle(cornerRadius:24).fill(.white.gradient).frame(width:84,height:58)
                RoundedRectangle(cornerRadius:19).fill(ink.gradient).frame(width:72,height:46)
                ForEach([-1,1], id:\.self) { side in
                    Capsule().fill(mint).frame(width:9,height:blink ? 2 : 15)
                        .shadow(color:mint.opacity(0.7),radius:3).offset(x:CGFloat(side)*15,y:-3)
                    Capsule().fill(.pink.opacity(0.85)).frame(width:9,height:4).offset(x:CGFloat(side)*23,y:8)
                }
                Path { path in
                    path.move(to:CGPoint(x:0,y:0))
                    path.addQuadCurve(to:CGPoint(x:12,y:0),control:CGPoint(x:6,y:8))
                }.stroke(mint,style:StrokeStyle(lineWidth:2.5,lineCap:.round)).frame(width:12,height:4).offset(y:9)
            }.rotationEffect(.degrees(4*bob)).offset(y:5*bob)
             .shadow(color:.black.opacity(0.22),radius:4,y:3).frame(width:150,height:150)
        }
    }
}

enum Placement:String,CaseIterable {
    case center="Center", topLeft="Top left", topRight="Top right", bottomLeft="Bottom left", bottomRight="Bottom right"
    var left:Bool {self == .topLeft || self == .bottomLeft}
    func origin(_ f:CGRect)->CGPoint {
        if self == .center {return CGPoint(x:f.midX-150,y:f.midY-165)}
        let top = self == .topLeft || self == .topRight
        return CGPoint(x:left ? f.minX+6 : f.maxX-306,y:top ? f.maxY-342 : f.minY+4)
    }
}
@MainActor final class Pose: ObservableObject {
    @Published var zoom = 1.0
    var left = false
    var right:Bool {left != (snoozed != nil && !arrived)}
    @Published var distance:Double?
    @Published var arrived = false
    @Published var snoozed:Bool?
}
struct Visit:View {
    @ObservedObject var pose:Pose
    let hero:Hero
    let message:String
    let image:NSImage?
    let still:Bool
    let start:Double
    var body:some View {
        VStack(spacing:0) {
            VStack {
                Spacer(minLength:0)
                if pose.arrived {
                    Text(verbatim:pose.snoozed.map { $0 ? "💤  See you in 10 minutes!" : "✨  Arigato!" } ?? message)
                        .font(.system(size:16,weight:.semibold,design:.rounded))
                        .multilineTextAlignment(.center).lineLimit(6).minimumScaleFactor(0.75)
                        .padding(12).frame(maxWidth:276)
                        .background(Color(nsColor:.windowBackgroundColor),in:RoundedRectangle(cornerRadius:16))
                        .shadow(color:.black.opacity(0.24),radius:4,y:2)
                        .transition(.opacity)
                }
            }.frame(height:140)
            Color.clear.frame(height:40)
            if hero.sprite {
                Sprite(hero:hero,distance:pose.distance,right:pose.right,still:still,preview:false,reaction:pose.snoozed)
            } else if hero.walks {
                Walker(hero:hero,distance:pose.distance,right:pose.right,still:still,preview:false)
            } else {
                Avatar(image:hero == .custom ? image : nil,start:start,still:still)
            }
        }.frame(width:300,height:330).scaleEffect(pose.zoom)
    }
}

@MainActor final class Companion {
    private var window:NSPanel?
    private var flight:Timer?
    private var pose = Pose()
    private var home = CGPoint.zero
    private var walking = false
    private var travel = 0.0
    private var still = false
    func hide() {
        flight?.invalidate()
        flight = nil
        window?.orderOut(nil)
        window?.contentView = nil
        window = nil
    }
    func setOpacity(_ opacity:Double) {window?.alphaValue = opacity}
    func show(by card:NSPanel,hero:Hero,image:NSImage?,quote:String,opacity:Double,placement:Placement,animated:Bool) {
        hide()
        pose = Pose()
        walking = hero.walks
        let w = NSPanel(contentRect:NSRect(x:0,y:0,width:300,height:330),styleMask:[.borderless,.nonactivatingPanel],backing:.buffered,defer:false)
        window = w
        setOpacity(opacity)
        w.level = .floating
        w.collectionBehavior = [.canJoinAllSpaces,.fullScreenAuxiliary]
        w.isOpaque = false
        w.backgroundColor = .clear
        w.hasShadow = false
        w.hidesOnDeactivate = false
        w.ignoresMouseEvents = true
        pose.left = placement.left
        still = !animated || NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
        w.contentView = NSHostingView(rootView:Visit(pose:pose,hero:hero,message:quote,image:image,still:still,start:Date.timeIntervalSinceReferenceDate))
        home = CGPoint(x:card.frame.midX-150,y:card.frame.minY-153)
        travel = still || placement == .center ? 0 : (placement.left ? -144 : 144)
        if placement == .center && !still {pose.zoom = 0.08}
        w.setFrameOrigin(CGPoint(x:home.x+travel,y:home.y))
        w.orderFrontRegardless()
        animate(duration:still ? 0 : (walking ? 1.35 : 0.95)) { [weak self] t in
            guard let self else {return}
            self.step(1-t)
            if t >= 1 {
                self.pose.distance = nil
                self.pose.arrived = true
                card.orderFrontRegardless()
            }
        }
    }
    func step(_ fraction:Double) {
        if travel == 0 {
            let u = min(1,max(0,1-fraction))
            pose.zoom = still ? 1 : 0.08 + 0.92*u*u*(3-2*u)
            return
        }
        if walking {pose.distance = abs(travel)*(pose.snoozed == nil ? 1-fraction : fraction)}
        let lift = still || walking ? 0 : 9*abs(sin(fraction*6*Double.pi))
        window?.setFrameOrigin(CGPoint(x:home.x+travel*fraction,y:home.y+lift))
    }
    func respond(_ snooze:Bool,completion:@escaping ()->Void) {
        pose.snoozed = snooze
        pose.arrived = true
        animate(duration:still ? 1.25 : 2.15) { [weak self] t in
            guard let self else {return}
            if t >= 1 {self.hide(); completion(); return}
            if self.still {return}
            if t < 0.6 {
                let beat = min(1,t/0.44)
                let lift = snooze ? -9*sin(beat*Double.pi) : 26*abs(sin(beat*2*Double.pi))*(1-beat)
                self.window?.setFrameOrigin(CGPoint(x:self.home.x,y:self.home.y+lift))
            } else {
                self.pose.arrived = false
                self.step((t-0.6)/0.4)
                self.window?.alphaValue = min(self.window?.alphaValue ?? 1,(1-t)*8)
            }
        }
    }
    func animate(duration:Double,frame:@escaping @MainActor (Double)->Void) {
        flight?.invalidate()
        guard duration > 0 else {frame(1);return}
        let start = ProcessInfo.processInfo.systemUptime
        let timer = Timer(timeInterval:1/60,repeats:true) { timer in
            MainActor.assumeIsolated {
                let t = min(1,(ProcessInfo.processInfo.systemUptime-start)/duration)
                if t >= 1 {timer.invalidate()}
                frame(t)
            }
        }
        flight = timer
        RunLoop.main.add(timer,forMode:.common)
    }
}
