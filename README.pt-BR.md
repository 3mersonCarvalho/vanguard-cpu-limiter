# Vanguard CPU Limiter (League of Legends)

Script leve em PowerShell que ajusta automaticamente a **prioridade** e a **afinidade de CPU** dos processos do Riot Vanguard (`vgc.exe` e `vgtray.exe`) sempre que o League of Legends estiver aberto.

Ideal para computadores com processadores de poucos núcleos/threads que sofrem travamentos (*stuttering*) ou picos de 100% de uso de CPU durante partidas, evitando ter que reconfigurar tudo manualmente no Gerenciador de Tarefas a cada vez que o jogo reinicia.

## Como funciona

- Roda silenciosamente em segundo plano a partir da inicialização do Windows via **Agendador de Tarefas**.
- Verifica a cada poucos segundos (padrão: 5s) se o cliente (`LeagueClient`) ou a partida (`League of Legends`) está em execução.
- Quando detecta o jogo aberto, aplica e mantém a prioridade e os núcleos de CPU definidos pelo usuário em `vgc.exe` e `vgtray.exe`.
- Permite alterar a configuração a qualquer momento editando o arquivo `config.json` (sem precisar reiniciar o PC ou a tarefa).

## Sugestões de configuração por hardware

Durante a instalação, o script detecta quantas threads sua CPU possui e permite escolher os valores. Como ponto de partida:

| Processador (threads) | Prioridade sugerida | CPUs sugeridas (`CpuCores`) | Objetivo |
| --- | --- | --- | --- |
| **4 threads** (ex.: i3/i5 antigos) | `Idle` (Baixa) ou `BelowNormal` | `[0]` ou `[3]` | Liberar 3 núcleos inteiros para o jogo |
| **6 a 8 threads** | `BelowNormal` (Abaixo do Normal) | `[5]` ou `[6, 7]` | Isolar o Vanguard nas últimas threads sem risco de desconexão |
| **12+ threads** | `BelowNormal` ou `Normal` | Últimas 2 threads (ex.: `[10, 11]`) | Evitar disputa de cache/agendamento com os núcleos principais |

> **Dica:** Se ocorrerem erros ou desconexões do Vanguard durante partidas, significa que o núcleo escolhido ficou saturado. Troque a prioridade de `Idle` para `BelowNormal` ou adicione mais um núcleo em `CpuCores`.

## Instalação

1. Baixe este repositório (botão **Code > Download ZIP**) e extraia a pasta em qualquer local.
2. Abra o **Terminal** ou **Windows PowerShell** como **Administrador**.
3. Navegue até a pasta extraída e execute o instalador:

```powershell
cd "C:\caminho\para\vanguard-cpu-limiter"
powershell -ExecutionPolicy Bypass -File .\Instalar.ps1
```

4. Siga as opções na tela para escolher a prioridade, os núcleos de CPU e o intervalo de verificação.

O script será instalado em `C:\Scripts\VanguardLimiter` e ativado imediatamente.

## Como alterar a configuração depois

Você tem duas opções:

- **Pelo instalador:** execute `Instalar.ps1` novamente como Administrador para escolher novos valores pelo menu.
- **Editando diretamente:** abra `C:\Scripts\VanguardLimiter\config.json` no Bloco de Notas e salve as alterações. O script em execução aplica os novos valores automaticamente em alguns segundos.

Valores aceitos em `Priority`: `Idle` (Baixa), `BelowNormal` (Abaixo do Normal) ou `Normal`.

## Como verificar se está funcionando

1. Abra o League of Legends e aguarde cerca de 5 segundos.
2. Pressione `Ctrl + Shift + Esc` para abrir o **Gerenciador de Tarefas** e acesse a aba **Detalhes**.
3. Clique com o botão direito em `vgc.exe` e `vgtray.exe` e confira **Definir prioridade** e **Definir afinidade**.

## Desinstalação

No PowerShell aberto como **Administrador**, dentro da pasta do projeto, execute:

```powershell
powershell -ExecutionPolicy Bypass -File .\Desinstalar.ps1
```

## Transparência e aviso de uso

- **Por que pede permissão de Administrador / conta `SYSTEM`?** O serviço `vgc.exe` é executado em nível de sistema; o Windows bloqueia alterações de prioridade e afinidade feitas por usuários comuns.
- **Código 100% aberto:** Não há arquivos executáveis compilados (`.exe`). Todo o código está legível nos arquivos `.ps1` para auditoria antes da execução.
- **Aviso:** Este projeto usa apenas APIs nativas de gerenciamento de processos do Windows e não modifica arquivos, memória ou comportamento interno do jogo. Em algumas atualizações do Vanguard, o driver de kernel (`vgk.sys`) pode restringir modificações externas no `vgc.exe`, fazendo com que apenas o `vgtray.exe` aceite a alteração. Use por sua conta e risco.

## Licença

Distribuído sob a licença MIT. Veja o arquivo [LICENSE](LICENSE) para mais detalhes.
