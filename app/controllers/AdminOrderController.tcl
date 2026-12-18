namespace eval ::controllers {

  # /admin/orders: the orders, and their status
  oo::class create AdminOrderController {
    superclass AdminBase
    Controller {
      route-path /admin/orders
      allowed-methods {status post}
      inject {OrderService}
    }

    method index {req} {
      my render -model [dict create orders [$orderService views]]
    }

    # GET /admin/orders/detail/:id
    method detail {req} {
      set order [$orderService detail [req params $req id]]
      if {$order eq ""} { return [my not_found] }
      set statuses [lmap s {pending paid shipped delivered canceled} {
        dict create value $s name [::shop::status_name $s] selected [expr {$s eq [dict get $order status]}]
      }]
      my render -model [dict create order $order items [dict get $order items] statuses $statuses]
    }

    # POST /admin/orders/status/:id: shipped sends an e-mail
    method status {req} {
      set id [req params $req id]
      set status [req form $req status]
      try {
        if {![$orderService set_status $id $status]} { return [my not_found] }
      } trap {TRAILS VALIDATION} {} {
        return [render -status 422 -text "status inválido"]
      }
      if {$status eq "shipped"} {
        ::trails::mail::later OrderMailer shipped $id
      }
      my redirect [my base]/detail/$id 303
    }
  }
}
