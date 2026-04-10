# 🚀 Odoo Dockerized Environment with CI/CD

> Projeto académico — DevOps & ERP  
> **Autor:** Fernando Carvalho Valentim

---

## 📌 Descrição

Ambiente completo do ERP **Odoo 17** containerizado com Docker, incluindo base de dados PostgreSQL e proxy reverso Nginx. Pipeline CI/CD automatizado via GitHub Actions com build, testes de integração, scan de segurança e deploy automático.

---

## 🏗️ Arquitetura

```
Internet
    │
    ▼
┌──────────────┐
│    Nginx     │  ← Reverse Proxy (porta 80)
│  (Port 80)   │
└──────┬───────┘
       │
       ▼
┌──────────────┐
│    Odoo      │  ← ERP Application (porta 8069 interna)
│  (Port 8069) │
└──────┬───────┘
       │
       ▼
┌──────────────┐
│  PostgreSQL  │  ← Base de dados (porta 5432 interna)
│  (Port 5432) │
└──────────────┘
```

| Serviço    | Imagem              | Função           |
|------------|---------------------|------------------|
| odoo       | odoo:17.0 (custom)  | ERP principal    |
| db         | postgres:15-alpine  | Base de dados    |
| nginx      | nginx:1.25-alpine   | Proxy reverso    |

---

## 📁 Estrutura do Projeto

```
odoo-devops/
├── 📄 docker-compose.yml       # Orquestração dos containers
├── 📄 .env                     # Variáveis sensíveis (não commitar!)
├── 📄 .env.example             # Template de variáveis
├── 📄 Makefile                 # Comandos simplificados
├── 📄 .gitignore
│
├── 🐳 odoo/
│   ├── Dockerfile              # Imagem customizada Odoo 17
│   ├── config/
│   │   └── odoo.conf           # Configuração do Odoo
│   └── addons/                 # Módulos personalizados
│
├── 🌐 nginx/
│   └── nginx.conf              # Configuração do proxy reverso
│
└── ⚙️ .github/
    └── workflows/
        └── ci.yml              # Pipeline CI/CD (GitHub Actions)
```

---

## ⚙️ Pré-requisitos

- [Docker](https://docs.docker.com/get-docker/) >= 24.0
- [Docker Compose](https://docs.docker.com/compose/) >= 2.0
- `make` (Linux/macOS nativo; Windows: Git Bash ou WSL)
- Git

---

## 🚀 Como Executar

### 1. Clonar o repositório
```bash
git clone https://github.com/<teu-user>/odoo-devops.git
cd odoo-devops
```

### 2. Configurar variáveis de ambiente
```bash
cp .env.example .env
# Editar .env com as tuas credenciais
nano .env
```

### 3. Subir o ambiente
```bash
make up
```

### 4. Aceder ao Odoo
```
http://localhost
```

---

## 🛠️ Comandos Disponíveis

```bash
make help         # 📖 Ver todos os comandos
make up           # ▶️  Iniciar ambiente
make down         # ⏹️  Parar ambiente
make restart      # 🔄 Reiniciar serviços
make build        # 🏗️  Reconstruir imagens
make logs         # 📋 Ver logs de todos os serviços
make logs-odoo    # 📋 Logs apenas do Odoo
make ps           # 📊 Estado dos containers
make status       # 🩺 Health status
make health       # 🏥 Verificar endpoint HTTP
make shell        # 🐚 Shell no container Odoo
make db-shell     # 🐘 Shell psql no PostgreSQL
make clean        # 🧹 Limpar containers e redes
make clean-all    # ⚠️  Limpar tudo (inclui volumes!)
make rollback     # ⏪ Rollback para versão anterior
```

---

## 📦 Volumes Persistentes

| Volume        | Caminho no Container          | Conteúdo              |
|---------------|-------------------------------|-----------------------|
| postgres_data | /var/lib/postgresql/data      | Dados da base de dados|
| odoo_data     | /var/lib/odoo                 | Ficheiros do Odoo     |
| odoo_logs     | /var/log/odoo                 | Logs da aplicação     |

---

## 🔐 Segurança

- ✅ Variáveis sensíveis isoladas no ficheiro `.env`
- ✅ `.env` incluído no `.gitignore` (nunca é commitado)
- ✅ Imagem Odoo corre com utilizador `odoo` (não root)
- ✅ Configurações de ficheiro com permissões restritas (`640`)
- ✅ Headers de segurança HTTP no Nginx
- ✅ Scan automático de secrets com Gitleaks no CI
- ✅ Lint do Dockerfile com Hadolint no CI

---

## 🔄 Pipeline CI/CD

**Plataforma:** GitHub Actions  

**Justificação da escolha:**
- Integração nativa com repositórios GitHub
- Configuração simples via YAML
- Gratuito para projetos públicos e académicos
- Suporte a cache de Docker layers

### Etapas do Pipeline

```
Push/PR
  │
  ├─ 🏗️  BUILD
  │   └─ Construção da imagem Docker
  │   └─ Push para GitHub Container Registry
  │
  ├─ 🧪  TEST
  │   └─ Inicialização do ambiente completo
  │   └─ Verificação endpoint /web (HTTP 200/303)
  │   └─ Verificação endpoint /health (Nginx)
  │   └─ Teste de conectividade PostgreSQL
  │
  ├─ 🔒  SECURITY SCAN
  │   └─ Gitleaks (deteção de secrets)
  │   └─ Hadolint (lint Dockerfile)
  │
  └─ 🚀  DEPLOY (apenas branch main)
      └─ SSH para servidor de produção
      └─ git pull + docker compose up --build
      └─ Health check pós-deploy
```

### Secrets necessários no GitHub

| Secret                | Descrição                          |
|-----------------------|------------------------------------|
| `POSTGRES_USER`       | Utilizador da base de dados        |
| `POSTGRES_PASSWORD`   | Password da base de dados          |
| `POSTGRES_DB`         | Nome da base de dados              |
| `ODOO_ADMIN_PASSWORD` | Password do admin Odoo             |
| `SSH_PRIVATE_KEY`     | Chave SSH para deploy              |
| `DEPLOY_HOST`         | IP/hostname do servidor            |
| `DEPLOY_USER`         | Utilizador SSH do servidor         |

---

## 🧪 Health Checks

Todos os serviços têm health checks configurados:

```bash
# Verificar via Make
make health

# Verificar manualmente
curl http://localhost/web
curl http://localhost/health

# Verificar containers
docker inspect odoo_app --format='{{.State.Health.Status}}'
```

---

## 🔁 Estratégia de Rollback

### Método 1 — Git (recomendado)
```bash
# Ver versões disponíveis
git log --oneline

# Reverter para versão estável
git checkout <hash_da_versao_estavel>
make up
```

### Método 2 — Docker Compose
```bash
make down
make up
```

### Método 3 — Via Makefile
```bash
make rollback
```

---

## 🎯 Objetivos Atingidos

| Objetivo                             | Estado |
|--------------------------------------|--------|
| Containerização completa             | ✅     |
| Volumes persistentes                 | ✅     |
| Configuração via variáveis ambiente  | ✅     |
| Reverse proxy com Nginx              | ✅     |
| Pipeline CI/CD automatizado          | ✅     |
| Health checks em todos os serviços   | ✅     |
| Scan de segurança automatizado       | ✅     |
| Estratégia de rollback               | ✅     |
| Documentação completa                | ✅     |

---

## 👨‍💻 Autor

**Fernando Carvalho Valentim**  
Projeto Académico — DevOps & ERP
