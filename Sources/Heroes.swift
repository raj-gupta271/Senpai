import SwiftUI

enum Hero:String,CaseIterable {
    case itachi="Itachi", tsunade="Tsunade", naruto="Naruto", kakashi="Kakashi", pip="Pip", ninja="Kiri", sun="Surya", storm="Bijli", custom="Photo"
    var sprite:Bool {self == .itachi || self == .tsunade || self == .naruto || self == .kakashi}
    var available:Bool {
        guard sprite else {return true}
        return Sprite.frames[self]?.isEmpty == false
    }
    var walks:Bool {self != .pip && self != .custom}
}
struct Walker:View {
    let hero:Hero
    let distance:Double?
    let right:Bool
    let still:Bool
    let preview:Bool
    var body:some View {
        TimelineView(.animation(minimumInterval:1/30,paused:still)) { clock in
            let t = still ? 0 : clock.date.timeIntervalSinceReferenceDate
            Canvas { g,_ in
                let moving = !still && (preview || distance != nil)
                let phase = moving ? (distance ?? (t*108)).truncatingRemainder(dividingBy:72)/72 : 0
                let wave = cos(phase*2*Double.pi)
                let dy = moving ? 3*cos(phase*4*Double.pi) : sin(t*3)*1.4
                let ninja = hero == .ninja, sun = hero == .sun
                let ink = Color(red:0.075,green:0.065,blue:0.16)
                let suit:Color = ninja ? .indigo : sun ? .red : .purple
                let trim:Color = ninja ? .mint : sun ? .yellow : .cyan
                let skin = Color(red:0.77,green:0.43,blue:0.26)
                func oval(_ x:Double,_ y:Double,_ w:Double,_ h:Double,_ c:Color) {
                    g.fill(Path(ellipseIn:CGRect(x:x-w/2,y:y-h/2,width:w,height:h)),with:.color(c))
                }
                func poly(_ pts:[CGPoint],_ c:Color) {
                    var p = Path();p.addLines(pts);p.closeSubpath();g.fill(p,with:.color(c))
                }
                func line(_ pts:[CGPoint],_ w:Double,_ c:Color) {
                    var p = Path();p.addLines(pts)
                    g.stroke(p,with:.color(c),style:StrokeStyle(lineWidth:w,lineCap:.round,lineJoin:.round))
                }
                func pt(_ x:Double,_ y:Double)->CGPoint {CGPoint(x:x,y:y)}
                oval(75,139,75,8,.black.opacity(0.23))
                let tail = 5*sin(t*7)
                if ninja {
                    poly([pt(80,64),pt(117,70),pt(141,58+tail),pt(130,76),pt(144,80+tail),pt(90,82)],trim)
                } else if sun {
                    poly([pt(65,66),pt(93,66),pt(132,125+tail),pt(98,116),pt(53,129)],.orange)
                } else {
                    line([pt(91,36),pt(117,30),pt(129,56+tail),pt(118,79+tail)],22,ink)
                    line([pt(110,30),pt(126,46),pt(120,65+tail)],5,trim)
                }
                for i in 0...1 {
                    let sign:Double = i == 0 ? -1 : 1
                    let u = (phase+Double(i)*0.5).truncatingRemainder(dividingBy:1)
                    let swing = u > 0.5 ? (u-0.5)*2 : 0
                    let x = moving ? 75+(u <= 0.5 ? 72*u-18 : 18*cos(swing*Double.pi)) : 75+sign*12
                    let lift = 13*sin(swing*Double.pi)
                    let leg = [pt(75+sign*6,96+dy),pt((75+x)/2-5-lift*0.65,114+dy-lift/2),pt(x,133-lift)]
                    line(leg,16,ink);line(leg,10,i == 0 ? suit.opacity(0.65) : suit)
                    line([pt(x,134-lift),pt(x-8,134-lift)],11,ink)
                    line([pt(x-4,129-lift),pt(x+4,129-lift)],3,trim)
                }
                g.translateBy(x:0,y:dy)
                oval(75,84,44,49,ink);oval(75,83,38,43,suit)
                line([pt(59,96),pt(91,96)],6,trim)
                for s:Double in [-1,1] {
                    let dx = moving ? s*wave*21 : s*5
                    let arm = [pt(75+s*17,73),pt(75+s*21+dx/2,86),pt(75+s*19+dx,97-abs(dx)*0.45)]
                    line(arm,14,ink);line(arm,9,suit);oval(arm[2].x,arm[2].y,12,12,trim)
                }
                oval(73,41,73,65,ink)
                if ninja {
                    oval(74,15,24,21,ink)
                    line([pt(64,19),pt(85,19)],5,trim)
                    oval(68,43,54,24,skin)
                    line([pt(43,29),pt(99,29)],7,suit)
                } else {
                    oval(69,46,57,46,skin)
                    poly([pt(40,36),pt(56,12),pt(96,20),pt(100,44),pt(68,28),pt(47,40)],ink)
                    poly([pt(43,24),pt(67,31),pt(96,21),pt(69,39)],trim)
                }
                for x:Double in [55,81] {
                    oval(x,45,10,t.truncatingRemainder(dividingBy:3.5)>3.33 ? 2 : 14,ink)
                    if t.truncatingRemainder(dividingBy:3.5)<=3.33 {oval(x-1,42,4,4,.white)}
                }
                if !ninja {line([pt(63,57),pt(68,59),pt(73,57)],2,ink)}
                g.draw(Text(Image(systemName:ninja ? "sparkle" : sun ? "sun.max.fill" : "bolt.fill")).font(.system(size:16)).foregroundColor(trim),at:pt(74,82))
            }.frame(width:150,height:150).scaleEffect(x:right ? -1 : 1,y:1)
        }
    }
}

struct Sprite: View {
    let hero:Hero
    let distance:Double?
    let right:Bool
    let still:Bool
    let preview:Bool
    var reaction:Bool? = nil
    static let frames:[Hero:[NSImage]] = [.itachi:load("itachi",11),.tsunade:load("tsunade",15),.naruto:load("naruto",8),.kakashi:load("kakashi",5)]
    static func load(_ name:String,_ count:Int)->[NSImage] {
        let images = (0..<count).compactMap { i -> NSImage? in
            guard let url = Bundle.main.url(forResource:name+String(i),withExtension:"png") else {return nil}
            return NSImage(contentsOf:url)
        }
        return images.count == count ? images : []
    }
    func index(_ t:Double)->Int {
        let n = hero == .naruto
        if still {return 0}
        if hero == .itachi || hero == .tsunade {
            let itachi = hero == .itachi
            if preview || distance != nil {
                let cycle = itachi ? [1,2,3,4,5,6] : [5,6,7,6]
                return cycle[Int((distance ?? t*108)/12)%cycle.count]
            }
            if let snooze = reaction {
                if snooze { return itachi ? 10 : [12,13,14,13][Int(t*4)%4] }
                let action = itachi ? [7,7,8,8,9,8,7] : [8,9,10,11,10,9,8]
                return action[Int(t*6)%action.count]
            }
            return itachi ? 0 : [0,1,2,1][Int(t*4)%4]
        }
        if preview || distance != nil {
            let cycle = n ? [2,4,3,5] : [0,1,4,1]
            return cycle[Int((distance ?? (t*108))/15)%4]
        }
        if let snooze = reaction {
            if snooze {return n ? 1 : 4}
            return (n ? [6,7,7,6] : [0,2,3,2])[Int(t*6)%4]
        }
        return n && Int(t*2)%8 == 0 ? 1 : 0
    }
    var body:some View {
        TimelineView(.animation(minimumInterval:1/20,paused:still)) { context in
            let t = context.date.timeIntervalSinceReferenceDate
            let i = index(t)
            let run = !still && (preview || distance != nil)
            if let frames = Self.frames[hero], frames.indices.contains(i) {
                Image(nsImage:frames[i]).resizable().interpolation(.none).scaledToFit()
                    .frame(height:122).scaleEffect(x:(right != (hero == .tsunade && run)) ? 1 : -1,y:1)
                    .offset(y:still ? 0 : run ? -4*abs(sin((distance ?? t*108)*Double.pi/30)) : 1.5*sin(t*3))
                    .shadow(color:.black.opacity(0.25),radius:2,y:2).frame(width:150,height:150)
            }
        }
    }
}
