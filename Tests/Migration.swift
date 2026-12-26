import Foundation
@main struct Migration {
 static func main() throws {
    let json = #"{"id":"96086BAA-CFD8-4BF3-AD93-A6FE9C10139E","title":"Water","cron":"0 9-18 * * 1-5","pending":false}"#
    var item = try JSONDecoder().decode(Reminder.self,from:Data(json.utf8))
    precondition(item.schedule == nil && item.cron != nil)
    item.cron = nil
    item.schedule = RepeatSchedule(days:[2,4],start:540,interval:45,end:1080)
    let decoded = try JSONDecoder().decode(Reminder.self,from:JSONEncoder().encode(item))
    precondition(decoded.schedule?.interval == 45 && decoded.schedule?.days == [2,4])
    print("Saved reminders passed")
 }
}
