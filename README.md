# 🛡️ SPF, DKIM & DMARC: Guida per Blue Team e Recruiter

> **Obiettivo:** Spiegare in modo semplice (anche ai non tecnici) come funzionano **SPF**, **DKIM** e **DMARC** e come il **Blue Team / SOC** li verifica contro il phishing.

---

## 1. La Metafora Visiva (Zero gergo tecnico)

Immagina l'email come una **busta cartacea** spedita da un'azienda:

| Protocollo | Ruolo nella vita reale | Cosa garantisce |
| :--- | :--- | :--- |
| **SPF** | 📋 **Lista degli Invitati** | Definisce quali server possono spedire email a nome del dominio. |
| **DKIM** | 🔏 **Sigillo di Ceralacca** | Firma digitale che garantisce che il messaggio non sia stato alterato. |
| **DMARC** | 🛂 **Buttafuori Aziendale** | Decide cosa fare se SPF o DKIM falliscono (*None*, *Quarantine*, *Reject*). |

---

## 2. Come Appaiono nei DNS (Esempi Pratici)

* **Record SPF:** `v=spf1 include:_https://google.com ip4:192.0.2.14 -all`
  * `include:` autorizza i server Google; `ip4:` autorizza un server specifico; `-all` (**Hard Fail**) blocca tutti gli altri.
* **Record DKIM:** `v=DKIM1; k=rsa; p=MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8A...`
  * `k=rsa` indica l'algoritmo; `p=...` è la **chiave pubblica** usata dal destinatario per verificare la firma.
* **Record DMARC:** `v=DMARC1; p=reject; pct=100; rua=mailto:dmarc@azienda.com`
  * `p=reject` scarta le email false; `pct=100` applica la regola al 100% del traffico; `rua=` invia i report al Blue Team.

---

## 3. Come Lavora il Blue Team / SOC (Verifica Pratica)

Durante un'analisi di phishing, l'analista SOC esegue **2 controlli rapidi**:

1. **Analisi Header Email (`Authentication-Results`):** verifica che tutti e tre i controlli risultino `pass` (`spf=pass dkim=pass dmarc=pass`). Se `spf=fail` e `dmarc=fail`, è **email spoofing**.
2. **Verifica DNS da Terminale Linux (Recon):**
   * Controllo SPF: `dig +short TXT dominio.com | grep "v=spf1"`
   * Controllo DMARC: `dig +short TXT _https://dominio.com`

### Spiegazione delle Flag utilizzate
* **`dig +short TXT`**: `+short` restituisce solo il valore pulito del record DNS; `TXT` specifica il tipo di record testuale dove risiedono SPF e DMARC.
* **`| grep "v=spf1"`**: la pipe (`|`) passa l'output al comando `grep`, che filtra solo la riga relativa al protocollo SPF.
