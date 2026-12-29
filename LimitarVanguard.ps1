$ErrorActionPreference = "SilentlyContinue"
$configPath = Join-Path $PSScriptRoot "config.json"

# Valores padrao caso o config.json nao seja encontrado
$prioridade = [System.Diagnostics.ProcessPriorityClass]::Idle
[int64]$mascaraAfinidade = 1
$intervaloSegundos = 5
$alvoJogos = @("LeagueClient", "League of Legends")
$alvoVanguard = @("vgc", "vgtray")
$ultimaModificacaoConfig = [DateTime]::MinValue

function Atualizar-Configuracao {
    if (-not (Test-Path $configPath)) { return }

    try {
        $arquivo = Get-Item $configPath -ErrorAction Stop
        if ($arquivo.LastWriteTimeUtc -eq $script:ultimaModificacaoConfig) { return }

        $cfg = Get-Content -Path $configPath -Raw -Encoding UTF8 | ConvertFrom-Json

        # Prioridade do processo
        if ($cfg.Priority) {
            try {
                $script:prioridade = [System.Diagnostics.ProcessPriorityClass]$cfg.Priority
            } catch {
                $script:prioridade = [System.Diagnostics.ProcessPriorityClass]::Idle
            }
        }

        # Afinidade de CPU (converte lista de nucleos em mascara de bits)
        $maxCpus = [Math]::Min([Environment]::ProcessorCount, 64)
        [int64]$novaMascara = 0

        foreach ($cpu in @($cfg.CpuCores)) {
            $indice = [int]$cpu
            if ($indice -ge 0 -and $indice -lt $maxCpus) {
                $novaMascara = $novaMascara -bor ([int64]1 -shl $indice)
            }
        }

        if ($novaMascara -gt 0) {
            $script:mascaraAfinidade = $novaMascara
        } else {
            $script:mascaraAfinidade = 1
        }

        # Intervalo de verificacao
        if ($cfg.CheckIntervalSeconds -and [int]$cfg.CheckIntervalSeconds -ge 1) {
            $script:intervaloSegundos = [int]$cfg.CheckIntervalSeconds
        }

        # Processos monitorados
        if ($cfg.TargetGames -and @($cfg.TargetGames).Count -gt 0) {
            $script:alvoJogos = @($cfg.TargetGames)
        }
        if ($cfg.TargetProcesses -and @($cfg.TargetProcesses).Count -gt 0) {
            $script:alvoVanguard = @($cfg.TargetProcesses)
        }

        $script:ultimaModificacaoConfig = $arquivo.LastWriteTimeUtc
    } catch {}
}

while ($true) {
    Atualizar-Configuracao

    $jogoAberto = Get-Process -Name $alvoJogos -ErrorAction SilentlyContinue

    if ($jogoAberto) {
        foreach ($nome in $alvoVanguard) {
            $processos = Get-Process -Name $nome -ErrorAction SilentlyContinue
            foreach ($proc in $processos) {
                try {
                    if ($proc.PriorityClass -ne $prioridade) {
                        $proc.PriorityClass = $prioridade
                    }
                } catch {}

                try {
                    if ($proc.ProcessorAffinity.ToInt64() -ne $mascaraAfinidade) {
                        $proc.ProcessorAffinity = [IntPtr]$mascaraAfinidade
                    }
                } catch {}
            }
        }
    }

    Start-Sleep -Seconds $intervaloSegundos
}
