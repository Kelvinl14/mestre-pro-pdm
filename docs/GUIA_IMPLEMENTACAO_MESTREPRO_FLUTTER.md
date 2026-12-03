# GUIA OFICIAL DE IMPLEMENTAÇÃO E ARQUITETURA — MESTREPRO FLUTTER/DART
> **Versão:** 1.0.0  
> **Data:** Novembro de 2026  
> **Status:** Aprovado para Planejamento e Reconstrução  
> **Projeto de Origem:** MestrePro (React 19 + TypeScript + Vite + Tailwind + Capacitor + Supabase)  
> **Projeto de Destino:** MestrePro Flutter (Dart 3.4+ / Flutter 3.22+, Feature-First, Clean Architecture, Offline-First)

---

## SUMÁRIO EXECUTIVO

1. [Introdução e Objetivos](#1-introdução-e-objetivos)
2. [Contexto da Migração: Do React/Capacitor para Flutter Nativo](#2-contexto-da-migração-do-reactcapacitor-para-flutter-nativo)
3. [Metodologia de Engenharia e Princípios de Reconstrução](#3-metodologia-de-engenharia-e-princípios-de-reconstrução)
4. [Relatório de Inspeção Forense do Arquivo ZIP](#4-relatório-de-inspeção-forense-do-arquivo-zip)
5. [Inventário Técnico de Arquivos, Recursos e Dependências Legadas](#5-inventário-técnico-de-arquivos-recursos-e-dependências-legadas)
6. [Inventário Completo e Detalhado das Telas e Telas-Filhas](#6-inventário-completo-e-detalhado-das-telas-e-telas-filhas)
7. [Mapa Geral de Funcionalidades por Módulo](#7-mapa-geral-de-funcionalidades-por-módulo)
8. [Engenharia Reversa dos Fluxos de Navegação](#8-engenharia-reversa-dos-fluxos-de-navegação)
9. [Especificação Rigorosa das Regras de Negócio](#9-especificação-rigorosa-das-regras-de-negócio)
10. [Arquitetura Proposta para Flutter/Dart](#10-arquitetura-proposta-para-flutterdart)
11. [Estrutura Completa de Diretórios do Projeto (`lib/`)](#11-estrutura-completa-de-diretórios-do-projeto-lib)
12. [Estrutura Interna Padrão de Cada Feature](#12-estrutura-interna-padrão-de-cada-feature)
13. [Estratégia de Componentização de Widgets](#13-estratégia-de-componentização-de-widgets)
14. [Design System & Identidade Visual no Flutter](#14-design-system--identidade-visual-no-flutter)
15. [Gerenciamento de Estado, Injeção de Dependências e Reatividade](#15-gerenciamento-de-estado-injeção-de-dependências-e-reatividade)
16. [Navegação, Rotas e Route Guards](#16-navegação-rotas-e-route-guards)
17. [Integração com Supabase e Modelo de Dados Normalizado](#17-integração-com-supabase-e-modelo-de-dados-normalizado)
18. [Estratégia Offline-First, UI Otimista e Resiliência de Sincronização](#18-estratégia-offline-first-ui-otimista-e-resiliência-de-sincronização)
19. [Geração e Exportação de Documentos (PDF & Excel)](#19-geração-e-exportação-de-documentos-pdf--excel)
20. [Segurança, Governança de Acessos e LGPD](#20-segurança-governança-de-acessos-e-lgpd)
21. [Padrões de Código, Diretrizes Dart e Boas Práticas](#21-padrões-de-código-diretrizes-dart-e-boas-práticas)
22. [Estratégia de Testes Automatizados](#22-estratégia-de-testes-automatizados)
23. [Planejamento Incremental por Fases](#23-planejamento-incremental-por-fases)
24. [Quadro Kanban Detalhado de Tarefas (Backlog a Done)](#24-quadro-kanban-detalhado-de-tarefas-backlog-a-done)
25. [Definition of Done (DoD) e Critérios de Aceitação](#25-definition-of-done-dod-e-critérios-de-aceitação)
26. [Memória Arquitetural e Architecture Decision Records (ADRs)](#26-memória-arquitetural-e-architecture-decision-records-adrs)
27. [Matriz de Riscos Técnicos e Pendências de Validação](#27-matriz-de-riscos-técnicos-e-pendências-de-validação)

---

## 1. INTRODUÇÃO E OBJETIVOS

O **MestrePro** é um sistema especializado para mestres de obras, construtoras e encarregados operacionais de canteiros de obra. Sua proposta de valor concentra-se na digitalização imediata do controle de mão de obra física: gerenciamento de empreendimentos (obras), cadastro de equipes operacionais, apontamento diário e mensal de frequência no canteiro (Livro de Ponto), cálculo financeiro automático de diárias e emissão em campo de relatórios gerenciais e folhas de frequência prontas para assinatura em formatos PDF e Excel.

Este documento tem como objetivo **definir formalmente o plano diretor de engenharia de software** para reconstruir integralmente o aplicativo em **Flutter e Dart**, abandonando o modelo híbrido anterior baseado em webview (Capacitor/React), atingindo performance nativa de 60/120 fps, robustez transacional offline e arquitetura modular de padrão empresarial.

> [!IMPORTANT]
> **DIRETRIZ DE ENGENHARIA:** Esta etapa constitui estritamente a fase de diagnóstico, análise estrutural, engenharia reversa e planejamento arquitetural. Nenhuma alteração de código ou implementação de telas deve ser executada antes da homologação deste documento.

---

## 2. CONTEXTO DA MIGRAÇÃO: DO REACT/CAPACITOR PARA FLUTTER NATIVO

### 2.1. O Cenário da Aplicação Legada
A versão original contida no arquivo `gestao-de-obras.zip` originou-se de um protótipo ágil gerado via Google AI Studio e evoluído para uma Single Page Application (SPA) em **React 19 + TypeScript + Vite + Tailwind CSS**, envelopada para Android via **Capacitor 5**.

Embora o protótipo legado contenha a lógica de negócio completa e fluxos de banco de dados funcionais no Supabase, ele exibe os seguintes gargalos estruturais críticos que motivaram a migração para Flutter:
1. **Monolito de Interface (`App.tsx` com 2.120 linhas):** Todas as telas, formulários, modais, estados e manipuladores de evento foram concentrados em um único arquivo, inviabilizando testes automatizados, manutenibilidade e trabalho colaborativo concorrente.
2. **Dependência de WebView:** O uso do Capacitor impunha limitações de renderização móvel, dependência de permissões legadas de armazenamento externo (`requestLegacyExternalStorage`), atrasos de rolagem em tabelas densas e manipulação rudimentar de arquivos via bridges JavaScript-Nativo.
3. **Persistência Frágil:** A persistência local dependia de `window.localStorage` serializando objetos JSON brutos (`mestrepro_db_v1_{userId}`), o que expõe o aplicativo a corrupção silenciosa de dados em quedas de energia ou limpezas automáticas de cache pelo sistema operacional móvel.
4. **Acoplamento de Camadas:** Funções de chamada de API ao Supabase (`supabase.from(...)`), mutações otimistas de estado local, lógica de negócio (cálculo de 0.5 diária, validação de conflitos) e código de apresentação visual (classes Tailwind) estão misturados sem fronteiras arquiteturais.

### 2.2. Ganhos Estratégicos com a Reconstrução em Flutter
- **Experiência Nativa Fluida:** Renderização direta pelo motor gráfico do Flutter (Impeller), assegurando resposta tátil imediata, mesmo em canteiros de obra com dispositivos Android de entrada.
- **Arquitetura Feature-First:** Modularização completa em fatias verticais desacopladas por domínio de negócio.
- **Banco de Dados Local ACID:** Substituição do `localStorage` frágil por SQLite/Drift ou Hive com transações atômicas para operação 100% offline.
- **Geração Nativa de Documentos:** Bibliotecas Dart puras para compilação direta de PDFs binários e planilhas XLSX sem necessidade de emular engines de navegadores (`html2canvas`/`jspdf`).

---

## 3. METODOLOGIA DE ENGENHARIA E PRINCÍPIOS DE RECONSTRUÇÃO

O ciclo de desenvolvimento será guiado pelas seguintes diretrizes consagradas de engenharia de software:

- **Desenvolvimento Incremental Vertical:** O projeto será entregue em fatias funcionais verticais ponta a ponta (UI + Lógica de Negócio + Persistência Local + Sincronização Remota), permitindo validação funcional contínua.
- **Fluxo Kanban com WIP Limitado:** Todas as atividades serão rastreadas por cartões com IDs únicos (`TASK-XXX`), dependências mapeadas e critérios de aceitação objetivos.
- **Separação Rigorosa de Responsabilidades:** Camadas de Apresentação (Presentation), Regras de Negócio e Casos de Uso (Domain) e Acesso a Dados/Provedores Externos (Data) não se misturam.
- **Domain-Driven Design Leve (DDD):** Entidades centrais (`Worker`, `Project`, `Attendance`) possuem identidade própria, invariantes de negócio e tipos semânticos fortemente tipados em Dart, blindadas contra nulabilidade inconsistente (`Sound Null Safety`).
- **Respeito Absoluto à Lógica e Identidade do Original:** O comportamento funcional, as fórmulas de cálculo e a paleta de cores original (identificada no Figma e no código legado) serão rigorosamente respeitados, elevando a qualidade de código sem introduzir quebras conceituais.

---

## 4. RELATÓRIO DE INSPEÇÃO FORENSE DO ARQUIVO ZIP

Foi realizada a inspeção aprofundada do arquivo `gestao-de-obras.zip` (tamanho: **78.599.887 bytes**, ~78,6 MB), localizado na raiz da área de trabalho do projeto.

### 4.1. Conteúdo e Estrutura Identificada
A expansão dos metadados do arquivo ZIP revelou que seu peso expressivo se deve primordialmente à inclusão das pastas `node_modules/`, `.git/` e artefatos compilados do Gradle na pasta `android/`. Isolando-se o código-fonte essencial, o aplicativo é composto por uma base concisa em TypeScript e SQL.

```
gestao-de-obras.zip (78.6 MB)
│
├── App.tsx                     # 99.047 bytes | Monolito com todo o app React (2.120 linhas)
├── auth.ts                    # 8.278 bytes  | Lógica de autenticação e perfis Supabase
├── db.ts                      # 5.617 bytes  | Estratégia de cache local e snapshot Supabase
├── supabaseClient.ts          # 721 bytes    | Inicialização do Supabase JS Client
├── types.ts                   # 2.136 bytes  | Interfaces TypeScript e enums centrais
├── capacitor.config.ts        # 227 bytes    | Configuração Capacitor (appId: com.mestrepro.app)
├── index.html                 # 1.043 bytes  | Shell HTML, importmaps e Google Fonts (Inter)
├── index.tsx                  # 351 bytes    | Ponto de entrada React DOM
├── metadata.json              # 245 bytes    | Metadados da aplicação
├── package.json               # 931 bytes    | Dependências e scripts npm
├── vite.config.ts             # 730 bytes    | Configuração do Vite e variáveis de ambiente
├── .env / .env.local          # Configurações de API Supabase e chave Gemini
├── supabase/
│   └── sql/
│       ├── 001_schema.sql     # 2.593 bytes  | DDL PostgreSQL das tabelas do banco
│       ├── 002_policies.sql   # 6.399 bytes  | Políticas de Row Level Security (RLS)
│       └── 003_fix_recursion.sql # 2.134 bytes | Correção de políticas recursivas RLS
├── utils/
│   └── export.ts              # 12.571 bytes | Motores de exportação PDF (jsPDF) e Excel (xlsx)
└── android/                   # Projeto nativo Capacitor com manifests e recursos visuais
```

### 4.2. Tecnologia Original Utilizada
- **Linguagem:** TypeScript 5.8
- **Framework Web:** React 19.2 (Hooks, Contexts implícitos, renderização condicional)
- **Tooling & Build:** Vite 6.2
- **Camada Móvel:** Capacitor 5.7 (@capacitor/core, @capacitor/android, @capacitor/dialog, @capacitor/filesystem, @capacitor/share)
- **Backend as a Service:** Supabase (Auth com JWT, PostgreSQL 15+, Row Level Security)
- **Estilização:** Tailwind CSS via CDN com fonte Google Inter
- **Ícones:** Lucide React (pacote de ícones SVG modernos)
- **Exportadores:** jsPDF 4.0, jsPDF-AutoTable 5.0, SheetJS/XLSX 0.18

---

## 5. INVENTÁRIO TÉCNICO DE ARQUIVOS, RECURSOS E DEPENDÊNCIAS LEGADAS

### 5.1. Dependências do `package.json` e seus Equivalentes Oficiais em Flutter

| Dependência React/Capacitor | Versão | Finalidade no Legado | Substituto Oficial Recomendado no Flutter |
| :--- | :--- | :--- | :--- |
| `react` / `react-dom` | `^19.2.3` | Camada de renderização UI | Flutter Framework Nativo (`flutter/material.dart`) |
| `@supabase/supabase-js` | `^2.90.1` | Cliente Supabase (Auth, RLS, DB) | `supabase_flutter: ^2.8.0` |
| `lucide-react` | `^0.562.0` | Biblioteca de ícones vetoriais | `lucide_icons: ^0.257.0` (ou Material Symbols) |
| `jspdf` + `jspdf-autotable` | `^4.0.0` | Geração de PDFs financeiros e relatórios | `pdf: ^3.10.8` + `printing: ^5.13.0` |
| `xlsx` | `^0.18.5` | Criação de planilhas Excel (.xlsx) | `excel: ^4.0.3` |
| `@capacitor/filesystem` | `^5.0.0` | Gravação em diretórios de cache/documentos | `path_provider: ^2.1.3` |
| `@capacitor/share` | `^5.0.0` | Disparo do Share Sheet nativo do SO | `share_plus: ^9.0.0` |
| `@capacitor/dialog` | `^5.0.0` | Alertas e confirmações nativas | `showAdaptiveDialog` / Material Dialogs nativos |
| `localStorage` | Nativo | Cache local de dados | `shared_preferences` / `drift` / `hive_ce` |

### 5.2. Inventário de Recursos Visuais e Ativos
Identificados no diretório `android/app/src/main/`:
- **Ícone do Aplicativo:** `ic_launcher-playstore.png` (512x512 px) e variações WebP mipmap (mdpi, hdpi, xhdpi, xxhdpi, xxxhdpi) com logo estilizado de capacete de obras e fundo dinâmico.
- **Splash Screen:** `splash.png` em resoluções portrait e landscape.
- **Fontes:** Tipografia Inter (pesos 300, 400, 500, 600, 700) carregada via Google Fonts. No Flutter, será integrada de forma offline via pacote `google_fonts` ou arquivos `.ttf` em `assets/fonts/`.

---

## 6. INVENTÁRIO COMPLETO E DETALHADO DAS TELAS E TELAS-FILHAS

Abaixo está o mapeamento exaustivo de cada interface identificada na aplicação original (localizadas em `App.tsx`):

### 6.1. Tela 01 — Autenticação e Entrada (`AuthScreen`)
- **Caminho no Legado:** `App.tsx` (linhas 193–300)
- **Módulo:** `features/auth`
- **Funcionalidade Principal:** Ponto de entrada unificado com alternador em abas (`Tabs`):
  1. *Entrar:* E-mail e senha para usuários existentes.
  2. *Cadastrar MASTER:* Nome, E-mail e Senha para novo mestre de obras.
  3. *Sou Funcionário:* Cadastro com Nome, Código de Acesso (`accessCode`), E-mail e Senha.
- **Elementos Visuais:** Logotipo "MestrePro" com ícone de capacete (`HardHat`), seletor segmented button para o modo, inputs estilizados com labels em caixa alta de tamanho reduzido (`text-[10px] font-black uppercase tracking-widest`), botão primário laranja (`bg-orange-600`) com feedback de loading (`authSubmitting`).
- **Ações:** `signIn()`, `signUpMaster()`, `signUpWorkerWithCode()`, alternar modo auth.
- **Prioridade:** **P0 (Bloqueante)**.

### 6.2. Tela 02 — Conclusão de Primeiro Acesso do Funcionário (`WorkerFirstAccessScreen`)
- **Caminho no Legado:** `App.tsx` (linhas 302–329) e `auth.ts` (linhas 154–170)
- **Módulo:** `features/auth`
- **Funcionalidade Principal:** Fluxo exibido quando um `WORKER` recém-cadastrado via código faz login e a flag `first_access === true`. Solicita a confirmação/ajuste final do seu nome civil.
- **Ações:** Atualizar nome no perfil (`profiles.name`), setar `workers.first_access = false`, prosseguir para a tela principal restrita de funcionário.
- **Prioridade:** **P1**.

### 6.3. Tela 03 — Painel de Controle Principal (`DashboardScreen`)
- **Caminho no Legado:** `App.tsx` (linhas 428–517)
- **Módulo:** `features/dashboard`
- **Funcionalidade Principal:** Visão panorâmica dos indicadores operacionais da obra atualmente selecionada e do canteiro.
- **Elementos Visuais:**
  - *Grid de StatCards:*
    - Total de Obras cadastradas (`Construction` icon, badge azul).
    - Tamanho da Equipe (`Users` icon, badge índigo).
    - Total de Registros de Ponto da obra ativa (`Calendar` icon, badge âmbar).
    - Custo Total Acumulado em R$ (`DollarSign` icon, badge esmeralda).
  - *Card de Ações Rápidas:* Botões para "Lançar Ponto", "Equipe" e "Relatórios".
  - *Card da Obra Ativa:* Nome em destaque, data de início formatada, endereço/localização e nome do mestre responsável. Se nenhuma obra estiver ativa, exibe placeholder informativo tracejado.
- **Prioridade:** **P1**.

### 6.4. Tela 04 — Gestão de Obras e Empreendimentos (`ProjectsScreen`)
- **Caminho no Legado:** `App.tsx` (linhas 1090–1517)
- **Módulo:** `features/projects`
- **Funcionalidade Principal:** Gerenciamento do ciclo de vida das obras de construção civil do mestre.
- **Elementos Visuais:**
  - Cabeçalho com botão "Nova Obra".
  - Painel de Formulário Expansível (Novo Empreendimento ou Editar Empreendimento): campos para Nome do Projeto, Endereço/Localização, Mestre Responsável, Data de Início (`date picker`), Data de Término e renderização dinâmica dos **Campos Personalizados da Entidade Projeto**.
  - Grid de Cards de Obra: Título em destaque, localização, data de início, mestre responsável, botão de ação rápida "Ativar Obra" (ou badge "Projeto em Foco" quando já ativa), e botões secundários para "Editar" e "Excluir".
- **Prioridade:** **P0 (Bloqueante para o Livro de Ponto)**.

### 6.5. Tela 05 — Gestão de Equipe e Colaboradores (`WorkersScreen`)
- **Caminho no Legado:** `App.tsx` (linhas 1519–1932)
- **Módulo:** `features/workers`
- **Funcionalidade Principal:** Cadastro e manutenção da equipe de campo de cada mestre.
- **Elementos Visuais:**
  - Cabeçalho com botão "Novo Colaborador".
  - Painel de Formulário Expansível: Nome Completo, Função/Cargo, Tipo de Acordo (`select`: Diária, Semanal, Quinzenal, Mensal, Tarefa), Valor Base em R$ (`number`), e campos personalizados dinâmicos de trabalhador.
  - Tabela/Lista Responsiva de Trabalhadores: Avatar circular com inicial, nome e data de admissão, cargo, tag colorida com o tipo de acordo, valor base formatado em moeda (ex: `R$ 150,00`), botão de edição e botão de exclusão com confirmação.
- **Prioridade:** **P0 (Bloqueante para o Livro de Ponto)**.

### 6.6. Tela 06 — Livro de Ponto e Frequência (`AttendanceScreen`)
- **Caminho no Legado:** `App.tsx` (linhas 722–1088)
- **Módulo:** `features/attendance`
- **Funcionalidade Principal:** Apontamento diário e conferência mensal da jornada de trabalho de cada colaborador na obra ativa.
- **Sub-visualizações (Toggle Superior):**
  1. **Modo "Por Data" (Diário de Canteiro):**
     - Seletor de data (`min: data_inicio_obra`, `max: hoje`).
     - Contador de colaboradores na obra.
     - Lista de operários com grupo de botões de estado exclusivo: **Inteira** (verde), **Meia** (âmbar), **Falta** (vermelho) e botão de lixeira para remover o lançamento do dia.
  2. **Modo "Por Equipe" (Calendário Mensal do Trabalhador):**
     - Painel lateral com lista de operários para seleção.
     - Grid de calendário mensal (7 colunas de Domingo a Sábado).
     - Navegador de mês (mês anterior/próximo).
     - Célula de dia interativa com ciclo de status via toque consecutivo: *Sem Registro -> Inteira -> Meia -> Falta -> Sem Registro*.
     - Dias futuros ou anteriores ao início da obra desabilitados visualmente com bloqueio de toque.
     - Legenda inferior com contagem de status.
- **Prioridade:** **P0 (Coração Funcional do Aplicativo)**.

### 6.7. Tela 07 — Emissão e Exportação de Relatórios (`ReportsScreen`)
- **Caminho no Legado:** `App.tsx` (linhas 1934–2118) e `utils/export.ts`
- **Módulo:** `features/reports`
- **Funcionalidade Principal:** Painel de parametrização e geração de relatórios de pagamento e listas de frequência oficiais.
- **Elementos Visuais:**
  - Seletor de tipo de relatório: *Financeiro da Obra* vs *Frequência Mensal*.
  - Seletor da obra de referência.
  - Para Relatório Financeiro: Lista de seleção (checkboxes) de campos customizados que devem constar no relatório; botões para "GERAR PDF" e "EXCEL".
  - Para Frequência Mensal: Seleção de Mês e Ano de competência; seletor de preenchimento ("Vazio" para modelo de prancheta ou "Preenchido" com presenças); botão "GERAR PDF".
- **Prioridade:** **P1**.

### 6.8. Tela 08 — Configurações e Campos Personalizados (`SettingsScreen`)
- **Caminho no Legado:** `App.tsx` (linhas 520–721)
- **Módulo:** `features/settings`
- **Funcionalidade Principal:** Motor de campos dinâmicos customizados gerenciado pelo mestre de obras.
- **Elementos Visuais:**
  - Abas para alternar entre campos de *Colaborador* (`WORKER`) e campos de *Empreendimento* (`PROJECT`).
  - Formulário para adicionar novo campo: Rótulo (`label`), Tipo (`text`, `number`, `date`, `select`), Flag obrigatório (`required`).
  - Lista de campos cadastrados com indicação de ordem, tipo e botão de exclusão (com aviso severo de que dados já preenchidos nesse campo serão perdidos).
- **Prioridade:** **P2**.

---

## 7. MAPA GERAL DE FUNCIONALIDADES POR MÓDULO

```mermaid
mindmap
  root((MestrePro))
    Autenticação e Perfis
      Login Email e Senha
      Cadastro Mestre de Obras
      Cadastro Trabalhador com Codigo
      Fluxo de Primeiro Acesso
      Controle de Papeis ADMIN MASTER WORKER
    Gestao de Obras
      Cadastro e Edicao de Obras
      Definicao de Mestre Responsavel
      Definicao de Vigencia Inicio e Fim
      Ativacao de Obra Contexto Ativo
      Exclusao com Cascata
    Gestao de Equipe
      Cadastro de Colaboradores
      Definicao de Funcao e Cargo
      Acordo Diaria Semanal Mensal Tarefa
      Definicao de Valor Base R$
      Desativacao e Exclusao
    Livro de Ponto
      Apontamento Diario Inteira Meia Falta
      Calculo Automatico de Valor Ganho
      Conferencia por Calendario Mensal Individual
      Ciclo de Toque no Calendario
      Validacao de Conflito de Obras
    Relatorios e Exportacao
      Relatorio Financeiro Consolidado PDF
      Planilha de Folha de Pagamento XLSX
      Lista de Frequencia Mensal Paisagem PDF
      Modo Prancheta Vazio vs Preenchido
      Compartilhamento Nativo Share Sheet
    Campos Customizados
      Criacao de Campos Dinamicos
      Tipos Texto Numero Data e Selecao
      Vinculacao a Operarios ou Obras
    Infraestrutura e Sincronizacao
      Cache Local Seguro Offline First
      Sincronizacao em Background
      UI Otimista com Rollback
      Isolamento de Dados via Supabase RLS
```

---

## 8. ENGENHARIA REVERSA DOS FLUXOS DE NAVEGAÇÃO

### 8.1. Fluxo de Autenticação e Roteamento por Perfil

```mermaid
sequenceDiagram
    autonumber
    actor U as Usuário
    participant UI as Flutter App (GoRouter)
    participant Auth as AuthService / Supabase
    participant DB as Banco de Dados / Profiles

    U->>UI: Abre o aplicativo
    UI->>Auth: Verifica sessão persistida
    alt Sem sessão ativa
        UI->>U: Exibe AuthScreen (Entrar / Cadastrar Master / Sou Funcionário)
        U->>UI: Preenche credenciais e submete
        UI->>Auth: Autentica com Supabase
    end

    Auth->>DB: Consulta profiles.role e workers.first_access
    DB-->>UI: Retorna Role (MASTER, WORKER, ADMIN) e flags

    alt Role == 'WORKER' e first_access == true
        UI->>U: Redireciona para WorkerFirstAccessScreen
        U->>UI: Confirma nome e conclui
        UI->>DB: Atualiza workers.first_access = false
    end

    alt Role == 'MASTER'
        UI->>U: Redireciona para DashboardScreen (Menu completo)
    else Role == 'WORKER'
        UI->>U: Redireciona para AttendanceScreen (Menu restrito: Ponto e Relatórios)
    else Role == 'ADMIN'
        UI->>U: Redireciona para Dashboard Administrativo Global
    end
```

### 8.2. Fluxo Operacional Diário de Apontamento de Ponto

```mermaid
flowchart TD
    Start([Início da Jornada]) --> CheckProject{Existe Obra Ativa?}
    CheckProject -- Não --> ScreenProject[Abrir Gestão de Obras e Ativar Obra]
    ScreenProject --> SelectActive[Selecionar 'Ativar Obra']
    SelectActive --> AttendanceView[Abrir Livro de Ponto]
    CheckProject -- Sim --> AttendanceView

    AttendanceView --> ChooseMode{Escolher Modo}
    ChooseMode -- Por Data --> PickDate[Definir Data: Início da Obra <= Data <= Hoje]
    PickDate --> RenderWorkers[Renderizar Lista de Operários]
    RenderWorkers --> MarkAction[Tocar em Inteira, Meia ou Falta]

    MarkAction --> ValidateConflict{Colaborador já tem ponto em outra obra?}
    ValidateConflict -- Sim --> AlertConflict[Exibir Alerta Nativo de Conflito e Cancelar]
    ValidateConflict -- Não --> CalcValue[Calcular Valor Ganho:<br/>Inteira = Base<br/>Meia = Base * 0.5<br/>Falta = 0]
    CalcValue --> OptimisticUpdate[Atualizar UI Otimista + Salvar Cache Local]
    OptimisticUpdate --> SyncRemote[Upsert no Supabase em Background]
    SyncRemote -- Erro --> Rollback[Reverter UI e Notificar Erro]
    SyncRemote -- Sucesso --> Confirm[Registro Persistido com Sucesso]

    ChooseMode -- Por Equipe --> SelectWorker[Selecionar Operário da Lista]
    SelectWorker --> ShowMonth[Exibir Calendário do Mês]
    ShowMonth --> TapDay[Tocar no Dia Desejado]
    TapDay --> CycleState[Ciclar: Vazio -> Inteira -> Meia -> Falta -> Vazio]
    CycleState --> ValidateConflict
```

---

## 9. ESPECIFICAÇÃO RIGOROSA DAS REGRAS DE NEGÓCIO

Todas as regras descritas a seguir foram extraídas diretamente do código TypeScript original (`App.tsx`, `auth.ts`, `db.ts`, `utils/export.ts` e SQLs do Supabase):

### 9.1. Regra de Conflito de Presença entre Obras (RN-001)
- **Definição:** Um operário não pode prestar serviço simultâneo em dois canteiros no mesmo dia civil.
- **Implementação Legada (`App.tsx` linhas 742–746):**
  Se já existir um registro de presença na tabela `attendance` para aquele `worker_id` na mesma data com tipo `FULL` ou `HALF`, associado a um `project_id` diferente da obra ativa, a operação deve ser **bloqueada imediatamente**, emitindo o diálogo: *"Conflito de Presença: Este funcionário já possui presença registrada em outra obra neste dia."*

### 9.2. Regra de Cálculo de Valor Ganho na Presença (RN-002)
- **Definição:** O valor creditado ao operário em cada lançamento é proporcional ao seu valor base diário (`base_value`):
  $$\text{Valor Ganho} = \begin{cases} \text{worker.base\_value} \times 1.0 & \text{se tipo} = \text{INTEIRA} \\ \text{worker.base\_value} \times 0.5 & \text{se tipo} = \text{MEIA} \\ 0.00 & \text{se tipo} = \text{FALTA} \end{cases}$$
- **Observação:** Em caso de exclusão da presença, o registro correspondente é removido e o valor retoma a zero.

### 9.3. Regra de Restrição Temporal do Apontamento (RN-003)
- **Definição:** No seletor de data do Livro de Ponto:
  - A data mínima selecionável é a data de início da obra (`activeProject.start_date`).
  - A data máxima permitida é o dia de hoje (`today`). Lançamentos futuros são proibidos.
  - No calendário mensal individual, dias fora desse intervalo aparecem desabilitados e bloqueados ao clique.

### 9.4. Regra de Cadastro de Funcionário por Código de Acesso (RN-004)
- **Definição:** Um usuário que se cadastra com o papel `WORKER` não pode se auto-vincular arbitrariamente. Ele deve fornecer um `access_code` válido gerado previamente por um Mestre na tabela `access_codes`.
- **Condições de Validação:**
  1. O código deve existir na tabela `access_codes`.
  2. `used` deve ser falso.
  3. `expires_at` deve ser nulo ou superior ao timestamp atual (`Date.now()`).
- **Efeito Transacional:**
  - O usuário é criado no Supabase Auth com role `WORKER`.
  - É criado o registro em `profiles` com `role = 'WORKER'`.
  - É criado o registro em `workers` com `profile_id`, `master_id` do emissor do código e `first_access = true`.
  - O código de acesso é queimado: `used = true`, `used_at = now()`.

### 9.5. Regra de Escopo da Obra Ativa (RN-005)
- Toda operação de Livro de Ponto e Emissão de Relatório depende obrigatoriamente de uma obra selecionada como contexto (`activeProjectId`).
- O identificador da obra ativa deve ser mantido no armazenamento local do mestre para que o app já reabra no canteiro em que ele está trabalhando.
- Se a obra ativa for excluída, o sistema deve automaticamente redefinir a obra ativa para o próximo projeto disponível ou `null`.

### 9.6. Regra de Exclusão em Cascata e Campos Dinâmicos (RN-006)
- A exclusão de um campo customizado em `custom_field_definitions` remove em cascata todos os valores preenchidos na tabela `custom_field_values`.
- A exclusão de um projeto ou trabalhador remove seus respectivos campos customizados e registros de presença vinculados.

---

## 10. ARQUITETURA PROPOSTA PARA FLUTTER/DART

A arquitetura adotará o padrão **Feature-First + Clean Architecture (Presentation, Domain, Data) com Repository Pattern**, seguindo as diretrizes oficiais do time de Engenharia do Flutter.

```mermaid
graph TD
    subgraph Presentation_Layer ["Camada de Apresentação (UI)"]
        View[Views / Screens] --> ViewModel[ViewModels / Cubits / Controllers]
        ViewModel --> State[Immutable UI States]
        View --> Widgets[Reconstructed Widgets]
    end

    subgraph Domain_Layer ["Camada de Domínio (Negócio Puro)"]
        ViewModel --> UseCases[Use Cases / Interactors]
        UseCases --> Entity[Domain Entities & Enums]
        UseCases --> RepoInterface[Repository Interfaces (Contracts)]
    end

    subgraph Data_Layer ["Camada de Dados (Infraestrutura)"]
        RepoImpl[Repository Implementations] -.->|Implementa| RepoInterface
        RepoImpl --> LocalDS[Local Data Source (Drift/SQLite/Hive)]
        RepoImpl --> RemoteDS[Remote Data Source (Supabase SDK)]
        LocalDS --> LocalCache[(Dispositivo Offline)]
        RemoteDS --> SupabaseAPI[(Nuvem Supabase)]
        RepoImpl --> Mappers[DTO Mappers (fromJson/toJson)]
    end
```

### 10.1. Princípios Arquiteturais Obrigatórios
- **Domínio Puro (Pure Dart):** A camada `domain` não depende de pacotes do Flutter, nem do Supabase. Apenas Dart nativo, garantindo total testabilidade e longevidade.
- **DTOs vs Entidades de Domínio:** O que vem do Supabase é um `Data Transfer Object (DTO)` com anotações de serialização. Esse DTO é convertido em uma Entidade Imutável de Domínio antes de subir para as camadas superiores.
- **Inversão de Dependências (DIP):** Os casos de uso e view models dependem exclusivamente de interfaces abstratas (`abstract class WorkerRepository`), nunca de implementações concretas.

---

## 11. ESTRUTURA COMPLETA DE DIRETÓRIOS DO PROJETO (`lib/`)

```
lib/
├── main.dart                                # Ponto de entrada, inicialização de bindings e configs
├── app.dart                                 # MaterialApp, tema global, rotas e observers
│
├── core/                                    # Recursos compartilhados transversais
│   ├── config/                              # Variáveis de ambiente e constantes de inicialização
│   │   ├── env.dart                         # Supabase URL e Anon Key tipadas
│   │   └── supabase_config.dart             # Inicialização do cliente Supabase
│   ├── constants/                           # Constantes de layout, chaves de cache e enums globais
│   │   ├── app_colors.dart                  # Paleta oficial (Orange 600, Slate 900, etc.)
│   │   ├── app_typography.dart              # Estilos tipográficos baseados em Inter
│   │   └── storage_keys.dart                # Chaves padronizadas de armazenamento
│   ├── errors/                              # Tratamento tipado de exceções e falhas
│   │   ├── exceptions.dart                  # Exceções de infraestrutura
│   │   └── failures.dart                    # Falhas de domínio para exibição na UI
│   ├── network/                             # Monitor de conectividade de rede
│   │   └── network_info.dart                # Verificador de status online/offline
│   ├── routing/                             # Configuração GoRouter e guards de autenticação
│   │   ├── app_router.dart                  # Rotas declarativas da aplicação
│   │   └── route_guards.dart                # Proteção por perfil (MASTER vs WORKER vs ADMIN)
│   ├── theme/                               # Tema Material 3 customizado
│   │   └── app_theme.dart                   # ThemeData claro e escuro compatíveis com o Figma
│   ├── utils/                               # Formatadores e utilitários de sistema
│   │   ├── currency_formatter.dart          # Formatação BRL (R$ 1.250,00)
│   │   ├── date_formatter.dart              # Formatação de datas em padrão brasileiro
│   │   └── file_saver_helper.dart           # Helpers multiplataforma de arquivo
│   └── ui/                                  # Componentes visuais atômicos globais
│       └── components/
│           ├── app_header.dart              # Cabeçalho com obra ativa, avatar e perfil
│           ├── app_button.dart              # Botão primário (laranja), secundário e perigo
│           ├── app_text_field.dart          # Inputs com labels pequenas em caixa alta
│           ├── app_dialogs.dart             # Diálogos modais de confirmação e alerta
│           ├── stat_card.dart               # Card de estatísticas do dashboard
│           └── empty_state_card.dart        # Feedback de lista vazia ou obra não selecionada
│
├── features/                                # Módulos funcionais (Feature-First)
│   ├── auth/                                # Autenticação e Perfis
│   │   ├── domain/
│   │   │   ├── models/                      # UserProfile, UserRole, AccessCode
│   │   │   ├── repositories/                # AuthRepository (Interface)
│   │   │   └── use_cases/                   # SignInUseCase, SignUpMasterUseCase, SignUpWorkerUseCase
│   │   ├── data/
│   │   │   ├── models/                      # ProfileDto, AccessCodeDto
│   │   │   ├── data_sources/                # AuthRemoteDataSource, AuthLocalDataSource
│   │   │   └── repositories/                # AuthRepositoryImpl
│   │   └── presentation/
│   │       ├── view_models/                 # AuthViewModel / AuthCubit
│   │       ├── views/                       # AuthScreen, WorkerFirstAccessScreen
│   │       └── widgets/                     # AuthTabsSelector, LoginForm, WorkerCodeForm
│   │
│   ├── dashboard/                           # Painel de Controle Principal
│   │   ├── domain/                          # Métricas agregadas da obra
│   │   ├── data/                            # Agregador de dados locais
│   │   └── presentation/
│   │       ├── view_models/                 # DashboardViewModel
│   │       ├── views/                       # DashboardScreen
│   │       └── widgets/                     # QuickActionButtons, ActiveProjectHeroCard
│   │
│   ├── projects/                            # Gestão de Obras / Empreendimentos
│   │   ├── domain/
│   │   │   ├── models/                      # Project, ProjectStatus
│   │   │   ├── repositories/                # ProjectRepository (Interface)
│   │   │   └── use_cases/                   # GetProjectsUseCase, SaveProjectUseCase, SetActiveProjectUseCase
│   │   ├── data/
│   │   │   ├── models/                      # ProjectDto
│   │   │   ├── data_sources/                # ProjectLocalDataSource, ProjectRemoteDataSource
│   │   │   └── repositories/                # ProjectRepositoryImpl
│   │   └── presentation/
│   │       ├── view_models/                 # ProjectsViewModel
│   │       ├── views/                       # ProjectsScreen
│   │       └── widgets/                     # ProjectCard, ProjectFormModal
│   │
│   ├── workers/                             # Gestão de Equipe e Colaboradores
│   │   ├── domain/
│   │   │   ├── models/                      # Worker, PaymentType
│   │   │   ├── repositories/                # WorkerRepository (Interface)
│   │   │   └── use_cases/                   # GetWorkersUseCase, SaveWorkerUseCase, DeleteWorkerUseCase
│   │   ├── data/
│   │   │   ├── models/                      # WorkerDto
│   │   │   ├── data_sources/                # WorkerLocalDataSource, WorkerRemoteDataSource
│   │   │   └── repositories/                # WorkerRepositoryImpl
│   │   └── presentation/
│   │       ├── view_models/                 # WorkersViewModel
│   │       ├── views/                       # WorkersScreen
│   │       └── widgets/                     # WorkerListItem, WorkerFormModal, PaymentTypeBadge
│   │
│   ├── attendance/                          # Livro de Ponto e Calendário de Frequência
│   │   ├── domain/
│   │   │   ├── models/                      # Attendance, AttendanceType (Inteira, Meia, Falta)
│   │   │   ├── repositories/                # AttendanceRepository (Interface)
│   │   │   └── use_cases/                   # RegisterAttendanceUseCase, GetAttendanceByProjectUseCase
│   │   ├── data/
│   │   │   ├── models/                      # AttendanceDto
│   │   │   ├── data_sources/                # AttendanceLocalDataSource, AttendanceRemoteDataSource
│   │   │   └── repositories/                # AttendanceRepositoryImpl
│   │   └── presentation/
│   │       ├── view_models/                 # AttendanceViewModel
│   │       ├── views/                       # AttendanceScreen
│   │       └── widgets/                     # DailyAttendanceList, WorkerCalendarGrid, StatusButtonGroup
│   │
│   ├── reports/                             # Emissão de Relatórios Financeiros e de Frequência
│   │   ├── domain/
│   │   │   ├── models/                      # FinancialReportData, FrequencySheetData
│   │   │   └── use_cases/                   # GenerateFinancialPdfUseCase, GenerateExcelSheetUseCase
│   │   ├── data/
│   │   │   └── services/                    # PdfGenerationService, ExcelGenerationService
│   │   └── presentation/
│   │       ├── view_models/                 # ReportsViewModel
│   │       ├── views/                       # ReportsScreen
│   │       └── widgets/                     # ReportTypeSelector, CustomFieldCheckboxes
│   │
│   └── settings/                            # Campos Customizados e Configurações
│       ├── domain/
│       │   ├── models/                      # CustomFieldDefinition, CustomFieldValue, FieldType
│       │   ├── repositories/                # SettingsRepository (Interface)
│       │   └── use_cases/                   # SaveCustomFieldUseCase, DeleteCustomFieldUseCase
│       ├── data/
│       │   ├── models/                      # CustomFieldDto
│       │   ├── data_sources/                # SettingsLocalDataSource, SettingsRemoteDataSource
│       │   └── repositories/                # SettingsRepositoryImpl
│       └── presentation/
│           ├── view_models/                 # SettingsViewModel
│           ├── views/                       # SettingsScreen
│           └── widgets/                     # DynamicCustomFieldInput, CustomFieldManagerList
│
└── shared/                                  # Recursos compartilhados entre várias features
    ├── domain/                              # Entidades comuns
    └── widgets/                             # Widgets compartilhados
```

---

## 12. ESTRUTURA INTERNA PADRÃO DE CADA FEATURE

Cada pasta de funcionalidade dentro de `lib/features/<nome_da_feature>/` obedece à mesma segregação estrita de 3 camadas:

```
feature_name/
├── presentation/                            # Interface com o usuário
│   ├── views/                               # Telas inteiras (Scaffolds com AppBar)
│   ├── view_models/                         # Lógica de apresentação (ChangeNotifier / Cubit)
│   └── widgets/                             # Sub-componentes visuais específicos desta feature
│
├── domain/                                  # Regras puras de negócio da funcionalidade
│   ├── models/                              # Classes imutáveis de domínio (ex: Worker, Project)
│   ├── repositories/                        # Interfaces abstratas com os métodos de I/O
│   └── use_cases/                           # Casos de uso únicos (ex: SetAttendanceUseCase)
│
└── data/                                    # Implementação técnica de obtenção e persistência
    ├── models/                              # DTOs com serialização fromJson / toJson / toDomain
    ├── data_sources/                        # Clientes locais (SQLite) e remotos (Supabase SDK)
    └── repositories/                        # Implementação concreta da interface do repositório
```

---

## 13. ESTRATÉGIA DE COMPONENTIZAÇÃO DE WIDGETS

Para manter o código manutenível e evitar reconstruções desnecessárias da árvore de elementos, os widgets serão classificados em 4 níveis:

```
[Nível 1: Core Global] -> AppHeader, AppButton, AppTextField, AppModal
      ↓
[Nível 2: Cross-Feature Shared] -> StatCard, EmptyStatePlaceholder, ConfirmDeleteDialog
      ↓
[Nível 3: Feature-Level Composite] -> ProjectCard, WorkerListItem, CalendarDayCell
      ↓
[Nível 4: Screen / View] -> AttendanceScreen, ProjectsScreen, DashboardScreen
```

### Critérios Formais para Extração de Widgets:
1. **Reutilização Reversa:** Se um padrão visual aparecer em mais de 2 telas (ex: campos com label uppercase reduzida e bordas arredondadas de 16px), ele **deve** ser extraído para `core/ui/components/`.
2. **Isolamento de Reconstrução:** Se uma sub-árvore de widgets sofrer mutações frequentes (ex: o toque em um dia do calendário que altera apenas a cor daquela célula), ela deve ser extraída em um widget isolado com controle de estado focado, evitando o rebuild de toda a lista de operários.
3. **Complexidade Cognitiva:** Arquivos de tela (`views/`) não devem ultrapassar 250 linhas de código. Componentes de formulário ou listas devem ser fatiados em arquivos específicos em `widgets/`.

---

## 14. DESIGN SYSTEM & IDENTIDADE VISUAL NO FLUTTER

A identidade visual reconstruída em Flutter espelhará com precisão o padrão visual consagrado no React/Tailwind e Figma:

### 14.1. Tokens de Cores (`AppColors`)

```dart
class AppColors {
  // Cores de Marca / Primárias (Canteiro de Obras)
  static const Color primary = Color(0xFFEA580C);       // orange-600
  static const Color primaryHover = Color(0xFFC2410C);  // orange-700
  static const Color primaryLight = Color(0xFFFFF7ED);  // orange-50
  static const Color primaryBorder = Color(0xFFFFEDD5); // orange-100

  // Superfícies e Escuros (Construção Civil / Concreto / Ardósia)
  static const Color surfaceDark = Color(0xFF0F172A);   // slate-900 (Menu e Botões de destaque)
  static const Color surfaceCard = Color(0xFFFFFFFF);   // white
  static const Color scaffoldBg = Color(0xFFF8FAFC);    // slate-50 / gray-50
  static const Color borderLight = Color(0xFFF1F5F9);   // slate-100
  static const Color borderMedium = Color(0xFFE2E8F0);  // slate-200

  // Tipografia e Contrastes
  static const Color textHeadline = Color(0xFF0F172A);  // slate-900
  static const Color textBody = Color(0xFF334155);      // slate-700
  static const Color textMuted = Color(0xFF94A3B8);     // slate-400
  static const Color labelUppercase = Color(0xFF94A3B8);// slate-400

  // Cores Semânticas de Negócio e Status
  static const Color statusFull = Color(0xFF10B981);    // emerald-500 (Presença Inteira)
  static const Color statusHalf = Color(0xFFF59E0B);    // amber-500 (Presença Meia)
  static const Color statusAbsent = Color(0xFFF43F5E);  // rose-500 (Falta do Colaborador)
  static const Color danger = Color(0xFFDC2626);        // red-600 (Exclusões)
  static const Color info = Color(0xFF2563EB);          // blue-600 (Projetos)
  static const Color team = Color(0xFF4F46E5);          // indigo-600 (Equipe)
}
```

### 14.2. Tipografia e Escalas (`AppTypography`)
- **Família Tipográfica:** `Inter`
- **Títulos de Telas:** `Inter 24px Bold (FontWeight.w900)`
- **Labels de Campos:** `Inter 10px Black (FontWeight.w900, uppercase, letterSpacing: 1.5)`
- **Corpo de Texto:** `Inter 14px Medium (FontWeight.w500)`
- **Valores Monetários e Métricas:** `Inter 18px a 24px Black (FontWeight.w900)`

### 14.3. Formas, Raios de Borda e Elevação
- **Cards Principais:** `BorderRadius.circular(24.0)` com borda sutil de 1px em `borderLight` e sombra suave (`BoxShadow(color: Color(0x05000000), blurRadius: 10, offset: Offset(0, 4))`).
- **Inputs e TextFields:** `BorderRadius.circular(16.0)` com preenchimento em `Color(0xFFF8FAFC)` e borda em `borderMedium`. Ao focar: borda primária laranja.
- **Botões de Ação:** `BorderRadius.circular(16.0)` com padding generoso (16px vertical).

---

## 15. GERENCIAMENTO DE ESTADO, INJEÇÃO DE DEPENDÊNCIAS E REATIVIDADE

### 15.1. Comparativo e Escolha Tecnológica

| Critério | `ChangeNotifier` / `ListenableBuilder` (Nativo) | `Bloc` / `Cubit` | `Riverpod` |
| :--- | :--- | :--- | :--- |
| **Complexidade** | Muito Baixa | Média | Média-Alta |
| **Boilerplate** | Quase nulo | Moderado | Baixo |
| **Previsibilidade de Estados** | Boa | **Excelente (Estados Imutáveis)** | Excelente |
| **Aderência às Regras de Negócio** | Adequada | **Ideal para UI Otimista e Rollback** | Muito Boa |
| **Testabilidade Unitária** | Boa | **Excelente (Streams/Eventos)** | Excelente |

> [!TIP]
> **RECOMENDAÇÃO ARQUITETURAL:**  
> Adotaremos **Cubit (do ecossistema flutter_bloc)** ou **StateNotifier/ChangeNotifier fortemente tipado com ViewModels dedicados**.  
> O padrão `Cubit` destaca-se perfeitamente para o MestrePro pois permite emitir estados funcionais discretos (`AttendanceLoading`, `AttendanceLoaded`, `AttendanceConflictAlert`, `AttendanceRollbackState`) de maneira imutável e sem o overhead de eventos complexos do Bloc clássico.
>
> Para Injeção de Dependências e Service Locator, adotaremos **`get_it`**, que desacopla totalmente a instanciação das camadas de repositório, garantindo substituição trivial por Mocks em testes unitários.

---

## 16. NAVEGAÇÃO, ROTAS E ROUTE GUARDS

A navegação será gerenciada via **`go_router`**, permitindo roteamento declarativo, suporte unificado para Deep Links no mobile e proteção por Route Guards:

### 16.1. Tabela de Rotas Declarativas

| Rota | View Correspondente | Perfil de Acesso Permitido |
| :--- | :--- | :--- |
| `/login` | `AuthScreen` | Público / Não-autenticado |
| `/primeiro-acesso` | `WorkerFirstAccessScreen` | `WORKER` com `first_access == true` |
| `/dashboard` | `DashboardScreen` | `MASTER`, `ADMIN` |
| `/obras` | `ProjectsScreen` | `MASTER` |
| `/equipe` | `WorkersScreen` | `MASTER` |
| `/ponto` | `AttendanceScreen` | `MASTER`, `WORKER` |
| `/relatorios` | `ReportsScreen` | `MASTER`, `WORKER`, `ADMIN` |
| `/configuracoes` | `SettingsScreen` | `MASTER` |

### 16.2. Lógica do Route Guard
Se o usuário tentar navegar para uma rota não autorizada (ex: um `WORKER` digitando ou acionando a rota `/obras` ou `/equipe`), o `GoRouter` intercepta a transição e redireciona automaticamente para `/ponto`. Se a sessão for encerrada ou invalidada, o redirecionador conduz imediatamente para `/login`.

---

## 17. INTEGRAÇÃO COM SUPABASE E MODELO DE DADOS NORMALIZADO

O backend Supabase existente já possui tabelas normalizadas com políticas RLS ativas. O Flutter consumirá o banco através do pacote `supabase_flutter`.

### 17.1. Modelo Entidade-Relacionamento do Banco

```mermaid
erDiagram
    PROFILES ||--o{ PROJECTS : "master cria"
    PROFILES ||--o{ WORKERS : "vinculado a perfil / master"
    PROFILES ||--o{ ACCESS_CODES : "master emite"
    PROJECTS ||--o{ ATTENDANCE : "registrado na"
    WORKERS ||--o{ ATTENDANCE : "possui presenças"
    PROFILES ||--o{ CUSTOM_FIELD_DEFINITIONS : "master define"
    CUSTOM_FIELD_DEFINITIONS ||--o{ CUSTOM_FIELD_VALUES : "possui valores"

    PROFILES {
        uuid id PK
        text name
        text role "ADMIN | MASTER | WORKER"
        timestamptz created_at
    }

    PROJECTS {
        uuid id PK
        uuid master_id FK
        text name
        text location
        text responsible
        date start_date
        date end_date
        text status "active | completed"
        boolean is_active
        timestamptz created_at
    }

    WORKERS {
        uuid id PK
        uuid profile_id FK
        uuid master_id FK
        text name
        text role
        text payment_type "Diária | Semanal | etc."
        numeric base_value
        boolean is_active
        boolean first_access
        timestamptz created_at
    }

    ATTENDANCE {
        uuid id PK
        uuid worker_id FK
        uuid project_id FK
        date date
        text type "INTEIRA | MEIA | FALTA"
        numeric value_earned
        text observation
        timestamptz created_at
    }

    ACCESS_CODES {
        uuid id PK
        text code UK
        uuid master_id FK
        boolean used
        timestamptz expires_at
        timestamptz used_at
    }

    CUSTOM_FIELD_DEFINITIONS {
        uuid id PK
        uuid master_id FK
        text entity "WORKER | PROJECT"
        text label
        text type "text | number | date | select"
        boolean required
        int order
    }

    CUSTOM_FIELD_VALUES {
        uuid id PK
        uuid field_id FK
        uuid entity_id
        text value
    }
```

### 17.2. Respeito às Políticas RLS (Row Level Security)
- Consultas a `projects`, `workers` e `custom_field_definitions` devem filtrar por `master_id = auth.uid()` ou aproveitar o RLS nativo garantido pelo token JWT.
- O campo `master_id` deve ser sempre preenchido nos payloads de criação para evitar bloqueio de inserção pelo RLS.

---

## 18. ESTRATÉGIA OFFLINE-FIRST, UI OTIMISTA E RESILIÊNCIA DE SINCRONIZAÇÃO

A principal vulnerabilidade no canteiro de obras é a oscilação severa de sinal 3G/4G. A nova implementação em Flutter implementará o padrão **Cache-First com UI Otimista**:

```mermaid
sequenceDiagram
    autonumber
    actor M as Mestre de Obras
    participant VM as AttendanceViewModel
    participant LocalDB as SQLite / Cache Local
    participant Remote as Supabase Remote API

    M->>VM: Toca em 'Inteira' para o operário João
    VM->>VM: Salva snapshot do estado anterior
    VM->>LocalDB: Grava registro no banco local (Transação Imediata)
    VM->>M: Atualiza a tela instantaneamente (Feedback Visual Verde)
    
    par Sincronização em Background
        VM->>Remote: Upsert no Supabase via REST
        alt Conexão Estável
            Remote-->>VM: Confirmação HTTP 200/201 (Id mantido)
            VM->>LocalDB: Marca registro como 'SINCRONIZADO'
        else Falha de Rede ou Timeout
            VM->>LocalDB: Marca registro como 'PENDENTE_SYNC'
            Note over VM,LocalDB: Enfileirado para sync automático na reconexão
        else Violação de Regra no Servidor
            Remote-->>VM: Erro 409 (Conflito de integridade)
            VM->>LocalDB: Reverte para snapshot anterior
            VM->>M: Reverte UI e alerta o Mestre
        end
    end
```

---

## 19. GERAÇÃO E EXPORTAÇÃO DE DOCUMENTOS (PDF & EXCEL)

No Flutter, eliminaremos as limitações do jsPDF/Capacitor através de geradores binários nativos de alto desempenho:

### 19.1. Relatório Financeiro Consolidado (PDF)
- **Pacote:** `pdf` (gerador nativo de baixo nível) e `printing`.
- **Layout:** Orientação Retrato (Portrait A4), cabeçalho oficial com título "MestrePro - Relatório de Obra", dados da obra (Nome, Endereço, Data), tabela formatada via widget `pw.Table.fromTextArray` contendo: Nome, Função, Valor da Diária, Dias Inteiros, Meias Diárias, Faltas, Total a Receber e colunas dinâmicas selecionadas.
- **Rodapé:** Total Geral Acumulado da Folha formatado em Moeda Real (`R$`).

### 19.2. Folha de Frequência Mensal Administrativa (Landscape A4)
- **Layout:** Orientação Paisagem (Landscape A4).
- **Estrutura:**
  - Título centralizado: Nome da Obra + "LISTA DE FREQUÊNCIA DOS TRABALHADORES" + Mês de Referência.
  - Agrupamento dos operários por cargo/função (em ordem alfabética).
  - Tabela com colunas: Nº, Nome, Cargo, Valor da Diária e **31 colunas numeradas para cada dia do mês**.
  - Marcação visual idêntica à original: `X` para presença inteira, `½` para meia diária, vazio para faltas/não registrado.
  - Suporte ao parâmetro `isFilled: false`, gerando a folha em branco com linhas pautadas para impressão física.

### 19.3. Planilha Financeira Excel (`.xlsx`)
- **Pacote:** `excel`.
- **Estrutura:** Pasta de trabalho criada via código com aba "Relatório de Pagamentos", linhas tipadas com strings e números decimais corretos para permitir fórmulas no Excel do cliente.
- **Exportação Móvel:** O arquivo é salvo no diretório temporário (`path_provider`) e entregue ao sistema operacional via `share_plus` para envio direto por WhatsApp, E-mail ou Google Drive.

---

## 20. SEGURANÇA, GOVERNANÇA DE ACESSOS E LGPD

### 20.1. Princípios de Segurança e Isolamento
- **Armazenamento Seguro de Tokens:** Utilização do armazenamento nativo criptografado do sistema operacional (`KeyStore` no Android e `Keychain` no iOS) através do gerenciador de sessão do `supabase_flutter`.
- **Dupla Barreira de Autorização:** A interface gráfica oculta elementos não autorizados, mas o **PostgreSQL Row Level Security (RLS)** atua como barreira final intransponível no backend.
- **Conformidade com LGPD:** Dados de funcionários (nomes, funções, registros de diárias e dados customizados) são tratados sob legítimo interesse operacional trabalhista. Nenhuma informação pessoal sensível é exposta em logs de console (`kReleaseMode` desativa logs detalhados).

---

## 21. PADRÕES DE CÓDIGO, DIRETRIZES DART E BOAS PRÁTICAS

1. **Null Safety Absoluto:** Proibido uso indiscriminado de force unwrapping (`!`). Tratar nulabilidade com checagens explícitas ou valores de fallback.
2. **Imutabilidade de Modelos:** Todas as entidades de domínio devem ser declaradas como imutáveis (`@immutable`) com atributos `final`.
3. **Nomenclatura Estrita Dart:**
   - Classes, Enums e Tipos: `UpperCamelCase` (ex: `AttendanceRepositoryImpl`).
   - Arquivos, pastas e assets: `lowercase_with_underscores` (ex: `worker_list_item.dart`).
   - Métodos, variáveis e parâmetros: `lowerCamelCase` (ex: `calculateEarnedValue`).
   - Constantes de topo: `lowerCamelCase` ou `kConstantName` (ex: `kDefaultPadding`).
4. **Imports Organizados:**
   - 1º: Imports da SDK do Dart (`dart:async`).
   - 2º: Imports do Flutter Framework (`package:flutter/...`).
   - 3º: Imports de pacotes externos (`package:supabase_flutter/...`).
   - 4º: Imports internos do projeto (`package:app_mestre_pro/...`).

---

## 22. ESTRATÉGIA DE TESTES AUTOMATIZADOS

O plano de testes cobrirá os pilares críticos da aplicação:

```
          / \
         / E2E \       -> Testes de Integração (Fluxo Completo de Apontamento)
        /-------\
       / Widgets \     -> Testes de Componentes (AttendanceButtons, AppHeader)
      /-----------\
     /   Unitários \   -> Regras de Negócio (RN-001 Conflito, RN-002 Cálculo)
    /_______________\
```

### Escopo Mínimo de Testes Obrigatórios:
- **Testes Unitários de Regras de Negócio:**
  - Validar cálculo do valor ganho para `FULL` ($1.0 \times \text{base}$), `HALF` ($0.5 \times \text{base}$) e `ABSENT` ($0.0$).
  - Validar rejeição de lançamento caso exista conflito de presença em outra obra na mesma data (RN-001).
- **Testes de Repositório e Mappers:**
  - Validar serialização e desserialização de JSON de todas as entidades do Supabase.
- **Testes de Widgets:**
  - Validar renderização do `AppHeader` exibindo a obra ativa selecionada.
  - Validar alternância dos botões de status de presença no Livro de Ponto.

---

## 23. PLANEJAMENTO INCREMENTAL POR FASES

A reconstrução será conduzida em **5 Fases Incrementais Verificáveis**:

- **Fase 1 — Fundação, Design System e Infraestrutura Base:** Setup de dependências no `pubspec.yaml`, tokens visuais de cores e fontes, widgets atômicos globais (`AppHeader`, `AppButton`, `AppTextField`), configuração do cliente Supabase e sistema de rotas base com GoRouter.
- **Fase 2 — Autenticação, Perfis e Governança:** Implementação da tela de autenticação unificada, cadastro de Mestre, cadastro de Trabalhador com validação de código de acesso, fluxo de primeiro acesso e proteção de rotas por papel.
- **Fase 3 — Obras, Equipe e Campos Customizados:** Implementação das telas e repositórios de Projetos (CRUD + Ativação) e Equipe (CRUD + tipos de pagamento), além do motor dinâmico de campos customizados.
- **Fase 4 — Livro de Ponto, Calendário e Regras de Negócio:** Implementação do núcleo funcional do app: visão diária de apontamento, visão mensal por calendário individual, validação de conflitos e persistência otimista offline.
- **Fase 5 — Painel de Controle, Relatórios Nativos e Homologação:** Dashboard com métricas consolidadas, geração binária de relatórios PDF e planilhas Excel com Share Sheet nativo, testes de regressão e polimento visual.

---

## 24. QUADRO KANBAN DETALHADO DE TAREFAS (BACKLOG A DONE)

Todas as atividades foram decompostas em itens executáveis com identificador, dependências e critérios de aceitação:

| ID | Tarefa | Fase | Prioridade | Dependências | Critérios de Aceitação | Status |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **TSK-001** | Configuração do `pubspec.yaml` e assets | Fase 1 | P0 | Nenhuma | Todas as dependências necessárias instaladas e compilando sem erros. | **Backlog** |
| **TSK-002** | Implementação do Design System e Temas | Fase 1 | P0 | TSK-001 | `AppColors`, `AppTypography` e `AppTheme` refletindo o Figma e Tailwind. | **Backlog** |
| **TSK-003** | Componentes Globais Atômicos | Fase 1 | P0 | TSK-002 | `AppButton`, `AppTextField`, `AppDialogs` e `StatCard` criados e testados. | **Backlog** |
| **TSK-004** | Setup do Supabase e Estrutura Core | Fase 1 | P0 | TSK-001 | Inicialização robusta do cliente e leitura de variáveis de ambiente. | **Backlog** |
| **TSK-005** | Configuração de Rotas e Route Guards | Fase 1 | P0 | TSK-004 | `GoRouter` configurado com rotas declarativas e guards de perfil. | **Backlog** |
| **TSK-006** | Módulo de Autenticação (Login & Cadastro) | Fase 2 | P0 | TSK-005 | Login e cadastro de Master funcionando contra o Supabase Auth. | **Backlog** |
| **TSK-007** | Cadastro de Worker via Código de Acesso | Fase 2 | P0 | TSK-006 | Validação de `access_codes`, vinculação ao `master_id` e queima do código. | **Backlog** |
| **TSK-008** | Fluxo de Primeiro Acesso do Colaborador | Fase 2 | P1 | TSK-007 | Confirmação de nome e atualização de `first_access = false`. | **Backlog** |
| **TSK-009** | Gestão de Obras (CRUD Completo) | Fase 3 | P0 | TSK-006 | Criação, listagem, edição e exclusão de projetos sincronizados com banco. | **Backlog** |
| **TSK-010** | Mecanismo de Obra Ativa no Contexto Global | Fase 3 | P0 | TSK-009 | Obra ativa persistida localmente e refletida no `AppHeader` global. | **Backlog** |
| **TSK-011** | Gestão de Equipe (CRUD de Colaboradores) | Fase 3 | P0 | TSK-006 | Cadastro de trabalhadores com função, tipo de acordo e valor diário. | **Backlog** |
| **TSK-012** | Motor de Campos Customizados (Settings) | Fase 3 | P2 | TSK-009, 11 | Definição de campos dinâmicos vinculados a obras ou trabalhadores. | **Backlog** |
| **TSK-013** | Livro de Ponto — Visão Diária de Apontamento | Fase 4 | P0 | TSK-010, 11 | Lançamento rápido de Inteira, Meia e Falta com cálculo de valor ganho. | **Backlog** |
| **TSK-014** | Validador de Conflito de Obras (RN-001) | Fase 4 | P0 | TSK-013 | Bloqueio automático com diálogo caso operário já tenha presença no dia. | **Backlog** |
| **TSK-015** | Livro de Ponto — Calendário Mensal por Equipe | Fase 4 | P1 | TSK-013 | Grid interativo mensal com ciclo de toque consecutivo nos dias. | **Backlog** |
| **TSK-016** | Persistência Local Offline e UI Otimista | Fase 4 | P0 | TSK-013 | Cache local das presenças e rollback automático em falhas de sync. | **Backlog** |
| **TSK-017** | Dashboard Principal e Métricas em Tempo Real | Fase 5 | P1 | TSK-010, 13 | Indicadores de total de obras, equipe, presenças e custo acumulado. | **Backlog** |
| **TSK-018** | Emissão de Relatório Financeiro (PDF & XLSX) | Fase 5 | P1 | TSK-013 | Geração binária de PDF e planilha Excel com totalizadores e campos extras. | **Backlog** |
| **TSK-019** | Emissão de Folha de Frequência Paisagem (PDF)| Fase 5 | P1 | TSK-013 | Geração em formato Landscape A4 (dias 1 a 31) preenchida ou em branco. | **Backlog** |
| **TSK-020** | Testes Automatizados, Homologação e Ajustes | Fase 5 | P0 | TSK-014, 18 | Cobertura de testes unitários das regras e validação final de UX. | **Backlog** |

---

## 25. DEFINITION OF DONE (DOD) E CRITÉRIOS DE ACEITAÇÃO

Para que qualquer tarefa do Kanban seja considerada **CONCLUÍDA (`Done`)**, ela deve obrigatoriamente cumprir a seguinte lista de critérios de conformidade:

1. **Separação Arquitetural Respeitada:** O código reside estritamente nas camadas designadas (`presentation`, `domain`, `data`). Nenhuma regra de negócio inserida diretamente no método `build()` dos widgets.
2. **Compatibilidade de Identidade Visual:** As cores, espaçamentos, raios de borda e tipografia utilizam estritamente as constantes de `AppColors`, `AppTypography` e `AppTheme`, sem valores literais (*hardcoded*).
3. **Tratamento de Exceções e Resiliência:** Chamadas de rede ou I/O possuem tratamento explícito de erro com feedback visual amigável ao usuário (via `SnackBar` ou `AppDialog`).
4. **Sem Alertas de Análise Estática:** O código passa limpo na validação do linter oficial do Dart (`flutter analyze`), sem avisos (*warnings*) ou erros de compilação.
5. **Comentários e Documentação:** Classes e métodos públicos possuem docstrings elucidativas em português explicando sua finalidade.
6. **Validação Funcional Manual ou Automatizada:** A funcionalidade foi verificada contra os fluxos originais e regras de negócio mapeadas neste guia.

---

## 26. MEMÓRIA ARQUITETURAL E ARCHITECTURE DECISION RECORDS (ADRS)

Para garantir rastreabilidade histórica das decisões de engenharia, registram-se abaixo as 4 decisões fundamentais da reconstrução:

### ADR-001: Adoção da Arquitetura Feature-First
- **Contexto:** O projeto legado concentrava toda a lógica em um único arquivo monolítico (`App.tsx`), impedindo manutenibilidade.
- **Decisão:** Estruturar o projeto em módulos verticais autônomos orientados a funcionalidades (`features/auth`, `features/attendance`, etc.), subdivididos internamente em camadas limpas (`presentation`, `domain`, `data`).
- **Consequências:** Altíssima coesão, facilidade para múltiplos desenvolvedores atuarem em paralelo sem conflitos de merge e isolamento de falhas.

### ADR-002: Gerenciamento de Estado via ViewModels / Cubit com Estados Imutáveis
- **Contexto:** A interface necessita de mutações otimistas com capacidade de rollback instantâneo quando uma chamada ao Supabase falha no canteiro.
- **Decisão:** Utilizar o padrão Cubit/ViewModel emitindo classes de estado imutáveis com retenção do snapshot anterior.
- **Consequências:** Transições de estado previsíveis, interface reativa e testes unitários simplificados por meio de asserção de estados sequenciais.

### ADR-003: Geração Binária Nativa de Relatórios (PDF e Excel)
- **Contexto:** No modelo híbrido anterior, a exportação dependia de bridges do Capacitor, gerando strings base64 pesadas e travamento de interface em aparelhos modestos.
- **Decisão:** Compilar documentos diretamente em memória nativa com os pacotes Dart puros `pdf` e `excel`, integrados ao sistema operacional via `share_plus`.
- **Consequências:** Performance de exportação até 10x mais rápida, sem consumo excessivo de memória RAM e suporte a compartilhamento instantâneo via WhatsApp.

### ADR-004: Estratégia de Isolamento de Dados por Row Level Security (RLS)
- **Contexto:** O banco de dados PostgreSQL é compartilhado entre múltiplos mestres e operários.
- **Decisão:** Manter rigorosamente o esquema de segurança baseado em políticas RLS ativas no Supabase (`002_policies.sql` e `003_fix_recursion.sql`), validando o `auth.uid()` diretamente no motor do banco.
- **Consequências:** Garantia absoluta de privacidade e isolamento dos dados de cada construtora/mestre, mesmo em caso de falhas na camada de apresentação.

---

## 27. MATRIZ DE RISCOS TÉCNICOS E PENDÊNCIAS DE VALIDAÇÃO

| Item de Risco / Pendência | Impacto | Probabilidade | Estratégia de Mitigação |
| :--- | :--- | :--- | :--- |
| **Operação 100% Offline Prolongada** | Alto | Média | Implementar tabela local SQLite de fila de sincronização (*sync queue*) para persistir operações realizadas sem internet por dias seguidos. |
| **Recursão em Políticas RLS do Supabase** | Alto | Baixa | Já solucionada no script SQL `003_fix_recursion.sql` legado através de checagem direta nas claims JWT sem subqueries em `profiles`. Deve ser mantida. |
| **Permissões de Compartilhamento no Android 13+** | Médio | Média | Evitar gravação direta em armazenamento externo público; utilizar cache interno de aplicativo (`getTemporaryDirectory`) e acionar o `FileProvider` nativo. |
| **Formatação de Moeda e Idioma em Aparelhos em Inglês** | Baixo | Média | Forçar explicitamente a localidade padrão do aplicativo para `pt_BR` no `MaterialApp` e inicializar os dados de internacionalização com `intl`. |

---
*Documento homologado como Diretriz Oficial de Reconstrução do MestrePro em Flutter/Dart.*
