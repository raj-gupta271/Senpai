const main = document.querySelector('main')
const title = document.querySelector('strong')
const quote = document.querySelector('small')
window.senpai.listen(state=>{
  document.querySelector('img').src=state.hero==='Custom'?state.photo:'img/'+state.hero+'.png'
  title.textContent=state.message
  const lines=state.quotes.split('\n').map(s=>s.trim()).filter(Boolean)
  quote.textContent=lines[Math.floor(Math.random()*lines.length)] || ''
  main.style.opacity=state.opacity/100
  if (state.motion) main.className='animate'
})
for (const button of document.querySelectorAll('button')) button.onclick=()=>{
  window.senpai.answer(button.id)
  title.textContent=button.id==='done'?'Arigato!':'See you in 10 minutes!'
  quote.textContent=''
  document.querySelectorAll('button').forEach(b=>b.hidden=true)
}
