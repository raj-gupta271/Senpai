import Foundation
struct Cron {
    let sets: [Set<Int>]
    let either: Bool
    init?(_ input: String) {
        let parts = input.split(whereSeparator: {$0.isWhitespace})
        guard parts.count == 5 else {return nil}
        var fields = [Set<Int>]()
        for (p, bounds) in zip(parts, [0...59,0...23,1...31,1...12,0...7]) {
            var values = Set<Int>()
            for item in p.split(separator:",",omittingEmptySubsequences:false) {
                let tokens = item.split(separator:"/",omittingEmptySubsequences:false)
                guard tokens.count <= 2, let step = Int(tokens.count == 2 ? String(tokens[1]) : "1"), (1...1000).contains(step) else {return nil}
                var range = bounds
                if tokens[0] != "*" {
                    let ends = tokens[0].split(separator:"-",omittingEmptySubsequences:false)
                    guard ends.count <= 2, tokens.count == 1 || ends.count == 2,
                          let a = Int(ends[0]), let b = Int(ends.last!), bounds.contains(a), bounds.contains(b), a <= b else {return nil}
                    range = a...b
                }
                values.formUnion(stride(from:range.lowerBound,through:range.upperBound,by:step))
            }
            fields.append(values)
        }
        if fields[4].contains(7) {fields[4].insert(0)}
        sets = fields
        either = !parts[2].hasPrefix("*") && !parts[4].hasPrefix("*")
    }
    func matches(_ date: Date) -> Bool {
        let c = Calendar(identifier:.gregorian).dateComponents([.minute,.hour,.day,.month,.weekday],from:date)
        let day = sets[2].contains(c.day!), week = sets[4].contains(c.weekday!-1)
        return sets[0].contains(c.minute!) && sets[1].contains(c.hour!) && sets[3].contains(c.month!) && (either ? day || week : day && week)
    }
}

struct RepeatSchedule: Codable {
    static let weekdays:Set<Int> = [2,3,4,5,6]
    static let all = Set(1...7)
    var days:Set<Int>
    var start:Int
    var interval:Int?
    var end:Int
    var monthDay:Int?

    static func minute(_ date:Date) -> Int {
        let c = Calendar.current.dateComponents([.hour,.minute],from:date)
        return c.hour! * 60 + c.minute!
    }
    static func clock(_ minute:Int) -> String {
        var c = Calendar.current
        c.timeZone = TimeZone(secondsFromGMT:0)!
        let formatter = DateFormatter()
        formatter.timeZone = c.timeZone
        formatter.timeStyle = .short
        return formatter.string(from:Date(timeIntervalSince1970:Double(minute*60)))
    }
    var problem:String? {
        if monthDay == nil && days.isEmpty {return "Choose at least one day."}
        if let interval {
            if interval <= 0 {return "Enter a positive interval."}
            if end <= start {return "Choose an end time later on the same day."}
            if end-start < interval {return "Allow enough time for at least two reminders."}
        }
        return nil
    }
    func matches(_ date:Date)->Bool {
        let c = Calendar.current
        if let monthDay {
            guard c.component(.day,from:date) == monthDay else {return false}
        } else if !days.contains(c.component(.weekday,from:date)) {return false}
        let m = Self.minute(date)
        guard let interval else {return m == start}
        return interval > 0 && m >= start && m <= end && (m-start)%interval == 0
    }
    var summary:String {
        if let problem {return problem}
        let when:String
        if let monthDay {when = "Monthly on day \(monthDay)"}
        else if days == Self.all {when = "Every day"}
        else if days == Self.weekdays {when = "Weekdays"}
        else if days == [1,7] {when = "Weekends"}
        else {when = [2,3,4,5,6,7,1].filter{days.contains($0)}.map{Calendar.current.shortWeekdaySymbols[$0-1]}.joined(separator:", ")}
        guard let interval else {return when + " at " + Self.clock(start)}
        let frequency = interval == 60 ? "Every hour" : interval%60 == 0 ? "Every \(interval/60) hours" : interval == 1 ? "Every minute" : "Every \(interval) minutes"
        return when + " · " + frequency + " · " + Self.clock(start) + " – " + Self.clock(end)
    }
}
extension Cron {
    var summary:String {
        let minutes = sets[1].sorted().flatMap { h in sets[0].sorted().map { h*60+$0 } }
        guard sets[2].count == 31, sets[3].count == 12, !either, let first = minutes.first, let last = minutes.last else {return "Custom repeating schedule"}
        let days = Set(sets[4].filter{$0<7}.map{$0+1})
        let step = minutes.count > 1 ? minutes[1]-first : nil
        if let step, !zip(minutes,minutes.dropFirst()).allSatisfy({$1-$0 == step}) {return "Custom repeating schedule"}
        return RepeatSchedule(days:days,start:first,interval:step,end:last).summary
    }
}
