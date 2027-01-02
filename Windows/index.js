const $ = id => document.getElementById(id)
const {listen,edit} = window.senpai
function defaultTime() {
  const date = new Date(Date.now()+900000)
  $('date').value = new Date(+date-date.getTimezoneOffset()*60000).toISOString().slice(0,16)
}
defaultTime()
$('test').onclick = ()=>edit('test')
$('repeat').onchange = ()=>{
  $('interval').hidden = $('minutes').disabled = $('repeat').value !== 'Interval'
}
$('repeat').onchange()
document.querySelector('form').onsubmit = event=>{
  event.preventDefault()
  const title = $('message').value.trim()
  const date = new Date($('date').value)
  const repeat = $('repeat').value
  if (!title || !(+date>Date.now())) return alert('Enter a message and choose a future time.')
  if (repeat==='Weekdays' && [0,6].includes(date.getDay())) return alert('Choose a weekday to start.')
  edit('add',{title,due:+date,repeat,minutes:Number($('minutes').value)})
  $('message').value=''
  $('list').parentElement.open=true
  defaultTime()
}
for (const key of ['hero','opacity','position','motion','quotes']) {
  $(key).onchange = ()=>edit('settings',{[key]:key==='motion' ? $(key).checked : $(key).value})
}
$('photo').onchange = async ()=>{
  const file = $('photo').files[0]
  if (!file) return
  try {
    const img = await createImageBitmap(file)
    const canvas = document.createElement('canvas')
    const scale = Math.min(1,450/Math.max(img.width,img.height))
    canvas.width = Math.max(1,img.width*scale)
    canvas.height = Math.max(1,img.height*scale)
    canvas.getContext('2d').drawImage(img,0,0,canvas.width,canvas.height)
    edit('settings',{hero:'Custom',photo:canvas.toDataURL()})
  } catch { alert('Please choose a valid image.') }
}
listen(state=>{
  for (const key of ['hero','opacity','position','quotes']) {
    if (document.activeElement!==$(key)) $(key).value=state[key]
  }
  $('motion').checked=state.motion
  $('preview').src=state.hero==='Custom'?state.photo:'img/'+state.hero+'.png'
  $('count').textContent='Reminders · '+state.items.length
  $('list').replaceChildren()
  const time = item=>item.snooze ?? item.due
  for (const item of state.items.sort((a,b)=>time(a)-time(b))) {
    const row=document.createElement('article')
    const remove=document.createElement('button')
    remove.textContent='Remove'
    remove.onclick=()=>edit('remove',item.id)
    const info=document.createElement('small')
    const repeat=item.repeat==='Interval'?'Every '+item.minutes+' min':item.repeat
    info.textContent=(item.snooze?'Snoozed · ':'')+new Date(time(item)).toLocaleString()+' · '+repeat
    row.append(remove,item.title,info)
    $('list').append(row)
  }
})
