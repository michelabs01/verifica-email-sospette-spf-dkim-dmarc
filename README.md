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

---

## 4. Flusso di Verifica Email (Diagramma Visivo)

```mermaid
flowchart LR
    A[Email in Arrivo] --> B{Controllo SPF}
    B -- Pass/Fail --> C{Controllo DKIM}
    C -- Pass/Fail --> D{Policy DMARC}
    D -- p=none --> E[Solo Monitoraggio]
    D -- p=quarantine --> F[Sposta in Spam]
    D -- p=reject --> G[Blocca e Scarta]
```

## 5. Matrice Decisionale del Blue Team (SOC Playbook)

| SPF | DKIM | Policy DMARC | Esito Finale | Azione dell'Analista SOC |
| :--- | :--- | :--- | :--- | :--- |
| ✅ `pass` | ✅ `pass` | `p=reject` | **Consegnata** | Traffico legittimo; nessuna azione richiesta. |
| ❌ `fail` | ✅ `pass` | `p=reject` | **Consegnata** | Probabile inoltro automatico (*forwarding*); verificare allineamento DKIM. |
| ❌ `fail` | ❌ `fail` | `p=reject` | **Bloccata** | **Spoofing confermato**; estrarre IP mittente e aggiungerlo alla blocklist. |
| ❌ `fail` | ❌ `fail` | `p=none` | **Consegnata** | **Allerta alta**; il dominio è esposto a spoofing, segnalare al team DNS. |

---

## 6. Esempio Reale di Recon DNS da Terminale Linux

Output ottenuto interrogando un dominio reale per verificarne la postura di sicurezza:

```bash
\$ dig +short TXT google.com | grep "v=spf1"
"v=spf1 include:_https://google.com ~all"

\$ dig +short TXT _https://google.com
"v=DMARC1; p=reject; rua=mailto:mailauth-reports@google.com"
```

* **Analisi Blue Team:** Il dominio pubblica sia un record SPF (`~all`) sia una policy DMARC restrittiva (`p=reject`) con reportistica attiva (`rua=`), proteggendo gli utenti da tentativi di spoofing diretto.

### Prova Esecuzione su Terminale Ubuntu
![DNS Recon Terminal](assets/01-dns-recon-terminal.png)

### Prova Esecuzione su Terminale Ubuntu
![DNS Recon Terminal](assets/01-dns-recon-terminal.png)
