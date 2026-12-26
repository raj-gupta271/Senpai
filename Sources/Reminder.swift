import Foundation

struct Reminder: Identifiable, Codable {
    var id = UUID()
    var title: String
    var time: Date?
    var cron: String?
    var schedule: RepeatSchedule?
    var last: Int?
    var pending = false
}
