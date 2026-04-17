# CAA App

Aplicativo Flutter para Comunicacao Aumentativa e Alternativa, com foco em acessibilidade, organizacao por categorias e persistencia local.

## Stack

- Flutter com Material Design 3
- Gerenciamento de estado com `Provider`
- Persistencia local com `sqflite`
- Selecao de imagens com `image_picker`
- Tipografia com `google_fonts`

## Decisao de arquitetura

O projeto foi organizado em camadas para facilitar manutencao e expansao futura:

- `models/`: entidades do dominio
- `services/`: infraestrutura local, banco e imagens
- `repositories/`: acesso e persistencia de dados
- `providers/`: estado da interface e regras de negocio
- `views/`: paginas e widgets reutilizaveis
- `utils/`: tema, rotas e paleta

`Provider` foi escolhido por combinar bem com um app local-first de medio porte, com baixo custo de manutencao, boa legibilidade e evolucao simples para novas features, como audio nos cards.

## Funcionalidades entregues

- Splash screen com `assets/logo_caa.png`
- Menu principal com categorias em grid moderno
- Tela de uso dos cards com selecao exclusiva
- Configuracoes para criar e editar categorias
- Gestao de cards por categoria com criacao, edicao e exclusao
- Persistencia em SQLite com seed inicial
- Estrutura preparada para imagens locais e expansao futura

## Estrutura principal

```text
lib/
├─ models/
├─ providers/
├─ repositories/
├─ services/
├─ utils/
└─ views/
   ├─ pages/
   └─ widgets/
```

## Como rodar com FVM

1. Garanta que a versao Flutter desejada esteja configurada no FVM.
2. Instale as dependencias:

```bash
fvm flutter pub get
```

3. Execute o app:

```bash
fvm flutter run
```

## Observacao importante sobre este workspace

Este repositorio estava vazio no inicio e, como a solicitacao foi nao executar comandos Flutter aqui, eu entreguei toda a camada de aplicacao (`lib/`, `assets/`, `pubspec.yaml`, etc.) sem rodar `flutter create`.

Se voce ainda nao tiver os diretorios nativos gerados (`android/`, `ios/`, `web/`, `windows/`, `linux/`, `macos/`), gere-os localmente antes da primeira execucao em um ambiente com permissao para comandos Flutter. A forma mais segura e:

1. criar um projeto Flutter vazio em outra pasta com `fvm flutter create nome_do_projeto`
2. copiar para ele os arquivos deste workspace (`lib/`, `assets/`, `pubspec.yaml`, `analysis_options.yaml` e `test/`)

## Melhorias futuras sugeridas

- suporte a audio por card
- exportacao e importacao de categorias
- ordenacao manual dos cards
- perfis de usuario
