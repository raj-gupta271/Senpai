function next(item, now) {
  if (item.repeat === 'Once') return null
  if (item.repeat === 'Interval') {
    const step = item.minutes * 60000
    return item.due + (Math.floor((now - item.due) / step) + 1) * step
  }
  const start = new Date(item.due)
  const date = new Date(now)
  date.setHours(start.getHours(), start.getMinutes(), 0, 0)
  for (let i = 0; i < 65; i++) {
    const day = date.getDay()
    const matches = {Daily:true, Weekdays:day > 0 && day < 6,
      Weekly:day === start.getDay(), Monthly:date.getDate() === start.getDate()}
    if (+date > now && matches[item.repeat]) return +date
    date.setDate(date.getDate() + 1)
  }
  throw Error('Invalid repeat')
}
function resolve(items, item, action, now) {
  if (action === 'snooze') item.snooze = now + 600000
  else {
    delete item.snooze
    const due = next(item, now)
    if (due === null) items.splice(items.indexOf(item), 1)
    else item.due = due
  }
}
module.exports = {next, resolve}
