@echo off
title Irys - Discord Rich Presence
powershell -NoProfile -ExecutionPolicy Bypass -Command "$c=Get-Content -Raw -Encoding UTF8 -LiteralPath '%~f0'; $i=$c.IndexOf(([string][char]10+'#PS_START'))+10; iex $c.Substring($i)"
echo.
pause
exit /b
#PS_START
$ErrorActionPreference = 'Stop'

# ---------------- CONFIG (pour l'auteur du script) ----------------
$ClientId    = '1578512114941698220'   # Application ID Discord (identique pour tout le monde)
$IntervalSec = 60                      # Frequence de mise a jour (ne pas descendre sous 15 s)

# Images : nom d'une image uploadee dans le Developer Portal (Rich Presence > Art Assets)
# ou lien direct https://... vers une image. Laisse vide pour ne pas en afficher.
$LargeImage  = 'irys'     # Grande image
$LargeText   = 'IRYS' # Texte au survol de la grande image
# Petite image = drapeau du joueur (demande une seule fois, puis enregistre). Survol : state_name du jeu

# Bouton (max 32 caracteres pour le texte)
$ButtonLabel = 'Découvre Irys'
$ButtonUrl   = 'https://playirys.com/'
# ------------------------------------------------------------------

# Le lien personnel de chaque joueur est enregistre ici, PAS dans ce fichier
$ConfigDir  = Join-Path $env:APPDATA 'IrysPresence'
$ConfigFile = Join-Path $ConfigDir 'config.json'
$OldFile    = Join-Path $ConfigDir 'lien.txt'
$ApiUrl     = ''
$Flag       = ''
$HasConfig  = $false
$AskFlag    = $false

function Send-Frame($pipe, [int]$op, $obj) {
    $json = $obj | ConvertTo-Json -Compress -Depth 10
    $data = [Text.Encoding]::UTF8.GetBytes($json)
    $buf  = New-Object byte[] (8 + $data.Length)
    [BitConverter]::GetBytes([int]$op).CopyTo($buf, 0)
    [BitConverter]::GetBytes([int]$data.Length).CopyTo($buf, 4)
    $data.CopyTo($buf, 8)
    $pipe.Write($buf, 0, $buf.Length)
    $pipe.Flush()
}

function Read-Frame($pipe) {
    $head = New-Object byte[] 8
    [void]$pipe.Read($head, 0, 8)
    $len  = [BitConverter]::ToInt32($head, 4)
    $body = New-Object byte[] $len
    $got  = 0
    while ($got -lt $len) { $got += $pipe.Read($body, $got, $len - $got) }
    [Text.Encoding]::UTF8.GetString($body)
}

function Connect-Discord($id) {
    for ($n = 0; $n -le 9; $n++) {
        $p = New-Object IO.Pipes.NamedPipeClientStream('.', "discord-ipc-$n", [IO.Pipes.PipeDirection]::InOut)
        try { $p.Connect(500) } catch { $p.Dispose(); continue }
        Send-Frame $p 0 @{ v = 1; client_id = $id }
        $reply = Read-Frame $p
        if ($reply -notmatch 'READY') {
            $p.Dispose()
            throw "FATAL: Discord a refuse l'Application ID ($reply)"
        }
        return $p
    }
    throw "Discord est introuvable. Ouvre l'application Discord sur ton ordinateur (pas le navigateur)."
}

function Get-GameState {
    $r    = Invoke-WebRequest -Uri $ApiUrl -UseBasicParsing -TimeoutSec 15
    $text = [Text.Encoding]::UTF8.GetString($r.RawContentStream.ToArray())
    $obj  = $text | ConvertFrom-Json
    if (-not $obj.state_name) { throw 'Reponse inattendue du jeu.' }
    $obj
}

function Ask-Link {
    Write-Host ''
    Write-Host 'Colle le lien "Rich Presence" que le jeu Irys te donne.' -ForegroundColor Cyan
    Write-Host 'Pour le trouver : va sur https://playirys.com/account, onglet Sécurité, puis "Générer mon token Rich Presence".' -ForegroundColor Cyan
    Write-Host '(clic droit dans cette fenetre pour coller), puis appuie sur Entree.' -ForegroundColor Cyan
    while ($true) {
        $l = (Read-Host 'Ton lien').Trim().Trim('"').Trim("'")
        if ($l -match '^https://playirys\.com/') { return $l }
        Write-Host "Ce lien ne ressemble pas a un lien Irys (il doit commencer par https://playirys.com/). Reessaie." -ForegroundColor Yellow
    }
}

function Ask-Flag {
    Write-Host ''
    Write-Host "Colle le lien de l'image de ton drapeau (https://...)." -ForegroundColor Cyan
    Write-Host "Pour le trouver : clique sur ton territoire, puis sur le nom de ton pays, fais un clic droit sur ton drapeau et choisis 'Copier l'adresse de l'image'." -ForegroundColor Cyan
    Write-Host "Sinon, appuie simplement sur Entree si tu ne veux pas de drapeau." -ForegroundColor Cyan
    while ($true) {
        $f = (Read-Host 'Lien de ton drapeau (facultatif)').Trim().Trim('"').Trim("'")
        if (-not $f) { return '' }
        if ($f -match '^https://\S+$') { return $f }
        Write-Host "Ce lien doit commencer par https://  Reessaie, ou appuie sur Entree pour passer." -ForegroundColor Yellow
    }
}

Write-Host '=========================================='
Write-Host '      Irys - Discord Rich Presence'
Write-Host '=========================================='
Write-Host 'Programme créé par Dorian avec l''IA Claude'
Write-Host 'Le programme enregistre des données dans %APPDATA%\IrysPresence\ pour que tu ne tapes tes liens qu''une seule fois.'
Write-Host 'Ce programme n''envoie rien vers l''extérieur, à part Discord (affichage) et playirys.com (lecture de tes données de jeu).'
Write-Host '=========================================='
Write-Host "Ouvre l'application Discord de bureau avant de continuer."

# Reglages deja enregistres ?
if (Test-Path $ConfigFile) {
    try {
        $cfg = Get-Content -Raw -Encoding UTF8 $ConfigFile | ConvertFrom-Json
        $ApiUrl = [string]$cfg.link
        $Flag   = [string]$cfg.flag
        $HasConfig = $true
    } catch { }
}
elseif (Test-Path $OldFile) {
    $ApiUrl = (Get-Content -Raw -Encoding UTF8 $OldFile).Trim()
    $HasConfig = $true
}

if ($HasConfig -and $ApiUrl) {
    Write-Host ''
    $choice = Read-Host 'Appuie sur Entree pour demarrer (ou tape C pour changer ton lien et ton drapeau)'
    if ($choice -match '^[cC]') { $ApiUrl = ''; $Flag = '' }
}

# Verification du lien
while ($true) {
    if (-not $ApiUrl) { $ApiUrl = Ask-Link; $AskFlag = $true }
    try {
        $null = Get-GameState
        break
    }
    catch {
        Write-Host "Impossible de lire les donnees avec ce lien ($($_.Exception.Message))." -ForegroundColor Red
        Write-Host 'Verifie ta connexion et que le lien est complet, puis colle-le a nouveau.' -ForegroundColor Yellow
        $ApiUrl = ''
    }
}

# Drapeau (demande une seule fois, a la configuration)
if ($AskFlag) { $Flag = Ask-Flag }

# Enregistrement pour les prochains lancements
New-Item -ItemType Directory -Path $ConfigDir -Force | Out-Null
@{ link = $ApiUrl; flag = $Flag } | ConvertTo-Json | Set-Content -Path $ConfigFile -Encoding UTF8
Write-Host ''
Write-Host 'Reglages enregistres : tu ne les retapperas plus aux prochains lancements.' -ForegroundColor Green
Write-Host ''

$SmallImage = $Flag
$startTime = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
$pipe = $null

try {
    while ($true) {
        try {
            if (-not $pipe) {
                $pipe = Connect-Discord $ClientId
                Write-Host 'Connecte a Discord. Laisse cette fenetre ouverte pendant que tu joues.' -ForegroundColor Green
            }

            $g = Get-GameState

            $details = "$($g.state_name) - Jour $($g.sim_day)"
            $state   = "Satisfaction $($g.satisfaction)% | Tresor $($g.treasury_formatted)"
            if ($g.status -and $g.status -ne 'active') { $state = "$($g.status) | $state" }

            $activity = @{
                details    = $details
                state      = $state
                timestamps = @{ start = $startTime }
            }

            $assets = @{}
            if ($LargeImage) {
                $assets.large_image = $LargeImage
                $assets.large_text  = $LargeText
            }
            if ($SmallImage) {
                $assets.small_image = $SmallImage
                $assets.small_text  = [string]$g.state_name
            }
            if ($assets.Count -gt 0) { $activity.assets = $assets }

            if ($ButtonLabel -and $ButtonUrl) {
                $activity.buttons = [object[]]@( @{ label = $ButtonLabel; url = $ButtonUrl } )
            }

            Send-Frame $pipe 1 @{
                cmd   = 'SET_ACTIVITY'
                args  = @{ pid = $PID; activity = $activity }
                nonce = [guid]::NewGuid().ToString()
            }
            $resp = Read-Frame $pipe
            if ($resp -match '"evt":"ERROR"' -or $resp -match '"code":\d{4}') {
                Write-Host "Discord a refuse l'activite : $resp" -ForegroundColor Red
            }

            Write-Host ("[{0}] {1} / {2}" -f (Get-Date -Format 'HH:mm:ss'), $details, $state)
        }
        catch {
            $msg = $_.Exception.Message
            if ($pipe) { $pipe.Dispose(); $pipe = $null }
            if ($msg -like 'FATAL:*') { Write-Host $msg -ForegroundColor Red; break }
            Write-Host "Probleme : $msg (nouvel essai dans $IntervalSec s)" -ForegroundColor Yellow
        }
        Start-Sleep -Seconds $IntervalSec
    }
}
finally {
    if ($pipe) { $pipe.Dispose() }
}
