import SwiftUI
@main struct CalendarTests {
    @MainActor static func main() {
        let calendar = Calendar.current
        let now = calendar.date(from:DateComponents(year:2028,month:2,day:28,hour:23,minute:56,second:23))!
        for n in [5,15,30,60] {
            let result = ReminderDatePicker.target(now.addingTimeInterval(-600),delay:n,now:now)
            precondition(result.timeIntervalSince(now) == Double(n*60))
            precondition(calendar.component(.day,from:result) == 29)
        }
        let tomorrow = calendar.date(byAdding:.day,value:1,to:now)!
        let chosen = ReminderDatePicker.onDay(tomorrow,keeping:now)
        precondition(calendar.component(.day,from:chosen) == 29)
        precondition(calendar.component(.hour,from:chosen) == 23)
        precondition(calendar.component(.minute,from:chosen) == 56)
        precondition(ReminderDatePicker.target(chosen,delay:nil,now:now) == chosen)
        for first in 1...7 {
            var cal = Calendar(identifier:.gregorian)
            cal.firstWeekday = first
            for month in 1...24 {
                let date = cal.date(from:DateComponents(year:2027,month:month,day:1))!
                let grid = SenpaiCalendar.grid(date,calendar:cal)
                precondition(grid.count == 42 && Set(grid).count == 42)
                precondition(cal.component(.weekday,from:grid[0]) == first)
                let displayed = grid.filter{cal.isDate($0,equalTo:date,toGranularity:.month)}
                precondition(displayed.count == cal.range(of:.day,in:.month,for:date)!.count)
            }
        }
        let gregorian = Calendar(identifier:.gregorian)
        func day(_ year:Int,_ month:Int,_ day:Int)->Date {
            gregorian.date(from:DateComponents(year:year,month:month,day:day))!
        }
        let today = day(2027,12,12)
        let feb = SenpaiCalendar.jump(from:day(2028,2,29),toYear:day(2029,1,1),now:today,calendar:gregorian)
        precondition(feb == day(2029,2,1))
        let back = SenpaiCalendar.jump(from:feb,toYear:today,now:today,calendar:gregorian)
        precondition(back == day(2027,12,1))
        _ = NSApplication.shared
        let start = calendar.dateInterval(of:.year,for:Date())!.start
        let future = calendar.date(byAdding:.year,value:42,to:start)!
        var picked:Date?
        let years = NSHostingView(rootView:YearList(selected:future){ picked = $0 }.frame(width:300,height:224))
        let window = NSWindow(contentRect:NSRect(x:0,y:0,width:300,height:224),styleMask:.borderless,backing:.buffered,defer:false)
        window.contentView = years
        years.layoutSubtreeIfNeeded()
        RunLoop.main.run(until:Date().addingTimeInterval(0.15))
        func scrollView(_ view:NSView)->NSScrollView? {
            if let scroll = view as? NSScrollView {return scroll}
            return view.subviews.compactMap(scrollView).first
        }
        let scroll = scrollView(years)!
        let grid = scroll.documentView!
        let buttons = grid.subviews.compactMap{$0 as? NSButton}
        print("Year list",scroll.documentVisibleRect,buttons.count)
        precondition(scroll.hasVerticalScroller && !scroll.autohidesScrollers && scroll.scrollerStyle == .legacy)
        precondition(scroll.documentVisibleRect.contains(buttons[42].frame))
        grid.scroll(.zero)
        precondition(scroll.documentVisibleRect.contains(buttons[0].frame))
        buttons[0].performClick(nil)
        precondition(picked == start)
        grid.scroll(NSPoint(x:0,y:560))
        buttons[30].performClick(nil)
        precondition(picked == calendar.date(byAdding:.year,value:30,to:start))
        let editor = Editor(store:Store())
        let view = NSHostingView(rootView:editor)
        print("Editor size",view.fittingSize)
        precondition(view.fittingSize.width <= 411)
        print("Calendar checks passed")
    }
}
