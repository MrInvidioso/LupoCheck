# =====================================================================
#  LUPO CHECK - by RavnVarg (TikTok @mrinvidioso)
#  Controlla le impostazioni del PC e crea un report con i consigli.
#  SOLO LETTURA: non modifica nulla e non invia niente su internet.
#  Il codice è tutto qui sotto: potete leggerlo riga per riga.
# =====================================================================
$ErrorActionPreference = 'SilentlyContinue'
try { Remove-TypeData -TypeName System.Array -ErrorAction SilentlyContinue } catch {}
$ProgressPreference    = 'SilentlyContinue'
try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch {}
$Host.UI.RawUI.WindowTitle = 'Lupo Check - RavnVarg'

function Say($t, $c = 'Gray') { Write-Host $t -ForegroundColor $c }
function Step($t) { Write-Host '  [' -NoNewline -ForegroundColor DarkGray; Write-Host '~' -NoNewline -ForegroundColor Yellow; Write-Host "] $t" -ForegroundColor Gray; Start-Sleep -Milliseconds 220 }

Clear-Host
Say ''
Say '      /\_/\        L U P O   C H E C K' Cyan
Say '     ( o.o )       by RavnVarg  -  TG Lupo' Cyan
Say '      > ^ <        Solo lettura: non tocco niente.' DarkCyan
Say ''

$checks = New-Object System.Collections.ArrayList
function Add-Check($icon, $title, $s, $found, $fix, $steps, $warn, $note) {
    [void]$checks.Add([ordered]@{ icon = $icon; title = $title; s = $s; found = $found; fix = $fix; steps = @($steps | Where-Object { $_ }); warn = $warn; note = $note })
}

# ---------------- informazioni di base ----------------
Step 'Guardo che PC sei...'
$os   = Get-CimInstance Win32_OperatingSystem
$cpu  = Get-CimInstance Win32_Processor | Select-Object -First 1
$gpus = @(Get-CimInstance Win32_VideoController | Where-Object { $_.Name -notmatch 'Basic|Virtual|Parsec|Remote|Meta|Mirage|DisplayLink|Citrix' })
$mods = @(Get-CimInstance Win32_PhysicalMemory)
$encl = Get-CimInstance Win32_SystemEnclosure
$isLaptop = $false
foreach ($t in @($encl.ChassisTypes)) { if (@(8,9,10,11,12,14,18,21,30,31,32) -contains [int]$t) { $isLaptop = $true } }
if (Get-CimInstance Win32_Battery) { $isLaptop = $true }

$ramGB  = [math]::Round((($mods | Measure-Object Capacity -Sum).Sum) / 1GB)
$cpuName = (($cpu.Name -replace '\s+\d+-Core Processor', '') -replace '\s+', ' ').Trim()
$dGpu = $gpus | Where-Object { $_.Name -match 'NVIDIA|Radeon RX|Radeon Pro|Radeon \(TM\) RX|Arc\(TM\) A|Arc\(TM\) B|Arc A|Arc B' } | Select-Object -First 1
$mainGpu = if ($dGpu) { $dGpu } else { $gpus | Select-Object -First 1 }
$sys = @($cpuName, $mainGpu.Name, "$ramGB GB RAM", ("{0} (build {1})" -f $os.Caption, $os.BuildNumber))

# ---------------- 1. RAM: XMP / EXPO ----------------
Step 'Controllo la velocità della RAM...'
$curTest = ($mods | Measure-Object ConfiguredClockSpeed -Minimum).Minimum
if ($mods.Count -gt 0 -and $curTest -gt 0) {
    $cur  = [int]$curTest
    $spdMax = ($mods | Measure-Object Speed -Maximum).Maximum
    $type = switch ([int]$mods[0].SMBIOSMemoryType) { 26 { 'DDR4' } 34 { 'DDR5' } 24 { 'DDR3' } default { 'RAM' } }
    $pn = (($mods | ForEach-Object { $_.PartNumber }) -join ' ').Trim()
    $rated = 0
    if ($pn -match '(?<!\d)(2400|2666|2933|3000|3200|3466|3600|3733|3800|3866|4000|4133|4266|4400|4600|4800|5200|5600|6000|6200|6400|6600|6800|7000|7200|7600|8000|8200|8400)(?!\d)') { $rated = [int]$Matches[1] }
    elseif ($pn -match 'KF[45](\d\d)C') { $rated = [int]$Matches[1] * 100 }
    elseif ($pn -match 'BL\w*?G(\d\d)C') { $rated = [int]$Matches[1] * 100 }
    if ($spdMax -gt $rated) { $rated = [int]$spdMax }
    $where = 'Gestione attività > Prestazioni > Memoria > voce **Velocità**'
    $stepsX = @('Riavvia il PC ed entra nel BIOS (di solito tasto **CANC** o **F2** all''accensione).',
                'Cerca **XMP** (Intel) oppure **EXPO** (AMD). Su MSI può chiamarsi A-XMP, su ASUS anche DOCP.',
                'Imposta **Profile 1**, salva con **F10** e riavvia.',
                'Ricontrolla in Gestione attività che la velocità sia salita.')
    $warnX = 'Tecnicamente è un overclock certificato dal produttore della RAM: se dopo il PC diventa instabile, rimetti Disabled e torna tutto com''era.'
    if ($rated -gt ($cur + 50)) {
        Add-Check '🧠' 'RAM: XMP / EXPO' 'r' "La tua $type va a **$cur MT/s**, ma i banchi sono da **$rated**." 'Stai lasciando velocità sul tavolo: attiva il profilo XMP/EXPO nel BIOS.' $stepsX $warnX "Dove controllarlo: $where. Nota: su alcune schede madri Intel più vecchie ed economiche (chipset H/B) la RAM resta limitata anche con XMP."
    } elseif (($type -eq 'DDR4' -and $cur -ge 3400) -or ($type -eq 'DDR5' -and $cur -ge 5800)) {
        Add-Check '🧠' 'RAM: XMP / EXPO' 'g' "La tua $type va a **$cur MT/s**: il profilo di velocità sembra attivo." '' $null $null ''
    } else {
        $defs = @(2133, 2400, 2666, 2933, 3200, 4000, 4400, 4800, 5200, 5600)
        if ($defs -contains [int]$cur) {
            Add-Check '🧠' 'RAM: XMP / EXPO' 'y' "La tua $type va a **$cur MT/s**, una velocità standard di fabbrica (JEDEC)." "Guarda la scatola o l'etichetta dei banchi: se c'è scritto un numero più alto (es. 3600 o 6000), attiva XMP/EXPO." $stepsX $warnX "Non riesco a leggere la velocità dichiarata dei tuoi banchi ($pn), per questo te lo chiedo."
        } else {
            Add-Check '🧠' 'RAM: XMP / EXPO' 'g' "La tua $type va a **$cur MT/s**." '' $null $null ''
        }
    }

    # ---------------- 2. RAM: dual channel ----------------
    Step 'Guardo in che slot sono i banchi...'
    $n = $mods.Count
    $ch = @()
    foreach ($m in $mods) {
        $txt = "$($m.DeviceLocator) $($m.BankLabel)"
        if ($txt -match 'CHANNEL\s*([A-D])') { $ch += $Matches[1] }
        elseif ($txt -match 'DIMM[_\s-]?([A-D])\d') { $ch += $Matches[1] }
        elseif ($txt -match 'Chan(?:nel)?\s*([A-D])') { $ch += $Matches[1] }
    }
    $slots = ($mods | ForEach-Object { $bl = ($_.BankLabel -replace '^P\d+\s*', '' -replace '(?i)CHANNEL\s*', 'Canale ').Trim(); if ($bl) { "$bl · $($_.DeviceLocator)" } else { $_.DeviceLocator } }) -join ', '
    if ($n -eq 1) {
        Add-Check '🛣️' 'RAM: dual channel' 'y' "Hai **un solo banco** di RAM: lavora su una corsia sola (single channel)." 'Con due banchi uguali la RAM lavora su due corsie. Se un giorno fai upgrade, meglio un kit da 2.' $null $null "Slot usato: $slots"
    } elseif ($n -ge 2 -and $ch.Count -eq $n) {
        $uniq = @($ch | Select-Object -Unique).Count
        if ($uniq -ge 2) {
            Add-Check '🛣️' 'RAM: dual channel' 'g' "**$n banchi** su canali diversi: dual channel ok." '' $null $null "Slot usati: $slots"
        } else {
            Add-Check '🛣️' 'RAM: dual channel' 'r' "I tuoi **$n banchi** sembrano sullo **stesso canale**." 'Probabilmente sono negli slot sbagliati e vanno su una corsia sola.' @('Spegni il PC e stacca la corrente.', 'Apri il manuale della scheda madre: indica gli slot giusti per 2 banchi (spesso il **2° e il 4°**, A2 e B2).', 'Sposta i banchi e riaccendi.') $null "Slot rilevati: $slots"
        }
    } else {
        Add-Check '🛣️' 'RAM: dual channel' 'i' "Hai **$n banchi** di RAM." 'Controlla sul manuale della scheda madre che siano negli slot consigliati (con 2 banchi spesso il 2° e il 4°).' $null $null "Slot rilevati: $slots"
    }
}

# ---------------- 3. Monitor: Hz + cavo ----------------
Step 'Misuro i tuoi monitor...'
$cs = @'
using System; using System.Runtime.InteropServices; using System.Collections.Generic;
public class LupoDisp {
 [StructLayout(LayoutKind.Sequential, CharSet=CharSet.Unicode)]
 public struct DD { public int cb; [MarshalAs(UnmanagedType.ByValTStr,SizeConst=32)] public string DeviceName; [MarshalAs(UnmanagedType.ByValTStr,SizeConst=128)] public string DeviceString; public int StateFlags; [MarshalAs(UnmanagedType.ByValTStr,SizeConst=128)] public string DeviceID; [MarshalAs(UnmanagedType.ByValTStr,SizeConst=128)] public string DeviceKey; }
 [StructLayout(LayoutKind.Sequential, CharSet=CharSet.Unicode)]
 public struct DM { [MarshalAs(UnmanagedType.ByValTStr,SizeConst=32)] public string dmDeviceName; public short dmSpecVersion; public short dmDriverVersion; public short dmSize; public short dmDriverExtra; public int dmFields; public int dmPositionX; public int dmPositionY; public int dmDisplayOrientation; public int dmDisplayFixedOutput; public short dmColor; public short dmDuplex; public short dmYResolution; public short dmTTOption; public short dmCollate; [MarshalAs(UnmanagedType.ByValTStr,SizeConst=32)] public string dmFormName; public short dmLogPixels; public int dmBitsPerPel; public int dmPelsWidth; public int dmPelsHeight; public int dmDisplayFlags; public int dmDisplayFrequency; public int dmICMMethod; public int dmICMIntent; public int dmMediaType; public int dmDitherType; public int dmReserved1; public int dmReserved2; public int dmPanningWidth; public int dmPanningHeight; }
 [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern bool EnumDisplayDevices(string dev, uint n, ref DD dd, uint f);
 [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern bool EnumDisplaySettings(string dev, int mode, ref DM dm);
 public static List<string> Scan() {
  var res = new List<string>();
  for (uint i = 0; i < 32; i++) {
   var d = new DD(); d.cb = Marshal.SizeOf(typeof(DD));
   if (!EnumDisplayDevices(null, i, ref d, 0)) break;
   if ((d.StateFlags & 1) == 0) continue;
   var cur = new DM(); cur.dmSize = (short)Marshal.SizeOf(typeof(DM));
   if (!EnumDisplaySettings(d.DeviceName, -1, ref cur)) continue;
   int max = cur.dmDisplayFrequency;
   var m = new DM(); m.dmSize = (short)Marshal.SizeOf(typeof(DM));
   for (int k = 0; EnumDisplaySettings(d.DeviceName, k, ref m); k++) {
    if (m.dmPelsWidth == cur.dmPelsWidth && m.dmPelsHeight == cur.dmPelsHeight && m.dmDisplayFrequency > max) max = m.dmDisplayFrequency;
   }
   var mon = new DD(); mon.cb = Marshal.SizeOf(typeof(DD)); string mn = "";
   if (EnumDisplayDevices(d.DeviceName, 0, ref mon, 0)) mn = mon.DeviceString;
   res.Add(d.DeviceString + "|" + mn + "|" + cur.dmPelsWidth + "|" + cur.dmPelsHeight + "|" + cur.dmDisplayFrequency + "|" + max);
  }
  return res;
 }
}
'@
$disp = @()
try { if (-not ('LupoDisp' -as [type])) { Add-Type -TypeDefinition $cs -Language CSharp }; $disp = @([LupoDisp]::Scan()) } catch {}
$k = 0
foreach ($line in $disp) {
    $k++
    $p = $line.Split('|')
    $adapter = $p[0]; $mon = $p[1]; if (-not $mon -or $mon -match 'Generic|generico') { $mon = "Monitor $k" }
    $res = "$($p[2])x$($p[3])"; $hz = [int]$p[4]; $max = [int]$p[5]
    if ($max -ge 100 -and $hz -le ($max - 20)) {
        Add-Check '🖥️' "Monitor: Hz ($mon)" 'r' "Va a **$hz Hz**, ma supporta fino a **$max Hz** ($res)." 'Stai guardando meno fotogrammi di quelli che il monitor può mostrare.' @('Impostazioni > Sistema > **Schermo** > **Schermo avanzato**.', "Scegli questo monitor e alla voce **Frequenza di aggiornamento** metti **$max Hz**.", 'Se il valore alto non compare, prova un cavo **DisplayPort** o un HDMI più recente.') $null ''
    } elseif ($max -gt ($hz + 4)) {
        Add-Check '🖥️' "Monitor: Hz ($mon)" 'y' "Va a **$hz Hz**, ma dichiara anche **$max Hz** ($res)." 'Puoi provare a impostarlo più alto: non tutti i monitor reggono bene la frequenza in più, quindi guarda se l''immagine resta pulita.' @('Impostazioni > Sistema > **Schermo** > **Schermo avanzato**.', "Scegli questo monitor e alla voce **Frequenza di aggiornamento** prova **$max Hz**.", 'Se lo schermo diventa nero o strano, non toccare niente: dopo **15 secondi** Windows torna da solo all''impostazione di prima.') $null ''
    } else {
        Add-Check '🖥️' "Monitor: Hz ($mon)" 'g' "Va a **$hz Hz** ($res): è già il massimo disponibile a questa risoluzione." '' $null $null ''
    }
    if ($dGpu -and -not $isLaptop -and $adapter -notmatch 'NVIDIA|Radeon RX|Radeon Pro|Radeon \(TM\) RX|Arc' -and $adapter -match 'Intel|Radeon') {
        Add-Check '🔌' "Cavo del monitor ($mon)" 'r' "Questo monitor è collegato alla **grafica integrata** ($adapter), non alla tua **$($dGpu.Name)**." 'Probabilmente il cavo è attaccato alle uscite della scheda madre.' @('Spegni il PC.', 'Sposta il cavo del monitor dalle uscite della **scheda madre** (in alto, vicino alle USB) a quelle della **scheda video** (più in basso, in orizzontale).', 'Riaccendi.') $null ''
    }
}

# ---------------- 4. Resizable BAR ----------------
Step 'Busso alla scheda video (Resizable BAR)...'
$smi = $null
foreach ($c in @("$env:SystemRoot\System32\nvidia-smi.exe", "$env:ProgramFiles\NVIDIA Corporation\NVSMI\nvidia-smi.exe")) { if (Test-Path $c) { $smi = $c; break } }
$fwType = 0
if ($env:firmware_type -eq 'UEFI') { $fwType = 2 } elseif ($env:firmware_type -eq 'Legacy') { $fwType = 1 }
if ($fwType -eq 0) { $fwReg = Get-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Control' -ErrorAction SilentlyContinue; if ($fwReg -and $fwReg.PEFirmwareType) { $fwType = [int]$fwReg.PEFirmwareType } }
$stepsRB = @('Prima controlla la scheda **Modalità BIOS** qui nel report: deve essere **UEFI**.',
             'Entra nel BIOS e cerca **Above 4G Decoding**: mettilo su **Enabled**.',
             'Cerca **Re-Size BAR Support**: mettilo su **Auto** o **Enabled**.',
             'Il **CSM** deve essere **Disabled**. Salva con F10.',
             'Verifica: Pannello di controllo NVIDIA > Guida > Informazioni di sistema > **Resizable BAR: Sì**.')
$warnRB = 'Se Windows è installato in modalità Legacy e spegni il CSM, il PC può non avviarsi. Niente si rompe: si riaccende il CSM e torna tutto come prima.'
if ($smi) {
    $q = & $smi -q -d MEMORY 2>$null | Out-String
    $fb = 0; $bar = 0
    if ($q -match 'FB Memory Usage\s+Total\s*:\s*(\d+)') { $fb = [int]$Matches[1] }
    if ($q -match 'BAR1 Memory Usage\s+Total\s*:\s*(\d+)') { $bar = [int]$Matches[1] }
    if ($fb -gt 0 -and $bar -gt 0) {
        if ($bar -ge ($fb * 0.9)) {
            Add-Check '🔓' 'Resizable BAR' 'g' "**Attivo**: il processore vede tutta la memoria della scheda video ($bar MiB)." '' $null $null 'NVIDIA lo usa nei giochi dove aiuta: in alcuni il guadagno c''è, in altri no.'
        } else {
            Add-Check '🔓' 'Resizable BAR' 'r' "Sembra **spento**: il processore vede solo **$bar MiB** dei **$fb MiB** della scheda video." 'Acceso può migliorare le prestazioni in certi giochi (in altri non cambia niente).' $stepsRB $warnRB 'Serve una scheda video, un processore e una scheda madre che lo supportino (in genere dal 2020 in poi), con BIOS aggiornato.'
        }
    } else {
        Add-Check '🔓' 'Resizable BAR' 'i' 'Non sono riuscito a leggerlo in automatico.' 'Controllalo a mano: Pannello di controllo NVIDIA > Guida > Informazioni di sistema > Resizable BAR.' $null $null ''
    }
} elseif ($mainGpu.Name -match 'Radeon') {
    Add-Check '🔓' 'Resizable BAR (Smart Access Memory)' 'i' 'Su AMD non riesco a leggerlo in automatico.' 'Controllalo in **AMD Software: Adrenalin** > Prestazioni/Grafica > **Smart Access Memory**.' $stepsRB $warnRB ''
}

# ---------------- 5. Modalità BIOS (CSM) ----------------
Step 'Guardo come si avvia Windows (UEFI o Legacy)...'
if ($fwType -eq 2) {
    Add-Check '💾' 'Modalità BIOS' 'g' 'Windows si avvia in **UEFI**: se serve, il CSM si può spegnere senza problemi.' '' $null $null 'Controllo a mano: Win+R > msinfo32 > Modalità BIOS.'
} elseif ($fwType -eq 1) {
    Add-Check '💾' 'Modalità BIOS' 'y' 'Windows si avvia in **Legacy** (modalità vecchia).' '**Non spegnere il CSM** nel BIOS, altrimenti il PC non trova da dove avviarsi. Per passare a UEFI serve convertire il disco (strumento mbr2gpt di Windows): da fare con calma e con un backup.' $null $null ''
}

# ---------------- 6. Disco di sistema ----------------
Step 'Controllo il disco di Windows...'
try {
    $part = Get-Partition -DriveLetter ($env:SystemDrive.TrimEnd(':'))
    $pd = Get-PhysicalDisk | Where-Object { $_.DeviceId -eq [string]$part.DiskNumber } | Select-Object -First 1
    if ($pd) {
        if ($pd.MediaType -eq 'HDD') {
            Add-Check '🐢' 'Disco di Windows' 'r' "Windows è installato su un **disco meccanico** ($($pd.FriendlyName))." 'È la cosa che rallenta di più avvio, caricamenti e programmi. Un SSD costa poco e cambia la vita al PC.' $null $null ''
        } elseif ($pd.MediaType -eq 'SSD' -or $pd.BusType -eq 'NVMe') {
            $bt = if ($pd.BusType -eq 'NVMe') { 'SSD NVMe' } else { 'SSD' }
            Add-Check '⚡' 'Disco di Windows' 'g' "Windows è su un **$bt** ($($pd.FriendlyName))." '' $null $null ''
        }
    }
} catch {}
$ld = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='$env:SystemDrive'"
if ($ld -and $ld.Size -gt 0) {
    $freeGB = [math]::Round($ld.FreeSpace / 1GB); $pct = [math]::Round(100 * $ld.FreeSpace / $ld.Size)
    $st = if ($pct -lt 10) { 'r' } elseif ($pct -lt 20) { 'y' } else { 'g' }
    $fx = if ($st -ne 'g') { 'Con il disco quasi pieno Windows e gli aggiornamenti soffrono. Libera spazio: Impostazioni > Sistema > Archiviazione > **Pulizia consigliata**.' } else { '' }
    Add-Check '📦' "Spazio libero ($env:SystemDrive)" $st "Liberi **$freeGB GB** su $([math]::Round($ld.Size/1GB)) GB (**$pct%**)." $fx $null $null ''
}

# ---------------- 7. Driver scheda video ----------------
Step 'Controllo l''età dei driver...'
if ($mainGpu -and $mainGpu.DriverDate) {
    $days = [int]((Get-Date) - $mainGpu.DriverDate).TotalDays
    $ver = $mainGpu.DriverVersion
    if ($mainGpu.Name -match 'NVIDIA' -and $ver) { $dv = ($ver -replace '\.', ''); if ($dv.Length -ge 5) { $dv = $dv.Substring($dv.Length - 5); $ver = $dv.Substring(0, 3) + '.' + $dv.Substring(3) } }
    $st = if ($days -gt 365) { 'r' } elseif ($days -gt 180) { 'y' } else { 'g' }
    $mesi = [math]::Round($days / 30)
    $fx = ''
    if ($st -ne 'g') { $fx = if ($mainGpu.Name -match 'NVIDIA') { 'Aggiornali dall''app **NVIDIA** o da nvidia.com: i driver nuovi correggono bug e migliorano i giochi recenti.' } elseif ($mainGpu.Name -match 'Radeon') { 'Aggiornali da **AMD Software: Adrenalin** o da amd.com.' } else { 'Aggiornali dal sito del produttore della scheda video.' } }
    $eta = if ($days -lt 30) { 'aggiornato di recente (meno di un mese)' } elseif ($mesi -le 1) { 'vecchio di circa **1 mese**' } else { "vecchio di circa **$mesi mesi**" }
    Add-Check '🎮' 'Driver scheda video' $st "Driver **$ver**, $eta." $fx $null $null ''
}

# ---------------- 8. Piano energetico ----------------
Step 'Guardo il risparmio energetico...'
$pc = (powercfg /getactivescheme) | Out-String
if ($pc -match 'a1841308-3541-4fab-bc81-f71556f20b4a' -and -not $isLaptop) {
    Add-Check '🔋' 'Piano energetico' 'y' 'Sul PC fisso è attivo **Risparmio energia**.' 'Su un fisso da gaming conviene **Bilanciato**: Pannello di controllo > Opzioni risparmio energia.' $null $null ''
}

# ---------------- 9. Sicurezza vs giochi (solo info) ----------------
Step 'Controllo le funzioni di sicurezza che possono pesare sui giochi...'
$dg = Get-CimInstance -Namespace root\Microsoft\Windows\DeviceGuard -ClassName Win32_DeviceGuard
$hvci = $false; if ($dg -and (@($dg.SecurityServicesRunning) -contains 2)) { $hvci = $true }
$vmp = Get-CimInstance Win32_OptionalFeature -Filter "Name='VirtualMachinePlatform'"
$vmpOn = ($vmp -and $vmp.InstallState -eq 1)
$on = @(); if ($hvci) { $on += 'Integrità della memoria' }; if ($vmpOn) { $on += 'Virtual Machine Platform' }
if ($on.Count -gt 0) {
    Add-Check '🛡️' 'Sicurezza e prestazioni' 'i' ("Attive: **" + ($on -join '** e **') + "**.") 'Microsoft stessa scrive che queste funzioni **possono** pesare sulle prestazioni nei giochi, ma proteggono il PC da certi attacchi. Se decidi di spegnerle per giocare, Microsoft consiglia di riaccenderle dopo.' @('Integrità della memoria: Sicurezza di Windows > Sicurezza dispositivi > **Isolamento core**.', 'Virtual Machine Platform: Win+R > **optionalfeatures** (spegnendola perdi macchine virtuali, WSL e app Android).') $null 'Il Lupo non te lo consiglia né sconsiglia: è una scelta tra sicurezza e qualche FPS.'
}

# ---------------- 10. Undervolt CPU (solo info) ----------------
if ($cpuName -match 'Ryzen' -and -not $isLaptop) {
    $gen = 0; if ($cpuName -match 'Ryzen \d+ (\d)\d{3}') { $gen = [int]$Matches[1] }
    if ($gen -ge 5) {
        Add-Check '❄️' 'Undervolt CPU' 'i' "Il tuo **$cpuName** supporta il **Curve Optimizer**." 'Meno tensione = meno calore, e un processore più fresco può tenere le frequenze alte più a lungo.' @('Nel BIOS (PBO > Curve Optimizer) o con **Ryzen Master**.', 'Valore **negativo piccolo**, poi si scende a piccoli passi.', 'Dopo ogni passo: test (es. Cinebench) e soprattutto **giocaci**.', 'Crash, schermate blu o riavvii? Torna al passo prima.') $null 'Ogni processore è diverso: non esiste un numero giusto da copiare.'
    }
} elseif ($cpuName -match 'Intel' -and -not $isLaptop) {
    Add-Check '❄️' 'Undervolt CPU' 'i' "Processore **$cpuName**." 'Su Intel l''undervolt si fa con un **offset** dal BIOS o con **Intel XTU**. Dalla 12ª generazione c''è l''**Undervolt Protection**: su molti PC di marca è bloccato.' @('Se hai una **13ª o 14ª generazione**: prima di tutto **aggiorna il BIOS** (Intel ha rilasciato correzioni per problemi di stabilità).', 'Poi offset piccoli, test e soprattutto giocaci.') $null ''
}

# ---------------- punteggio e report ----------------
Step 'Scrivo il report...'
$pts = 0; $tot = 0
foreach ($c in $checks) { switch ($c.s) { 'g' { $pts += 1; $tot++ } 'y' { $pts += 0.5; $tot++ } 'r' { $tot++ } } }
$score = if ($tot -gt 0) { [int][math]::Round(100 * $pts / $tot) } else { 100 }
$data = [ordered]@{ date = (Get-Date -Format 'dd/MM/yyyy HH:mm'); score = $score; sys = $sys; checks = $checks; wolf = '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' }
$json = ($data | ConvertTo-Json -Depth 6 -Compress) -replace '</', '<\/'
$html = @'
<!DOCTYPE html>
<html lang="it"><head><meta charset="utf-8"><title>Lupo Check - RavnVarg</title>
<meta name="viewport" content="width=device-width,initial-scale=1">
<style>
:root{--bg1:#06123a;--bg2:#0b2a8a;--card:rgba(10,18,48,.78);--line:rgba(255,255,255,.12);--txt:#eef2ff;--mut:#9fb0d9;--g:#3ddc8f;--y:#ffd23f;--r:#ff4d6a;--b:#5aa0ff}
*{box-sizing:border-box}
body{margin:0;min-height:100vh;font-family:"Segoe UI",Inter,system-ui,sans-serif;color:var(--txt);background:radial-gradient(1200px 700px at 70% -10%,#1d4fe0 0,transparent 60%),linear-gradient(180deg,var(--bg2),var(--bg1) 70%);overflow-x:hidden}
#grid{position:fixed;inset:0;pointer-events:none;background-image:linear-gradient(rgba(120,170,255,.09) 1px,transparent 1px),linear-gradient(90deg,rgba(120,170,255,.09) 1px,transparent 1px);background-size:60px 60px;transform:perspective(600px) rotateX(55deg) translateY(30%);transform-origin:50% 100%;animation:gr 6s linear infinite;mask-image:linear-gradient(transparent,#000 40%)}
@keyframes gr{to{background-position:0 60px}}
.wrap{max-width:1100px;margin:0 auto;padding:34px 22px 60px;position:relative}
header{display:flex;gap:28px;align-items:center;flex-wrap:wrap}
.wolf{position:relative;width:200px;height:240px;border-radius:24px;overflow:hidden;background:linear-gradient(180deg,#123a9e,#0a1f5c);border:2px solid var(--line);box-shadow:0 20px 60px rgba(0,0,0,.5);flex:none}
.wolf img{width:100%;height:100%;object-fit:cover;object-position:top}
.scan{position:absolute;left:0;right:0;height:46px;background:linear-gradient(180deg,transparent,rgba(61,220,143,.55),transparent);top:-60px;animation:sc 2.2s ease-in-out 3}
@keyframes sc{0%{top:-60px}100%{top:260px}}
.brand{font-weight:900;letter-spacing:1px}
.brand .tg{display:inline-block;background:#fff;color:#0b2a8a;padding:2px 10px;border-radius:6px;margin-right:6px}
h1{font-size:46px;line-height:1;margin:10px 0 6px;font-weight:900}
h1 span{color:var(--y)}
.sub{color:var(--mut);font-size:16px;max-width:560px}
.sys{display:flex;flex-wrap:wrap;gap:8px;margin-top:14px}
.sys div{background:rgba(255,255,255,.07);border:1px solid var(--line);border-radius:999px;padding:6px 14px;font-size:13px;color:#dbe4ff}
.score{margin-left:auto;position:relative;width:200px;height:200px;flex:none}
.score svg{transform:rotate(-90deg)}
.score .n{position:absolute;inset:0;display:flex;flex-direction:column;align-items:center;justify-content:center}
.score .n b{font-size:60px;font-weight:900;line-height:1}
.score .n span{font-size:13px;color:var(--mut);letter-spacing:2px;text-transform:uppercase;margin-top:4px}
.verdict{text-align:center;font-weight:800;margin-top:6px;font-size:15px}
.legend{display:flex;gap:16px;margin:30px 0 14px;flex-wrap:wrap;color:var(--mut);font-size:14px}
.legend i{display:inline-block;width:12px;height:12px;border-radius:50%;margin-right:6px;vertical-align:-1px}
.cards{display:grid;align-items:start;grid-template-columns:repeat(auto-fill,minmax(330px,1fr));gap:16px}
.card{background:var(--card);border:1px solid var(--line);border-radius:20px;padding:18px 18px 14px;backdrop-filter:blur(6px);position:relative;overflow:hidden;opacity:0;transform:translateY(24px) scale(.98);animation:in .55s cubic-bezier(.2,.9,.3,1.2) forwards}
@keyframes in{to{opacity:1;transform:none}}
.card:before{content:"";position:absolute;left:0;top:0;bottom:0;width:5px;background:var(--c)}
.card.g{--c:var(--g)}.card.y{--c:var(--y)}.card.r{--c:var(--r)}.card.i{--c:var(--b)}
.top{display:flex;align-items:center;gap:12px}
.ico{font-size:28px;width:48px;height:48px;border-radius:14px;display:flex;align-items:center;justify-content:center;background:rgba(255,255,255,.07);flex:none}
.top h3{margin:0;font-size:18px}
.chip{margin-left:auto;font-size:12px;font-weight:900;letter-spacing:1px;padding:5px 10px;border-radius:999px;color:#07101f;background:var(--c);white-space:nowrap}
.card.r .chip{animation:pulse 1.4s ease-in-out infinite}
@keyframes pulse{50%{box-shadow:0 0 0 7px rgba(255,77,106,.18)}}
.found{margin:12px 0 4px;font-size:15px;color:#dbe4ff}
.found b{color:#fff}
.fix{font-size:14px;color:var(--mut);margin-top:8px}
details{margin-top:10px;border-top:1px dashed var(--line);padding-top:8px}
summary{cursor:pointer;font-weight:800;font-size:14px;color:var(--c);list-style:none}
summary::-webkit-details-marker{display:none}
summary:before{content:"▸ ";}
details[open] summary:before{content:"▾ "}
ol{margin:8px 0 2px;padding-left:20px;font-size:14px;color:#dbe4ff}
ol li{margin:4px 0}
.warn{margin-top:8px;font-size:13px;background:rgba(255,77,106,.12);border:1px solid rgba(255,77,106,.35);border-radius:10px;padding:8px 10px;color:#ffd0d8}
.note{margin-top:8px;font-size:13px;color:var(--mut);font-style:italic}
footer{margin-top:34px;color:var(--mut);font-size:13px;text-align:center;line-height:1.6}
footer b{color:#fff}
.btn{display:inline-block;margin-top:12px;background:var(--y);color:#07101f;font-weight:900;border:0;border-radius:12px;padding:10px 18px;cursor:pointer;font-size:14px}
@media print{#grid,.btn{display:none}.card{opacity:1;transform:none;animation:none}}
</style></head>
<body><div id="grid"></div>
<div class="wrap">
<header>
 <div class="wolf"><img id="wimg" alt="Lupo"><div class="scan"></div></div>
 <div style="flex:1;min-width:280px">
  <div class="brand"><span class="tg">TG</span>LUPO · RAVNVARG</div>
  <h1>LUPO <span>CHECK</span> 🐺</h1>
  <div class="sub">Il Lupo ha ispezionato il tuo PC. <b>Non ho cambiato niente</b>: qui sotto trovi cosa va bene, cosa si può migliorare e come farlo.</div>
  <div class="sys" id="sys"></div>
 </div>
 <div class="score"><svg width="200" height="200"><circle cx="100" cy="100" r="86" stroke="rgba(255,255,255,.1)" stroke-width="16" fill="none"/><circle id="arc" cx="100" cy="100" r="86" stroke="#3ddc8f" stroke-width="16" fill="none" stroke-linecap="round" stroke-dasharray="540.35" stroke-dashoffset="540.35"/></svg>
  <div class="n"><b id="sc">0</b><span>PC in forma</span></div>
  <div class="verdict" id="vd"></div></div>
</header>
<div class="legend"><span><i style="background:var(--g)"></i>Tutto ok</span><span><i style="background:var(--y)"></i>Da controllare</span><span><i style="background:var(--r)"></i>Da sistemare</span><span><i style="background:var(--b)"></i>Info utile</span></div>
<div class="cards" id="cards"></div>
<footer>
 <b>Lupo Check</b> legge solo le informazioni di Windows: non modifica nulla e non invia niente su internet.<br>
 I consigli che toccano il BIOS fateli con calma: se qualcosa non va, si torna indietro rimettendo l'impostazione com'era.<br>
 Report generato il <span id="dt"></span> · TikTok <b>@mrinvidioso</b><br>
 <button class="btn" onclick="window.print()">💾 Salva / stampa il report</button>
</footer>
</div>
<script>
const D=__DATA__;
const arr=x=>Array.isArray(x)?x:(x&&Array.isArray(x.value))?x.value:(x?[x]:[]);
D.checks=arr(D.checks);D.sys=arr(D.sys);D.checks.forEach(c=>c.steps=arr(c.steps));
document.getElementById('wimg').src='data:image/webp;base64,'+D.wolf;
document.getElementById('dt').textContent=D.date;
const sys=document.getElementById('sys');
(D.sys||[]).forEach(s=>{const e=document.createElement('div');e.textContent=s;sys.appendChild(e)});
const LBL={g:'OK',y:'CONTROLLA',r:'DA SISTEMARE',i:'INFO'};
const esc=s=>String(s==null?'':s).replace(/[&<>"]/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;'}[c]));
const md=s=>esc(s).replace(/\*\*(.+?)\*\*/g,'<b>$1</b>');
const box=document.getElementById('cards');
const order={r:0,y:1,g:2,i:3};
D.checks.sort((a,b)=>order[a.s]-order[b.s]);
D.checks.forEach((c,k)=>{
 const d=document.createElement('div');d.className='card '+c.s;d.style.animationDelay=(0.9+k*0.12)+'s';
 let h=`<div class="top"><div class="ico">${esc(c.icon)}</div><h3>${esc(c.title)}</h3><span class="chip">${LBL[c.s]}</span></div><div class="found">${md(c.found)}</div>`;
 if(c.fix)h+=`<div class="fix">${md(c.fix)}</div>`;
 if(c.steps&&c.steps.length){h+=`<details${c.s==='r'?' open':''}><summary>Come si fa</summary><ol>${c.steps.map(x=>'<li>'+md(x)+'</li>').join('')}</ol>`;
  if(c.warn)h+=`<div class="warn">⚠️ ${md(c.warn)}</div>`;
  if(c.note)h+=`<div class="note">${md(c.note)}</div>`;h+='</details>'}
 else{if(c.warn)h+=`<div class="warn">⚠️ ${md(c.warn)}</div>`;if(c.note)h+=`<div class="note">${md(c.note)}</div>`}
 d.innerHTML=h;box.appendChild(d)});
const sc=D.score,arc=document.getElementById('arc'),num=document.getElementById('sc');
const col=sc>=85?'#3ddc8f':sc>=60?'#ffd23f':'#ff4d6a';arc.style.stroke=col;
const t0=performance.now();
function tick(t){const p=Math.min(1,(t-t0)/1800),e=1-Math.pow(1-p,3);num.textContent=Math.round(sc*e);arc.style.strokeDashoffset=540.35*(1-sc/100*e);if(p<1)requestAnimationFrame(tick);else document.getElementById('vd').textContent=sc>=85?'🐺 Il Lupo approva!':sc>=60?'🛠️ Qualcosa da sistemare':'🅿️ Freno a mano tirato!'}
requestAnimationFrame(tick);
</script></body></html>

'@
$html = $html.Replace('__DATA__', $json)
# Il report va in una cartella tutta sua (non in TEMP, dove alcuni antivirus o
# le pulizie automatiche bloccano o cancellano i file). Se non si riesce, si prova
# la cartella successiva.
$out = $null
$dirs = @((Join-Path $env:LOCALAPPDATA 'LupoCheck'), (Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'LupoCheck'), $env:TEMP)
foreach ($d in $dirs) {
    try {
        if (-not $d) { continue }
        if (-not (Test-Path -LiteralPath $d)) { New-Item -ItemType Directory -Path $d -Force -ErrorAction Stop | Out-Null }
        $try = Join-Path $d 'LupoCheck_Report.html'
        [IO.File]::WriteAllText($try, $html, (New-Object Text.UTF8Encoding($true)))
        [void][IO.File]::ReadAllBytes($try)
        $out = $try
        break
    } catch { }
}

Say ''
$col = if ($score -ge 85) { 'Green' } elseif ($score -ge 60) { 'Yellow' } else { 'Red' }
Say "   PC IN FORMA: $score / 100" $col
$nr = @($checks | Where-Object { $_.s -eq 'r' }).Count; $ny = @($checks | Where-Object { $_.s -eq 'y' }).Count
Say "   Da sistemare: $nr   Da controllare: $ny" Gray
Say ''
if ($out) {
    Say "   Report: $out" DarkGray
    Say '   Lo apro nel browser...' Cyan
    # explorer.exe apre il report col browser predefinito come utente normale,
    # anche se Lupo Check e' stato avviato come amministratore.
    try { Start-Process -FilePath 'explorer.exe' -ArgumentList ('"' + $out + '"') -ErrorAction Stop }
    catch { try { Start-Process $out -ErrorAction Stop } catch { Say '   Non riesco ad aprirlo da solo: apri a mano il file qui sopra.' Yellow } }
    Say '   Se il browser dice "Accesso negato", apri a mano il file qui sopra' DarkGray
    Say '   (doppio clic) oppure avvia Lupo Check senza "Esegui come amministratore".' DarkGray
} else {
    Say '   Non sono riuscito a salvare il report (antivirus o permessi).' Yellow
}
Say ''
Say '   Premi INVIO per chiudere.' DarkGray
[void](Read-Host)
