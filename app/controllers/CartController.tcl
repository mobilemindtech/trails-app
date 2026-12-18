namespace eval ::controllers {

  # /cart, and POST /cart/add/:id, /cart/quantity/:id, /cart/remove/:id
  oo::class create CartController {
    superclass ShopController
    Controller {
      allowed-methods {add post quantity post remove post}
    }

    method index {req} {
      set items [$cartService items [my Cart $req]]
      my render -model [dict create items $items \
                          total [::shop::money [$cartService total $items]] \
                          error [req query $req error]]
    }

    method add {req} {
      try {
        $cartService add [my Cart $req] [req params $req id] [my Quantity $req 1]
      } trap {TRAILS VALIDATION} {err opts} {
        return [my redirect "/cart?error=[my Message $opts]" 303]
      }
      my redirect /cart 303
    }

    method quantity {req} {
      $cartService set_quantity [my Cart $req] [req params $req id] [my Quantity $req 0]
      my redirect /cart 303
    }

    method remove {req} {
      $cartService remove [my Cart $req] [req params $req id]
      my redirect /cart 303
    }

    method Quantity {req default} {
      set q [req form $req quantity $default]
      expr {[string is integer -strict $q] && $q >= 0 && $q <= 999 ? $q : $default}
    }

    method Message {opts} {
      ::shop::urlenc [join [dict values [lindex [dict get $opts -errorcode] 2]] {; }]
    }
  }
}
