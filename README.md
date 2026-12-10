# Autify Web

Landing Flutter Web per Autify. La presentazione illustra il controllo documentale, le scale di valutazione e il confronto tra rilevazioni con dati dimostrativi. La sezione sull’impatto riprende le ipotesi dei tre scenari dello studio costi-benefici v1.3.

## Anteprima locale

```powershell
flutter pub get
flutter run -d chrome
```

Per provare anche il servizio contatti, avvia lo stack Docker dalla radice.

## Attivazione del modulo demo

1. Crea un widget **Managed** in Cloudflare Turnstile e autorizza i domini pubblici su cui sarà servito il sito.
2. Configura un account SMTP con invio autenticato e abilita l’indirizzo mittente nel pannello del provider.
3. Imposta questi valori in un file locale `.env` oppure nelle variabili dello stack. Conserva segreto Turnstile e password SMTP nella configurazione privata.

| Variabile | Valore |
| --- | --- |
| `TURNSTILE_SITE_KEY` | Chiave pubblica del widget |
| `TURNSTILE_SECRET_KEY` | Chiave segreta del widget |
| `TURNSTILE_HOSTNAMES` | Host consentiti, separati da virgola, ad esempio `autify.it,www.autify.it` |
| `SMTP_HOST` | Server di posta del provider |
| `SMTP_PORT` | Porta SMTP, ad esempio `465` o `587` |
| `SMTP_MODE` | `ssl` per TLS implicito oppure `starttls`, secondo il provider |
| `SMTP_USER` e `SMTP_PASSWORD` | Credenziali SMTP |
| `SMTP_FROM` | Mittente autorizzato dal provider |
| `CONTACT_TO` | Casella interna che riceve le richieste |

```powershell
docker compose up -d --build
```

Il sito risponde sulla porta 8085. Per il collaudo del CAPTCHA usa uno degli host autorizzati con HTTPS. Invia una richiesta di prova e controlla che arrivi nella casella interna e che «Rispondi» selezioni l’indirizzo inserito nel modulo. Il server risponde con una conferma solo dopo che SMTP ha accettato il messaggio.

Nginx inoltra le richieste del modulo al servizio privato sulla rete Docker. Per limitare gli invii usa l’indirizzo remoto visibile a Nginx. Se il sito è dietro un proxy esterno, configura gli indirizzi fidati del proxy per conservare la limitazione per singolo visitatore.
