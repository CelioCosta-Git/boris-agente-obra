# Changelog

Todas as mudanças relevantes do Boris ficam registradas aqui.
O formato segue o [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/) e as versões seguem o [Versionamento Semântico](https://semver.org/lang/pt-BR/).

## [1.0.0] - 2026-05-24

Primeira versão funcional do Boris.

### Adicionado
- Bot no Telegram com entrada por texto, áudio (Whisper), foto de placa (Claude Vision) e localização GPS.
- "Cérebro" com Claude Sonnet: classifica a intenção (8 categorias) e decide a ação em JSON.
- Cadastro de obras em várias mensagens, com memória da conversa no Google Sheets.
- Enriquecimento da razão social pelo CNPJ via BrasilAPI.
- Consulta das obras cadastradas pelo próprio usuário.
- Escalonamento para humano em emergências, com aviso ao administrador no Telegram.
- Infraestrutura local com Docker (n8n) e túnel ngrok com domínio fixo.

[1.0.0]: ../../releases/tag/v1.0.0
