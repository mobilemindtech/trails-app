# Hooks of the application (see trails::on)

# every interpreter: the folder of the images
trails::on boot {
  file mkdir [::shop::uploads_dir]/products
}

# once, before serving: the first admin (ADMIN_EMAIL and ADMIN_PASSWORD)
# and, in dev, some products
trails::on start {
  ::shop::seed
}

trails::on stop {
  ${::trails::app::log}::info "shop: bye"
}

namespace eval ::shop {
  proc seed {} {
    if {[info exists ::env(ADMIN_EMAIL)] && [info exists ::env(ADMIN_PASSWORD)]
        && ![::domain::User exists {lower(username) = lower(:u)} [dict create u $::env(ADMIN_EMAIL)]]} {
      [::trails::auth::create_user $::env(ADMIN_EMAIL) $::env(ADMIN_PASSWORD) admin {name Admin created_at 0}] destroy
      ${::trails::app::log}::info "shop: admin $::env(ADMIN_EMAIL) created"
    }
    if {[::trails::configs::config is_dev] && [::domain::Product count] == 0} {
      foreach {name price stock desc} {
        "Caneca Tcl" 4990 25 "Caneca de cerâmica, 300 ml, com a pena do Tcl."
        "Camiseta Trails" 7990 40 "Algodão, preta, estampa na frente."
        "Adesivos (kit)" 1500 100 "Seis adesivos de vinil."
        "Livro: Tcl para a web" 12900 10 "Servidores, templates e bancos de dados com Tcl 9."
      } {
        set p [::domain::Product new name $name price_cents $price stock $stock description $desc active 1 created_at [clock seconds]]
        $p save
        $p destroy
      }
      ${::trails::app::log}::info "shop: demo products created"
    }
  }
}
