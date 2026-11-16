# Guia de publicação: GitHub e APK

Passo a passo para cumprir os dois itens da avaliação:

1. publicar o código em um repositório público no GitHub e publicar o APK (7 pontos);
2. ter um README com prints do app funcionando e a explicação da arquitetura (3 pontos).

O código do tutorial já está pronto e versionado com commits semânticos. Faltam as etapas que exigem o Flutter instalado e a sua conta do GitHub.

> Os comandos abaixo são para o PowerShell, executados na pasta `compras`.

---

## 0. Pré-requisitos

- Ambiente da §1 do tutorial: Flutter, Android Studio (SDK e emulador), licenças aceitas e **Modo de Desenvolvedor** do Windows ligado.
- `flutter doctor -v` com `[√]` em **Flutter**, **Android toolchain** e **Android Studio**.
- Uma conta no [github.com](https://github.com).
- Opcional: [GitHub CLI](https://cli.github.com/) (`gh`), que simplifica os passos 6 e 7.

> **Caminho do projeto.** O tutorial recomenda uma pasta curta e sem espaços, como `C:\dev\projetos\compras`. Se o build falhar com `Font subsetting failed` ou erro de caminho, mova a pasta `compras` inteira (incluindo a pasta oculta `.git`) para `C:\dev\projetos`.

---

## 1. Completar os arquivos gerados pelo `flutter create`

O repositório tem todo o código-fonte e a configuração Android em texto. Faltam alguns arquivos que o `flutter create` gera e que não podem ser escritos à mão: os ícones `mipmap-*/ic_launcher.png`, o `local.properties` (que aponta para o seu SDK) e o `.metadata`.

Execute na pasta do projeto, **com o ponto no final**:

```powershell
flutter create --org br.com.eduardoanjos --platforms android .
```

Quando a pasta já tem um projeto, o comando **só cria os arquivos que faltam** e mantém os existentes (`lib/`, `pubspec.yaml`, `AndroidManifest.xml`, `MainActivity.kt` e outros).

Depois, apague o teste de exemplo que ele recria (Passo 1.1 do tutorial):

```powershell
del test\widget_test.dart
```

Para conferir se nada do tutorial foi sobrescrito:

```powershell
git status
git diff
```

O `git diff` deve vir **vazio**: só aparecem arquivos novos (não rastreados). Se algum arquivo existente mudou, desfaça com `git checkout -- <arquivo>`.

## 2. Instalar as dependências e validar

```powershell
flutter pub get
flutter analyze
flutter test
```

Resultado esperado: `No issues found!` e `All tests passed!` (16 testes).

Se o teste do repositório falhar mencionando `sqlite3.dll`, siga a observação da §5.2 do tutorial: baixe o *Precompiled Binaries for Windows* (64 bits) em [sqlite.org/download.html](https://sqlite.org/download.html), extraia `sqlite3.dll` em uma pasta do `Path` e abra um novo terminal.

## 3. Completar a identidade

Em `lib/config/identidade.dart`, troque o integrante pelo seu **nome completo** e pela **matrícula** real e remova o comentário `TODO(autoria)`. A lista de verificação final do tutorial pede que nenhum valor de exemplo continue no código.

```dart
static const integrantes = [
  Integrante(nome: 'Seu Nome Completo', matricula: '123456789'),
];
```

## 4. Executar e tirar os prints

1. Abra um emulador (ou conecte o celular) e rode `flutter run`, ou aperte **F5** no VS Code.
2. Cadastre alguns itens, marque um como comprado e siga o roteiro da §5.4 do tutorial.
3. Tire os prints e salve em `docs/prints/` **com estes nomes exatos**, que já estão referenciados no `README.md`:

| Arquivo | O que mostrar |
|---|---|
| `lista.png` | Lista com itens, resumo de progresso e ícones de envio |
| `novo-item.png` | Formulário de novo item (pode ser com a mensagem de validação) |
| `offline.png` | Faixa "Sem conexão" (ative o modo avião) |
| `descarte.png` | Diálogo "Descartar alterações?" |
| `sobre.png` | Tela Sobre com autoria, dados do aparelho e data do banco |
| `tablet.png` | Grade com 2 ou 3 colunas em um emulador de tablet ou dobrável |

Formas de capturar:

- **Emulador:** botão de câmera na barra lateral do emulador.
- **Terminal:** `flutter screenshot --out docs\prints\lista.png`.
- **Celular:** print normal do aparelho, depois copie o arquivo para o computador.

Se preferir menos prints, apague as linhas correspondentes da tabela no `README.md` para não deixar imagens quebradas.

## 5. Gerar o APK

Se for gerar uma nova versão, ajuste `version:` no `pubspec.yaml` (por exemplo, `1.0.1+2`).

```powershell
flutter build apk
```

Depois, renomeie o arquivo com o identificador e a versão, como sugere a §6.1 do tutorial:

```powershell
Copy-Item build\app\outputs\flutter-apk\app-release.apk compras-eduardoanjos-v1.0.0.apk
```

Teste a instalação em um aparelho ou emulador:

```powershell
adb install -r compras-eduardoanjos-v1.0.0.apk
```

> O `.gitignore` ignora `*.apk`. O APK **não vai para o código do repositório**: ele é publicado como anexo de uma *release* (passo 7), que é a forma correta de distribuir binários no GitHub.

## 6. Commitar e publicar o repositório

### 6.1 Commitar o que foi gerado nos passos 1 a 4

Seguindo o padrão de commits semânticos usado no histórico:

```powershell
git add android .metadata pubspec.lock
git commit -m "chore(android): adiciona recursos gerados pelo flutter create"
```

```powershell
git add lib/config/identidade.dart
git commit -m "feat(config): define autoria e matrícula"
```

```powershell
git add docs/prints
git commit -m "docs: adiciona prints do app em execução"
```

> Em um aplicativo, o `pubspec.lock` **deve** ser commitado, porque garante que todos compilem com as mesmas versões dos pacotes.

### 6.2 Conferir o autor dos commits

Os commits foram criados com o e-mail configurado **apenas neste repositório**. Como o repositório será público, esse e-mail ficará visível. Para usar o e-mail privado do GitHub, pegue o endereço `ID+usuario@users.noreply.github.com` em *GitHub > Settings > Emails* e rode:

```powershell
git config user.email "ID+usuario@users.noreply.github.com"
git rebase -r --root --exec "git commit --amend --no-edit --reset-author"
```

O segundo comando reescreve o autor de todos os commits. Faça isso **antes** do primeiro push.

### 6.3 Criar o repositório público e enviar

**Opção A: GitHub CLI**

```powershell
gh auth login
gh repo create compras --public --source . --remote origin --push --description "Lista de compras Flutter com SQLite e arquitetura em camadas (Aula 15)"
```

**Opção B: pelo site**

1. Em [github.com/new](https://github.com/new), dê o nome `compras`, marque **Public** e **não** marque "Add a README", ".gitignore" nem "license" (o repositório já tem esses arquivos).
2. Clique em **Create repository** e rode os comandos que o GitHub mostra para um repositório existente:

```powershell
git remote add origin https://github.com/SEU-USUARIO/compras.git
git push -u origin main
```

## 7. Publicar o APK em uma release

**Opção A: GitHub CLI**

```powershell
gh release create v1.0.0 compras-eduardoanjos-v1.0.0.apk --title "Compras v1.0.0" --notes "Primeira versão do aplicativo da Aula 15. APK universal assinado com a chave de depuração; para instalar, permita 'Instalar apps desconhecidos'."
```

**Opção B: pelo site**

1. Na página do repositório, clique em **Releases > Create a new release**.
2. Em **Choose a tag**, digite `v1.0.0` e escolha **Create new tag**.
3. Título: `Compras v1.0.0`. Na descrição, explique o que é o APK e como instalar.
4. Arraste o arquivo `compras-eduardoanjos-v1.0.0.apk` para a área **Attach binaries**.
5. Clique em **Publish release**.

O link `Releases` no topo do `README.md` (`../../releases/latest`) já aponta para a última release, sem precisar editar.

## 8. Conferência final antes de entregar

- [ ] Repositório **público**: abra o link em uma janela anônima.
- [ ] O `README.md` mostra os prints, sem imagens quebradas, e a seção **Arquitetura**.
- [ ] A release `v1.0.0` tem o `.apk` anexado e o download funciona.
- [ ] O APK instala em um aparelho diferente do usado no desenvolvimento. Se aparecer `INSTALL_FAILED_UPDATE_INCOMPATIBLE`, desinstale a versão anterior (§6.3 do tutorial).
- [ ] `identidade.dart` sem valores de exemplo; `applicationId` = `br.com.eduardoanjos.compras`.
- [ ] Os itens da "Verificação final" do tutorial estão atendidos.

Por fim, envie o link do repositório (`https://github.com/SEU-USUARIO/compras`) na atividade do Moodle.
