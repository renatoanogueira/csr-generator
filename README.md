<div align="right">
  <a href="#english">🇺🇸 English</a> &nbsp;|&nbsp;
  <a href="#português">🇧🇷 Português</a>
</div>

---

## English

### CSR Generator

Interactive shell script that generates a Certificate Signing Request (CSR) and RSA private key using a pre-configured OpenSSL template with Subject Alternative Names (SAN) support.

---

#### Prerequisites

| Requirement | Notes |
|---|---|
| `bash` 3.x+ | Included on macOS and Linux |
| `openssl` | Included on macOS and Linux |
| `python3` | Used to patch the config file at runtime |

---

#### Usage

```bash
chmod +x generate-csr.sh
./generate-csr.sh
```

The script will:

1. Display the base parameters from `san-template.cnf` (Country, State, Locality, Organization, OU)
2. Prompt for the **CN** (Common Name — typically the server hostname)
3. Automatically set `DNS.1` to the CN value
4. Prompt for additional SANs (`DNS.2`, `DNS.3`, ...) until left empty
5. Display the assembled config for review
6. Ask whether to reuse an existing `.key` if one already exists for the same CN
7. Generate `<CN>.key` and `<CN>.csr` in the same directory

---

#### Output files

| File | Description |
|---|---|
| `<CN>.key` | RSA 2048-bit private key — keep this secret |
| `<CN>.csr` | Certificate Signing Request — submit to your CA |

---

#### File Structure

```
csr-generator/
├── generate-csr.sh    # Interactive CSR generation script
├── san-template.cnf   # Base OpenSSL config (org details, SHA-256, SAN extension)
└── .gitignore         # Excludes *.key, *.csr, *.pem from version control
```

---

#### Configuration

Edit `san-template.cnf` to set your organization details before running the script:

| Field | Description | Example |
|---|---|---|
| `C` | Country code (2 letters) | `US` |
| `ST` | State or Province | `California` |
| `L` | City / Locality | `San Francisco` |
| `O` | Organization name | `Example Corp` |
| `OU` | Organizational Unit | `IT` |

The `CN` and `DNS.*` fields are filled in interactively at runtime — no need to edit them in the template.

---

#### Security

⚠️ **Never commit private keys or CSR files to version control.**

The `.gitignore` already excludes `*.key`, `*.csr`, `*.pem`, `*.p12`, `*.pfx`, and `*.der`.

Store generated `.key` files in a secure location (password manager, secrets vault, or encrypted storage). The `.csr` file can be shared with your Certificate Authority for signing.

---

## Português

### CSR Generator

Script shell interativo que gera um Certificate Signing Request (CSR) e chave privada RSA usando um template OpenSSL pré-configurado com suporte a Subject Alternative Names (SAN).

---

#### Pré-requisitos

| Requisito | Notas |
|---|---|
| `bash` 3.x+ | Incluído no macOS e Linux |
| `openssl` | Incluído no macOS e Linux |
| `python3` | Usado para montar o config em tempo de execução |

---

#### Uso

```bash
chmod +x generate-csr.sh
./generate-csr.sh
```

O script irá:

1. Mostrar os parâmetros base do `san-template.cnf` (Country, State, Locality, Organization, OU)
2. Pedir o **CN** (Common Name — normalmente o hostname do servidor)
3. Definir automaticamente `DNS.1` com o valor do CN
4. Pedir SANs adicionais (`DNS.2`, `DNS.3`, ...) até deixar em branco
5. Mostrar o config montado para revisão
6. Perguntar se reutiliza uma `.key` existente caso já exista para o mesmo CN
7. Gerar `<CN>.key` e `<CN>.csr` no mesmo diretório

---

#### Ficheiros gerados

| Ficheiro | Descrição |
|---|---|
| `<CN>.key` | Chave privada RSA 2048-bit — manter em segredo |
| `<CN>.csr` | Certificate Signing Request — enviar à sua CA |

---

#### Estrutura de ficheiros

```
csr-generator/
├── generate-csr.sh    # Script interativo de geração de CSR
├── san-template.cnf   # Config OpenSSL base (dados da org, SHA-256, extensão SAN)
└── .gitignore         # Exclui *.key, *.csr, *.pem do controlo de versão
```

---

#### Configuração

Editar `san-template.cnf` com os dados da sua organização antes de executar o script:

| Campo | Descrição | Exemplo |
|---|---|---|
| `C` | Código do país (2 letras) | `PT` |
| `ST` | Estado ou Região | `Porto` |
| `L` | Cidade | `Porto` |
| `O` | Nome da organização | `Example Corp` |
| `OU` | Unidade organizacional | `IT` |

Os campos `CN` e `DNS.*` são preenchidos interativamente em tempo de execução — não é necessário editá-los no template.

---

#### Segurança

⚠️ **Nunca commitar chaves privadas ou ficheiros CSR no controlo de versão.**

O `.gitignore` já exclui `*.key`, `*.csr`, `*.pem`, `*.p12`, `*.pfx` e `*.der`.

Guardar os ficheiros `.key` gerados num local seguro (gestor de passwords, vault de segredos ou armazenamento cifrado). O ficheiro `.csr` pode ser partilhado com a CA para assinatura.
