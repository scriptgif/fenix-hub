# FENIX HUB

Interface modular em Lua para Roblox, com tema preto/vermelho e módulos separados por experiência.

## Arquivos

- `main.lua`: interface, identificação do PlaceId e carregador de módulos.
- `FenixConfig.lua`: nome, versão e cores do hub.
- `SteelFighters.lua`: módulo específico de Steel Fighters.

## Inicialização

O ponto de entrada é `main.lua`. O carregador busca a configuração e o módulo de jogo nas URLs Raw deste repositório. O ambiente de execução precisa permitir requisições HTTP e compilação de código Lua (`loadstring`).

## Adicionar outro jogo

1. Crie um arquivo Lua que retorne uma tabela.
2. Inclua `Name`, `PlaceId` e uma função `Init(Hub)`.
3. Registre o PlaceId e a URL Raw do módulo na tabela `JogosSuportados` em `main.lua`.
4. Use a API fornecida: `Hub.ClearPage()`, `Hub.SetTitle(text)` e `Hub.CreateButton(options)`.

## Observações

- O módulo deve validar personagens, objetos e destinos antes de usá-los.
- Os nomes `Junkyard` e `ArenaSpawn` são referências configuráveis e precisam existir no mapa para que os teletransportes funcionem.
- As funções locais dependem da estrutura atual do jogo e podem precisar de atualização se o jogo mudar.
