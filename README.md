# 🐺 Lupo Check

**Il controllo gratuito del PC del TG Lupo** – by RavnVarg ([TikTok @mrinvidioso](https://www.tiktok.com/@mrinvidioso))

Lupo Check controlla in pochi secondi le impostazioni del PC che spesso sono sbagliate "di fabbrica" e ti dice, con un report a semaforo, cosa va bene e cosa si può migliorare. Con i passaggi per farlo.

![Report di Lupo Check](screenshot.png)

## ✅ Cosa controlla
| Controllo | Cosa guarda |
|---|---|
| 🧠 RAM: XMP / EXPO | se la RAM va alla velocità per cui l'hai pagata |
| 🛣️ RAM: dual channel | se i banchi sono su due canali |
| 🖥️ Monitor | se il monitor va agli Hz massimi che supporta |
| 🔌 Cavo del monitor | se è attaccato alla grafica integrata invece che alla scheda video |
| 🔓 Resizable BAR | se è attivo (lettura automatica su NVIDIA) |
| 💾 Modalità BIOS | UEFI o Legacy (importante prima di toccare il CSM) |
| ⚡ Disco | se Windows è su SSD o su disco meccanico, e lo spazio libero |
| 🎮 Driver | quanto sono vecchi i driver della scheda video |
| 🔋 Energia | se un PC fisso è in "Risparmio energia" |
| 🛡️ / ❄️ Info | funzioni di sicurezza che possono pesare sui giochi, undervolt CPU |

## 🔒 Cosa NON fa
- **Non modifica niente**: legge solo le informazioni di Windows.
- **Non invia niente su internet.**
- Non va installato e non chiede permessi da amministratore.
- Il codice è tutto in `LupoCheck.ps1`: si apre con il Blocco note e si legge riga per riga.

## ▶️ Come si usa
1. Scarica lo zip da **[Releases](../../releases)** (oppure *Code > Download ZIP*).
2. Tasto destro sullo zip > **Estrai tutto**.
3. Doppio clic su **`Avvia_LupoCheck.bat`**.
4. Se Windows avvisa "Autore sconosciuto" / "Windows ha protetto il PC": è normale per i file non firmati. Clicca **Esegui** (o *Ulteriori informazioni > Esegui comunque*).
5. Dopo qualche secondo il report si apre nel browser.

Requisiti: Windows 10 o 11.

## ⚠️ Nota
I consigli che toccano il BIOS (XMP/EXPO, Resizable BAR, CSM, undervolt) vanno fatti con calma: se qualcosa non va, si rimette l'impostazione com'era. Lupo Check dà indicazioni, ma ogni PC è diverso.

---
Fatto con 🐺 per la community del **TG Lupo**.
