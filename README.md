# WKACBrMobile

Material do curso **Mobile com ACBr** — emissão de NFC-e/SAT a partir de um app mobile (Delphi FMX) que consome uma API REST construída com DMVCFramework e componentes ACBr.

## Estrutura

| Pasta | Descrição |
|---|---|
| `server` | API REST (DMVCFramework + WebBroker/Indy) que emite NFC-e ou SAT conforme o `config.ini` |
| `comum` | Classes compartilhadas entre server e client (`TPedido`, `TPedidoItem`) |
| `client mobile/App Pedido` | App mobile (Delphi FMX) com cadastro local (SQLite) e envio de pedidos |
| `Demo Consumo API` | Exemplos de consumo da API |
| `Exemplo Crud` / `Exemplo Crud Novo` | Exemplos de CRUD |
| `Exemplo1_dmvc` / `Exemplo1_dmvc Zeos` | Exemplos de DMVCFramework (com e sem Zeos) |
| `Leitura de Codigo usando a camera` | Leitura de código de barras/QR com a câmera |
| `doc` | Documentação do curso |

## Endpoints da API (porta 8081)

| Método | Rota | Descrição |
|---|---|---|
| GET | `/api` | Página inicial da API |
| GET | `/api/produtos` | Lista produtos (`?like=texto` filtra por descrição) |
| GET | `/api/produtos/{id}` | Produto por id |
| GET | `/api/produtos/{atual}/{quantidade}` | Produtos paginados |
| GET | `/api/clientes` | Lista clientes |
| GET | `/api/clientes/{id}` | Cliente por id |
| GET | `/api/pedido` | Gera um pedido de exemplo |
| POST | `/api/pedido` | Envia um pedido e emite o documento fiscal |
| GET | `/api/pedido/{numero}/{serie}/{tipo}` | Retorna o documento como XML, PDF ou ESCPOS |

## Como executar o server

1. Abra `server/NFCeServer.dproj` no RAD Studio (Delphi);
2. Configure o `config.ini` ao lado do executável com IP, porta e path do banco Firebird e o `tipo` (`0` = NFC-e, `1` = SAT, `2` = MFe);
3. Compile e execute `NFCeServer.exe` — a API sobe na porta **8081**.

> Os dados de emissão (CNPJ, CSC, certificado, schemas) são exemplos didáticos do curso e devem ser ajustados para uso em produção.
