const assert=require('node:assert/strict')
const {next,resolve}=require('./schedule')
const due=+new Date(2027,0,29,10)
for (const [repeat,date] of [['Once',null],['Daily',+new Date(2027,0,30,10)],['Weekdays',+new Date(2027,1,1,10)],['Weekly',+new Date(2027,1,5,10)],['Monthly',+new Date(2027,2,29,10)]]) {
  assert.equal(next({repeat,due},due),date)
}
const item={repeat:'Interval',due,minutes:4}
const items=[item]
resolve(items,item,'snooze',due)
assert.equal(item.snooze,due+600000)
resolve(items,item,'done',item.snooze)
assert.equal(item.due,due+720000)
assert.equal(item.snooze,undefined)
item.repeat='Once'
resolve(items,item,'done',item.due)
assert.equal(items.length,0)
