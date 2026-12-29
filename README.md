# Flux, versão plugin

Memória compartilhada, Photoshop, Illustrator, After Effects, Blender, Figma e Google Flow para os seus agentes de IA, com painel próprio. Funciona no Claude Code, Codex, T3 Code, Antigravity e no chat do Claude Desktop.

## Instalar

```
npx -y https://github.com/arthurgn1/flux-plugin-atualizacoes/releases/latest/download/flux-plugin.tgz install
```

Cole no terminal e aperte Enter. O painel abre no navegador, e lá você escolhe os agentes. Depois, feche e abra os agentes.

Precisa do [Node](https://nodejs.org) 22 ou mais novo. **Sem o Node**, cole no PowerShell:

```powershell
irm https://raw.githubusercontent.com/arthurgn1/flux-plugin-atualizacoes/main/instalar.ps1 | iex
```

**Sem comando nenhum:** baixe o zip na [última versão](https://github.com/arthurgn1/flux-plugin-atualizacoes/releases/latest), extraia a pasta inteira e dê dois cliques em `INSTALAR.cmd`.

## Usar

| Para | Como |
|---|---|
| Abrir o painel | Peça ao agente: "abra o painel do Flux". No T3 Code e na aba Code do Claude Desktop, ele abre ao lado da conversa. Onde não há navegador interno, o agente mostra o endereço para clicar |
| Ligar outro agente depois | Painel, Conexões, Conectar |
| Atualizar | Automático. O Flux baixa a versão nova e troca quando ninguém está usando. Se ela não abrir, a de antes volta sozinha |
| Tirar | O mesmo comando do `npx`, com `uninstall` no lugar de `install`. As memórias e os ajustes ficam guardados |

Sem o Node, para tirar: `& ([scriptblock]::Create((irm https://raw.githubusercontent.com/arthurgn1/flux-plugin-atualizacoes/main/instalar.ps1))) -Tirar`

## O PC precisa de

- Windows 10 ou 11 de 64 bits e pelo menos um dos agentes. Não precisa de administrador.
- Google Chrome e o Google Flow em português na conta, para usar o Flow.
- Photoshop, Illustrator, After Effects, Blender (4.5 ou mais novo) ou Figma Desktop: só os que você for usar.
- ffmpeg, só para juntar vídeo do After renderizado em partes: `winget install Gyan.FFmpeg`.

## Onde ficam os seus dados

As memórias e os ajustes ficam em `%USERPROFILE%\.flux-plugin\dados`, no seu computador.
