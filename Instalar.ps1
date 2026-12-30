$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "Este instalador precisa ser executado como Administrador." -ForegroundColor Red
    Write-Host "Abra o Terminal ou Windows PowerShell como Administrador e tente novamente." -ForegroundColor Yellow
    Read-Host "Pressione Enter para sair"
    exit 1
}

$scriptOrigem = Join-Path $PSScriptRoot "LimitarVanguard.ps1"
if (-not (Test-Path $scriptOrigem)) {
    Write-Host "Erro: o arquivo 'LimitarVanguard.ps1' nao foi encontrado na mesma pasta do instalador." -ForegroundColor Red
    Read-Host "Pressione Enter para sair"
    exit 1
}

$totalCpus = [Environment]::ProcessorCount
$maxIndice = [Math]::Min($totalCpus, 64) - 1

Clear-Host
Write-Host "====================================================" -ForegroundColor Cyan
Write-Host "   Instalador - Limitador de CPU do Riot Vanguard   " -ForegroundColor Cyan
Write-Host "====================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Processadores logicos (threads) detectados: $totalCpus (indices disponiveis: 0 ate $maxIndice)" -ForegroundColor Green
Write-Host ""

# 1. Escolha de prioridade
Write-Host "1. Escolha a prioridade para o Vanguard (vgc.exe e vgtray.exe):" -ForegroundColor Yellow
Write-Host "   [1] Baixa (Idle)                   - Mais agressiva; recomendada para CPUs com poucos nucleos (padrao)"
Write-Host "   [2] Abaixo do Normal (BelowNormal) - Mais equilibrada; menor risco de desconexao"
Write-Host "   [3] Normal (Normal)                - Mantem prioridade padrao e limita apenas os nucleos"

$escolhaPrioridade = Read-Host "Digite 1, 2 ou 3 [Enter = 1]"
switch ($escolhaPrioridade) {
    "2" { $prioridadeEscolhida = "BelowNormal" }
    "3" { $prioridadeEscolhida = "Normal" }
    default { $prioridadeEscolhida = "Idle" }
}

# 2. Escolha de afinidade de CPU
Write-Host ""
Write-Host "2. Escolha quais CPUs (nucleos logicos) o Vanguard podera usar:" -ForegroundColor Yellow
Write-Host "   Digite um unico numero (ex: 0 ou $maxIndice) ou varios separados por virgula (ex: 0,1)."
if ($totalCpus -le 4) {
    Write-Host "   Sugestao para seu hardware ($totalCpus threads): 0 (ou $maxIndice para isolar no ultimo nucleo)" -ForegroundColor DarkGray
} elseif ($totalCpus -le 8) {
    Write-Host "   Sugestao para seu hardware ($totalCpus threads): $maxIndice (1 thread) ou $($maxIndice - 1),$maxIndice (2 threads)" -ForegroundColor DarkGray
} else {
    Write-Host "   Sugestao para seu hardware ($totalCpus threads): $($maxIndice - 1),$maxIndice (ultimas 2 threads)" -ForegroundColor DarkGray
}

$nucleosEscolhidos = @()
while ($nucleosEscolhidos.Count -eq 0) {
    $entradaCpus = Read-Host "Indices de CPU [Enter = 0]"
    if ([string]::IsNullOrWhiteSpace($entradaCpus)) {
        $nucleosEscolhidos = @(0)
        break
    }

    $partes = $entradaCpus -split "," | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne "" }
    $valido = $true
    $listaTemp = @()

    foreach ($item in $partes) {
        $num = 0
        if ([int]::TryParse($item, [ref]$num) -and $num -ge 0 -and $num -le $maxIndice) {
            if ($listaTemp -notcontains $num) {
                $listaTemp += $num
            }
        } else {
            $valido = $false
            break
        }
    }

    if ($valido -and $listaTemp.Count -gt 0) {
        $nucleosEscolhidos = @($listaTemp | Sort-Object)
    } else {
        Write-Host "Entrada invalida. Use apenas numeros entre 0 e $maxIndice separados por virgula." -ForegroundColor Red
    }
}

# 3. Intervalo de verificacao
Write-Host ""
$entradaIntervalo = Read-Host "3. Intervalo de verificacao em segundos [Enter = 5]"
$intervalo = 5
$numIntervalo = 0
if ([int]::TryParse($entradaIntervalo, [ref]$numIntervalo) -and $numIntervalo -ge 1) {
    $intervalo = $numIntervalo
}

# Instalacao e registro da tarefa agendada
$pastaDestino = "C:\Scripts\VanguardLimiter"
$scriptDestino = Join-Path $pastaDestino "LimitarVanguard.ps1"
$configDestino = Join-Path $pastaDestino "config.json"
$nomeTarefa = "LimitarVanguardLoL"

Stop-ScheduledTask -TaskName $nomeTarefa -ErrorAction SilentlyContinue

if (-not (Test-Path $pastaDestino)) {
    New-Item -ItemType Directory -Path $pastaDestino -Force | Out-Null
}

Copy-Item -Path $scriptOrigem -Destination $scriptDestino -Force

$configObj = [ordered]@{
    Priority             = $prioridadeEscolhida
    CpuCores             = @($nucleosEscolhidos)
    CheckIntervalSeconds = $intervalo
    TargetGames          = @("LeagueClient", "League of Legends")
    TargetProcesses      = @("vgc", "vgtray")
}

$configObj | ConvertTo-Json -Depth 3 | Set-Content -Path $configDestino -Encoding UTF8

$Action = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$scriptDestino`""
$Trigger = New-ScheduledTaskTrigger -AtStartup
$Principal = New-ScheduledTaskPrincipal -UserId "SYSTEM" -LogonType ServiceAccount -RunLevel Highest
$Settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit (New-TimeSpan -Seconds 0) -RestartCount 3 -RestartInterval (New-TimeSpan -Minutes 1)

Register-ScheduledTask -TaskName $nomeTarefa -Action $Action -Trigger $Trigger -Principal $Principal -Settings $Settings -Force | Out-Null
Start-ScheduledTask -TaskName $nomeTarefa

$tarefa = Get-ScheduledTask -TaskName $nomeTarefa
Write-Host ""
Write-Host "Instalacao concluida com sucesso!" -ForegroundColor Green
Write-Host " - Pasta instalada     : $pastaDestino"
Write-Host " - Prioridade          : $prioridadeEscolhida"
Write-Host " - CPUs selecionadas   : $($nucleosEscolhidos -join ', ')"
Write-Host " - Intervalo           : ${intervalo}s"
Write-Host " - Status da tarefa    : $($tarefa.State)"
Write-Host ""
Write-Host "Voce pode alterar a configuracao depois editando '$configDestino' ou rodando este instalador novamente." -ForegroundColor Cyan
