# Estrutura da planilha (Google Sheets)

Crie uma planilha (ex.: **Boris - Base de Dados**) com **duas abas**, com os nomes exatamente iguais aos abaixo e os cabeçalhos na primeira linha.

O ID da planilha é a parte da URL entre `/d/` e `/edit`:
`https://docs.google.com/spreadsheets/d/`**`ESTE_E_O_ID`**`/edit`

## Aba `obras`

| Coluna | Descrição |
|---|---|
| `id_obra` | Identificador gerado (`OBR-<timestamp>`) |
| `data_cadastro` | Data/hora do cadastro (ISO) |
| `chat_id` | ID do Telegram de quem cadastrou |
| `usuario` | Primeiro nome de quem cadastrou |
| `endereco` | Endereço da obra |
| `bairro` | Bairro |
| `cidade` | Cidade (padrão: Uberlandia) |
| `construtora` | Nome da construtora |
| `cnpj` | CNPJ da construtora |
| `razao_social` | Razão social (via BrasilAPI) |
| `tipo` | residencial, comercial... |
| `fase` | fundação, estrutura, acabamento... |
| `latitude` / `longitude` | Coordenadas |
| `responsavel_tecnico` | Engenheiro(a) / arquiteto(a) |
| `crea_cau` | Registro profissional |
| `cno` | Cadastro Nacional de Obras |
| `alvara` | Número do alvará |
| `area_m2` | Área construída |
| `pavimentos` | Número de pavimentos |
| `data_inicio` / `previsao_termino` | Datas da placa |
| `observacoes` | Observações |
| `link_maps` | Link do Google Maps |
| `status` | ativa |

Cabeçalho pronto para colar:

```
id_obra	data_cadastro	chat_id	usuario	endereco	bairro	cidade	construtora	cnpj	razao_social	tipo	fase	latitude	longitude	responsavel_tecnico	crea_cau	cno	alvara	area_m2	pavimentos	data_inicio	previsao_termino	observacoes	link_maps	status
```

## Aba `memoria_conversa`

| Coluna | Descrição |
|---|---|
| `chat_id` | ID do Telegram |
| `timestamp` | Data/hora |
| `role` | `user` ou `assistant` |
| `mensagem` | Texto da mensagem |
| `intencao` | Intenção classificada pelo Cérebro |

```
chat_id	timestamp	role	mensagem	intencao
```

## Mapa (opcional)

No [Google My Maps](https://www.google.com/mymaps): crie um mapa → **Importar** → escolha a aba `obras` → posicione pelos campos `latitude` e `longitude` → título pelo `endereco`.

> Na v1.0 o My Maps não se atualiza sozinho: é preciso reimportar para ver obras novas.
