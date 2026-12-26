import SwiftUI
import AppKit

@MainActor enum Brand {
    static let menu:NSImage = {
        let icon = NSImage(size:NSSize(width:18,height:18),flipped:true) { _ in
            NSColor.black.setFill()
            let shape = NSBezierPath()
            shape.move(to:.init(x:3,y:7))
            for (x,y) in [(3,1),(7,3),(11,3),(15,1),(15,7),(16,11),(17,13),(16,14),(2,14),(1,13),(2,11)] {
                shape.line(to:.init(x:x,y:y))
            }
            shape.close()
            shape.windingRule = .evenOdd
            shape.appendRoundedRect(.init(x:4,y:5.5,width:10,height:5.5),xRadius:2.75,yRadius:2.75)
            for x in [6.0,10.0] {shape.appendOval(in:.init(x:x,y:6.6,width:2,height:3.3))}
            shape.fill()
            NSBezierPath(roundedRect:.init(x:6.7,y:15,width:4.6,height:2.2),xRadius:1.1,yRadius:1.1).fill()
            return true
        }
        icon.isTemplate = true
        return icon
    }()
}
