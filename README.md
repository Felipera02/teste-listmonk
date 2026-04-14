# listmonk-ez

Setup do [Listmonk](https://listmonk.app) para a ezaligner.

**Arquitetura:** Listmonk roda via Docker Desktop; Postgres roda nativamente no Windows.  
**Único ambiente** — o mesmo setup serve para local e produção, trocando apenas o `.env`.

---

## Pré-requisitos

- [Docker Desktop](https://www.docker.com/products/docker-desktop/) instalado e rodando
- PostgreSQL 18 instalado nativamente no Windows
- `psql` disponível no PATH (vem com a instalação do Postgres)

---

## Configuração inicial (apenas uma vez)

### 1. Crie o `.env`

```powershell
copy .env.example .env
```

Edite `.env` e substitua os dois `TROQUE_ESTA_SENHA` por senhas reais.  
Esse arquivo está no `.gitignore` e nunca vai para o repositório.

### 2. Crie o banco de dados

Abra o PowerShell **dentro da pasta do projeto** e rode os dois comandos em sequência:

```powershell
$env:PGPASSWORD = "senha_do_seu_postgres_superuser"
psql -h 127.0.0.1 -U postgres -v db_password="MESMA_SENHA_DO_LISTMONK_db__password" -f init.sql
```

- `$env:PGPASSWORD` → senha do superusuário `postgres` (a mesma que você usa no pgAdmin)
- `-v db_password=` → a senha que você definiu para `LISTMONK_db__password` no `.env`

O script é idempotente: pode ser rodado mais de uma vez sem erros.

### 3. Libere a conexão do Docker no `pg_hba.conf`

Abra o arquivo:

```
C:\Program Files\PostgreSQL\18\data\pg_hba.conf
```

Adicione a linha abaixo **antes** das regras existentes:

```
host    listmonk    listmonk    172.16.0.0/12   scram-sha-256
```

> Essa faixa cobre os IPs internos que o Docker usa para se comunicar com o host.

Depois recarregue o Postgres sem reiniciar o serviço (rode no pgAdmin ou no psql):

```sql
SELECT pg_reload_conf();
```

---

## Subindo o Listmonk

```bash
docker compose up -d
```

Na primeira execução, o serviço `listmonk-init` instala o schema no banco automaticamente e encerra. Em seguida o `listmonk` sobe normalmente.

Acesse o painel em: **http://localhost:9000**

---

## Parando

```bash
docker compose down
```

---

## Estrutura do projeto

```
listmonk-ez/
├── .env                          # Credenciais (gitignored)
├── .env.example                  # Modelo do .env para novos setups
├── .gitignore
├── config.toml                   # Configuração do Listmonk
├── docker-compose.yml            # Orquestra o Listmonk + conexão com Postgres nativo
├── init.sql                      # Cria usuário e banco no Postgres (roda uma vez)
└── custom/
    ├── static/
    │   └── logo.png              # Logo da ezaligner
    ├── public/
    │   └── theme.css             # CSS de tema para páginas públicas
    └── templates/
        └── unsubscribe.html      # Página de confirmação de cancelamento
```

---

## Personalização visual

Os arquivos em `custom/` são servidos publicamente pelo Listmonk:

| Arquivo | URL |
|---|---|
| `custom/static/logo.png` | `http://localhost:9000/public/logo.png` |
| `custom/public/theme.css` | `http://localhost:9000/public/theme.css` |
| `custom/templates/unsubscribe.html` | `http://localhost:9000/public/unsubscribe.html` |

Para configurar a logo no painel: **Settings → General → Logo URL** → `/public/logo.png`

> O painel admin usa o visual padrão do Listmonk. A customização visual via `theme.css` se aplica às páginas públicas (formulários de inscrição, unsubscribe, etc.).

---

## Migração para produção

Não há mudanças estruturais — apenas preencha o `.env` com as credenciais do ambiente de produção e rode `docker compose up -d` no servidor.
