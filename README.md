# trails-app: uma loja pequena em Trails

App de exemplo do [Trails](https://github.com/mobilemindtech/trails): uma loja
virtual simples que usa boa parte do framework.

| Parte                    | Onde                                                   | Recursos do Trails                                         |
|--------------------------|--------------------------------------------------------|------------------------------------------------------------|
| Vitrine e página do produto | `IndexController`, `views/index`                    | views, layouts, `view_context`                             |
| Carrinho (cookie)        | `CartController`, `CartService`                        | `enter`/`leave`, DI (`inject`), serviços transacionais      |
| Criação de conta, login  | `AccountController`, `views/login.html`                | `auth::create_user`, `start_session`, roles por action     |
| Checkout                 | `CheckoutController`, `OrderService`                   | transação com baixa de estoque, mailer em segundo plano    |
| Admin com 2FA            | `AdminBase` em `ShopController.tcl`, `/account/security` | role `admin`, TOTP obrigatório, DSL HTML no dashboard     |
| Produtos com imagem      | `AdminProductController`, `ProductService`             | scaffold REST, upload multipart, `_method` em multipart    |
| Pedidos no admin         | `AdminOrderController`                                 | mudança de status, e-mail de envio                         |
| E-mails                  | `app/mailers/OrderMailer.tcl`, `views/mailers`         | mailer com views HTML e texto, envio por job               |
| Jobs                     | `app/jobs/CleanCarts.tcl`                              | job periódico (`every`) com serviço injetado               |
| API JSON                 | `app/handlers/api.tcl`, rotas `/api` no yaml           | rotas aninhadas, CORS, rate limit                          |
| Inicialização            | `app/bootstrap.tcl`                                    | hooks `boot`, `start` e `stop`                             |

## Rodar

Precisa de Tcl 9 com tjit, Thread, tcllib (logger, yaml, smtp, mime) e
tdbc::sqlite3 (tdbc::mysql em produção). Os pacotes de `./.tcl` têm
prioridade sobre os instalados.

	$ ADMIN_EMAIL=admin@loja.com ADMIN_PASSWORD=admin-12345 ./app.tcl dev

Em http://localhost:5151:

- a vitrine tem 4 produtos de demonstração, criados no primeiro start em dev;
- crie uma conta em **Entrar → Criar conta**, adicione produtos ao carrinho e
  finalize o pedido. O e-mail de confirmação aparece no log (em dev o
  transporte é `log`);
- entre com o admin. Na primeira vez, `/admin` manda para
  `/account/security`, onde se ativa o autenticador (Google Authenticator,
  Authy etc.). Daí em diante, o login pede o código;
- em **Admin → Produtos**, crie produtos com imagem (JPEG, PNG, WebP ou GIF, até
  2 MB, salvas em `./data/uploads/products`). Em **Pedidos**, marque um pedido
  como enviado: o cliente recebe outro e-mail.

Outros comandos:

	$ ./app.tcl routes             # as rotas, com roles
	$ ./app.tcl test               # testes (banco em memória, jobs inline)
	$ ./app.tcl jobs list          # fila de jobs; também failed, retry, clear
	$ ./app.tcl user add ana@x.com -roles admin
	$ ./app.tcl migrate prod

## Configuração

`app/conf/application.yaml`. Em produção:

| Variável                                   | Uso                               |
|--------------------------------------------|-----------------------------------|
| `DB_HOST`, `DB_NAME`, `DB_USER`, `DB_PASSWORD` | MySQL                         |
| `SMTP_HOST`, `SMTP_PORT`, `SMTP_USER`, `SMTP_PASSWORD` | envio de e-mails      |
| `ADMIN_EMAIL`, `ADMIN_PASSWORD`            | admin criado no start, se não existir |
| `WORKERS`                                  | threads HTTP (padrão 2)           |

Em dev o banco é `./data/dev.db` (SQLite, em modo WAL), e as migrações rodam no
start.
