# trails-app: a small shop in Trails

Example app of [Trails](https://github.com/mobilemindtech/trails): a simple
online shop that uses a good part of the framework. The
[Trails book](https://mobilemindtech.github.io/trails/) describes it in the
chapter [Example](https://mobilemindtech.github.io/trails/example.html).

| Part                     | Where                                                  | Trails features                                            |
|--------------------------|--------------------------------------------------------|------------------------------------------------------------|
| Storefront and product page | `IndexController`, `views/index`                    | views, layouts, `view_context`                             |
| Cart (cookie)            | `CartController`, `CartService`                        | `enter`/`leave`, DI (`inject`), transactional services     |
| Sign-up, login           | `AccountController`, `views/login.html`                | `auth::create_user`, `start_session`, roles per action     |
| Checkout                 | `CheckoutController`, `OrderService`                   | transaction with stock decrement, mailer in the background |
| Admin with 2FA           | `AdminBase` in `ShopController.tcl`, `/account/security` | role `admin`, mandatory TOTP, HTML DSL in the dashboard  |
| Products with images     | `AdminProductController`, `ProductService`             | REST scaffold, multipart upload, `_method` in multipart    |
| Orders in the admin      | `AdminOrderController`                                 | status change, shipping email                              |
| Emails                   | `app/mailers/OrderMailer.tcl`, `views/mailers`         | mailer with HTML and text views, sent by a job             |
| Jobs                     | `app/jobs/CleanCarts.tcl`                              | periodic job (`every`) with an injected service            |
| JSON API                 | `app/handlers/api.tcl`, `/api` routes in the yaml      | nested routes, CORS, rate limit                            |
| Messages                 | `app/i18n/pt-BR.yaml`                                  | i18n: the messages of the shop in one file                 |
| Plugins                  | `plugins:` in `application.yaml`                       | console (`/console`), observability (`/metrics`, `/health`) |
| Startup                  | `app/bootstrap.tcl`                                    | `boot`, `start` and `stop` hooks                           |

## Running

It needs Tcl 9 with tjit, Thread, tcllib (logger, yaml, smtp, mime) and
tdbc::sqlite3 (tdbc::mysql in production). The packages in `./.tcl` take
priority over the installed ones.

	$ ADMIN_EMAIL=admin@loja.com ADMIN_PASSWORD=admin-12345 ./app.tcl dev

At http://localhost:5151:

- the storefront has 4 demo products, created on the first start in dev;
- create an account in **Entrar → Criar conta**, add products to the cart and
  place the order. The confirmation email shows up in the log (in dev the
  transport is `log`);
- log in as the admin. The first time, `/admin` redirects to
  `/account/security`, where the authenticator app is enabled (Google
  Authenticator, Authy etc.). From then on, the login asks for the code;
- in **Admin → Produtos**, create products with images (JPEG, PNG, WebP or GIF,
  up to 2 MB, saved in `./data/uploads/products`). In **Pedidos**, mark an
  order as shipped: the customer gets another email.

Other commands:

	$ ./app.tcl routes             # the routes, with roles
	$ ./app.tcl test               # tests (in-memory database, inline jobs)
	$ ./app.tcl jobs list          # job queue; also failed, retry, clear
	$ ./app.tcl user add ana@x.com -roles admin
	$ ./app.tcl console            # Tcl with the application loaded (plugin console)
	$ ./app.tcl migrate prod

## Your own app

With Trails installed (`make install` in its repository also installs the
`trails` command), a new application with the whole structure and a start
page:

	$ trails create myapp
	$ cd myapp
	$ ./app.tcl dev                # http://localhost:3000

See [Getting started](https://mobilemindtech.github.io/trails/getting-started.html).

## Configuration

`app/conf/application.yaml`. In production:

| Variable                                   | Use                               |
|--------------------------------------------|-----------------------------------|
| `DB_HOST`, `DB_NAME`, `DB_USER`, `DB_PASSWORD` | MySQL                         |
| `SMTP_HOST`, `SMTP_PORT`, `SMTP_USER`, `SMTP_PASSWORD` | sending emails        |
| `ADMIN_EMAIL`, `ADMIN_PASSWORD`            | admin created at start, if it does not exist |
| `WORKERS`                                  | HTTP threads (default 2)          |
| `METRICS_TOKEN`                            | token for `/metrics` (Prometheus) |
| `CONSOLE`                                  | where the console is on: `dev` (default), `true` or `false`. In production it always asks for a code of the authenticator |

In dev the database is `./data/dev.db` (SQLite, in WAL mode), and the
migrations run at start.
