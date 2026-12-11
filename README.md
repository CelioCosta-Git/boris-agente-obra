# 🏗️ Boris — Agente de IA para Mapeamento de Obras

> Assistente conversacional no **Telegram** que cadastra e consulta obras de construção civil em **Uberlândia-MG**. Entende **texto, áudio, foto da placa da obra e localização GPS**, guarda tudo numa planilha do Google e mantém memória da conversa.

![Versão](https://img.shields.io/badge/vers%C3%A3o-1.0.0-blue)
![n8n](https://img.shields.io/badge/n8n-2.x-EA4B71?logo=n8n&logoColor=white)
![Claude](https://img.shields.io/badge/IA-Claude%20Sonnet-D97757)
![Docker](https://img.shields.io/badge/Docker-2496ED?logo=docker&logoColor=white)
![Licença](https://img.shields.io/badge/licen%C3%A7a-MIT-green)

---

## 💡 O problema

Quem trabalha com prospecção na construção civil (fornecedores, corretores, prestadores de serviço) precisa saber **onde estão as obras, de qual construtora e em qual fase**. Normalmente isso é anotado em papel ou em planilhas preenchidas à mão, depois de rodar a cidade.

## ✅ A solução

O Boris é um "colega de trabalho digital": a pessoa está na rua, vê uma obra e simplesmente **manda uma mensagem, um áudio ou uma foto da placa** no Telegram. O Boris entende, pergunta o que estiver faltando e cadastra a obra numa planilha — com coordenadas para aparecer no mapa.

### Exemplo de conversa

```
Usuário: Tem uma obra da MRV na Av Rondon Pacheco
Boris:   Boa! Anotei MRV na Rondon Pacheco. Pode me dizer o número,
         tipo (residencial/comercial) e fase (fundação/estrutura/acabamento)?
Usuário: [áudio] "é residencial, tá na estrutura, número 1500"
Boris:   Show! Obra cadastrada com sucesso, uai!
```

---

## ✨ Funcionalidades

| Entrada | O que o Boris faz |
|---|---|
| 💬 **Texto** | Entende linguagem natural, extrai construtora, endereço, tipo e fase |
| 🎙️ **Áudio** | Transcreve com Whisper (OpenAI) e trata como texto |
| 📷 **Foto da placa** | Lê a placa com Claude Vision e extrai CNPJ, CNO, responsável técnico, alvará etc. |
| 📍 **Localização** | Usa as coordenadas GPS do Telegram no cadastro |

- **Cadastro em várias mensagens:** memória da conversa guardada na planilha; o Boris junta as informações até ter o essencial.
- **Enriquecimento por CNPJ:** busca a razão social na [BrasilAPI](https://brasilapi.com.br/).
- **Consulta:** "quantas obras eu cadastrei?" lista as obras do usuário.
- **Escalonamento humano:** em emergências (ex.: acidente na obra) orienta a ligar para SAMU/Bombeiros e avisa o administrador no Telegram.
- **Personalidade:** tom mineiro moderado, conciso e bem-humorado.

---

## 🧱 Arquitetura

```mermaid
flowchart LR
    U([Usuário no Telegram]) -->|mensagem| T[Telegram Trigger]
    T --> S{Tipo da mensagem}
    S -->|foto| V[Claude Vision<br/>lê a placa]
    S -->|áudio| W[Whisper<br/>transcreve]
    S -->|localização| L[Captura GPS]
    S -->|texto| X[Texto]
    V & W & L & X --> N[Normaliza mensagem]
    N --> H[(Histórico<br/>Google Sheets)]
    H --> B[Claude — Cérebro<br/>intenção + ação em JSON]
    B --> R{Roteador de ação}
    R -->|salvar| C[BrasilAPI CNPJ] --> P[(Planilha de obras)]
    R -->|consultar| Q[(Planilha de obras)]
    R -->|escalar| A[Avisa administrador]
    R -->|responder| M
    P & Q & A --> M[Monta resposta]
    M --> E[Envia no Telegram] --> G[(Salva conversa)]
```

Detalhes nó a nó em **[docs/arquitetura.md](docs/arquitetura.md)**.

### Stack

| Camada | Tecnologia |
|---|---|
| Orquestração | [n8n](https://n8n.io) (self-hosted em Docker) |
| Interface | Telegram Bot API |
| Raciocínio e visão | Claude Sonnet (Anthropic) |
| Transcrição de áudio | Whisper (OpenAI) |
| Banco de dados | Google Sheets |
| Dados de CNPJ | BrasilAPI |
| Exposição do webhook | ngrok (domínio fixo) |

---

## 📁 Estrutura do repositório

```
boris-agente-obras/
├── workflows/
│   └── boris-agente-obras.json   # workflow do n8n (importável)
├── prompts/
│   ├── cerebro.md                # prompt principal (classificação + ação)
│   └── visao-placa.md            # prompt de leitura da placa de obra
├── docs/
│   ├── arquitetura.md            # como o fluxo funciona, nó a nó
│   ├── instalacao.md             # passo a passo para rodar
│   ├── planilha.md               # estrutura das abas do Google Sheets
│   └── seguranca.md              # como lidar com credenciais
├── scripts/
│   └── iniciar-boris.bat         # sobe n8n + túnel ngrok (Windows)
├── docker-compose.yml
├── .env.example                  # modelo das variáveis de ambiente
├── CHANGELOG.md                  # histórico de versões
└── LICENSE
```

---

## 🚀 Como rodar

Resumo (o passo a passo completo está em **[docs/instalacao.md](docs/instalacao.md)**):

1. Copie `.env.example` para `.env` e preencha o domínio do ngrok e uma chave de criptografia.
2. Crie a planilha com as abas descritas em [docs/planilha.md](docs/planilha.md).
3. Rode `scripts\iniciar-boris.bat` (ou `docker compose up -d` + `ngrok http --url=SEU_DOMINIO 5678`).
4. No n8n (`http://localhost:5678`), importe `workflows/boris-agente-obras.json`.
5. Crie as credenciais (Telegram, Anthropic, OpenAI, Google Sheets) e selecione-as nos nós.
6. Troque `COLE_AQUI_O_ID_DA_SUA_PLANILHA` e `SEU_CHAT_ID_PESSOAL` pelos seus valores.
7. Ative o workflow e mande um "Oi" para o bot.

> 🔐 Nenhuma chave ou dado pessoal está neste repositório. Veja [docs/seguranca.md](docs/seguranca.md).

---

## 💰 Custo estimado

Com ~100 conversas por dia: **R$ 20 a R$ 55/mês**, quase tudo de IA (Claude ~R$ 15–40; Whisper ~R$ 5–15, só se usar áudio). n8n, Telegram, Google Sheets, BrasilAPI e o plano gratuito do ngrok não têm custo.

---

## 🧭 Limitações conhecidas (v1.0)

- Roda no computador local: precisa do PC ligado e do túnel ngrok aberto.
- O mapa depende do Google My Maps importando a planilha, que não atualiza sozinho.
- Obras cadastradas só com endereço (sem GPS) ficam sem coordenadas.
- Tipos de mensagem não previstos (vídeo, figurinha, documento) ficam sem resposta.
- Sem tratamento de erro: se uma API falhar, o usuário não recebe aviso.

Essas limitações são o ponto de partida das próximas versões — acompanhe no **[CHANGELOG](CHANGELOG.md)**.

## 🗺️ Próximos passos

- [ ] Tratamento de erros e respostas para mensagens não suportadas
- [ ] Coordenadas automáticas a partir do endereço
- [ ] Mapa de obras ao vivo
- [ ] Comandos `/listar` e `/relatorio`
- [ ] Hospedagem 24/7 em VPS

---

## 👤 Autor

**Célio Costa** — Uberlândia/MG
Projeto desenvolvido durante o curso de Análise e Desenvolvimento de Sistemas.

Licenciado sob a [Licença MIT](LICENSE).
