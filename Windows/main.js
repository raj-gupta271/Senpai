const {app, BrowserWindow, Menu, Tray, ipcMain, screen, nativeImage, dialog} = require('electron')
const fs = require('node:fs')
const path = require('node:path')
const {resolve} = require('./schedule')
const file = path.join(app.getPath('userData'), 'reminders.json')
let state = {items:[], hero:'Pip', position:'Bottom right', opacity:85, motion:true, quotes:''}
let editor, tray, popup, quitting = false
const show = () => { editor?.restore(); editor?.show(); editor?.focus() }
function save() {
  fs.writeFileSync(file + '.tmp', JSON.stringify(state))
  fs.renameSync(file + '.tmp', file)
  editor.webContents.send('state', state)
}
function present(item) {
  if (popup) return
  const {x,y,width,height} = screen.getPrimaryDisplay().workArea
  const center = state.position === 'Center'
  const win = popup = new BrowserWindow({
    width:320,height:300,frame:false,transparent:true,alwaysOnTop:true,
    skipTaskbar:true,resizable:false,show:false,hasShadow:false,
    x:x+(center ? Math.round((width-320)/2) : state.position.endsWith('right') ? width-340 : 20),
    y:y+(center ? Math.round((height-300)/2) : state.position.startsWith('Bottom') ? height-320 : 20),
    webPreferences:{preload:path.join(__dirname,'preload.js')}
  })
  win.setAlwaysOnTop(true,'floating')
  win.once('closed',()=>{popup=null;ipcMain.removeListener('answer',answer)})
  function answer(event, action) {
    if (event.sender !== win.webContents || !['done','snooze'].includes(action)) return
    ipcMain.removeListener('answer',answer)
    if (item && state.items.includes(item)) {
      resolve(state.items,item,action,Date.now())
      save()
    }
    setTimeout(()=>win.destroy(),1100)
  }
  ipcMain.on('answer',answer)
  win.loadFile('popup.html').then(()=>{
    win.webContents.send('state',{...state,items:[],message:item?.title || 'Time for a little break!'})
    win.showInactive()
  })
}
function start() {
  if (fs.existsSync(file)) state = JSON.parse(fs.readFileSync(file,'utf8'))
  const icon = nativeImage.createFromPath(path.join(__dirname,'img/senpai.png'))
  Menu.setApplicationMenu(null)
  editor = new BrowserWindow({width:490,height:730,icon,backgroundColor:'#171522',
    webPreferences:{preload:path.join(__dirname,'preload.js')}})
  editor.on('close',e=>{if (!quitting) {e.preventDefault();editor.hide()}})
  app.on('before-quit',()=>{quitting=true})
  tray = new Tray(icon.resize({width:32}))
  tray.setToolTip('Senpai')
  tray.on('click',show)
  tray.setContextMenu(Menu.buildFromTemplate([{label:'Open Senpai',click:show},
    {label:'Quit',click:()=>app.quit()}]))
  ipcMain.on('edit',(event,action,data)=>{
    if (event.sender !== editor.webContents) return
    if (action === 'add') state.items.push({...data,id:require('node:crypto').randomUUID()})
    if (action === 'remove') state.items = state.items.filter(i=>i.id!==data)
    if (action === 'settings') Object.assign(state,data)
    if (action === 'test') return present()
    save()
  })
  editor.webContents.on('did-finish-load',()=>editor.webContents.send('state',state))
  editor.loadFile('index.html')
  setInterval(()=>{
    const due = state.items.find(i=>(i.snooze ?? i.due)<=Date.now())
    if (due && !popup) present(due)
  },1000)
}
if (!app.requestSingleInstanceLock()) app.quit()
else {
  app.on('second-instance',show)
  app.whenReady().then(start).catch(error=>{dialog.showErrorBox('Senpai',error.message);app.quit()})
}
