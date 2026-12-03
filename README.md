# MestrePro — App de Gestão de Obras e Equipes

Aplicativo multiplataforma desenvolvido em **Flutter / Dart** para mestres de obras, encarregados e equipes de construção civil. O **MestrePro** centraliza o cadastro de empreendimentos (obras), gestão de colaboradores, apontamento diário e mensal de frequência (**Livro de Ponto**), cálculo automático de diárias e emissão nativa de relatórios financeiros e folhas de frequência em **PDF** e **Excel (`.xlsx`)**.

O projeto foi concebido como a reconstrução nativa em Flutter de um protótipo web híbrido anterior (React + TypeScript + Capacitor + Supabase), conforme documentado em [`docs/GUIA_IMPLEMENTACAO_MESTREPRO_FLUTTER.md`](docs/GUIA_IMPLEMENTACAO_MESTREPRO_FLUTTER.md).

---

## Sumário

- [Decisões Técnicas](#decisões-técnicas)
- [Principais Componentes](#principais-componentes)
- [Separação e Organização de Pastas](#separação-e-organização-de-pastas)
- [Boas Práticas Adotadas](#boas-práticas-adotadas)
- [Banco de Dados e Estratégia de Persistência](#banco-de-dados-e-estratégia-de-persistência)
- [Limitações Técnicas: O que foi possível e o que não foi](#limitações-técnicas-o-que-foi-possível-e-o-que-não-foi)
- [Como Executar o Projeto](#como-executar-o-projeto)

---

## Decisões Técnicas

1. **Flutter (Dart `>=3.4.1 <4.0.0`) com Material 3:**
   - Substitui o modelo híbrido em WebView (Capacitor) por renderização nativa, oferecendo rolagem fluida em listas e calendários densos, além de compilação única para Android, iOS, Web e Desktop (incluindo suporte ao runner Windows).

2. **Gerenciamento de Estado Reativo com `flutter_bloc` (`Cubit`) e `Equatable`:**
   - O estado global da aplicação (`AppStateModel`) é gerenciado pelo `AppCubit` (`lib/core/state/app_cubit.dart`).
   - A escolha pelo `Cubit` viabiliza **UI Otimista com Rollback**: ao criar, editar, excluir ou lançar um ponto, a UI e o cache local são atualizados imediatamente com o novo estado; caso a chamada remota ao Supabase falhe, o estado anterior (`previousData`) é restaurado e salvo novamente no cache local.

3. **Backend as a Service com Supabase (`supabase_flutter`):**
   - Toda a autenticação (e-mail/senha, cadastro de Mestre e vínculo de Funcionário via código de acesso) e o armazenamento em nuvem utilizam o Supabase (Auth + PostgreSQL via PostgREST).
   - As credenciais podem ser sobrescritas em tempo de build via `--dart-define` (`SUPABASE_URL` e `SUPABASE_ANON_KEY`) através da classe `Env` (`lib/core/config/env.dart`).

4. **Estratégia Cache-First no Carregamento (`shared_preferences`):**
   - Na inicialização da sessão (`AppCubit.checkAuth`), o aplicativo carrega imediatamente o último snapshot salvo localmente por usuário (`mestrepro_db_v1_<userId>`) antes de buscar a atualização remota (`loadRemoteState`) em segundo plano.
   - Se o dispositivo estiver sem conexão no momento da inicialização, `main.dart` captura a falha de inicialização do Supabase e `MestreProRepository.loadRemoteState` retorna o cache local como fallback.

5. **Geração Binária Nativa de Relatórios (`pdf`, `excel`, `path_provider`, `share_plus`):**
   - Em vez de depender de pontes JavaScript ou renderização HTML para gerar arquivos, `ReportExportService` (`lib/features/reports/data/services/report_export_service.dart`) gera os binários `.pdf` e `.xlsx` diretamente em memória Dart, grava em diretório temporário (`getTemporaryDirectory`) e aciona o compartilhamento nativo do sistema operacional (`Share.shareXFiles`).

6. **Design System Centralizado:**
   - Paleta inspirada no ambiente de construção civil (`AppColors`: `orange-600` `#EA580C`, `slate-900` `#0F172A`, `slate-50` `#F8FAFC`), tipografia com fonte **Inter** via `google_fonts` (`AppTextStyles`), tema unificado (`AppTheme.light()`) e iconografia com `lucide_icons_flutter`.

---

## Principais Componentes

### Núcleo Compartilhado (`lib/core/`)

| Componente | Arquivo | Responsabilidade |
| :--- | :--- | :--- |
| **`AppCubit` / `AppStateModel`** | `lib/core/state/app_cubit.dart` | Orquestra autenticação, troca de páginas, seleção da obra ativa, operações CRUD otimistas com rollback, validação de conflitos (`RN-001`) e cálculo de diárias (`RN-002`). |
| **`MestreProRepository` / `MestreProState`** | `lib/core/services/mestre_pro_repository.dart` | Centraliza a serialização do snapshot local (`SharedPreferences`) e todas as chamadas REST/Auth ao `SupabaseClient`. |
| **`MestreProHeader`** | `lib/core/ui/components/app_header.dart` | Cabeçalho fixo com botão de menu, nome da obra ativa (`OBRA SELECIONADA`) e avatar com iniciais do usuário. |
| **`MestreProDrawer`** | `lib/core/ui/components/app_drawer.dart` | Menu lateral escuro com itens filtrados dinamicamente pelo papel do usuário (`MASTER`, `WORKER`, `ADMIN`) e confirmação de logout. |
| **Componentes Atômicos** | `lib/core/ui/components/` | `AppButton` (variantes `primary`, `secondary`, `danger`), `AppTextField`, `ConfirmationDialog`, `StatCard` e `EmptyState`. |
| **Tema, Erros e Utilitários** | `lib/core/constants/`, `theme/`, `errors/`, `utils/` | `AppColors`, `AppTextStyles`, `AppTheme`, `StorageKeys`, hierarquia `Failure` (`NetworkFailure`, `AuthFailure`, `DatabaseFailure`, `ConflictFailure`, `ValidationFailure`), `CurrencyFormatter` e `DateFormatter`. |

### Módulos Funcionais (`lib/features/`)

- **`auth` (`AuthScreen`):** Tela única com alternância em abas entre *Entrar*, *Cadastrar MASTER* e *Sou Funcionário* (com validação de código de acesso).
- **`home` (`HomeScreen`):** Shell autenticado que integra `MestreProHeader`, `MestreProDrawer`, bottom sheet de perfil/encerramento de sessão e renderiza a view correspondente ao `MestreProPage` ativo.
- **`dashboard` (`DashboardView`):** Painel com 4 indicadores (`Obras`, `Equipe`, `Registros` e `Custo Total` da obra ativa), atalhos de ações rápidas e card detalhado da obra em foco.
- **`projects` (`ProjectsView`):** CRUD completo de empreendimentos com formulário expansível, suporte a campos personalizados de projeto, destaque visual para a obra em foco e botão `Ativar Obra`.
- **`workers` (`WorkersView`):** CRUD de colaboradores com cargo/função, tipo de acordo (`PaymentType`: Diária, Semanal, Quinzenal, Mensal, Tarefa), valor base e campos personalizados de trabalhador.
- **`attendance` (`AttendanceView`):** Núcleo operacional de Livro de Ponto com dois modos:
  - **Por Data:** seleção de dia (limitado entre `startDate` da obra e hoje) e marcação rápida de `INTEIRA`, `MEIA`, `FALTA` ou remoção do lançamento.
  - **Por Equipe:** seleção horizontal do colaborador e calendário mensal interativo com ciclo por toque (*Vazio → Inteira → Meia → Falta → Vazio*), bloqueio de dias inválidos e alerta de conflito entre obras.
- **`reports` (`ReportsView` + `ReportExportService`):**
  - **Financeiro da Obra:** gera **PDF (A4 Retrato)** e **Excel (`.xlsx`)** consolidando dias inteiros, meias diárias, faltas, total a receber e colunas dinâmicas opcionais dos campos customizados de trabalhador.
  - **Frequência Mensal:** gera **PDF (A4 Paisagem)** agrupado por cargo, com colunas dos dias 1 a 31, nos modos **Preenchido** (`X` para inteira, `½` para meia) ou **Vazio** (modelo em branco para prancheta).
- **`settings` (`SettingsView`):** Gerenciamento de campos personalizados para `Funcionários` (`WORKER`) e `Obras` (`PROJECT`), definindo rótulo, tipo (`text`, `number`, `date`, `select`) e obrigatoriedade.

### Enums Compartilhados (`lib/shared/enums/`)

- `AttendanceType`: `full` (`INTEIRA`, multiplicador `1.0`), `half` (`MEIA`, multiplicador `0.5`), `absent` (`FALTA`, multiplicador `0.0`).
- `PaymentType`: `daily` (`Diária`), `weekly` (`Semanal`), `fortnightly` (`Quinzenal`), `monthly` (`Mensal`), `task` (`Tarefa`).
- `UserRole`: `admin` (`ADMIN`), `master` (`MASTER`), `worker` (`WORKER`).

---

## Separação e Organização de Pastas

O projeto segue o modelo **Feature-First** combinado com a separação interna inspirada em **Clean Architecture** (`domain/`, `data/`, `presentation/`), além das camadas transversais `core/` e `shared/`:

```text
lib/
├── main.dart                                # Bootstrap do Flutter e inicialização tolerante a falha do Supabase
├── app.dart                                 # MestreProApp (BlocProvider<AppCubit>, AppTheme, troca Auth/Home)
│
├── core/                                    # Infraestrutura e UI compartilhada por todo o app
│   ├── config/
│   │   └── env.dart                         # Variáveis SUPABASE_URL e SUPABASE_ANON_KEY (--dart-define)
│   ├── constants/
│   │   ├── app_colors.dart                  # Tokens de cores
│   │   ├── app_text_styles.dart             # Tokens tipográficos (Inter)
│   │   └── storage_keys.dart                # Chaves de armazenamento local
│   ├── errors/
│   │   └── failures.dart                    # Hierarquia de falhas tipadas (Failure)
│   ├── services/
│   │   └── mestre_pro_repository.dart       # Repositório unificado (SharedPreferences + Supabase) e MestreProState
│   ├── state/
│   │   └── app_cubit.dart                   # Gerenciador de estado global e ações de negócio
│   ├── theme/
│   │   └── app_theme.dart                   # ThemeData Material 3
│   ├── ui/
│   │   └── components/                      # Widgets reutilizáveis (AppButton, AppTextField, Drawer, Header, etc.)
│   └── utils/
│       ├── currency_formatter.dart          # Formatação monetária pt_BR
│       └── date_formatter.dart              # Formatação de datas ISO / BR / US
│
├── features/                                # Módulos verticais por funcionalidade
│   ├── attendance/
│   │   ├── data/models/attendance_dto.dart
│   │   ├── domain/models/attendance.dart
│   │   ├── domain/repositories/attendance_repository.dart
│   │   └── presentation/views/attendance_view.dart
│   ├── auth/
│   │   ├── data/models/profile_dto.dart
│   │   ├── domain/models/user_profile.dart
│   │   ├── domain/repositories/auth_repository.dart
│   │   └── presentation/views/auth_screen.dart
│   ├── dashboard/
│   │   └── presentation/views/dashboard_view.dart
│   ├── home/
│   │   └── presentation/views/home_screen.dart
│   ├── projects/
│   │   ├── data/models/project_dto.dart
│   │   ├── domain/models/project.dart
│   │   ├── domain/repositories/project_repository.dart
│   │   └── presentation/views/projects_view.dart
│   ├── reports/
│   │   ├── data/services/report_export_service.dart
│   │   └── presentation/views/reports_view.dart
│   ├── settings/
│   │   ├── data/models/custom_field_definition_dto.dart
│   │   ├── data/models/custom_field_value_dto.dart
│   │   ├── domain/models/custom_field_definition.dart
│   │   ├── domain/models/custom_field_value.dart
│   │   ├── domain/repositories/settings_repository.dart
│   │   └── presentation/views/settings_view.dart
│   └── workers/
│       ├── data/models/worker_dto.dart
│       ├── domain/models/worker.dart
│       ├── domain/repositories/worker_repository.dart
│       └── presentation/views/workers_view.dart
│
└── shared/
    └── enums/
        ├── attendance_type.dart
        ├── payment_type.dart
        └── user_role.dart
```

### Como a separação funciona na prática

- **`domain/models/`**: contém entidades puras em Dart (`Project`, `Worker`, `Attendance`, `UserProfile`, `CustomFieldDefinition`, `CustomFieldValue`), imutáveis, com `Equatable` e `copyWith`, sem dependência de Flutter ou Supabase.
- **`domain/repositories/`**: define os contratos abstratos de cada domínio (`AuthRepository`, `ProjectRepository`, `WorkerRepository`, `AttendanceRepository`, `SettingsRepository`).
- **`data/models/`**: isola os DTOs (`*Dto`) responsáveis pela conversão entre os mapas JSON `snake_case` do PostgreSQL/Supabase e os modelos de domínio `camelCase` (`fromJson`, `toJson`, `fromDomain`, `toDomain`).
- **`presentation/views/`**: contém as telas e visualizações conectadas ao `AppCubit` via `BlocBuilder`/`BlocConsumer`.
- **Observação arquitetural:** embora os contratos em `domain/repositories/` já estejam definidos por módulo, nesta fase do projeto a implementação concreta de persistência e orquestração de estado foi consolidada em `MestreProRepository` + `AppCubit`, mantendo os arquivos e pastas preparados para uma eventual extração para `data_sources/`, `repositories/` concretos e `use_cases/` por feature.

---

## Boas Práticas Adotadas

- **Separação Domínio × DTO:** impede que mudanças de nomenclatura no banco (`master_id`, `base_value`, `value_earned`, `created_at`) vazem para a UI e regras de negócio.
- **Imutabilidade e Comparação por Valor:** uso de campos `final`, `copyWith` e `Equatable` em todas as entidades e no `AppStateModel`, garantindo reconstruções previsíveis no `BlocBuilder`.
- **Regras de Negócio Explícitas e Desacopladas:**
  - **RN-001 (Conflito entre obras):** impede registrar `INTEIRA` ou `MEIA` para um trabalhador que já possui presença na mesma data em outra obra.
  - **RN-002 (Cálculo proporcional):** `Attendance.calculateValue` calcula automaticamente `1.0 × baseValue` (`INTEIRA`), `0.5 × baseValue` (`MEIA`) e `0.0` (`FALTA`).
  - **RN-003 (Janela temporal do ponto):** restringe lançamentos no Livro de Ponto ao intervalo entre `activeProject.startDate` e a data atual (`today`).
- **Atualização Otimista com Rollback:** reduz latência percebida no canteiro de obras e protege a consistência do cache local em caso de erro de rede ou rejeição do servidor.
- **Componentização e Tokens Visuais:** uso consistente de `AppColors`, `AppTextStyles` e widgets globais (`AppButton`, `AppTextField`, `ConfirmationDialog`, `StatCard`, `EmptyState`), evitando estilos duplicados e ações destrutivas sem confirmação.
- **Análise Estática e Testes Unitários:** linting habilitado via `flutter_lints` (`analysis_options.yaml`) e suíte inicial de testes das regras de negócio (`RN-001`, `RN-002`, `RN-003`) em `test/widget_test.dart`.

---

## Banco de Dados e Estratégia de Persistência

### 1. Banco Remoto — Supabase (PostgreSQL + RLS)

O aplicativo consome 7 tabelas no PostgreSQL gerenciado pelo Supabase, com isolamento por `master_id` e controle de acesso por **Row Level Security (RLS)**:

| Tabela | Principais Campos | Finalidade |
| :--- | :--- | :--- |
| **`profiles`** | `id` (PK), `name`, `role` (`ADMIN` \| `MASTER` \| `WORKER`), `created_at` | Perfil e papel de acesso do usuário autenticado. |
| **`projects`** | `id` (PK), `master_id` (FK), `name`, `location`, `responsible`, `start_date`, `end_date`, `status`, `created_at` | Obras/empreendimentos gerenciados pelo mestre. |
| **`workers`** | `id` (PK), `profile_id` (FK), `master_id` (FK), `name`, `role`, `payment_type`, `base_value`, `is_active`, `first_access`, `created_at` | Colaboradores cadastrados pelo mestre ou vinculados via código. |
| **`attendance`** | `id` (PK), `worker_id` (FK), `project_id` (FK), `date`, `type`, `value_earned`, `observation`, `created_at` | Lançamentos diários do Livro de Ponto. |
| **`access_codes`** | `id` (PK), `code`, `master_id` (FK), `used`, `expires_at`, `used_at` | Códigos de convite de uso único para cadastro de `WORKER`. |
| **`custom_field_definitions`** | `id` (PK), `master_id` (FK), `entity` (`WORKER` \| `PROJECT`), `label`, `type`, `required`, `options`, `order`, `created_at` | Definições dinâmicas de campos extras criadas pelo mestre. |
| **`custom_field_values`** | `id` (PK), `field_id` (FK), `entity_id`, `value`, `created_at` | Valores preenchidos dos campos customizados por obra ou colaborador. |

### 2. Fluxo de Autenticação e Vínculo com o Banco

- **Mestre (`signUpMaster`):** cria o usuário no Supabase Auth com metadados `role: 'MASTER'` e realiza `upsert` na tabela `profiles`.
- **Funcionário (`signUpWorkerWithCode`):** valida na tabela `access_codes` se o código existe, se `used != true` e se `expires_at` não expirou; cria o usuário com `role: 'WORKER'`, grava em `profiles`, vincula em `workers` (`profile_id`, `master_id`, `first_access: false`) e marca o código como utilizado (`used: true`, `used_at`).

### 3. Persistência Local (Cache em Dispositivo)

- O estado completo (`projects`, `workers`, `attendance`, `activeProjectId`, `fieldDefinitions`, `fieldValues`) é serializado em JSON via DTOs e gravado no `SharedPreferences` sob a chave `mestrepro_db_v1_<userId>`.
- As operações de escrita realizam `upsert` (com `onConflict: 'id'`) ou `delete` diretamente no Supabase e atualizam o snapshot local.

---

## Limitações Técnicas: O que foi possível e o que não foi

### O que foi possível entregar

- **Autenticação completa** com login, cadastro de Mestre e cadastro de Funcionário validado por código de acesso (`access_codes`).
- **Controle de acesso por papel no menu lateral** (`MestreProDrawer`): trabalhadores (`WORKER`) visualizam apenas *Livro de Ponto* e *Relatórios*, enquanto `MASTER` acessa todos os módulos.
- **Gestão completa de Obras e Equipe**, com ativação de obra em foco persistida no cache local e recálculo imediato dos indicadores no `DashboardView`.
- **Livro de Ponto funcional** nos modos *Por Data* e *Por Equipe* (calendário mensal), aplicando bloqueio de conflito entre obras (`RN-001`), cálculo automático de diária/meia/falta (`RN-002`) e restrição de datas (`RN-003`).
- **Campos personalizados dinâmicos** configuráveis na `SettingsView`, preenchíveis nos cadastros de obras/trabalhadores e exportáveis como colunas no relatório financeiro.
- **Exportação binária nativa** de PDF Financeiro (A4 Retrato), Excel (`.xlsx`) e Folha de Frequência Mensal (A4 Paisagem, preenchida ou em branco) com compartilhamento nativo via `share_plus`.

### Limitações técnicas e o que não foi possível / ficou pendente

1. **Offline-First parcial (sem banco SQLite/Drift nem fila de sincronização):**
   - A persistência local utiliza `SharedPreferences` com um único JSON (`mestrepro_db_v1_<userId>`), em vez de um banco relacional local (como SQLite/Drift).
   - Como o `AppCubit` executa **rollback** quando a requisição ao Supabase falha, o aplicativo **suporta leitura offline do último snapshot**, mas **não persiste novas gravações offline** em uma fila de sincronização (*sync queue*) para envio posterior ao recuperar a conexão.

2. **Arquitetura centralizada em `AppCubit` e `MestreProRepository`:**
   - O `pubspec.yaml` declara pacotes previstos no guia arquitetural — como `go_router`, `get_it` e `flutter_secure_storage` — e as pastas `domain/repositories/` e `core/errors/failures.dart` definem contratos por módulo e classes `Failure`.
   - Porém, na implementação atual, não há container de injeção `get_it`, nem roteamento declarativo/route guards via `go_router` (a navegação ocorre por enum `MestreProPage` dentro do `HomeScreen`), nem implementações concretas/use cases separados por feature.

3. **Lacunas no fluxo de onboarding e emissão de convites para funcionários:**
   - Não há tela na interface para o Mestre gerar e visualizar novos `access_codes` para sua equipe (o consumo já funciona no cadastro do funcionário, mas a geração depende do backend/banco).
   - A tela de primeiro acesso (`WorkerFirstAccessScreen`) prevista na documentação não foi implementada, e `signUpWorkerWithCode` já define `first_access: false` no momento do cadastro.

4. **Campos customizados sem tipagem especializada na UI:**
   - Embora `SettingsView` permita criar campos dos tipos `text`, `number`, `date` e `select` com a flag `required`, os formulários em `ProjectsView` e `WorkersView` renderizam todos os campos customizados como `AppTextField` genéricos — sem seletor de data, sem dropdown de opções (`options`) e sem validação obrigatória bloqueando o salvamento.

5. **Relação global Equipe × Obras e detalhes de formulário:**
   - Não há tabela intermediária de alocação de trabalhadores por obra: todos os colaboradores vinculados ao `master_id` aparecem no Livro de Ponto e nos relatórios de qualquer obra ativa.
   - Em `ProjectsView`, o campo `endDate` existe no modelo `Project` e no `ReportExportService`, mas não possui campo de edição no formulário de obra (assim como falta validação visual via `Form`/`validator` nos formulários de obras, equipe e configurações).

6. **Segurança de credenciais, formatação de datas e cobertura de testes:**
   - `Env` (`lib/core/config/env.dart`) possui `defaultValue` em código para URL e `anonKey` caso `--dart-define` não seja informado, e a sessão utiliza a persistência padrão do `supabase_flutter` sem integração com `flutter_secure_storage`.
   - Algumas telas (`DashboardView`, `ProjectsView`, `WorkersView`) utilizam `DateFormatter.toUS` (`M/d/yyyy`) em vez de `DateFormatter.toBR`, e o `MaterialApp` não fixa `locale: const Locale('pt', 'BR')` para os seletores nativos.
   - A suíte em `test/widget_test.dart` cobre apenas testes unitários das regras `RN-001`, `RN-002` e `RN-003`, ainda sem testes de widget, repositório (com `mocktail`) ou integração ponta a ponta.

---

## Como Executar o Projeto

### Pré-requisitos

- Flutter SDK compatível com Dart `>=3.4.1 <4.0.0`
- Projeto Supabase configurado com as tabelas descritas em [Banco de Dados e Estratégia de Persistência](#banco-de-dados-e-estratégia-de-persistência)

### Comandos

```bash
# 1. Instalar dependências
flutter pub get

# 2. Executar o aplicativo (opcionalmente informando credenciais Supabase)
flutter run \
  --dart-define=SUPABASE_URL=https://sua-instancia.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=sua-chave-anon

# 3. Análise estática e testes unitários
flutter analyze
flutter test
```
