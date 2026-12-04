# api-finance

API REST Back-end para **controle e gestão financeira pessoal**, desenvolvida com **Java 21**, **Spring Boot 4.2.0**, **PostgreSQL 17** e **Flyway**.

O objetivo do projeto é oferecer uma base sólida, segura e financeiramente consistente para gerenciar a vida financeira pessoal — desde o controle básico de contas, receitas e despesas até planejamento por orçamentos, metas, lançamentos parcelados, recorrências e faturas de cartão de crédito.

---

## Sobre o Projeto

Aplicações financeiras exigem cuidados que vão além de um CRUD comum. O `api-finance` é estruturado com foco em:

- **Precisão monetária absoluta:** uso exclusivo de `BigDecimal` em Java e `NUMERIC(19, 2)` no PostgreSQL (nunca `double` ou `float`), evitando erros de arredondamento em cálculos de saldos e parcelas.
- **Consistência transacional:** movimentações financeiras e transferências entre contas executadas em transações atômicas (`@Transactional`), com controle de concorrência otimista (`@Version`) nos saldos.
- **Separação contábil correta:** transferências entre contas próprias não inflam relatórios de receitas nem de despesas.
- **Isolamento multi-usuário:** cada usuário acessa apenas suas próprias contas, categorias, transações, orçamentos e metas.
- **Schema versionado:** toda evolução do banco de dados é controlada exclusivamente por migrations SQL do **Flyway** (`V1` a `V6`), com validação estrita pelo Hibernate (`ddl-auto: validate`).
- **Infraestrutura enxuta:** containers baseados em **Alpine Linux** com limites explícitos de memória e CPU para evitar consumo excessivo de RAM no ambiente local e em produção.

---

## Funcionalidades e Escopo

### Core Financeiro
- **Autenticação e Usuários:** cadastro, login stateless com JWT e criação automática de categorias iniciais padrão.
- **Contas e Carteiras:** gestão de conta corrente, poupança, dinheiro em espécie e investimentos, arquivamento lógico e acompanhamento de saldo.
- **Transferências entre Contas:** movimentação atômica entre duas contas do usuário sem distorcer receitas/despesas mensais.
- **Categorias e Subcategorias:** organização de entradas (`INCOME`) e saídas (`EXPENSE`) com cor e ícone personalizáveis.
- **Transações (Receitas e Despesas):** lançamento com status (`PENDING`, `PAID`, `CANCELED`), filtros avançados (período, categoria, conta, tipo, status, busca textual) e paginação.

### Planejamento e Inteligência Financeira
- **Dashboard e Relatórios:** saldo consolidado, receitas vs. despesas do período, pendências a pagar/receber, distribuição de gastos por categoria e fluxo de caixa.
- **Orçamentos Mensais (Budgets):** definição de teto de gastos por categoria/mês com acompanhamento do percentual consumido.
- **Metas Financeiras (Goals):** objetivos como reserva de emergência ou viagens, com registro de aportes e resgates.

### Recursos Avançados
- **Compras Parceladas:** geração automática de `N` parcelas futuras com tratamento exato de divisão de centavos.
- **Transações Recorrentes:** regras semanais, mensais ou anuais (salário, aluguel, assinaturas) processadas por agendamento idempotente.
- **Cartões de Crédito e Faturas:** controle de limite, fechamento e vencimento, alocação de compras na fatura correta e pagamento debitado da conta bancária.

---

## Stack Tecnológica

### Stack Atual (configurada no `pom.xml` e infraestrutura)

| Categoria | Tecnologia | Versão / Detalhe | Finalidade |
| --- | --- | --- | --- |
| **Linguagem** | Java (JDK) | `21` (LTS) | Uso de `record`s em DTOs, tipagem forte e recursos modernos da JVM |
| **Framework Principal** | Spring Boot | `4.2.0` | Base da aplicação, injeção de dependência e autoconfiguração |
| **Camada Web** | Spring WebMVC | Starter `webmvc` | Construção da API REST, controllers, serialização JSON e filtros HTTP |
| **Persistência / ORM** | Spring Data JPA + Hibernate | Starter `data-jpa` | Repositórios, paginação, `Specifications` e mapeamento objeto-relacional |
| **Validação** | Jakarta Bean Validation | Starter `validation` | Validação declarativa de entrada nos DTOs (`@NotNull`, `@Positive`, etc.) |
| **Observabilidade** | Spring Boot Actuator | Starter `actuator` | Endpoints de healthcheck (`/actuator/health`) e `/actuator/info` |
| **Banco de Dados** | PostgreSQL | `17-alpine` | Banco relacional principal com suporte nativo a `NUMERIC`, `UUID` e índices compostos |
| **Migrations** | Flyway + `flyway-database-postgresql` | Starter `flyway` | Versionamento determinístico do schema SQL (`V1` a `V6`) |
| **Testes de Integração** | Testcontainers (`testcontainers-postgresql`) | `2.0.5` | Testes reais contra PostgreSQL 17 em container descartável |
| **Testes Unitários / API** | JUnit + Mockito + MockMvc | `mockito-core 5.23.0` | Base para testes unitários, de contexto e camada web |
| **Build** | Apache Maven / Maven Wrapper | `3.10.2` (`mvnw`) | Gerenciamento de dependências e empacotamento reproduzível |
| **Containerização** | Docker + Docker Compose | Multi-stage Alpine | Padronização do ambiente de banco e execução isolada da API |

### Stack Planejada para as Próximas Etapas

| Categoria | Tecnologia Prevista | Finalidade |
| --- | --- | --- |
| **Segurança e Auth** | Spring Security + JWT (`OAuth2 Resource Server` / `BCrypt`) | Autenticação stateless, hash seguro de senhas e proteção contra acesso indevido (IDOR) |
| **Documentação da API** | OpenAPI / Swagger UI (`springdoc-openapi`) | Contratos interativos e testes manuais dos endpoints com Bearer Token |

---

## Estado Atual do Desenvolvimento

- [x] **Setup inicial:** projeto Spring Boot `4.2.0` com Java `21`, `Dockerfile` multi-stage e `compose.yaml` enxuto
- [x] **Fase 0 — Fundação:** perfis (`application.yaml`, `dev`, `prod`, `test`), Actuator, Testcontainers e pacote raiz `com.financeapi`
- [x] **Arquitetura modular:** estrutura *Package by Feature* criada com todas as classes/interfaces/enums/DTOs base documentados (`config`, `common`, `auth`, `user`, `account`, `category`, `transaction`, `budget`, `goal`, `creditcard`, `recurring`, `report`)
- [x] **Modelagem e Banco (Flyway `V1`–`V6`):** migrations SQL criadas para todas as tabelas do domínio (`users`, `accounts`, `categories`, `credit_cards`, `credit_card_invoices`, `recurring_rules`, `transactions`, `budgets`, `financial_goals`)
- [ ] **Implementação dos Módulos & Segurança (Fases 1–4):** implementação das entidades JPA, regras de negócio, `ProblemDetail`, Spring Security + JWT e endpoints REST *(módulo `account` em andamento)*
- [ ] **Fase 5 — Hardening:** cobertura completa de testes unitários/integração, Swagger e CI

---

## Pré-requisitos

- **Docker** e **Docker Compose** *(recomendado para subir banco, API e rodar testes com Testcontainers)*
- **Java 21 (JDK)** *(caso deseje compilar, testar ou depurar diretamente pela IDE)*

---

## Como Executar Localmente

### 1. Clonar e configurar variáveis de ambiente

```bash
git clone https://github.com/MuriloFelipe-S/api-finance.git
cd api-finance
cp .env.example .env
```

> No PowerShell (Windows): `Copy-Item .env.example .env`

### 2. Subir o ambiente com Docker Compose

Você pode subir **somente o PostgreSQL** (ideal para rodar a API direto pela sua IDE durante o desenvolvimento) ou subir a **stack completa** (banco + API):

```bash
# Opção A: Apenas o PostgreSQL
docker compose up -d postgres

# Opção B: PostgreSQL + API em containers
docker compose up --build -d
```

Comandos úteis de acompanhamento:

```bash
docker compose logs -f api       # Logs da aplicação
docker compose logs -f postgres  # Logs do banco
docker stats                     # Consumo real de CPU e RAM dos containers
docker compose down              # Para e remove os containers (mantendo o volume do banco)
```

### 3. Executar pela IDE ou Maven

O perfil padrão (`dev` em [application-dev.yaml](src/main/resources/application-dev.yaml)) já aponta por padrão para `jdbc:postgresql://localhost:5432/finance_db` (`finance`/`finance123`), compatível com `docker compose up -d postgres`.

Para rodar a suíte de testes (com o **Docker Desktop** aberto para o Testcontainers):

```bash
# Linux / macOS / Git Bash
./mvnw -B test

# Windows PowerShell
.\mvnw.cmd -B test
```

---

## Otimização dos Containers Docker

Os arquivos [Dockerfile](Dockerfile) e [compose.yaml](compose.yaml) foram configurados para manter imagem pequena e consumo de RAM controlado:

| Serviço | Imagem Base | Limite de RAM | Limite de CPU | Otimizações Aplicadas |
| --- | --- | --- | --- | --- |
| `postgres` | `postgres:17-alpine` | `256m` | `0.5` | `shared_buffers=64MB`, `work_mem=4MB`, `maintenance_work_mem=32MB`, `max_connections=30` e `healthcheck` via `pg_isready` |
| `api` | `eclipse-temurin:21-jre-alpine` | `512m` | `1.0` | Build multi-stage (sem Maven/JDK na imagem final), usuário não-root (`appuser`), `MaxRAMPercentage=65.0`, `UseG1GC` e `HEALTHCHECK` em `/actuator/health` |

- **Teto combinado de memória da stack:** `768 MB` de RAM.
- **Cache de build:** o `Dockerfile` utiliza BuildKit cache mount (`/root/.m2`) e copia o `pom.xml` antes do código-fonte para acelerar recompilações.

---

## Variáveis de Ambiente

Definidas em [.env.example](.env.example):

| Variável | Padrão | Descrição |
| --- | --- | --- |
| `POSTGRES_DB` | `finance_db` | Nome do banco PostgreSQL |
| `POSTGRES_USER` | `finance` | Usuário do banco |
| `POSTGRES_PASSWORD` | `finance123` | Senha do banco *(altere fora do ambiente local)* |
| `POSTGRES_PORT` | `5432` | Porta exposta do PostgreSQL no host |
| `SERVER_PORT` | `8080` | Porta HTTP exposta pela API |
| `SPRING_PROFILES_ACTIVE` | `dev` | Perfil ativo do Spring Boot |
| `JAVA_TOOL_OPTIONS` | *(configurado no container)* | Parâmetros de heap e garbage collector da JVM |

---

## Estrutura Atual do Repositório

```text
api-finance/
├── .mvn/wrapper/                         # Configuração do Maven Wrapper
├── src/
│   ├── main/
│   │   ├── java/com/financeapi/
│   │   │   ├── config/                   # Configurações transversais (Security, JPA Auditing, CORS, OpenAPI)
│   │   │   ├── common/                   # BaseEntity, exceções globais, PageResponse, usuário autenticado
│   │   │   ├── auth/                     # Autenticação, registro e JWT
│   │   │   ├── user/                     # Perfil e dados do usuário
│   │   │   ├── account/                  # Contas/carteiras e transferências
│   │   │   ├── category/                 # Categorias e subcategorias
│   │   │   ├── transaction/              # Lançamentos, parcelamentos e Specifications
│   │   │   ├── budget/                   # Orçamentos mensais por categoria
│   │   │   ├── goal/                     # Metas financeiras e aportes
│   │   │   ├── creditcard/               # Cartões de crédito e faturas mensais
│   │   │   ├── recurring/                # Regras de recorrência e scheduler
│   │   │   ├── report/                   # Dashboard, fluxo de caixa e agregações
│   │   │   └── FinanceApiApplication.java
│   │   └── resources/
│   │       ├── application.yaml          # Configurações base (JPA, Flyway, Actuator)
│   │       ├── application-dev.yaml      # Perfil de desenvolvimento local
│   │       ├── application-prod.yaml     # Perfil de produção (env vars obrigatórias)
│   │       └── db/migration/             # Migrations SQL Flyway (V1 a V6)
│   └── test/
│       ├── java/com/financeapi/
│       │   ├── support/
│       │   │   └── AbstractIntegrationTest.java
│       │   └── FinanceApiApplicationTests.java
│       └── resources/
│           └── application-test.yaml     # Perfil de testes com Testcontainers
├── .dockerignore                         # Exclusões do contexto de build Docker
├── .env.example                          # Modelo de variáveis de ambiente
├── .gitattributes                        # Normalização de fim de linha (LF/CRLF)
├── .gitignore
├── compose.yaml                          # Orquestração PostgreSQL + API
├── Dockerfile                            # Build multi-stage Java 21 Alpine
├── mvnw / mvnw.cmd                       # Maven Wrapper
├── pom.xml                               # Dependências e configuração Maven
└── README.md
```