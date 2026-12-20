const PANELS = [
  { id: 'buyer', label: '1. Buyer / NRI App' },
  { id: 'owner', label: '2. Owner / JV' },
  { id: 'advisor', label: '3. Advisor / CP OS' },
  { id: 'academy', label: '4. Academy (LMS)' },
  { id: 'telecaller', label: '5. Telecaller & AI' },
  { id: 'siteops', label: '6. Site Ops' },
  { id: 'legal', label: '7. Legal & Registry' },
  { id: 'builder', label: '8. Builder Admin' },
  { id: 'superadmin', label: '9. Super Admin OS' }
];

let plots = [
  { id: 'P-101', status: 'available', sqft: 1800, rate: 1850 },
  { id: 'P-102', status: 'hold', sqft: 1800, rate: 1850 },
  { id: 'P-103', status: 'available', sqft: 2400, rate: 1950 },
  { id: 'P-104', status: 'sold', sqft: 1800, rate: 1850 },
  { id: 'P-105', status: 'mortgage_locked', sqft: 2100, rate: 1850 },
  { id: 'P-106', status: 'available', sqft: 1800, rate: 1900 }
];

let currentPanel = 'buyer';
const nav = document.getElementById('panelNav');
const content = document.getElementById('panelContent');

function renderNav() {
  nav.innerHTML = PANELS.map(p =>
    `<button class="panel-btn ${p.id === currentPanel ? 'active' : ''}" onclick="switchPanel('${p.id}')">${p.label}</button>`
  ).join('');
}

window.switchPanel = (id) => {
  currentPanel = id;
  renderNav();
  renderPanel();
};

function renderPanel() {
  if (currentPanel === 'buyer') {
    content.innerHTML = `
      <div class="grid">
        <div class="card">
          <h3>Interactive Verified Layout Map <span class="badge badge-green">RERA & LGD Verified</span></h3>
          <p style="font-size:0.85rem;color:#64748B;">Tap any green plot to simulate a time-bound hold request.</p>
          <div class="plot-grid">
            ${plots.map(p => `<div class="plot ${p.status}" onclick="toggleHold('${p.id}')">${p.id}<br><small>${p.status.replace('_',' ')}</small></div>`).join('')}
          </div>
        </div>
        <div class="card">
          <h3>Universal Cost Sheet & Unit Converter</h3>
          <div class="input-row">
            <input id="calcArea" type="number" value="200" placeholder="Area" />
            <select id="calcUnit">
              <option value="9">Sq.Yd / Gaj</option>
              <option value="1">Sq.Ft</option>
              <option value="435.6">Cent</option>
              <option value="1089">Guntha</option>
              <option value="27225">Bigha</option>
              <option value="5445">Kanal</option>
            </select>
            <input id="calcRate" type="number" value="1850" placeholder="Rate / Sq.Ft" />
          </div>
          <div class="input-row">
            <select id="calcGst">
              <option value="0">Open Plot / Ready-to-Move (0% GST)</option>
              <option value="0.01">Affordable Under-Const (1% GST)</option>
              <option value="0.05">Non-Affordable Under-Const (5% GST)</option>
            </select>
            <button class="btn btn-primary" onclick="calculateCost()">Calculate</button>
          </div>
          <div id="calcResult" class="result-box">Click Calculate to see Base Price, GST, Stamp Duty (6% est.), and TDS 194-IA alert.</div>
        </div>
      </div>`;
  } else if (currentPanel === 'academy') {
    content.innerHTML = `
      <div class="grid">
        <div class="card"><h3>Level 1: Foundation <span class="badge badge-navy">PDF + Video</span></h3><p>RERA, LP/DTCP/VMRDA/HMDA approvals, land unit conversions, and ethics quiz (80% pass).</p></div>
        <div class="card"><h3>Level 2: Digital Marketing <span class="badge badge-green">Live Class</span></h3><p>Meta/Google/YouTube lead generation, WhatsApp drips, co-branded poster kits.</p></div>
        <div class="card"><h3>Level 3: Sales & Closing <span class="badge badge-gold">Role-Play</span></h3><p>50+ Buyer Objections, Cost Sheet explanations, and Site Visit psychology.</p></div>
        <div class="card"><h3>Level 4: NRI & Legal Mastery <span class="badge badge-navy">QR Certificate</span></h3><p>Link docs, EC, 1B/7/12, TDS 194-IA, FEMA/PoA. Unlocks High-Ticket NRI Leads.</p></div>
      </div>`;
  } else if (currentPanel === 'advisor') {
    content.innerHTML = `
      <div class="grid">
        <div class="card"><h3>Lead Protection Lock <span class="badge badge-green">45–90 Days Active</span></h3><p>Phone hash + OTP/GPS visit proof prevents lead poaching across all channel partners.</p></div>
        <div class="card"><h3>Commission & Multi-Tier Tree</h3><p>Tracks Advisor → Team Lead → Manager → GM splits, TDS 194H, and clawback rules.</p></div>
      </div>`;
  } else {
    const info = PANELS.find(p => p.id === currentPanel);
    content.innerHTML = `
      <div class="card">
        <h3>${info.label} <span class="badge badge-gold">Module Ready in Blueprint & SQL Schema</span></h3>
        <p style="margin-top:8px;line-height:1.6;">
          This panel is wired to the <strong>BhuVetra Supabase Schema</strong> (<code>supabase/schema.sql</code>) with Role-Based Access Control (RLS), audit logging, and offline-first caching.
          Connect your Supabase URL and Anon Key to enable live sync for <strong>${info.label}</strong>.
        </p>
      </div>`;
  }
}

window.toggleHold = (id) => {
  const plot = plots.find(p => p.id === id);
  if (!plot || plot.status !== 'available') return alert(id + ' is not available for hold.');
  plot.status = 'hold';
  alert(id + ' locked on 24-hour hold countdown (demo).');
  renderPanel();
};

window.calculateCost = () => {
  const area = Number(document.getElementById('calcArea').value || 0);
  const factor = Number(document.getElementById('calcUnit').value || 1);
  const rate = Number(document.getElementById('calcRate').value || 0);
  const gstPct = Number(document.getElementById('calcGst').value || 0);
  const sqft = area * factor;
  const base = sqft * rate;
  const gst = base * gstPct;
  const stamp = base * 0.06;
  const tds = base >= 5000000 ? base * 0.01 : 0;
  const total = base + gst + stamp;
  document.getElementById('calcResult').innerHTML =
    `<strong>Total Area:</strong> ${sqft.toLocaleString('en-IN')} Sq.Ft.<br>` +
    `<strong>Base Price:</strong> ₹${Math.round(base).toLocaleString('en-IN')}<br>` +
    `<strong>GST:</strong> ₹${Math.round(gst).toLocaleString('en-IN')}<br>` +
    `<strong>Stamp Duty (Est. 6%):</strong> ₹${Math.round(stamp).toLocaleString('en-IN')}<br>` +
    `<strong>TDS 194-IA (₹50L+):</strong> ₹${Math.round(tds).toLocaleString('en-IN')}<br>` +
    `<strong>Grand Total (Excl. Reg):</strong> ₹${Math.round(total).toLocaleString('en-IN')}`;
};

document.getElementById('geoDetectBtn').addEventListener('click', () => {
  if (!navigator.geolocation) return alert('Geolocation not supported.');
  navigator.geolocation.getCurrentPosition(
    pos => alert(`GPS Detected: ${pos.coords.latitude.toFixed(4)}, ${pos.coords.longitude.toFixed(4)} — Ready to map to LGD State/District/Mandal/Village.`),
    () => alert('Please allow location permission for Auto-Location Detection.')
  );
});

if ('serviceWorker' in navigator) {
  navigator.serviceWorker.register('sw.js').catch(() => {});
}

renderNav();
renderPanel();
