<#
.SYNOPSIS
  Sets up (or repairs) the offline exam assistant: Ollama models + AnythingLLM
  settings + the "Acoustics 34840" workspace with all course documents.

.DESCRIPTION
  Safe to run as often as you like: it only adds what is missing.
  Everything goes through AnythingLLM's local API (http://127.0.0.1:3001),
  so data always ends up in AnythingLLM's normal storage folder.

  Run it by double-clicking "SETUP EXAM ASSISTANT.bat" in this folder.

.PARAMETER DryRun
  Only check and report what would be done. Changes nothing.

.PARAMETER Test
  At the end, ask the workspace one question to confirm answers work.
#>
param(
    [switch]$DryRun,
    [switch]$Test
)

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"

# ---------------- configuration ----------------
$CourseDir      = $PSScriptRoot
$WorkspaceName  = "Acoustics 34840"
$ChatModel      = "gpt-oss:20b"
$EmbedModel     = "nomic-embed-text:latest"
$ContextTokens  = "12288"
$Api            = "http://127.0.0.1:3001/api"
$OllamaUrl      = "http://127.0.0.1:11434"
$OllamaExe      = Join-Path $env:LOCALAPPDATA "Programs\Ollama\ollama.exe"
$OllamaAppExe   = Join-Path $env:LOCALAPPDATA "Programs\Ollama\ollama app.exe"
$AnythingExe    = Join-Path $env:LOCALAPPDATA "Programs\AnythingLLM\AnythingLLM.exe"
$TranscriptDir  = Join-Path $CourseDir "AI transcriptions (image content)"

$SystemPrompt = @'
You are an exam study assistant for course 34840 Fundamentals of Acoustics and Noise Control. Base your answers on the provided course context (lecture notes, slides, formula sheets, exercises, past exams).
Rules:
- Cite the source document name (and page/slide if shown) for every fact or formula you use.
- When giving a formula, define every symbol and its unit.
- For calculations, show each step. Remember decibel levels add logarithmically: L_total = 10*log10(sum 10^(L_i/10)). Flag the final number as something to double-check on a calculator.
- If the course context does not contain the answer, say "Not found in course material" before giving any general knowledge.
- Be concise and structured.
'@

# ---------------- helpers ----------------
function Write-Step($text) { Write-Host ""; Write-Host "==> $text" -ForegroundColor Cyan }
function Write-Ok($text)   { Write-Host "    OK  $text" -ForegroundColor Green }
function Write-Info($text) { Write-Host "        $text" }
function Write-Warn($text) { Write-Host "    !!  $text" -ForegroundColor Yellow }
function Stop-Setup($text) { Write-Host ""; Write-Host "FAILED: $text" -ForegroundColor Red; exit 1 }

function Invoke-Api($Method, $Path, $Body) {
    $params = @{ Uri = "$Api$Path"; Method = $Method; UseBasicParsing = $true; TimeoutSec = 1800 }
    if ($null -ne $Body) {
        $json = $Body | ConvertTo-Json -Depth 6
        $params.Body = [Text.Encoding]::UTF8.GetBytes($json)
        $params.ContentType = "application/json; charset=utf-8"
    }
    return (Invoke-WebRequest @params).Content | ConvertFrom-Json
}

function Test-Url($url) {
    try { Invoke-WebRequest $url -UseBasicParsing -TimeoutSec 3 | Out-Null; return $true } catch { return $false }
}

function Wait-Url($url, $seconds, $what) {
    for ($i = 0; $i -lt $seconds; $i += 2) {
        if (Test-Url $url) { return $true }
        Start-Sleep -Seconds 2
    }
    Stop-Setup "$what did not respond within $seconds s."
}

# Programs started from inside a packaged (MSIX) app such as the Claude desktop
# app get their AppData redirected to a private folder. AnythingLLM must never
# be launched from there, or its data ends up where you can't see it.
function Test-RunningInsidePackage {
    # Direct test: create a marker file in AppData and see whether Windows
    # redirected it into some app package's private LocalCache folder.
    $name = "exam-assistant-redirect-check-" + [guid]::NewGuid().ToString("N")
    $marker = Join-Path $env:APPDATA $name
    try {
        New-Item -ItemType File -Path $marker -Force | Out-Null
        return (Test-Path (Join-Path $env:LOCALAPPDATA "Packages\*\LocalCache\Roaming\$name"))
    } finally {
        Remove-Item $marker -Force -ErrorAction SilentlyContinue
    }
}

if ($DryRun) { Write-Host "DRY RUN: nothing will be changed." -ForegroundColor Magenta }

# ---------------- 1. Ollama ----------------
Write-Step "Checking Ollama"
if (-not (Test-Path $OllamaExe)) { Stop-Setup "Ollama is not installed (expected $OllamaExe)." }
if (-not (Test-Url "$OllamaUrl/api/tags")) {
    if ($DryRun) { Write-Warn "Ollama is not running (would start it)." }
    else {
        Write-Info "Starting Ollama..."
        Start-Process $OllamaAppExe
        Wait-Url "$OllamaUrl/api/tags" 60 "Ollama" | Out-Null
    }
}
if (Test-Url "$OllamaUrl/api/tags") {
    Write-Ok "Ollama is running"
    $installed = (Invoke-RestMethod "$OllamaUrl/api/tags").models.name
    foreach ($m in @($ChatModel, $EmbedModel)) {
        if ($installed -contains $m) { Write-Ok "model $m present" }
        elseif ($DryRun) { Write-Warn "model $m missing (would download it)" }
        else {
            Write-Info "Downloading $m (this can take a while)..."
            & $OllamaExe pull $m
            if ($LASTEXITCODE -ne 0) { Stop-Setup "could not download $m." }
            Write-Ok "model $m downloaded"
        }
    }
}

# ---------------- 2. AnythingLLM ----------------
Write-Step "Checking AnythingLLM"
if (-not (Test-Url "$Api/ping")) {
    if (Test-RunningInsidePackage) {
        Stop-Setup ("AnythingLLM is not running, and this script is running inside a packaged app " +
                    "(e.g. the Claude app), which would hide AnythingLLM's data. Open AnythingLLM " +
                    "from the Start menu, or run this script by double-clicking the .bat file, then try again.")
    }
    if (-not (Test-Path $AnythingExe)) { Stop-Setup "AnythingLLM is not installed (expected $AnythingExe)." }
    if ($DryRun) { Write-Warn "AnythingLLM is not running (would start it)." }
    else {
        Write-Info "Starting AnythingLLM..."
        Start-Process $AnythingExe
        Wait-Url "$Api/ping" 120 "AnythingLLM" | Out-Null
    }
}
if (-not (Test-Url "$Api/ping")) {
    if ($DryRun) { Write-Host ""; Write-Host "DRY RUN finished early: AnythingLLM must be running to check the rest." -ForegroundColor Magenta; exit 0 }
    Stop-Setup "AnythingLLM is not reachable at $Api."
}
$state = (Invoke-Api GET "/setup-complete").results
Write-Ok "AnythingLLM is running (storage: $($state.StorageDir))"
if ($state.StorageDir -like "*\Packages\*") {
    Write-Warn "This AnythingLLM stores data inside an app package folder. Close it and open it from the Start menu."
}

# ---------------- 3. Settings ----------------
Write-Step "Applying settings"
$wanted = [ordered]@{
    LLMProvider = "ollama"; OllamaLLMBasePath = $OllamaUrl; OllamaLLMModelPref = $ChatModel
    OllamaLLMTokenLimit = $ContextTokens; OllamaLLMKeepAliveSeconds = "1800"
    EmbeddingEngine = "ollama"; EmbeddingBasePath = $OllamaUrl; EmbeddingModelPref = $EmbedModel
    EmbeddingModelMaxChunkLength = "8192"; VectorDB = "lancedb"; DisableTelemetry = "true"
}
$embedderChanges = ($state.EmbeddingEngine -ne "ollama") -or ($state.EmbeddingModelPref -ne $EmbedModel)
if ($embedderChanges -and $state.HasExistingEmbeddings) {
    Write-Warn "The search model differs from the one this setup uses. Changing it resets the search index; documents will be re-uploaded below."
}
if ($DryRun) {
    Write-Info ("Current: chat {0}/{1}, embedder {2}/{3}, telemetry disabled={4}" -f $state.LLMProvider, $state.OllamaLLMModelPref, $state.EmbeddingEngine, $state.EmbeddingModelPref, $state.DisableTelemetry)
    Write-Info "Would set: chat ollama/$ChatModel, embedder ollama/$EmbedModel, telemetry off, chunks 1000/150"
} else {
    Invoke-Api POST "/system/update-env" $wanted | Out-Null
    Invoke-Api POST "/admin/system-preferences" @{ text_splitter_chunk_size = 1000; text_splitter_chunk_overlap = 150 } | Out-Null
    $state = (Invoke-Api GET "/setup-complete").results
    if ($state.LLMProvider -ne "ollama" -or $state.OllamaLLMModelPref -ne $ChatModel -or $state.EmbeddingModelPref -ne $EmbedModel) {
        Stop-Setup "settings did not stick (provider=$($state.LLMProvider), model=$($state.OllamaLLMModelPref))."
    }
    Write-Ok "chat: ollama / $ChatModel, search: ollama / $EmbedModel, telemetry off, chunks 1000/150"
}

# ---------------- 4. Workspace ----------------
Write-Step "Workspace '$WorkspaceName'"
$ws = (Invoke-Api GET "/workspaces").workspaces | Where-Object { $_.name -eq $WorkspaceName } | Select-Object -First 1
if (-not $ws) {
    if ($DryRun) { Write-Warn "workspace missing (would create it)" }
    else {
        $ws = (Invoke-Api POST "/workspace/new" @{ name = $WorkspaceName }).workspace
        Write-Ok "created (slug: $($ws.slug))"
    }
} else { Write-Ok "exists (slug: $($ws.slug))" }

if ($ws -and -not $DryRun) {
    Invoke-Api POST "/workspace/$($ws.slug)/update" @{
        openAiPrompt = $SystemPrompt; openAiTemp = 0.2; topN = 8; similarityThreshold = 0.25
        openAiHistory = 10; chatMode = "chat"; chatProvider = $null; chatModel = $null
    } | Out-Null
    Write-Ok "study prompt + search settings applied (chat mode, top 8 chunks, temperature 0.2)"
}

# ---------------- 5. Documents ----------------
Write-Step "Course documents"
$files = @(Get-ChildItem $CourseDir -Recurse -File -Include *.pdf, *.pptx |
           Where-Object { $_.FullName -notlike "*AI transcriptions*" })
if (Test-Path $TranscriptDir) { $files += @(Get-ChildItem $TranscriptDir -File -Filter *.md) }
Write-Info "$($files.Count) files found in the course folder"

$have = @()
if ($ws) {
    $detail = (Invoke-Api GET "/workspace/$($ws.slug)").workspace
    $have = @($detail.documents | ForEach-Object { ($_.metadata | ConvertFrom-Json).title })
}
$missing = @($files | Where-Object { $have -notcontains $_.Name })
Write-Info "$($have.Count) already in the workspace, $($missing.Count) to upload"

if ($DryRun) {
    $missing | Select-Object -First 15 | ForEach-Object { Write-Info "  would upload: $($_.Name)" }
    if ($missing.Count -gt 15) { Write-Info "  ...and $($missing.Count - 15) more" }
} else {
    $n = 0; $failed = @()
    foreach ($f in $missing) {
        $n++
        Write-Host ("        [{0}/{1}] {2}" -f $n, $missing.Count, $f.Name)
        $out = & curl.exe -s -X POST "$Api/workspace/$($ws.slug)/upload-and-embed" -F "file=@$($f.FullName)"
        try { $ok = ($out | ConvertFrom-Json).success } catch { $ok = $false }
        if (-not $ok) { $failed += $f.Name; Write-Warn "upload failed: $($f.Name)" }
    }
    if ($failed.Count) { Write-Warn "$($failed.Count) file(s) failed. Run the script again to retry them." }
}

# ---------------- 6. Summary ----------------
Write-Step "Summary"
if ($ws) {
    $detail = (Invoke-Api GET "/workspace/$($ws.slug)").workspace
    $vectors = (Invoke-Api GET "/system/system-vectors").vectorCount
    Write-Ok "$($detail.documents.Count) documents in '$WorkspaceName', $vectors searchable chunks in total"
    Write-Info "chat mode: $($detail.chatMode), model: $(if ($detail.chatModel) { $detail.chatModel } else { "default ($ChatModel)" })"
    $unsupported = @(Get-ChildItem $CourseDir -Recurse -File | Where-Object { $_.Extension -in ".docx", ".txt", ".png", ".jpg", ".jpeg" -and $_.Name -notlike "EXAM DAY*" })
    if ($unsupported.Count) { Write-Warn "Not uploaded (only PDF/PPTX and transcription .md files are): $($unsupported.Name -join ', ')" }
}

if ($Test -and $ws -and -not $DryRun) {
    Write-Step "Test question (the first answer can take 1-2 minutes while the model loads)"
    $q = Join-Path $env:TEMP "exam-assistant-test.json"
    [IO.File]::WriteAllText($q, '{"message":"What is Sabine''s formula for reverberation time? Define each symbol."}', (New-Object Text.UTF8Encoding $false))
    $raw = & curl.exe -s -N -X POST "$Api/workspace/$($ws.slug)/stream-chat" -H "Content-Type: application/json" --data-binary "@$q" --max-time 400
    $text = ""; $sources = @()
    foreach ($line in ($raw -split "`n")) {
        if ($line -like "data: *") {
            $ev = $line.Substring(6) | ConvertFrom-Json
            if ($ev.textResponse) { $text += $ev.textResponse }
            if ($ev.sources) { $sources += $ev.sources.title }
        }
    }
    $answer = ($text -replace '(?s)<think>.*?</think>', '').Trim()
    if ($answer) {
        Write-Host ($answer.Substring(0, [Math]::Min(600, $answer.Length)))
        Write-Ok "answered, sources: $((@($sources) | Select-Object -Unique) -join ' | ')"
    } else { Write-Warn "no answer received. Check that Ollama is running." }
}

Write-Host ""
if ($DryRun) { Write-Host "DRY RUN complete. Nothing was changed." -ForegroundColor Magenta }
else {
    Write-Host "Done. Open AnythingLLM and choose the '$WorkspaceName' workspace." -ForegroundColor Green
    Write-Host "If a welcome/setup screen appears, skip it: the settings are already applied." -ForegroundColor Green
}
