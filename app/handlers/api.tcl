# Routes of web.routes in application.yaml: procs that take the request

namespace eval ::api {

  # GET /api/products: the products of the shop, in JSON
  proc products {req} {
    set svc [::trails::di::get ProductService]
    set products [$svc visible]
    try {
      set list [lmap p $products {
        set v [$svc view $p]
        dict create id [dict get $v id] name [dict get $v name] price_cents [dict get $v price_cents] \
          stock [dict get $v stock] image [dict get $v image_url]
      }]
    } finally {
      foreach p $products { $p destroy }
    }
    render -json [::sjson::encode list $list -tpl {id int name str price_cents int stock int image str} -indent false]
  }

  # GET /api/products/:id
  proc product {req} {
    set svc [::trails::di::get ProductService]
    set p [$svc get [req params $req id]]
    if {$p eq "" || ![$p prop active]} {
      if {$p ne ""} { $p destroy }
      return [render -status 404 -json {{"error":"not found"}}]
    }
    try {
      render -json [$p to_json_string]
    } finally {
      $p destroy
    }
  }
}
