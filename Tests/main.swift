import Foundation
let monday = Calendar(identifier:.gregorian).date(from:DateComponents(year:2026,month:12,day:28,hour:9))!
assert(Cron("0 9-18 * * 1-5")!.matches(monday))
assert(!Cron("0 9-18 * * 1-5")!.matches(monday.addingTimeInterval(-86400)))
assert(Cron("*/15 9,10 * * *")!.matches(monday.addingTimeInterval(900)))
assert(!Cron("*/15 * * * *")!.matches(monday.addingTimeInterval(60)))
assert(Cron("60 * * * *") == nil && Cron("*/0 * * * *") == nil)
print("passed")
let water = RepeatSchedule(days:RepeatSchedule.weekdays,start:540,interval:45,end:1080)
for minute in 0..<1440 {
    let d = monday.addingTimeInterval(Double((minute-540)*60))
    precondition(water.matches(d) == (minute >= 540 && minute <= 1080 && (minute-540)%45 == 0))
}
precondition(!water.matches(monday.addingTimeInterval(-86400)))
precondition(RepeatSchedule(days:[2],start:540,end:0).matches(monday))
precondition(RepeatSchedule(days:[],start:540,end:0,monthDay:28).matches(monday))
precondition(RepeatSchedule(days:[],start:540,end:0).problem != nil)
precondition(RepeatSchedule(days:[1],start:540,interval:30,end:530).problem != nil)
print(water.summary,Cron("0 9-18 * * 1-5")!.summary)
