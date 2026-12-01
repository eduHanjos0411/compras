# Compras: lista de compras com SQLite e arquitetura em camadas

Aplicativo Flutter para Android, feito a partir do tutorial integrador da **Aula 15** de Desenvolvimento para Dispositivos Móveis. Esta versão é uma lista de compras de peças de computador (processador, placa-mãe, memória, placa de vídeo etc.). Ela refaz a lista de compras da Aula 12 com arquitetura em camadas, gerenciamento de estado com Riverpod, banco SQLite, sincronização com um servidor simulado, navegação declarativa com ligação profunda e um canal de plataforma em Kotlin.

> **Download do APK:** [Releases](../../releases/latest) (arquivo `compras-eduardoanjos-v1.0.0.apk`)

## Funcionalidades

- Cadastro de itens com nome, categoria, quantidade e observação, com validação dos campos.
- Marcar itens como comprados e excluí-los arrastando o cartão para a esquerda.
- Edição em tela própria, com confirmação antes de descartar alterações não salvas.
- Dados guardados em um banco SQLite no aparelho.
- Envio das alterações a um servidor simulado, com nova tentativa automática e indicação dos itens pendentes.
- Aviso quando não há rede e sincronização automática quando a conexão volta.
- Abertura de um item diretamente pelo endereço `compras://app/item/<id>`.
- Tela "Sobre" com a identificação do aplicativo e da autoria, dados do aparelho obtidos por código Kotlin e a data de criação do banco local.

## Prints do app funcionando

| Lista de itens | Novo item | Sem conexão |
|---|---|---|
| ![Lista de itens](docs/prints/lista.png) | ![Formulário de novo item](docs/prints/novo-item.png) | ![Aviso de ausência de rede](docs/prints/offline.png) |

| Descartar alterações | Sobre | Tablet (3 colunas) |
|---|---|---|
| ![Diálogo de descarte](docs/prints/descarte.png) | ![Tela Sobre](docs/prints/sobre.png) | ![Grade em tela larga](docs/prints/tablet.png) |

## Arquitetura

O aplicativo usa **arquitetura em camadas** (Aula 11), com três camadas e dependências que sempre apontam para o domínio:

```text
┌──────────────────────── Apresentação ────────────────────────┐
│ telas e componentes (widgets)                                │
│ providers.dart: estado observado pela interface e montagem   │
│                 das dependências                             │
└───────────────┬──────────────────────────────────────────────┘
                │ usa
┌───────────────▼──────────────────────────────────────────────┐
│ Domínio: Item, regras de validação e ordenação,              │
│          contrato ItemRepository                             │
└───────────────▲──────────────────────────────────────────────┘
                │ implementa
┌───────────────┴──────────────────────────────────────────────┐
│ Dados: SQLite, servidor simulado, sincronização,             │
│        canal de plataforma                                   │
└──────────────────────────────────────────────────────────────┘
```

### Camadas

| Camada | Pasta | O que faz |
|---|---|---|
| **Domínio** | `lib/dominio/` | Entidade imutável `Item`, regras puras (`validarNome`, `ajustarQuantidade`, `ordenarParaExibicao`, `resumir`) e o contrato `ItemRepository`. Não importa Flutter, SQLite nem pacotes de rede, então pode ser testada com Dart puro. |
| **Dados** | `lib/dados/` | `ItemRepositorySqlite` implementa o contrato do domínio usando `sqflite`. `item_mapper.dart` converte `Item` em linha da tabela e vice-versa. `ServicoRemotoSimulado` imita uma API com latência e falhas, `comNovaTentativa` repete falhas transitórias com backoff exponencial e *jitter*, e `Sincronizador` envia os itens pendentes. `DispositivoNativo` é o lado Dart do `MethodChannel`. |
| **Apresentação** | `lib/apresentacao/` | Telas e componentes (widgets), rotas do `go_router` e `providers.dart`, que guarda o estado observado pela interface (`AsyncNotifier`, `Notifier`, `StreamProvider`, `FutureProvider`). |

### Decisões principais

- **Inversão de dependência.** O domínio declara o contrato `ItemRepository` e a camada de dados o implementa. A seta entre domínio e dados aponta para cima: os dados dependem do domínio, nunca o contrário.
- **Ponto de montagem único (*composition root*).** `providers.dart` é o único arquivo que conhece as classes concretas e decide que o repositório usado em produção é o `ItemRepositorySqlite`. As telas pedem apenas um `ItemRepository`. Nos testes, o provider é trocado por um repositório em memória (`overrideWithValue`).
- **Estado com Riverpod.** `ItensNotifier` (`AsyncNotifier`) carrega e altera a lista. A interface trata os estados de carregamento, erro e dados com `.when`. A exclusão é otimista, porque o `Dismissible` exige que o item saia da lista na hora.
- **SQLite com defesa em profundidade.** A tabela `itens` tem `CHECK (quantidade BETWEEN 1 AND 99)`, repetindo a regra de domínio. As consultas usam parâmetros `?` para evitar injeção de SQL. A fábrica do banco é injetada, o que permite testar o repositório no computador com `sqflite_common_ffi`.
- **Concorrência otimista na sincronização.** `marcarComoSincronizado` só marca o item como enviado se `atualizado_em` ainda for o da versão enviada. Assim, uma edição feita durante o envio não é perdida.
- **Navegação declarativa.** As rotas `item/novo`, `item/:id` e `sobre` são filhas de `/`. Por isso, ao abrir um item pela ligação profunda, "voltar" leva à lista em vez de fechar o app. Ao sair de um formulário alterado, `PopScope` pede confirmação.
- **Canal de plataforma.** `MainActivity.kt` responde ao método `obterInformacoes` no canal `compras/dispositivo` com fabricante, modelo, versão do Android e nível da bateria.
- **Responsividade e acessibilidade.** `LayoutBuilder` monta uma grade de 1, 2 ou 3 colunas (pontos de quebra em 600 e 840 dp). A altura dos cartões acompanha a escala de fonte do sistema. Há temas claro e escuro gerados da mesma cor semente, `semanticLabel` e `tooltip` para o leitor de tela, e `Semantics(liveRegion:)` no aviso de ausência de rede.

### Fluxo de uma ação (marcar como comprado)

1. O `Checkbox` do `CartaoItem` chama `ItensNotifier.alternarComprado(item)`.
2. O notifier cria uma cópia do item com `comprado` invertido e chama `ItemRepository.salvar`.
3. O repositório SQLite faz um `UPDATE` e marca o item como pendente de envio (`sincronizado = 0`).
4. O notifier relê a tabela, ordena com `ordenarParaExibicao` e publica o resultado em `state`.
5. Os widgets que observam `itensProvider` são reconstruídos: o cartão aparece riscado, desce para o fim da lista e mostra o ícone de "aguardando envio".

## Estrutura do projeto

```text
lib/
├── main.dart                       ← ponto de entrada (ProviderScope)
├── app.dart                        ← MaterialApp, temas e roteador
├── config/identidade.dart          ← nome, autoria, cor e categorias
├── dominio/                        ← item.dart, regras_item.dart, item_repository.dart
├── dados/
│   ├── local/                      ← banco_de_dados.dart, item_mapper.dart, item_repository_sqlite.dart
│   ├── remoto/                     ← nova_tentativa.dart, servico_remoto_simulado.dart
│   ├── plataforma/                 ← dispositivo_nativo.dart
│   └── sincronizador.dart
└── apresentacao/
    ├── providers.dart
    ├── rotas.dart
    ├── telas/                      ← lista, item, sobre, não encontrada
    └── componentes/                ← cartao_item.dart, faixa_offline.dart
android/app/src/main/
├── AndroidManifest.xml             ← nome no inicializador e ligação profunda
└── kotlin/br/com/eduardoanjos/compras/MainActivity.kt  ← lado nativo do canal
test/                               ← testes de domínio, dados (SQLite real) e interface
```

## Tecnologias

| Pacote | Camada | Finalidade |
|---|---|---|
| `flutter_riverpod` | Apresentação | Gerenciamento de estado e injeção de dependências |
| `go_router` | Apresentação | Rotas declarativas e ligação profunda |
| `sqflite` | Dados | Acesso ao SQLite do Android |
| `path` | Dados | Caminho do arquivo do banco |
| `connectivity_plus` | Dados/apresentação | Observação do estado da rede |
| `sqflite_common_ffi` (dev) | Testes | SQLite no computador, para testar o repositório sem emulador |

## Como executar

Requisitos: Flutter 3.35 ou superior com a toolchain Android configurada (`flutter doctor`).

```bash
flutter pub get
flutter run
```

### Testes

```bash
flutter analyze
flutter test
```

São 16 testes: regras de domínio, nova tentativa, repositório com SQLite em memória e um teste de interface do fluxo da lista.

### Gerar o APK

```bash
flutter build apk
```

O arquivo fica em `build/app/outputs/flutter-apk/app-release.apk`.

### Testar a ligação profunda

```bash
adb shell am start -W -a android.intent.action.VIEW -d "compras://app/item/1" br.com.eduardoanjos.compras
```

## Autoria

Eduardo Henrique Vieira dos Anjos (matrícula 242016600017), Desenvolvimento para Dispositivos Móveis, 2026.
