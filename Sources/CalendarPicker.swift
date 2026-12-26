import SwiftUI
import AppKit

// Keep the scroller visible even on Macs that normally hide scroll bars.
struct YearList: NSViewRepresentable {
    let selected: Date
    let choose: (Date)->Void
    private let calendar = Calendar.current
    private var first:Date {calendar.dateInterval(of:.year,for:Date())!.start}
    private var index:Int {max(0,calendar.dateComponents([.year],from:first,to:selected).year ?? 0)}
    private var rows:Int {max(40,index/3+5)}

    final class Coordinator {
        var current:Date?
        var pick:((Date)->Void)?
        @objc func selectYear(_ sender:NSButton) {
            if let date = sender.cell?.representedObject as? Date {pick?(date)}
        }
    }
    func makeCoordinator()->Coordinator {Coordinator()}
    func makeNSView(context:Context)->NSScrollView {
        let scroll = NSScrollView()
        scroll.drawsBackground = false
        scroll.hasVerticalScroller = true
        scroll.scrollerStyle = .legacy
        scroll.autohidesScrollers = false
        scroll.verticalLineScroll = 56
        return scroll
    }
    final class Grid:NSView {
        override var isFlipped:Bool {true}
    }
    func updateNSView(_ scroll:NSScrollView,context:Context) {
        let handler = context.coordinator
        handler.pick = choose
        guard handler.current != selected else {return}
        handler.current = selected
        let grid = Grid(frame:NSRect(x:0,y:0,width:280,height:rows*56))
        for offset in 0..<(rows*3) {
            let value = calendar.date(byAdding:.year,value:offset,to:first)!
            let button = NSButton(title:value.formatted(.dateTime.year()),target:handler,action:#selector(Coordinator.selectYear(_:)))
            button.cell?.representedObject = value
            button.frame = NSRect(x:3+offset%3*93,y:4+offset/3*56,width:87,height:48)
            button.isBordered = false
            button.wantsLayer = true
            button.layer?.cornerRadius = 12
            button.font = .systemFont(ofSize:15,weight:.semibold)
            let active = offset == index
            button.layer?.backgroundColor = active ? NSColor(srgbRed:0.23,green:0.93,blue:0.78,alpha:1).cgColor : NSColor.gray.withAlphaComponent(0.12).cgColor
            button.contentTintColor = active ? .black : .labelColor
            button.setAccessibilitySelected(active)
            grid.addSubview(button)
        }
        scroll.documentView = grid
        let row = min(rows-4,max(0,index/3-1))
        grid.scroll(NSPoint(x:0,y:row*56))
    }
}
struct SenpaiCalendar: View {
    let selected:Date
    let choose:(Date)->Void
    let close:()->Void
    @State private var page:Date?
    @State private var hover:Date?
    private let cal = Calendar.current
    private let mint = Color(red:0.23,green:0.93,blue:0.78)
    private let ink = Color(red:0.11,green:0.08,blue:0.28)
    private var month:Date {cal.dateInterval(of:.month,for:page ?? selected)!.start}
    static func grid(_ date:Date, calendar:Calendar)->[Date] {
        let first = calendar.dateInterval(of:.month,for:date)!.start
        let offset = (calendar.component(.weekday,from:first)-calendar.firstWeekday+7)%7
        return (0..<42).map{calendar.date(byAdding:.day,value:$0-offset,to:first)!}
    }
    enum Panel {case days, months, years}
    @State private var panel = Panel.days
    private var year:Date {cal.dateInterval(of:.year,for:month)!.start}
    static func jump(from date:Date,toYear target:Date,now:Date,calendar:Calendar)->Date {
        let first = calendar.dateInterval(of:.year,for:target)!.start
        let last = calendar.dateInterval(of:.year,for:target)!.end.addingTimeInterval(-1)
        let offset = calendar.dateComponents([.month],from:calendar.dateInterval(of:.year,for:date)!.start,to:date).month ?? 0
        let candidate = min(last,calendar.date(byAdding:.month,value:offset,to:first)!)
        return calendar.dateInterval(of:.month,for:max(candidate,now))!.start
    }
    private func heading(_ kind:Panel,_ title:String)->some View {
        Button {
            hover = nil
            panel = panel == kind ? .days : kind
        } label: {
            HStack(spacing:4) {
                Text(title).font(.system(size:17,weight:.bold,design:.rounded)).lineLimit(1).minimumScaleFactor(0.65)
                Image(systemName:panel == kind ? "chevron.up" : "chevron.down").font(.system(size:9,weight:.bold))
            }.foregroundStyle(panel == kind ? mint : .white).frame(height:36).contentShape(Rectangle())
        }.buttonStyle(.plain).help(kind == .months ? "Choose month" : "Choose year")
    }
    private var choices:some View {
        let count = cal.range(of:.month,in:.year,for:month)!.count
        let rows = (count+2)/3
        return VStack(spacing:8) {
            ForEach(0..<rows,id:\.self) { row in
                HStack(spacing:6) {
                    ForEach(0..<3,id:\.self) { column in
                        let index = row*3+column
                        let value = cal.date(byAdding:.month,value:index,to:year)!
                        let component:Calendar.Component = .month
                        let active = cal.isDate(value,equalTo:month,toGranularity:component)
                        let past = cal.compare(value,to:Date(),toGranularity:component) == .orderedAscending
                        Button {
                            page = value
                            hover = nil
                            panel = .days
                        } label: {
                            Text(value.formatted(.dateTime.month(.abbreviated)))
                                .font(.system(size:15,weight:.semibold,design:.rounded))
                                .foregroundStyle(active ? ink : Color.primary)
                                .frame(width:91,height:rows > 4 ? 40 : 48)
                                .background(active ? mint : hover == value && !past ? Color.teal.opacity(0.18) : Color.secondary.opacity(0.08),in:RoundedRectangle(cornerRadius:12))
                        }.buttonStyle(.plain).disabled(past || index >= count).opacity(index >= count ? 0 : 1)
                            .onHover { inside in if inside {hover = value} else if hover == value {hover = nil} }
                    }
                }
            }
        }.frame(height:249)
    }
    func arrow(_ direction:Int)->some View {
        let base = panel == .days ? month : year
        let target = cal.date(byAdding:panel == .days ? .month : .year,value:direction,to:base)!
        let earliest = cal.dateInterval(of:panel == .days ? .month : .year,for:Date())!.start
        let disabled = direction < 0 && base <= earliest
        let unit = panel == .days ? "month" : "year"
        return Button {
            if panel != .days {page = Self.jump(from:month,toYear:target,now:Date(),calendar:cal)}
            else {page = target}
            hover = nil
        } label: {
            Image(systemName:direction < 0 ? "chevron.backward" : "chevron.forward")
                .font(.system(size:12,weight:.bold)).frame(width:29,height:29)
                .background(.white.opacity(0.14),in:Circle())
        }.buttonStyle(.plain).disabled(disabled).opacity(disabled ? 0.8 : 1)
            .accessibilityLabel((direction < 0 ? "Previous " : "Next ") + unit)
    }
    func cell(_ day:Date)->some View {
        let active = cal.isDate(day,inSameDayAs:selected)
        let today = cal.isDateInToday(day)
        let past = day < cal.startOfDay(for:Date())
        let outside = !cal.isDate(day,equalTo:month,toGranularity:.month)
        return Button {
            choose(day)
            page = day
        } label: {
            Text(day.formatted(.dateTime.day()))
                .font(.system(size:14,weight:active || today ? .bold : .medium,design:.rounded))
                .foregroundStyle(active ? ink : outside || past ? Color.secondary : Color.primary)
                .frame(width:32,height:32)
                .background(active ? mint : hover == day && !past ? Color.teal.opacity(0.16) : Color.clear,in:Circle())
                .overlay(Circle().stroke(today && !active ? Color.teal : .clear,lineWidth:1.5))
                .frame(width:40,height:36).contentShape(Rectangle())
        }.buttonStyle(.plain).disabled(past).opacity(past ? 0.95 : outside && !active ? 0.65 : 1)
            .onHover { inside in if inside {hover = day} else if hover == day {hover = nil} }
            .accessibilityLabel(day.formatted(date:.complete,time:.omitted))
            .accessibilityAddTraits(active ? .isSelected : [])
    }
    var body:some View {
        let days = Self.grid(month,calendar:cal)
        VStack(spacing:0) {
            HStack(spacing:8) {
                Image(nsImage:Brand.menu).renderingMode(.template).foregroundStyle(mint)
                heading(.months,month.formatted(.dateTime.month(.wide)))
                heading(.years,month.formatted(.dateTime.year())).fixedSize()
                Spacer(minLength:0)
                arrow(-1)
                arrow(1)
            }.foregroundStyle(.white).padding(.horizontal,18).frame(height:62)
                .background(LinearGradient(colors:[ink,Color(red:0.29,green:0.19,blue:0.59)],startPoint:.topLeading,endPoint:.bottomTrailing))
            if panel == .days {
                HStack(spacing:2) {
                    ForEach(Array(days.prefix(7)),id:\.self) { day in
                        Text(day.formatted(.dateTime.weekday(.abbreviated))).font(.system(size:11,weight:.semibold,design:.rounded))
                            .foregroundStyle(.secondary).frame(width:40).lineLimit(1).minimumScaleFactor(0.7)
                    }
                }.padding(.top,14).padding(.bottom,6)
                ForEach(0..<6,id:\.self) { row in
                    HStack(spacing:2) {
                        ForEach(0..<7,id:\.self) { column in cell(days[row*7+column]) }
                    }
                }
            } else if panel == .years {
                YearList(selected:year) { target in
                    page = Self.jump(from:month,toYear:target,now:Date(),calendar:cal)
                    hover = nil
                    panel = .months
                }.frame(width:300,height:224).frame(height:249)
            } else { choices }
            Divider().padding(.top,10)
            HStack {
                Button("Today") {panel = .days; page = Date(); choose(Date())}.buttonStyle(.plain).fontWeight(.semibold)
                Spacer()
                Button(action:close) {
                    Text("Done").fontWeight(.semibold).foregroundStyle(ink).padding(.horizontal,18).padding(.vertical,6)
                        .background(mint,in:Capsule())
                }.buttonStyle(.plain).keyboardShortcut(.defaultAction)
            }.padding(.horizontal,20).frame(height:52)
        }.frame(width:324).background(Color(nsColor:.windowBackgroundColor))
    }
}
struct ReminderDatePicker:View {
    @Binding var date:Date
    @Binding var delay:Int?
    @State private var calendarOpen = false
    static func onDay(_ day:Date, keeping time:Date, calendar:Calendar = .current)->Date {
        let parts = calendar.dateComponents([.hour,.minute],from:time)
        return calendar.date(bySettingHour:parts.hour!,minute:parts.minute!,second:0,of:day) ?? day
    }
    static func target(_ date:Date, delay:Int?, now:Date)->Date {
        if let delay {return now.addingTimeInterval(Double(delay)*60)}
        return Calendar.current.dateInterval(of:.minute,for:date)!.start
    }
    var selection:Binding<Date> {
        Binding(get:{Self.target(date,delay:delay,now:Date())},set:{date = $0; delay = nil})
    }
    func choose(_ day:Date) {
        let now = Date()
        let proposed = Self.onDay(day,keeping:selection.wrappedValue)
        date = proposed <= now && Calendar.current.isDateInToday(day) ? max(Calendar.current.startOfDay(for:now),min(now.addingTimeInterval(900),Calendar.current.dateInterval(of:.day,for:now)!.end.addingTimeInterval(-60))) : proposed
        delay = nil
    }
    var body:some View {
        TimelineView(.periodic(from:.now,by:15)) { context in
            let now = context.date
            let selected = Self.target(date,delay:delay,now:now)
            VStack(alignment:.leading,spacing:10) {
                HStack(spacing:6) {
                    ForEach([5,15,30,60],id:\.self) { n in
                        Button {
                            delay = n
                        } label: {
                            Text(n == 60 ? "In 1 hour" : "In \(n) min")
                                .font(.callout.weight(.medium)).frame(maxWidth:.infinity)
                                .padding(.vertical,6)
                                .background(delay == n ? Color.teal.opacity(0.25) : Color.secondary.opacity(0.1),in:Capsule())
                                .overlay(Capsule().stroke(delay == n ? Color.teal : .clear))
                        }.buttonStyle(.plain)
                    }
                }
                HStack {
                    Button("Today") {choose(now)}
                    Button("Tomorrow") {choose(Calendar.current.date(byAdding:.day,value:1,to:now)!)}
                    Spacer()
                    Button {
                        calendarOpen.toggle()
                    } label: {
                        Label(selected.formatted(.dateTime.month(.abbreviated).day().year()),systemImage:"calendar")
                    }.popover(isPresented:$calendarOpen) {
                        SenpaiCalendar(selected:selected,choose:choose,close:{calendarOpen = false})
                            .fixedSize()
                    }
                }
                HStack {
                    DatePicker("Time",selection:selection,displayedComponents:.hourAndMinute)
                        .datePickerStyle(.field)
                    Spacer()
                    if selected <= now {
                        Text("Choose a future time").foregroundStyle(.orange)
                    } else {
                        Text(selected.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day().hour().minute()))
                            .foregroundStyle(.secondary)
                    }
                }.font(.callout)
            }
        }
    }
}
