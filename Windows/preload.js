const {contextBridge,ipcRenderer} = require('electron')
contextBridge.exposeInMainWorld('senpai',{
  listen:fn=>ipcRenderer.on('state',(_,data)=>fn(data)),
  edit:(action,data)=>ipcRenderer.send('edit',action,data),
  answer:action=>ipcRenderer.send('answer',action)
})
