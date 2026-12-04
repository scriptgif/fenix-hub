# FENIX HUB V3.2

Plataforma modular para Roblox, com identidade visual própria e uma biblioteca preparada para receber várias experiências.

## Arquivos

- `main.lua`: interface, navegação, biblioteca de jogos e carregador modular.
- `FenixConfig.lua`: identidade e configuração visual.
- `SteelFighters.lua`: primeiro módulo de jogo integrado à página dinâmica **Jogo atual**.

## Interface V3.2\n\nO botão flutuante foi redesenhado com gradiente vermelho/laranja, contorno luminoso, identificação FENIX e suporte para arrastar pela tela. Ele acompanha o atalho Insert e reabre o painel minimizado.\n\n## Biblioteca de jogos

A página **Biblioteca** apresenta a experiência detectada e verifica se existe um módulo Fenix compatível com o PlaceId atual.

- **Jogo atual**: página única onde aparecem os recursos do jogo em execução.
- **Módulos independentes**: cada experiência pode ter seu próprio arquivo Lua.
- **Expansão gradual**: jogos sem módulo cadastrado são identificados, mas não recebem controles fictícios.
- **Steel Fighters**: primeiro módulo disponível nesta versão.

## Inicialização

O ponto de entrada é `main.lua`. O carregador baixa `SteelFighters.lua` somente quando o PlaceId corresponde à experiência cadastrada. O ambiente precisa permitir requisições HTTP e `loadstring`.

## Outras seções

- Início: apresentação e acesso à biblioteca.
- Combate e Visual: páginas preparadas para recursos futuros.
- Movimento e Player: informações e ajustes de personagem.
- Settings: configurações da interface.
- Redes Sociais: convite da comunidade.

## Auto Scrap

O módulo procura `ProximityPrompt` dentro de `Workspace.Client.Junkyard`. Ao ativar, salva a posição atual, tenta mover até o prompt com Tween, mantém a interação por 3 segundos e retorna à base.

## Limitações importantes

O movimento e a interação dependem das regras do servidor e da estrutura real do jogo. Em uma experiência própria, a movimentação e a coleta confiáveis devem ser validadas pelo servidor; alterações locais no cliente não substituem validação server-side.
