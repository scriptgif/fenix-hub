# FENIX HUB V3.0

Interface modular para Roblox, reconstruída com tema preto/vermelho e controles organizados.

## Arquivos

- `main.lua`: interface, navegação, páginas, controles e carregador.
- `FenixConfig.lua`: identidade e configuração visual.
- `SteelFighters.lua`: módulo específico de Steel Fighters.

## Inicialização

O ponto de entrada é `main.lua`. O carregador baixa `SteelFighters.lua` quando solicitado na aba Steel Fighters. O ambiente precisa permitir requisições HTTP e `loadstring`.

## Estrutura visual

- Início: avisos e carregamento do módulo.
- Steel Fighters: movimentos e Auto Scrap.
- Combate e Visual: páginas preparadas, sem controles falsos.
- Movimento e Player: informações e ajustes de personagem.
- Settings: configurações da interface.
- Redes Sociais: convite do Discord.

## Auto Scrap

O módulo procura `ProximityPrompt` dentro de `Workspace.Client.Junkyard`. Ao ativar, salva a posição atual, tenta mover até o prompt com Tween, mantém a interação por 3 segundos e retorna à base.

## Limitações importantes

O movimento e a interação dependem das regras do servidor e da estrutura real do jogo. Em uma experiência própria, a movimentação e a coleta confiáveis devem ser validadas pelo servidor; alterações locais no cliente não substituem validação server-side.
