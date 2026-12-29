$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "Este desinstalador precisa ser executado como Administrador." -ForegroundColor Red
    Read-Host "Pressione Enter para sair"
    exit 1
}

$nomeTarefa = "LimitarVanguardLoL"
$pastaDestino = "C:\Scripts\VanguardLimiter"

$tarefa = Get-ScheduledTask -TaskName $nomeTarefa -ErrorAction SilentlyContinue
if ($tarefa) {
    Stop-ScheduledTask -TaskName $nomeTarefa -ErrorAction SilentlyContinue
    Unregister-ScheduledTask -TaskName $nomeTarefa -Confirm:$false
    Write-Host "Tarefa agendada '$nomeTarefa' removida." -ForegroundColor Green
} else {
    Write-Host "Nenhuma tarefa agendada '$nomeTarefa' encontrada." -ForegroundColor Yellow
}

if (Test-Path $pastaDestino) {
    Remove-Item -Path $pastaDestino -Recurse -Force
    Write-Host "Pasta '$pastaDestino' removida." -ForegroundColor Green
} else {
    Write-Host "Pasta '$pastaDestino' nao encontrada." -ForegroundColor Yellow
}

Write-Host ""
Write-Host "Desinstalacao concluida. Reinicie o PC ou o jogo para restaurar o comportamento padrao do Vanguard." -ForegroundColor Cyan
