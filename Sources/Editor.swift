import SwiftUI
import AppKit

struct Editor: View {
    @Environment(\.openWindow) var openWindow
    @ObservedObject var store: Store
    @State var title = ""
    enum Mode:String,CaseIterable {case once="Once",daily="Daily / weekly",interval="Every…",monthly="Monthly"}
    @State var mode = Mode.once
    @State var delay:Int? = 15
    @State var date = Date().addingTimeInterval(900)
    @State var start = Calendar.current.date(bySettingHour:9,minute:0,second:0,of:Date())!
    @State var end = Calendar.current.date(bySettingHour:18,minute:0,second:0,of:Date())!
    @State var days = RepeatSchedule.all
    @State var minutes = 60
    @State var monthDay = 1
    var schedule:RepeatSchedule? {
        guard mode != .once else {return nil}
        return RepeatSchedule(days:days,start:RepeatSchedule.minute(start),interval:mode == .interval ? minutes : nil,
                              end:RepeatSchedule.minute(end),monthDay:mode == .monthly ? monthDay : nil)
    }
    var onceTime:Date {ReminderDatePicker.target(date,delay:delay,now:Date())}
    var dayControls:some View {
        VStack(spacing:8) {
            HStack {
                Button("Every day") {days = RepeatSchedule.all}
                Button("Weekdays") {days = RepeatSchedule.weekdays}
                Button("Weekends") {days = [1,7]}
            }
            HStack(spacing:5) {
                ForEach([2,3,4,5,6,7,1],id:\.self) { day in
                    Toggle(Calendar.current.shortWeekdaySymbols[day-1],isOn:Binding(
                        get:{days.contains(day)},set:{on in
                            if on {days.insert(day)} else {days.remove(day)}
                        })).toggleStyle(.button).tint(.teal).controlSize(.small)
                        .accessibilityLabel(Calendar.current.weekdaySymbols[day-1])
                }
            }
        }.frame(maxWidth:.infinity)
    }
    @ViewBuilder var controls:some View {
        Picker("Schedule",selection:$mode) {
            ForEach(Mode.allCases,id:\.self) { Text($0.rawValue).tag($0) }
        }.labelsHidden().pickerStyle(.segmented)
        if let schedule {
            if mode == .monthly {
                Text("Day of the month").font(.callout.bold())
                LazyVGrid(columns:Array(repeating:GridItem(.flexible(),spacing:4),count:8),spacing:4) {
                    ForEach(1...31,id:\.self) { n in
                        Button {
                            monthDay = n
                        } label: {
                            Text(String(n)).monospacedDigit().frame(maxWidth:.infinity,minHeight:23)
                                .background(monthDay == n ? Color.teal.opacity(0.3) : Color.secondary.opacity(0.08),in:RoundedRectangle(cornerRadius:6))
                                .overlay(RoundedRectangle(cornerRadius:6).stroke(monthDay == n ? Color.teal : .clear))
                        }.buttonStyle(.plain).accessibilityLabel("Day \(n)")
                    }
                }
                if monthDay > 28 {Text("Months without this day will be skipped.").font(.caption)}
            } else {dayControls}
            if mode == .interval {
                HStack {
                    Picker("Every",selection:$minutes) {
                        ForEach(Set([1,5,10,15,20,30,45,60,90,120,180,240,minutes]).sorted(),id:\.self) { n in
                            Text(n == 1 ? "1 minute" : "\(n) minutes").tag(n)
                        }
                    }
                    Stepper("Adjust minutes",value:$minutes,in:1...1439).labelsHidden()
                }
                HStack {
                    DatePicker("From",selection:$start,displayedComponents:.hourAndMinute)
                    DatePicker("Until",selection:$end,displayedComponents:.hourAndMinute)
                }
            } else {DatePicker("At",selection:$start,displayedComponents:.hourAndMinute)}
            Text(schedule.summary).font(.callout).foregroundStyle(schedule.problem == nil ? Color.secondary : Color.orange)
                .fixedSize(horizontal:false,vertical:true)
        } else {
            ReminderDatePicker(date:$date,delay:$delay)
        }
    }
    var body: some View {
        VStack(alignment:.leading,spacing:12) {
            HStack {
                Label { Text("Senpai") } icon: { Image(nsImage:NSApp.applicationIconImage).resizable().frame(width:32,height:32) }.font(.title2.bold())
                Spacer()
                Button("Customize") {
                    NSApp.activate(ignoringOtherApps:true)
                    openWindow(id:"customize")
                }
                Button("Test") {NSApp.keyWindow?.orderOut(nil); store.test()}
            }
            TextField("What should I remind you about?",text:$title).textFieldStyle(.roundedBorder)
            controls
            HStack {
                Button("💧 Water preset") {
                    title = "Have you had some water?"
                    mode = .interval
                    days = RepeatSchedule.weekdays
                    minutes = 60
                    start = Calendar.current.date(bySettingHour:9,minute:0,second:0,of:Date())!
                    end = Calendar.current.date(bySettingHour:18,minute:0,second:0,of:Date())!
                }
                Spacer()
                Button("Add reminder") {
                    guard schedule?.problem == nil, schedule != nil || onceTime > Date() else {return}
                    store.items.append(Reminder(title:title,time:schedule == nil ? onceTime : nil,schedule:schedule,last:Int(Date().timeIntervalSince1970/60)))
                    title = ""
                }.buttonStyle(.borderedProminent).tint(.teal)
                .disabled(title.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty || schedule?.problem != nil || (schedule == nil && onceTime <= Date()))
            }
            Divider()
            Text("Reminders · "+String(store.items.count)).font(.headline)
            ScrollView {
                VStack(alignment:.leading,spacing:10) {
                    ForEach(store.items) { r in
                        HStack {
                            VStack(alignment:.leading) {
                                Text(r.title).bold()
                                if let summary = r.schedule?.summary ?? r.cron.flatMap({Cron($0)?.summary}) {Text(summary).font(.caption).foregroundStyle(.secondary)}
                                if let time = r.time {Text(time.formatted(date:.abbreviated,time:.shortened)).font(.caption)}
                            }
                            Spacer()
                            Button {store.items.removeAll{$0.id == r.id}; store.tick()} label:{Image(systemName:"trash")}.help("Delete")
                        }
                    }
                }
            }.frame(height:mode == .monthly ? 88 : 130)
            HStack {
                Text("Local time · Keep Senpai running").font(.caption).foregroundStyle(.secondary)
                Spacer()
                Button("Quit") {NSApp.terminate(nil)}
            }
        }.padding(18).frame(width:410)
    }
}
struct ReminderButton:ButtonStyle {
    let color:Color
    func makeBody(configuration:Configuration)->some View {
        configuration.label.font(.system(size:13,weight:.bold,design:.rounded))
            .foregroundStyle(Color(red:0.04,green:0.09,blue:0.13))
            .frame(width:71,height:28)
            .background(color,in:Capsule())
            .overlay(Capsule().stroke(.white.opacity(0.5),lineWidth:1))
            .contentShape(Capsule())
            .scaleEffect(configuration.isPressed ? 0.94 : 1)
    }
}
