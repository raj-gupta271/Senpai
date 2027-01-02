const visitor = document.querySelector('.visitor');
const bubble = visitor.querySelector('.bubble');
const actions = visitor.querySelector('.actions');
const friend = document.querySelector('#friend');
const choices = [...document.querySelectorAll('#friends button')];
const messages = ['Design review in 5 minutes.', 'Send the project update.', 'Take a little stretch break.', 'Call home before dinner.'];
let current = 0;
let reset;
function show(index) {
  clearTimeout(reset);
  current = index;
  choices.forEach((button, i) => button.setAttribute('aria-pressed', i === index));
  const image = choices[index].querySelector('img');
  friend.src = image.src;
  friend.alt = image.alt;
  actions.hidden = false;
  bubble.textContent = messages[index];
  visitor.className = 'visitor';
  void visitor.offsetWidth;
  visitor.classList.add(index % 2 ? 'walk' : 'grow');
}
function respond(done) {
  actions.hidden = true;
  bubble.textContent = done ? '✨ Arigato!' : '💤 See you in 10 minutes!';
  visitor.className = done ? 'visitor happy' : 'visitor sleepy';
  reset = setTimeout(() => show(current), 3000);
}
choices.forEach((button, index) => button.onclick = () => show(index));
document.querySelector('#done').onclick = () => respond(true);
document.querySelector('#snooze').onclick = () => respond(false);
document.querySelector('#replay').onclick = () => show(current);
show(0);

// The preview is entirely local and never queries device or calendar APIs.
const callButton = document.querySelector('#call');
const priority = document.querySelector('#priority');
let onCall = true;
function updateDelivery() {
  const waiting = onCall && !priority.checked;
  priority.disabled = !onCall;
  document.querySelector('#status').textContent = onCall ? 'On a call' : 'Call ended';
  document.querySelector('#result').textContent = waiting ? 'Waiting until your call ends'
    : priority.checked ? 'Delivered during the call' : 'Delivered after the call';
  document.querySelector('.moment').classList.toggle('waiting', waiting);
  callButton.textContent = onCall ? 'End simulated call' : 'Start simulated call';
}
callButton.onclick = () => {
  onCall = !onCall;
  updateDelivery();
};
priority.onchange = updateDelivery;
updateDelivery();
