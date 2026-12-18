namespace eval ::controllers {

  # /checkout: the data of delivery, and the order. Only users logged in
  oo::class create CheckoutController {
    superclass ShopController
    Controller {
      roles *
      allowed-methods {place post}
      inject {OrderService}
    }

    method index {req} {
      set items [$cartService items [my Cart $req]]
      if {![llength $items]} {
        return [my redirect /cart 303]
      }
      set user [::trails::auth::current_user $req]
      set info [dict create name [$user prop name] email [$user prop username] address "" city "" zip ""]
      $user destroy
      my Form $req $items $info {}
    }

    method place {req} {
      set info [my input $req]
      try {
        set id [$orderService place [my Cart $req] [req get $req user_id] $info]
      } trap {TRAILS VALIDATION} {err opts} {
        set errors [lindex [dict get $opts -errorcode] 2]
        set items [$cartService items [my Cart $req]]
        if {![llength $items]} { return [my redirect /cart 303] }
        return [my Form $req $items $info $errors 422]
      }
      my flash placed 1
      my redirect /account/order/$id 303
    }

    method Form {req items info errors {status 200}} {
      my render -status $status -view index -model [dict create items $items info $info \
        total [::shop::money [$cartService total $items]] messages [dict values $errors]]
    }
  }
}
