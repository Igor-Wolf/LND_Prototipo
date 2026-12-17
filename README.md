# LND_Prototipo — Jogo de Cartas (Godot)

Projeto de protótipo de jogo de cartas colecionáveis (TCG) desenvolvido na **Godot Engine** usando **GDScript**. O jogo simula um duelo de cartas entre um jogador e um oponente controlado por IA simples, com sistema de turno, mana, ataque direto, habilidades de cartas e campo de batalha com slots.

> **Aviso:** Este é um protótipo inicial. O código **não foi alterado** durante a criação deste documento. Todas as sugestões abaixo são apenas recomendações para futuras implementações e alterações, visando evoluir o jogo para um estilo mais próximo de **Gods Unchained** e **Magic: The Gathering**.

---

## 📋 Visão Geral

- **Engine:** Godot 4.x (GDScript)
- **Resolução:** 1920 x 1080
- **Renderização:** Forward Plus / D3D12 (Windows)
- **Física 2D:** Jolt Physics (configurado em project.godot)
- **Gênero:** Card Game / TCG (Trading Card Game)
- **Estado:** Protótipo funcional básico (1 jogador vs IA)

---

## 🗂 Estrutura do Projeto

```
LND_Prototipo/
├── project.godot              # Configurações do projeto Godot
├── icon.svg                   # Ícone do projeto
├── Main.tscn                  # Cena principal (cena inicial)
├── README.md                  # Este arquivo
│
├── Scripts GDScript (root):
│   ├── battle_manager.gd      # Orquestrador da batalha (turnos, combate, vida)
│   ├── card_manager.gd        # Gerencia seleção, drag & drop, destaque de cartas
│   ├── card_database.gd       # Banco de dados estático de cartas (estatísticas e habilidades)
│   ├── card.gd                # Classe base da carta do jogador (Node2D)
│   ├── deck.gd                # Baralho do jogador (compra, embaralhar)
│   ├── enemy_card.gd          # Classe da carta do oponente
│   ├── input_manager.gd       # Gerenciador de entrada (cliques, raycast)
│   ├── monster_card_slot.gd   # Slot de monstro no campo de batalha
│   ├── magic_card_slot.gd     # Slot de magia no campo de batalha
│   ├── opponent_deck.gd       # Baralho do oponente
│   ├── opponent_hand.gd       # Mão do oponente
│   └── player_hand.gd         # Mão do jogador (posicionamento das cartas)
│
├── Abilities/                 # Habilidades das cartas
│   ├── arrow.gd               # Dano direto ao oponente quando jogada
│   ├── attack_twice.gd        # Permite ataque duplo no mesmo turno
│   └── tornado.gd             # Dano em área a todas as cartas do oponente
│
├── Scenes/                    # Cenas (.tscn)
│   ├── Main.tscn
│   ├── card.tscn
│   ├── enemyCard.tscn
│   ├── cardSlot.tscn
│   ├── enemyCardSlot.tscn
│   ├── deck.tscn
│   ├── deckOponent.tscn
│   └── cardDatabase.tscn
│
└── Assets/
	├── CardImages/            # Imagens das cartas (Knight, Archer, Demon, Soldier, Tornado, etc.)
	├── CardSlot.png           # Imagem do slot de carta
	├── Icons/                 # Ícones de UI (Mana, Life, Attack)
	└── Card_Game_Frames/      # Molduras de cartas (Dark Gothic, Celestial Tarot, SciFi CyberHUD)
		├── 02_Dark_Gothic/
		├── 03_SciFi_CyberHUD/
		└── 04_Celestial_Tarot/
```

---

## 🎮 Funcionalidades Detalhadas

### 1. Sistema de Batalha e Turnos (`battle_manager.gd`)
- **Turnos alternados:** Jogador e oponente jogam por turnos.
- **Vida:** Jogador e oponente começam com 10 de vida cada (`STARTING_HEALTH`).
- **Botão de fim de turno:** Existe um botão `EndTurnButton` que encerra o turno do jogador e inicia o turno do oponente.
- **Turno do oponente (IA simples):**
  1. Aguarda 1 segundo.
  2. Compra uma carta se houver cartas no baralho.
  3. Aguarda 1 segundo.
  4. Tenta jogar a carta de maior ataque em um slot vazio do campo.
  5. Se houver cartas do oponente no campo, elas atacam aleatoriamente uma carta do jogador no campo; se não houver, atacam o jogador diretamente.
- **Combate entre cartas:**
  - Uma carta atacante se move até a posição da carta defensora.
  - Ambas causam dano uma na outra com base em seu ataque (`attack`).
  - Cartas com vida zerada são destruídas e enviadas para o descarte (`discard`).
- **Ataque direto:** Se não houver cartas do oponente no campo, o jogador pode atacar o oponente diretamente com um monstro selecionado.
- **Controle de ataque por turno:** Cartas do jogador que já atacaram no turno são marcadas e não podem atacar novamente no mesmo turno (exceto se tiverem habilidade de ataque duplo).
- **Timer de batalha:** Um `Timer` (`BattleTimer`) é usado para criar pausas entre ações do oponente e animar o fluxo de turno.

### 2. Cartas (`card.gd`, `enemy_card.gd`)
- **Classe base `Card` (jogador):**
  - Sinais `hovered` e `hovered_off` para detecção de mouse sobre a carta.
  - Propriedades: `starting_position`, `card_slot_card_is_in`, `card_type`, `health`, `attack`, `defeated`, `ability_script`.
  - Detecta entrada/saída do mouse via `Area2D`.
- **Classe `EnemyCard` (oponente):**
  - Estrutura similar, mas simplificada (sem sinais de hover).
  - Propriedades: `starting_position`, `card_type`, `card_slot_card_is_in`, `health`, `attack`.
- **Tipos de carta:** `Monster` (criatura) e `Magic` (feitiço).

### 3. Banco de Dados de Cartas (`card_database.gd`)
- Dicionário estático `CARDS` contendo definições de cada carta:
  - `[attack, health, card_type, ability_script_path, ability_description]`
- Cartas atualmente cadastradas:
  - **Knight:** Ataque 2, Vida 3, Monstro, sem habilidade.
  - **Archer:** Ataque 1, Vida 1, Monstro, habilidade `arrow.gd` (dano direto ao oponente ao ser jogada).
  - **Demon:** Ataque 4, Vida 3, Monstro, sem habilidade.
  - **Soldier:** Ataque 1, Vida 2, Monstro, habilidade `attack_twice.gd` (ataca duas vezes no turno).
  - **Tornado:** Sem ataque/vida, Magia, habilidade `tornado.gd` (dano 1 em todas as cartas do oponente).

### 4. Baralho e Compra de Cartas (`deck.gd`, `opponent_deck.gd`)
- **Baralho do jogador (`deck.gd`):**
  - Lista fixa de nomes de cartas: `["Knight", "Archer", "Knight", "Demon", "Soldier", "Soldier", "Soldier", "Tornado"]`.
  - Embaralha ao iniciar (`_ready`).
  - Compra 5 cartas no início (`STARTING_HAND_SIZE = 5`).
  - Limite de 1 carta comprada por turno (`drawn_card_this_turn`).
  - Exibe quantidade de cartas restante no baralho via `RichTextLabel`.
  - Desativa o baralho visualmente quando vazio.
- **Baralho do oponente (`opponent_deck.gd`):**
  - Estrutura similar, com cartas `["Knight", "Archer", "Knight", "Demon", "Soldier", "Soldier", "Soldier"]`.
  - Não há limite explícito de compra por turno no oponente (compra 1 por turno do oponente na IA).

### 5. Mão do Jogador e do Oponente (`player_hand.gd`, `opponent_hand.gd`)
- Cartas são organizadas horizontalmente na parte inferior da tela (jogador) e superior (oponente).
- Posições calculadas centralizadas na tela com base no número de cartas (`CARD_WIDTH = 160`).
- Animação de movimento (`Tween`) quando cartas são adicionadas, removidas ou reposicionadas.
- `player_hand.gd`: `HAND_Y_POSITION = 955` (parte inferior).
- `opponent_hand.gd`: `HAND_Y_POSITION = -30` (parte superior).

### 6. Slots de Campo de Batalha (`monster_card_slot.gd`, `magic_card_slot.gd`)
- `monster_card_slot.gd`: Slots para cartas do tipo `Monster`. Propriedade `card_in_slot` e `card_slot_type = "Monster"`.
- `magic_card_slot.gd`: Slots para cartas do tipo `Magic`. Propriedade `card_in_slot` e `card_slot_type = "Magic"`.
- 5 slots de monstro do oponente são registrados no `battle_manager` (`EnemyCardSlot1` a `EnemyCardSlot5`).

### 7. Gerenciador de Cartas e Drag & Drop (`card_manager.gd`)
- **Seleção de carta para batalha:** Clicar em um monstro no campo seleciona-o para atacar. Clicar novamente desseleciona. Se houver cartas inimigas no campo, o jogador deve escolher um alvo; caso contrário, ataca o oponente diretamente.
- **Drag & Drop:**
  - Cartas na mão podem ser arrastadas pelo mouse.
  - Ao soltar, um raycast verifica se há um slot vazio compatível com o tipo da carta.
  - Se o slot for válido, a carta é movida para o campo, o slot é marcado como ocupado e a colisão do slot é desativada.
  - Se inválido, a carta retorna à mão.
- **Destaque (hover):** Carta sob o mouse aumenta de escala (`HOVER_SCALE = 0.85`) com `Tween` suave (`TRANS_CUBIC`, `EASE_OUT`).
- **Raycast:** Usa `PhysicsPointQueryParameters2D` para detectar cartas e slots sob o cursor, retornando a carta com maior `z_index` quando há sobreposição.
- **Limite:** Apenas 1 carta de monstro pode ser jogada por turno (`played_monster_card_this_turn`).

### 8. Gerenciador de Entrada (`input_manager.gd`)
- Sinais `left_mouse_button_clicked` e `left_mouse_button_released`.
- Ações de input: `leftClick` e `rightClick` configuradas no `project.godot`.
- Raycast no cursor para detectar cliques em cartas, baralho e cartas do oponente.
- Flag `inputs_disabled` para bloquear entrada durante animações e turnos do oponente.

### 9. Habilidades de Cartas (`Abilities/`)
Sistema baseado em eventos (trigger events). Cada habilidade tem um evento de disparo (`ABILITY_TRIGGER_EVENT`):
- **`arrow.gd`** (`card_placed`): Causa 1 de dano direto ao oponente quando a carta Archer é jogada.
- **`attack_twice.gd`** (`after_attack`): Remove a carta da lista de "já atacou este turno", permitindo um segundo ataque no mesmo turno.
- **`tornado.gd`** (`card_placed`): Causa 1 de dano a todas as cartas do oponente no campo, destruindo aquelas que chegarem a 0 de vida, e depois destrói a própria carta de Tornado.
- Cada habilidade pode desativar entradas e o botão de fim de turno durante sua execução.

### 10. UI e Texto (`description_text_label.gd`, `curved_rich_text.gd`)
- **`description_text_label.gd`:** `RichTextLabel` que ajusta automaticamente o tamanho da fonte para caber no espaço disponível (`fit_text`), variando entre `min_font_size` e `max_font_size`.
- **`curved_rich_text.gd`:** `@tool` que desenha texto com curvatura (arco) personagem por personagem, com controle de tamanho de fonte, espaçamento entre letras e quantidade de curva. Redesenha a cada frame (`_process`).

### 11. Cena Principal (`Main.tscn`)
- Contém os nós principais: `BattleManager`, `CardManager`, `InputManager`, `Deck`, `Deck2`, `PlayerHand`, `EnemyHand`, botão de fim de turno, painéis de vida, descarte, slots de campo, etc.

---

## ⚠️ Pontos de Atenção / Problemas Conhecidos (Protótipo)

- **Código acoplado:** Muitos scripts dependem diretamente uns dos outros via `@onready` e caminhos de nó (`%NodeName`), dificultando reutilização e manutenção.
- **Dados hardcoded:** Estatísticas de cartas e baralhos estão definidos diretamente nos scripts (`card_database.gd`, `deck.gd`, `opponent_deck.gd`), sem suporte a arquivos externos (JSON/CSV) ou editor de deck.
- **IA muito simples:** O oponente sempre joga a carta de maior ataque e escolhe alvos aleatórios, sem estratégia.
- **Sem sistema de mana/recursos:** Não há custos para jogar cartas; apenas o limite de 1 monstro por turno.
- **Sem animações de batalha elaboradas:** Movimentos são tweens lineares simples; não há partículas, efeitos visuais ou transições de carta.
- **UI básica:** Sem mão do oponente com cartas viradas (ocultas), sem indicador de turno claro, sem contador de mana.
- **Desempenho:** `curved_rich_text.gd` chama `queue_redraw()` a cada frame (`_process`), o que pode impactar desempenho se usado em muitos elementos.
- **Não há salvamento/carregamento:** Partidas não podem ser salvas ou carregadas.
- **Não há multijogador:** Apenas local 1v1 contra IA.

---

## 🚀 Sugestões de Melhorias (Estilo Gods Unchained / Magic: The Gathering)

Abaixo estão sugestões organizadas por categoria. **Não altere nada no código agora**; estas são apenas direções para futuras implementações.

### A. Sistema de Recursos (Mana / Energia)
- Implementar um sistema de mana semelhante ao Magic: The Gathering ou Gods Unchained:
  - Mana que se regenera a cada turno (ex: 1, 2, 3... até um máximo).
  - Cada carta tem um custo de mana para ser jogada.
  - Cartas de "terra" ou "recurso" que podem ser jogadas para aumentar o pool de mana permanente.
- Bar de mana visual no HUD com animação de preenchimento.

### B. Tipos de Carta e Palavras-chave (Keywords)
- Expandir o `card_database.gd` para suportar palavras-chave:
  - **Ataque Rápido (Charge/Haste):** Pode atacar no mesmo turno em que é jogado.
  - **Provocar (Taunt):** Força o oponente a atacar esta carta primeiro.
  - **Voadora (Flying):** Só pode ser bloqueada por outras voadoras.
  - **Morte Súbita (Deathrattle):** Efeito ao morrer.
  - **Esteouro (Overload):** Custo adiado para o próximo turno.
  - **Escudo Divino (Divine Shield):** Anula o próximo dano recebido.
- Tipos de carta adicionais: Feitiço, Arma, Herói, Locação, Artefato.

### C. Heróis / Líderes e Classes
- Cada jogador escolhe um herói/classe com:
  - Vida própria (ex: 30 HP ao invés de 10).
  - Poder de herói ativável por turno (custo de mana).
  - Baralho pré-construído ou personalizável por classe.
- Exemplo de classes: Mago, Guerreiro, Caçador, Clérigo, Necromante.

### D. Construção de Decks e Coleção
- Editor de deck dentro do jogo:
  - Limite de cópias por carta (ex: máximo 2 cópias de uma carta rara, 1 lendária).
  - Tamanho fixo do deck (ex: 30 cartas).
- Sistema de raridade: Comum, Incomum, Rara, Épica, Legendária.
- Coleção de cartas desbloqueáveis por progressão ou pacotes (booster packs).
- Salvar decks em arquivos JSON/CSV externos.

### E. IA do Oponente
- Substituir a IA aleatória por um sistema de decisão pontuado:
  - Avaliar o valor de jogar cada carta com base no estado do tabuleiro.
  - Priorizar remoção de ameaças do jogador.
  - Calcular trades favoráveis (troca de cartas no combate).
  - Decidir entre atacar o herói ou as criaturas do oponente.
- Dificuldade progressiva (Fácil, Médio, Difícil).

### F. Animações e Efeitos Visuais
- Animações de entrada de carta na mão (deslizar da mão com rotação leve).
- Animações de ataque com partículas de impacto.
- Efeitos visuais de habilidades (ex: seta para Arrow, tornado giratório para Tornado).
- Transições de turno comFade in/out.
- Cartas viradas para baixo na mão do oponente (revelar apenas ao jogar).
- Som de fundo e SFX (clique, compra de carta, ataque, vitória/derrota).

### G. UI / UX
- Indicador claro de turno (quem está jogando).
- Contador de mana atual / máximo.
- Tooltip ao passar o mouse sobre a carta mostrando descrição completa da habilidade.
- Botão de fim de turno com estado visual (ativado/desativado).
- Tela de vitória/derrota com opção de jogar novamente.
- Histórico de combate (log de eventos recentes).

### H. Arquitetura e Código (Otimização)
Dado que o projeto está mal otimizado, recomenda-se:
1. **Desacoplamento:** Substituir referências diretas (`%NodeName`) por sinais (Godot Signals) ou um sistema de eventos centralizado (`EventBus` / `Autoload`).
2. **Base de dados externa:** Mover `card_database.gd` para arquivos JSON/JSONL ou recursos (.tres/.gdextension) para permitir edição sem tocar no código.
3. **Gerenciamento de memória:** Usar `Object.free()` ou `queue_free()` corretamente ao destruir cartas; evitar vazamentos com `Tween` e `card_tweens` em `card_manager.gd`.
4. **Otimização de `curved_rich_text.gd`:** Remover `queue_redraw()` de `_process`; redesenhar apenas quando o texto ou parâmetros mudarem (`@tool` com `set`/`get` adequados).
5. **Pool de objetos:** Reutilizar instâncias de carta em vez de instanciar/destruir constantemente.
6. **Máquina de estados (State Machine):** Implementar estados de batalha (`EstadoDoJogador`, `EstadoDoOponente`, `EstadoAnimacao`, `EstadoFimDeJogo`) para evitar fluxo de controle confuso com `await`.
7. **Tipagem estática:** Aproveitar mais a tipagem estática do GDScript (`: Card`, `: int`, etc.) para evitar erros em tempo de execução.

### I. Multijogador e Rede (Futuro)
- Modo multijogador local (hotseat) no mesmo computador.
- Multijogador online usando `ENetMultiplayerPeer` ou WebSocket da Godot.
- Sincronização de estado de batalha e ações de cartas entre clientes.

### J. Persistência e Salvamento
- Salvar progresso da coleção, decks e vitórias em `user://`.
- Salvar/replayar partidas.

---

## 🗺 Roadmap Sugerido

| Fase | Objetivo | Exemplo de Entrega |
|------|----------|-------------------|
| 1 | Estabilizar protótipo | Corrigir bugs de turno, arrastar/soltar, UI básica |
| 2 | Sistema de mana | Custo de cartas, bar de mana, regeneração por turno |
| 3 | Palavras-chave | Ataque rápido, provocar, voadora |
| 4 | Heróis e classes | Vida 30, poder de herói, decks por classe |
| 5 | Construção de decks | Editor de deck, raridade, salvamento externo |
| 6 | IA melhorada | Decisão pontuada, dificuldades |
| 7 | Polish visual | Animações, partículas, tooltip, sons |
| 8 | Multijogador | Local e/ou online |

---

## ▶️ Como Executar

1. Instale a **Godot Engine 4.x** (recomendado 4.2 ou superior).
2. Abra o Godot e selecione **"Importar / Abrir Projeto"**.
3. Navegue até a pasta `LND_Prototipo` e selecione o arquivo `project.godot`.
4. Clique na cena `Main.tscn` no painel FileSystem e pressione **F6** (ou o botão "Play Project Scene") para iniciar.
5. Use o mouse para clicar, arrastar e soltar cartas. Clique em **End Turn** para passar o turno.

---

## 📄 Licença / Créditos

- As molduras de cartas em `Assets/Card_Game_Frames/` incluem arquivos `LICENSE.txt` e `README.txt` próprios. Verifique os termos antes de usar em projetos comerciais.
- Imagens de cartas e ícones são assets do protótipo.

---

*Documento gerado com base na análise estática do projeto. Nenhum arquivo de código-fonte foi modificado durante este processo.*
