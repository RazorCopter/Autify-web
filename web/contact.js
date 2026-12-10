const form = document.querySelector("#demo");
const button = form.querySelector("button");
const status = document.querySelector("#status");
let widget;
let token = "";
let pending = false;
let delivered = false;

function show(message, kind = "") {
  status.textContent = message;
  status.dataset.kind = kind;
}

function updateButton() {
  button.disabled = pending || delivered || !token;
}

async function setup() {
  let config;
  try {
    const response = await fetch("./api/contact-config", { cache: "no-store" });
    if (!response.ok) throw new Error("Missing contact configuration");
    config = await response.json();
  } catch {
    show("Il modulo è momentaneamente indisponibile. Riprova più tardi.", "error");
    return;
  }

  try {
    await new Promise((resolve, reject) => {
      const script = document.createElement("script");
      const cleanup = () => {
        window.clearTimeout(timeout);
        delete window.onAutifyTurnstileLoad;
      };
      const fail = () => {
        cleanup();
        script.remove();
        reject(new Error("Turnstile did not load"));
      };
      const timeout = window.setTimeout(fail, 15000);
      window.onAutifyTurnstileLoad = () => {
        cleanup();
        resolve();
      };
      script.src = "https://challenges.cloudflare.com/turnstile/v0/api.js?render=explicit&onload=onAutifyTurnstileLoad";
      script.onerror = fail;
      document.head.append(script);
    });

    widget = turnstile.render("#captcha", {
      sitekey: config.siteKey,
      action: config.action,
      theme: "dark",
      size: document.querySelector("#captcha").clientWidth < 310 ? "compact" : "flexible",
      callback(value) {
        token = value;
        updateButton();
      },
      "expired-callback"() {
        token = "";
        updateButton();
      },
      "error-callback"(code) {
        token = "";
        updateButton();
        console.warn("Turnstile widget error", code);
        show("Verifica di sicurezza non disponibile. Ricarica la pagina per riprovare.", "error");
      },
    });
  } catch {
    show("Impossibile caricare il CAPTCHA. Ricarica la pagina per riprovare.", "error");
  }
}

form.addEventListener("submit", async (event) => {
  event.preventDefault();
  if (!token || pending || delivered) return;
  const fields = Object.fromEntries(new FormData(form));
  fields.token = token;
  pending = true;
  updateButton();
  show("Invio in corso…");
  try {
    const response = await fetch("./api/contact", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(fields),
    });
    const data = await response.json().catch(() => ({}));
    if (response.ok && data.ok === true) {
      delivered = true;
      form.reset();
      form.querySelectorAll("input, textarea").forEach((input) => { input.disabled = true; });
      turnstile.remove(widget);
      show("Richiesta inviata. Ti risponderemo all’indirizzo indicato.", "success");
      return;
    }
    if (response.status === 403) {
      show("Verifica scaduta. Completa il CAPTCHA e riprova.", "error");
    } else if (response.status === 429) {
      show("Hai fatto troppi tentativi. Attendi un minuto e riprova.", "error");
    } else {
      show("Invio non riuscito. I campi sono ancora compilati, puoi riprovare.", "error");
    }
  } catch {
    show("Connessione interrotta. Verifica la rete prima di riprovare.", "error");
  } finally {
    token = "";
    pending = false;
    updateButton();
    if (!delivered) turnstile.reset(widget);
  }
});

setup();
