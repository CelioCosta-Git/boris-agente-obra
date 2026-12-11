# Instalação passo a passo

## Pré-requisitos

- Windows com **Docker Desktop** (WSL 2) — ou Linux/macOS com Docker
- Conta no **ngrok** com domínio fixo gratuito ([dashboard.ngrok.com](https://dashboard.ngrok.com))
- Bot do Telegram criado com o [@BotFather](https://t.me/BotFather)
- Chave da API da **Anthropic** ([console.anthropic.com](https://console.anthropic.com))
- Chave da API da **OpenAI** — apenas para áudio (opcional)
- Conta Google (Sheets)

## 1. Planilha

Crie a planilha e as abas conforme [planilha.md](planilha.md) e anote o **ID**.

## 2. Variáveis de ambiente

```powershell
Copy-Item .env.example .env
notepad .env
```

Preencha `NGROK_DOMAIN` e `N8N_ENCRYPTION_KEY`. Para gerar uma chave aleatória:

```powershell
[guid]::NewGuid().ToString("N") + [guid]::NewGuid().ToString("N")
```

## 3. ngrok

Instale o ngrok e registre seu token **uma única vez** (ele fica salvo na sua máquina, fora do projeto):

```powershell
ngrok config add-authtoken SEU_TOKEN_DO_NGROK
```

## 4. Subir o Boris

```powershell
.\scripts\iniciar-boris.bat
```

O script sobe o n8n com `docker compose` e abre o túnel. Deixe a janela aberta.

## 5. Importar o workflow

1. Acesse `http://localhost:5678` e crie seu usuário do n8n.
2. **Workflows → Import from File** → `workflows/boris-agente-obras.json`.

## 6. Credenciais no n8n

Em **Credentials**, crie:

| Credencial | Tipo | Observação |
|---|---|---|
| Telegram | Telegram API | Token do BotFather |
| Anthropic | Anthropic API | Chave `sk-ant-...` |
| OpenAI | OpenAI API | Só para áudio |
| Google Sheets | Google Sheets OAuth2 API | Faça o login acessando o n8n **pelo domínio do ngrok**, não pelo localhost |

Depois abra cada nó com aviso de credencial e selecione a credencial criada.

> **Google OAuth:** com o app do Google Cloud em modo *Testing*, a autorização expira a cada 7 dias. Para uso contínuo, publique o app em **APIs e serviços → Tela de consentimento OAuth → Publicar app**.

## 7. Trocar os valores de exemplo

| Onde | Trocar | Por |
|---|---|---|
| Todos os nós do Google Sheets | `COLE_AQUI_O_ID_DA_SUA_PLANILHA` | ID da sua planilha |
| Nó **15 - Notificar Celio** | `SEU_CHAT_ID_PESSOAL` | Seu chat_id (descubra com o [@userinfobot](https://t.me/userinfobot)) |

## 8. Ativar e testar

Ative o workflow (canto superior direito) e mande para o bot:

1. `Oi Boris`
2. `Tem uma obra da Construtora Teste na Av Rondon Pacheco 1500, residencial em fundação`
3. `Quantas obras eu cadastrei?`

Acompanhe cada execução na aba **Executions** do n8n.

## Problemas comuns

| Sintoma | Causa provável | Solução |
|---|---|---|
| Bot não responde | Túnel ngrok fechado | Rode o `iniciar-boris.bat` de novo |
| Erro de webhook | Domínio do ngrok diferente do `.env` | Corrija o `.env` e rode `docker compose up -d` |
| Planilha não salva | Autorização do Google expirou | Reconecte a credencial do Google Sheets |
| "Tive um probleminha pra processar" | Claude devolveu JSON inválido | Veja o nó **10** na execução e revise o prompt |
| Docker Desktop não inicia | Arquivo de socket preso em `%LOCALAPPDATA%\Docker\run` | Feche o Docker, renomeie a pasta `run` e abra de novo |
