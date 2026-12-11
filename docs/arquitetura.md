# Arquitetura do Boris

O Boris é um único workflow do n8n com 24 nós. Toda mensagem recebida no Telegram percorre o mesmo caminho: **entrada → normalização → contexto → decisão da IA → ação → resposta → memória**.

## Visão geral

```mermaid
flowchart TD
    T[1 - Telegram Trigger] --> S{2 - Identificar Tipo}
    S -->|foto| F1[3a - Baixar Foto] --> F2[3b - Visão Claude] --> F3[3c - Converter Visão em Texto]
    S -->|voz| A1[4a - Baixar Áudio] --> A2[4b - Whisper] --> A3[4c - Converter Áudio em Texto]
    S -->|localização| L[5 - Capturar Localização]
    S -->|texto| X[6 - Passar Texto]
    F3 & A3 & L & X --> N[7 - Normalizar Mensagem]
    N --> H[8 - Buscar Histórico] --> C[9 - Preparar Contexto] --> B[10 - Claude Cérebro] --> P[11 - Parse JSON]
    P --> R{12 - Roteador de Ação}
    R -->|salvar_planilha| E1[13a - Enriquecer CNPJ] --> E2[13b - Salvar Obra]
    R -->|buscar_planilha| Q[14 - Consultar Obras]
    R -->|escalar| K[15 - Notificar Administrador]
    R -->|responder| M
    E2 & Q & K --> M[16 - Montar Resposta]
    M --> Z[17 - Enviar Resposta] --> G1[18a - Salvar Msg Usuário] & G2[18b - Salvar Resposta Bot]
```

## Etapas

### 1. Entrada (nós 1 a 6)

| Nó | Função |
|---|---|
| **1 - Telegram Trigger** | Recebe cada mensagem enviada ao bot (via webhook exposto pelo ngrok). |
| **2 - Identificar Tipo** | `Switch` que separa foto, voz, localização e texto. |
| **3a/3b/3c - Foto** | Baixa a foto na maior resolução, envia ao Claude Vision com o [prompt de visão](../prompts/visao-placa.md) e transforma o resultado em um texto como `[FOTO_PLACA] Construtora: X, CNPJ: Y...`. |
| **4a/4b/4c - Áudio** | Baixa o áudio e transcreve com Whisper em português. |
| **5 - Capturar Localização** | Converte o pino do Telegram em `[LOCALIZACAO] lat=..., lng=...`, guardando as coordenadas. |
| **6 - Passar Texto** | Texto segue como está. |

**Ideia central:** qualquer tipo de entrada vira **texto**. Assim o "cérebro" trabalha sempre do mesmo jeito.

### 2. Contexto (nós 7 a 9)

- **7 - Normalizar Mensagem:** padroniza os campos (`chat_id`, nome, mensagem, origem, coordenadas, dados da visão).
- **8 - Buscar Histórico:** lê na aba `memoria_conversa` as mensagens daquele `chat_id`.
- **9 - Preparar Contexto:** pega as **10 últimas** mensagens e monta o histórico em uma linha, escapando caracteres que quebrariam o JSON.

### 3. Decisão (nós 10 e 11)

- **10 - Claude (Cérebro):** recebe histórico, mensagem atual, dados da visão e localização. Responde **apenas JSON** com:
  ```json
  {
    "intencao": "cadastro_obra",
    "resposta": "texto para o usuário",
    "acao": "responder | aguardar_complemento | buscar_planilha | salvar_planilha | escalar_humano",
    "dados_extraidos": { "construtora": "...", "endereco": "...", "tipo": "...", "fase": "..." },
    "escalar": false,
    "motivo_escalar": null
  }
  ```
  Regra principal: só salva quando tiver os **4 campos essenciais** (construtora, endereço, tipo e fase), somando o que já foi dito no histórico. Veja o [prompt completo](../prompts/cerebro.md).
- **11 - Parse JSON do Claude:** limpa blocos de markdown, faz o parse com plano B (regex) e devolve uma resposta amigável se ainda assim falhar. Também anexa `chat_id`, horário e coordenadas do Telegram.

### 4. Ação (nós 12 a 15)

- **12 - Roteador de Ação:** direciona pelo campo `acao` (ou `escalar = true`).
- **13a - Enriquecer CNPJ:** consulta a BrasilAPI (sem quebrar o fluxo se o CNPJ não existir).
- **13b - Salvar Obra:** grava a linha na aba `obras`, com ID `OBR-<timestamp>` e link do Google Maps.
- **14 - Consultar Obras:** lê as obras daquele usuário.
- **15 - Notificar Administrador:** manda para o administrador o motivo, o usuário e a mensagem original.

### 5. Resposta e memória (nós 16 a 18)

- **16 - Montar Resposta:** usa o texto do Claude ou, nas consultas, monta a lista das 5 primeiras obras.
- **17 - Enviar Resposta:** responde no Telegram.
- **18a/18b - Salvar conversa:** grava a mensagem do usuário e a resposta do bot em `memoria_conversa`. É isso que dá memória ao Boris na próxima mensagem.

## Decisões de projeto

| Decisão | Motivo |
|---|---|
| Tudo vira texto antes do cérebro | Um único prompt de decisão, mais fácil de manter e testar. |
| IA devolve JSON com `acao` | Separa "o que dizer" de "o que fazer"; o n8n executa as ações de forma determinística. |
| Google Sheets como banco | Gratuito, visual e integra com o Google My Maps. |
| Prompts em XML com exemplos | Estrutura clara para o modelo e poucos exemplos cobrindo os casos principais. |
| Histórico limitado a 10 mensagens | Mantém o custo por mensagem previsível. |
