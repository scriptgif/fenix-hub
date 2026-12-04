# Fenix Hub V5.1

Hub modular para Roblox com interface lateral, páginas separadas e controles móveis/desktop.

## Arquivos
- `main.lua`: interface, abas universais, combate/câmera, ESP, movimento, configurações e carregador.
- `SteelFighters.lua`: Auto Scrap, seleção de arena, retorno à base e controles específicos.
- `FenixConfig.lua`: paleta e configuração visual.

## Abas
- **Jogo atual**: funções do módulo Steel Fighters.
- **Combate**: assistência de câmera local, círculo FOV, suavidade e filtros de equipe/visibilidade/vida.
- **Visual**: Highlight, nome, distância, vida e tracers desenhados pela própria UI.
- **Movimento**: WalkSpeed, JumpPower e NoClip locais.
- **Settings**: Anti-AFK, otimização visual local e recarregamento.
- **Redes Sociais**: link da comunidade.

## Inicialização
Execute o carregador:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/scriptgif/fenix-hub/main/main.lua"))()
```

O carregador exige que o ambiente suporte `loadstring` e requisições HTTP. O módulo Steel Fighters só é carregado no PlaceId configurado em `main.lua`.

## Limitações técnicas
- Recursos locais podem ser sobrescritos pelo servidor ou por scripts do jogo.
- A interação com ProximityPrompt depende de distância, estado do prompt e validação do servidor.
- `setclipboard` e APIs específicas de executor variam; a função de copiar informa erro quando não está disponível.
- A assistência de câmera e ESP são operações locais e podem não funcionar em experiências com câmera/personagem customizados.
- O movimento por Tween no cliente não garante que o servidor aceite a posição.
- O código foi revisado estruturalmente, mas ainda precisa ser testado no Roblox em cada executor e dispositivo.