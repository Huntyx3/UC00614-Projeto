# EcoRent — Gestão de Frota de Veículos Elétricos (UC00614)

## Autores: Ana Fundo (8095820), Marcelo Gonçalves (8448175), Nuno Fontes (6742840)

## Data: 2026-12-15

## 📋 Descrição Geral

Plataforma web desenvolvida no âmbito do trabalho prático do módulo **UC00614** (Grupo 1 — Gestão de Frota de Veículos Elétricos).

A aplicação simula o portal de monitorização e gestão da **EcoRent** (empresa fictícia de rent-a-car sustentável sediada na Guarda). A arquitetura assenta em três camadas:

1. **Apresentação:** HTML5, CSS3 e templates Jinja2.
2. **Lógica de integração:** Python + Flask (`app.py`), responsável pelo routing, filtros SQL e regras de negócio.
3. **Persistência:** MySQL (`db_ecofrota`), com 5 tabelas relacionadas: `marca`, `modelo`, `veiculo`, `posto_carregamento` e `carregamento`.

A plataforma permite consultar e filtrar a frota, gerir dados através de formulários (`INSERT`/`UPDATE`), importar veículos de um ficheiro XML e exportar os dados da base de dados para XML.

---

## 🛠️ Tecnologias e Ferramentas

- **Linguagem:** Python 3.14
- **Backend:** Flask 3.1.3
- **Motor de templates:** Jinja2
- **Base de dados:** MySQL, com `mysql-connector-python`
- **Servidor WSGI:** Waitress (`wsgi.py`, porta `8080`)
- **Frontend:** HTML5 e CSS3 (`static/css/style.css`)
- **XML:** `xml.etree.ElementTree` (biblioteca nativa do Python)
- **Controlo de versões:** Git/GitHub

As dependências Python estão listadas em `requirements.txt`.

---

## 🗄️ Base de Dados

O script completo de criação e povoamento está em `basedados.sql`:

- cria a base de dados `db_ecofrota`;
- cria as tabelas com chaves primárias, estrangeiras e restrições (`CHECK`, `ENUM`, `UNIQUE`);
- insere 10 registos em cada tabela.

Para carregar a base de dados:

```bash
mysql -u root < basedados.sql
```

As credenciais de ligação ao MySQL estão em `credenciais.py`.

---

## 🔗 Rotas da Aplicação

| Rota | Método | Descrição |
| :--- | :--- | :--- |
| `/` | GET | Página inicial EcoRent |
| `/frota` | GET | Catálogo de veículos com pesquisa por marca/modelo e filtro de disponibilidade |
| `/contactos` | GET | Página de contactos e localização |
| `/admin` | GET | Página de administração da frota, com importação/exportação XML |
| `/dados` | GET | Gestão genérica de dados: seleção de tabela e registo |
| `/inserir` | POST | Inserir novo registo na tabela selecionada |
| `/atualizar` | POST | Atualizar registo existente pelo `id` |
| `/importar_xml` | POST | Ler ficheiro XML e inserir/atualizar dados no MySQL |
| `/exportar_xml` | GET | Consultar a BD e descarregar ficheiro XML atualizado (mesmo formato de `static/xml/dados_exemplo.xml`) |
| `/admin/logout` | GET | Redirecionar para a página inicial |

As consultas de leitura usam `SELECT` com `JOIN` e filtros SQL parametrizados (`WHERE`/`LIKE` com `%s`).

---

## 📄 XML

- **Importação:** `POST /importar_xml` lê um ficheiro XML com `ElementTree`, cria/atualiza marcas, modelos e veículos (identificando o veículo pela matrícula) e converte estados antigos de disponibilidade para os valores do `ENUM`.
- **Exportação:** `GET /exportar_xml` consulta `veiculo`, `modelo` e `marca` através de `JOIN`, gera o XML com `ElementTree` e devolve o download do ficheiro.
- **Ficheiro de exemplo:** `static/xml/dados_exemplo.xml` (exemplo no mesmo formato completo usado na importação/exportação).

---

## 📂 Estrutura do Repositório

```text
/UC00614-Projeto/
├── 📁 docs/
│   ├── arquitetura_modelos_1.vsdx
│   ├── arquitetura_modelos_2.vsdx
│   ├── diagrama_casos_uso.pdf
│   ├── diagrama_mer.pdf
│   ├── diagrama_sequencia.pdf
│   ├── diagrama_sequencia_1.png
│   └── diagrama_sequencia_2.png
├── 📁 static/
│   ├── 📁 assets/              # Imagens dos veículos (.png)
│   ├── 📁 css/
│   │   └── style.css           # Folha de estilos CSS3
│   └── 📁 xml/
│       └── dados_exemplo.xml   # Exemplo de XML completo para importação
├── 📁 templates/
│   ├── admin.html              # Administração da frota
│   ├── contactos.html          # Contactos e localização
│   ├── dados.html              # Gestão de dados (inserir/atualizar)
│   ├── frota.html              # Catálogo de veículos
│   └── index.html              # Página inicial
├── 📁 venv/                    # Ambiente virtual Python (local)
├── app.py                      # Aplicação Flask, rotas, SQL e XML
├── basedados.sql               # Script SQL (DDL + DML)
├── credenciais.py              # Credenciais de ligação ao MySQL(.gitignore)
├── requirements.txt            # Dependências Python
├── run.bat                     # Arranque do servidor WSGI em Windows
├── wsgi.py                     # Servidor Waitress
└── README.md                   # Documentação do projeto
```

---

## 📅 Histórico de Versões

| Versão | Data | Descrição / Alterações Efetuadas |
| :--- | :--- | :--- |
| **v1.0.0** | 2026-11-25 | Plataforma web inicial: leitura do ficheiro XML de exemplo (`static/xml/dados_exemplo.xml`), página inicial, catálogo com filtros e contactos. |
| **v2.0.0** | 2026-12-15 | Integração com MySQL: modelo relacional com 5 tabelas, script `basedados.sql`, pesquisa SQL parametrizada, gestão de dados (`/dados`), administração (`/admin`), importação XML → MySQL e exportação MySQL → XML. |
