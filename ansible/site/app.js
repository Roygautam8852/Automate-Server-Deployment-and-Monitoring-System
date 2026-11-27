// Live Clock Display
function updateClock() {
  const clockElement = document.getElementById('live-time');
  if (clockElement) {
    const now = new Date();
    clockElement.textContent = now.toUTCString();
  }
}
setInterval(updateClock, 1000);
updateClock();

// Toggle Specs Drawer
function toggleDetails() {
  const drawer = document.getElementById('tech-specs');
  if (drawer) {
    drawer.classList.toggle('hidden');
  }
}

// Latency Ping Test
function simulatePing() {
  const startTime = performance.now();
  fetch(window.location.href, { cache: 'no-store' })
    .then(response => {
      const endTime = performance.now();
      const latency = Math.round(endTime - startTime);
      alert(`[Nagios/HTTP Ping Simulation]\nTarget: ${window.location.host}\nResponse: HTTP ${response.status} OK\nRound-trip latency: ${latency} ms\n\nNginx server is healthy and responding!`);
    })
    .catch(err => {
      alert(`Connection check failed: ${err.message}`);
    });
}
