namespace eval ::controllers {

  # /admin: the dashboard, in HTML written in Tcl (::trails::html) inside
  # the layout of the templates
  oo::class create AdminController {
    superclass AdminBase
    Controller {
      inject {OrderService ProductService}
    }

    method index {req} {
      set orders [lrange [$orderService views] 0 9]
      set counts [dict create \
        Produtos [$productService count] \
        "Sem estoque" [$productService count {stock = 0}] \
        Pedidos [$orderService count] \
        Pendentes [$orderService count {status = :s} {s pending}]]
      set content [capture {
        div -class "row g-3 mb-4" {
          dict for {label n} $counts {
            div -class "col-6 col-md-3" {
              div -class "card text-center" {
                div -class card-body {
                  div -class "fs-2 fw-bold" - $n
                  div -class text-muted - $label
                }
              }
            }
          }
        }
        h2 -class h5 - "Últimos pedidos"
        table -class "table table-sm" {
          thead { tr { foreach h {# Data Cliente Total Status} { th - $h } } }
          tbody {
            foreach o $orders {
              tr {
                td { a -href /admin/orders/detail/[dict get $o id] - "#[dict get $o id]" }
                td - [dict get $o date]
                td - [dict get $o name]
                td - [dict get $o total]
                td { span -class "badge text-bg-secondary" - [dict get $o status_name] }
              }
            }
            if {![llength $orders]} {
              tr { td -colspan 5 -class text-muted - "Nenhum pedido ainda" }
            }
          }
        }
      }]
      my render -view dashboard -model [dict create content $content]
    }
  }
}
