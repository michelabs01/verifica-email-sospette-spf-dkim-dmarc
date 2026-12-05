# 🛡️ Verifica Email Sospette e Protezione Domini: Guida ai Protocolli SPF, DKIM & DMARC (Dalla Vita Reale al Blue Team)

> **Perché leggere questa guida?** Ogni giorno milioni di truffe (*Phishing* ed *Email Spoofing*) funzionano perché chiunque può falsificare il mittente di un'email (es. fingendosi una banca). Questa guida spiega — **senza gergo tecnico all'inizio** — come difendersi nella vita reale e come il **Blue Team** verifica le email.

---

## 1. Perché Contano nella Vita Reale (Vantaggi vs Rischi)

Senza questi tre controlli, **chiunque nel mondo può inviare un'email fingendosi la tua banca o il tuo capo** (*Email Spoofing*), perché il protocollo email originale (SMTP) non verifica l'identità del mittente.

| Scenario | Cosa succede al Destinatario | Impatto Aziendale e Personale |
| :--- | :--- | :--- |
| ✅ **Dominio Protetto** (`SPF + DKIM + DMARC p=reject`) | Le email false vengono **bloccate alla fonte** e non arrivano mai nella casella di posta. | **Zero truffe CEO Fraud / Phishing**, reputazione del brand protetta e clienti al sicuro. |
| ⚠️ **Protezione Parziale** (`Solo SPF o DMARC p=none`) | L'email falsa **arriva comunque nella casella** (o nello spam) perché manca l'ordine di blocco. | L'utente può ancora cliccare su link malevoli o scaricare allegati infetti. |
| ❌ **Nessuna Protezione** (Record assenti) | Chiunque può impersonare l'azienda presso fornitori, dipendenti e clienti. | **Furto di credenziali, bonifici fraudolenti** e perdita di fiducia verso il marchio. |

> **Nota sui limiti (Svantaggi):** Questi protocolli proteggono l'identità del **dominio** (es. `@tuaazienda.it`), ma **non** bloccano i domini simili creati dai truffatori (*Typosquatting*, es. `@tua-azlenda.it`) né gli account legittimi compromessi: per questo serve sempre l'occhio umano del Blue Team.

---
---

## 2. Caso Reale: Come Controllare un'Email Sospetta in 30 Secondi

Se ricevi un'email urgente dalla tua banca o da un corriere e vuoi sapere se è vera o una truffa, puoi verificarla senza installare nulla:

1. **Apri i dettagli tecnici dell'email ("Mostra originale"):**
   * **Su Gmail:** Apri l'email -> clicca sui **tre puntini verticali (`⋮`)** in alto a destra -> **Mostra originale**.
   * **Su Outlook:** Apri l'email -> **Altre azioni (`...`)** -> **Visualizza** -> **Visualizza origine messaggio**.
2. **Leggi il riepilogo di sicurezza in alto:**
   * ✅ **Email Autentica:** Vedrai **`SPF: PASS`**, **`DKIM: PASS`**, **`DMARC: PASS`**. Significa che il mittente è davvero chi dice di essere.
   * 🚨 **Email Truffa (Spoofing):** Vedrai **`FAIL`** (oppure `SOFTFAIL` / `NONE`) accanto a SPF o DMARC, oppure l'indirizzo `From:` (Mittente) non corrisponde al dominio che ha firmato l'email.
3. **La regola d'oro per chi non è tecnico:**
   * Controlla sempre **ciò che viene dopo la `@`**: se l'email dice di arrivare da *Poste* o *Intesa*, ma l'indirizzo reale è `assistenza@cliente-verifica99.com`, **è phishing** anche se il logo sembra identico all'originale.
---

## 3. La Metafora Visiva (Zero gergo tecnico)

Immagina l'email come una **busta cartacea** spedita da un'azienda:

| Protocollo | Ruolo nella vita reale | Cosa garantisce |
| :--- | :--- | :--- |
| **SPF** | 📋 **Lista degli Invitati** | Definisce quali server possono spedire email a nome del dominio. |
| **DKIM** | 🔏 **Sigillo di Ceralacca** | Firma digitale che garantisce che il messaggio non sia stato alterato. |
| **DMARC** | 🛂 **Buttafuori Aziendale** | Decide cosa fare se SPF o DKIM falliscono (*None*, *Quarantine*, *Reject*). |

---
---

## 4. Come Appaiono nei DNS (Esempi Pratici)

* **Record SPF:** `v=spf1 include:_spf.google.com ip4:192.0.2.14 -all`
  * `include:` autorizza i server Google; `ip4:` autorizza un server specifico; `-all` (**Hard Fail**) blocca tutti gli altri.
* **Record DKIM:** `v=DKIM1; k=rsa; p=MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8A...`
  * `k=rsa` indica l'algoritmo; `p=...` è la **chiave pubblica** usata dal destinatario per verificare la firma.
* **Record DMARC:** `v=DMARC1; p=reject; pct=100; rua=mailto:dmarc@azienda.com`
  * `p=reject` scarta le email false; `pct=100` applica la regola al 100% del traffico; `rua=` invia i report al Blue Team.

---
---

## 5. Come Lavora il Blue Team / SOC (Verifica Pratica)

Durante un'analisi di phishing, l'analista SOC esegue **2 controlli rapidi**:

1. **Analisi Header Email (`Authentication-Results`):** verifica che tutti e tre i controlli risultino `pass` (`spf=pass dkim=pass dmarc=pass`). Se `spf=fail` e `dmarc=fail`, è **email spoofing**.
2. **Verifica DNS da Terminale Linux (Recon):**
   * Controllo SPF: `dig +short TXT dominio.com | grep "v=spf1"`
   * Controllo DMARC: `dig +short TXT _dmarc.dominio.com`

### Spiegazione delle Flag utilizzate
* **`dig +short TXT`**: `+short` restituisce solo il valore pulito del record DNS; `TXT` specifica il tipo di record testuale dove risiedono SPF e DMARC.
* **`| grep "v=spf1"`**: la pipe (`|`) passa l'output al comando `grep`, che filtra solo la riga relativa al protocollo SPF.

---
---
### Workflow Operativo: Cosa fa concretamente l'Analista SOC su un Ticket?

Quando un utente segnala un'email sospetta (nonostante i filtri automatici del Secure Email Gateway o del SIEM come *Wazuh / Splunk / Microsoft Sentinel*), l'analista segue 4 step precisi:

1. **Acquisizione dell'Artefatto (`.eml` / `.msg`):**
   - Non si basa mai solo sullo screenshot dell'utente; recupera il sorgente completo con tutti gli header SMTP dalla quarantena del Gateway o dal client.
2. **Triage degli Header (`Received` e `Authentication-Results`):**
   - Legge la catena `Received` dal basso verso l'alto per isolare il **vero IP sorgente**, verifica l'allineamento tra `Return-Path` e `From:` e controlla gli esiti `spf=`, `dkim=` e `dmarc=`.
3. **Analisi dei Falsi Positivi vs Attacchi Reali:**
   - Distingue un *Forwarding* legittimo (`SPF=fail` ma `DKIM=pass` → `DMARC=pass`) da un tentativo di *Spoofing* (`SPF=fail` + `DKIM=fail` → `DMARC=fail`).
4. **Contenimento e Threat Hunting sul SIEM:**
   - Se l'attacco è confermato, estrae gli **IOC** (*IP sorgente, dominio, Message-ID*), verifica sul SIEM se altri dipendenti hanno ricevuto la stessa email, blocca l'IP/dominio sul Gateway e chiude il ticket documentando l'evidenza.

## 6. Flusso di Verifica Email (Diagramma Visivo)

```mermaid
flowchart LR
    A[Email in Arrivo] --> B{Controllo SPF}
    B -- Pass/Fail --> C{Controllo DKIM}
    C -- Pass/Fail --> D{Policy DMARC}
    D -- p=none --> E[Solo Monitoraggio]
    D -- p=quarantine --> F[Sposta in Spam]
    D -- p=reject --> G[Blocca e Scarta]
```
---

## 7. Matrice Decisionale del Blue Team (SOC Playbook)

| SPF | DKIM | Policy DMARC | Esito Finale | Azione dell'Analista SOC |
| :--- | :--- | :--- | :--- | :--- |
| ✅ `pass` | ✅ `pass` | `p=reject` | **Consegnata** | Traffico legittimo; nessuna azione richiesta. |
| ❌ `fail` | ✅ `pass` | `p=reject` | **Consegnata** | Probabile inoltro automatico (*forwarding*); verificare allineamento DKIM. |
| ❌ `fail` | ❌ `fail` | `p=reject` | **Bloccata** | **Spoofing confermato**; estrarre IP mittente e aggiungerlo alla blocklist. |
| ❌ `fail` | ❌ `fail` | `p=none` | **Consegnata** | **Allerta alta**; il dominio è esposto a spoofing, segnalare al team DNS. |

---
---

## 8. Esempio Reale di Recon DNS da Terminale Linux

Output ottenuto interrogando un dominio reale per verificarne la postura di sicurezza:

```bash
$ dig +short TXT google.com | grep "v=spf1"
"v=spf1 include:_spf.google.com ~all"

$ dig +short TXT _dmarc.google.com
"v=DMARC1; p=reject; rua=mailto:mailauth-reports@google.com"
```

* **Analisi Blue Team:** Il dominio pubblica sia un record SPF (`~all`) sia una policy DMARC restrittiva (`p=reject`) con reportistica attiva (`rua=`), proteggendo gli utenti da tentativi di spoofing diretto.

### Prova Esecuzione su Terminale Ubuntu

![DNS Recon Terminal](assets/01-dns-recon-terminal.png)

## 9. Riproduzione Rapida del Lab (Quickstart in 30 Secondi)

Vuoi testare subito i controlli DNS dal tuo terminale Linux (Ubuntu / Kali / WSL)? Esegui questi 3 passaggi:

1. **Clona il repository ed entra nella cartella:**
   ```bash
   git clone https://github.com/michelabs01/verifica-email-sospette-spf-dkim-dmarc.git
   cd verifica-email-sospette-spf-dkim-dmarc
   ```

2. **Rendi eseguibile lo script di recon:**
   ```bash
   chmod +x check_email_sec.sh
   ```

3. **Lancia la verifica su un dominio reale:**
   ```bash
   ./check_email_sec.sh google.com
   ```

### 4. Analizza un Artefatto `.eml` Simulato (Triage Header da Terminale)

Nella cartella `samples/` trovi un file di esempio (`phishing-ceo-fraud.eml`) che simula un attacco **CEO Fraud / Email Spoofing**. Puoi estrarre subito gli header critici da terminale senza aprire il client email:

```bash
grep -E "^(From:|Return-Path:|Received:|Authentication-Results:|spf=|dkim=|dmarc=)" samples/phishing-ceo-fraud.eml
```

* **Cosa noterai nell'output:** l'indirizzo `From:` finge di essere il CEO (`@tuaazienda.it`), ma `Return-Path` e l'IP sorgente (`198.51.100.42`) provengono da un server esterno non autorizzato (`spf=fail`, `dkim=none`, `dmarc=fail`).
