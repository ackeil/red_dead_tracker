# RDR2 · 100% — checklist pessoal (Flutter / Android)

App simples para marcar o progresso rumo aos 100% de *Red Dead Redemption 2*, seguindo
as planilhas **"The Schedule"** do guia
[RDR2 100% Completion Strategy Guide](https://gtaforums.com/topic/922595-rdr2-100-completion-strategy-guide/)
(Jimbatron, GTAForums).

- **489 tarefas** em 34 planilhas: Capítulos 1 a 6 e Epílogo, na ordem do guia.
- **424 links de vídeo** (YouTube) abrem direto no app do YouTube. Um deles já começa no minuto certo (9:18).
- **57 pontos de interesse** da [lista da IGN](https://www.ign.com/wikis/red-dead-redemption-2/Points_of_Interest),
  numa aba **Pontos de interesse** no fim de cada capítulo, conforme a região do acampamento:

  | Capítulo | Acampamento | Regiões dos pontos de interesse |
  |---|---|---|
  | 1 | Colter (Grizzlies West) | nenhum: o capítulo não tem exploração livre |
  | 2 | Horseshoe Overlook (Heartlands) | Heartlands, Cumberland Forest, Grizzlies East e West (13) |
  | 3 | Clemens Point (Scarlett Meadows) | Scarlett Meadows (4) |
  | 4 | Shady Belle (Bayou Nwa) | Bayou Nwa, Bluewater Marsh (4) |
  | 5 | Guarma | nenhum |
  | 6 | Beaver Hollow (Roanoke Ridge) | Roanoke Ridge (13) |
  | Epílogo | Pronghorn Ranch / Beecher's Hope (West Elizabeth) | Big Valley, Tall Trees, New Austin, Bayou Nwa e Blackwater (23) |

  A lista da IGN tem 49 pontos, e o mapa interativo dela traz mais 9 (Coal Mine Writing,
  Devil's Cave, Painting in Cabin e as 6 escritas misteriosas de Blackwater), que entraram
  no fim das abas do Cap. 6 e do Epílogo. O "Trading Post" já aparece no roteiro (Cap. 2,
  Parte I) e é o único ponto de interesse que conta para os 100%. Por isso todos os pontos
  das abas ficam marcados como *Não conta p/ 100%*. Cada ponto tem um botão
  **Buscar vídeo**, que abre a busca no YouTube.
- **Mapa interativo** (aba **Mapa**, na barra de baixo): o mapa do jogo com um pino para
  cada ponto de interesse (e o Trading Post do roteiro). Tocar no pino abre o card da
  tarefa, e marcar ali é o mesmo que marcar na lista. Dá para filtrar por capítulo e
  esconder os concluídos. Os tiles são os mesmos do
  [mapa da IGN](https://www.ign.com/maps/red-dead-redemption-2/world?filter=32), hospedados
  pela MapGenie, e precisam de internet; o que já foi visto fica em cache no celular. As
  coordenadas vêm do mesmo mapa. Só o "Hidden Tunnel" não está nele e fica apenas na lista.
- **22 pedidos do acampamento** (*item requests* dos companheiros), segundo o
  [guia da Game Rant](https://gamerant.com/red-dead-redemption-2-companion-item-request-guide/),
  numa aba **Pedidos do acampamento** no capítulo em que cada pedido começa a aparecer:
  15 no Cap. 2, 5 no Cap. 3 e 2 no Epílogo. Cada card mostra quando o pedido fica
  disponível (muitos valem do Cap. 2 ao 4), como ele aparece no acampamento, onde achar o
  item e a recompensa, com os botões **Buscar vídeo** e **Guia Game Rant**. Os pedidos não
  contam para os 100% e ficam marcados como opcionais. Completar 5 deles desbloqueia o
  troféu "Errand Boy".
- **Animais da região** (botão 🐾 em cada capítulo): uma lista de consulta, sem checklist, com
  os animais que o [guia de animais da IGN](https://www.ign.com/wikis/red-dead-redemption-2/Animals)
  situa nas regiões perto do acampamento. Cada espécie tem um botão **Guia IGN** que abre a
  página dela. São 55 espécies (75 dos 178 animais da lista), 16 delas lendárias. Para os
  animais, o Capítulo 2 também inclui Big Valley, do outro lado do Rio Dakota (o roteiro já
  caça o Buck lendário lá no Cap. 2). O Bull Gator lendário aparece só a partir do Cap. 6,
  como a IGN avisa. Os outros 103 animais não têm página de localização na IGN e ficam numa
  lista à parte, com link para a lista completa. Guarma não tem nenhum animal com localização no guia.
- Tudo salvo **só no celular** (SharedPreferences), sem internet, conta ou servidor.

## Funções

| Onde | O quê |
|---|---|
| Início | % total, progresso por capítulo, botão **Continuar de onde parei** (abre a próxima tarefa pendente) |
| Capítulo | Abas por parte (Parte I, II…), check em cada tarefa, botão **Marcar/Desmarcar tudo** da parte, botão 🐾 **Animais da região** |
| Card da tarefa | Tipo (Story, Gambler 4…), ícone do mapa, local, observações do guia (toque para expandir), botões de vídeo |
| 🔍 Busca | Procura por missão, local, desafio ou texto das observações |
| ⋮ Menu | Ocultar concluídas · Ocultar itens "Non 100%" · Exportar/Importar backup · Zerar · Sobre |

O texto das tarefas está no idioma original do guia (inglês), e a interface está em português.
Itens marcados como **"Non 100%"** no guia (ex.: pegar a barra de ouro) aparecem com a
etiqueta *Não conta p/ 100%* e podem ser ocultados pelo menu.

**Backup:** como o progresso fica só no aparelho, desinstalar o app apaga tudo. Use
*⋮ → Exportar progresso* de vez em quando. Ele gera um código (`RDR2v2-…`), que você cola de volta em
*Importar progresso*. O código guarda os IDs das tarefas, então continua valendo quando o
app ganha seções novas. Os códigos antigos (`RDR2-489-…`, `RDR2-537-…`) também são aceitos.

## Como instalar no celular

### Opção A: pelo seu PC (precisa do Flutter SDK + Android SDK)

```powershell
cd rdr2_checklist
.\setup.ps1              # Windows (no Linux/macOS: ./setup.sh)
flutter run --release    # com o celular conectado via USB (depuração USB ativa)
```

O `setup` roda `flutter create` só para gerar a pasta `android/` (os arquivos do app não
são sobrescritos), muda o nome do app para "RDR2 100%" e baixa as dependências.

Para gerar só o APK e instalar manualmente:

```powershell
flutter build apk --release
# arquivo: build/app/outputs/flutter-apk/app-release.apk
```

Copie o APK para o celular e abra o arquivo. O Android vai pedir para permitir
"instalar apps desconhecidos". O APK é assinado com a chave de debug, o que basta para
uso pessoal.

### Opção B: sem instalar nada (GitHub Actions)

Suba a pasta para um repositório **privado** no GitHub e abra *Actions → Build APK → Run workflow*.
No fim da execução, baixe o APK em **Artifacts**.

## Estrutura

```
assets/data/schedule.json   ← tarefas do guia + pontos de interesse + pedidos do acampamento
assets/data/animals.json    ← animais da IGN por região e capítulo
lib/models.dart             ← Guide / Chapter / Section / Task / Video
lib/progress_store.dart     ← progresso local
lib/backup.dart             ← códigos de backup (formato novo e antigos)
lib/screens/                ← início (Lista/Mapa), capítulo, mapa, busca
lib/widgets/                ← card da tarefa, menu, componentes
```

Para corrigir ou acrescentar uma tarefa, edite `schedule.json`. O progresso é guardado
pelo `id` de cada tarefa (ex.: `ch3-s5-12`, `ch2-req-07`). Não renumere IDs existentes:
acrescente tarefas novas no fim da seção, ou em seções novas.
