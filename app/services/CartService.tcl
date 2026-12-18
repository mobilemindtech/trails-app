namespace import ::trails::services::Service

namespace eval ::services {

  # The carts: rows of cart_item by the token of a cookie
  oo::class create CartService {
    Service {
      domain ::domain::CartItem
      inject {ProductService}
    }

    # The items: dicts product_id name image_url price_cents quantity
    # subtotal_cents price subtotal stock
    method items {token} {
      set result {}
      foreach it [my list {cart_token = :t} [dict create t $token] -fetch product -orderby id] {
        set p [$it related product]
        if {$p ne ""} {
          set q [$it prop quantity]
          set sub [expr {$q * [$p prop price_cents]}]
          lappend result [dict merge [$productService view $p] [dict create \
            product_id [$p prop id] quantity $q subtotal_cents $sub subtotal [::shop::money $sub]]]
        }
        $it destroy
      }
      return $result
    }

    method total {items} {
      set t 0
      foreach it $items { incr t [dict get $it subtotal_cents] }
      return $t
    }

    method count {token} {
      if {$token eq ""} { return 0 }
      set n [lindex [$::tcldb::ds select_one {select sum(quantity_) from cart_item where cart_token_ = :t} [dict create t $token]] 0]
      expr {$n eq "" ? 0 : $n}
    }

    # Add quantity of a product (up to its stock)
    method add {token product_id {quantity 1}} {
      set p [$productService get $product_id]
      if {$p eq ""} {
        ::trails::services::invalid {product "produto não encontrado"}
      }
      try {
        if {![$p prop active] || [$p prop stock] < 1} {
          ::trails::services::invalid {product "produto indisponível"}
        }
        set it [my find {cart_token = :t and product_id = :p} [dict create t $token p $product_id]]
        if {$it eq ""} {
          set it [::domain::CartItem new cart_token $token product_id $product_id quantity 0]
        }
        try {
          set q [expr {min([$it prop quantity] + $quantity, [$p prop stock])}]
          $it props quantity $q updated_at [clock seconds]
          $it save
        } finally {
          $it destroy
        }
      } finally {
        $p destroy
      }
    }

    method set_quantity {token product_id quantity} {
      if {![string is integer -strict $quantity] || $quantity <= 0} {
        return [my remove $token $product_id]
      }
      set it [my find {cart_token = :t and product_id = :p} [dict create t $token p $product_id]]
      if {$it eq ""} { return }
      set p [$productService get $product_id]
      try {
        set max [expr {$p eq "" ? 0 : [$p prop stock]}]
        $it props quantity [expr {min($quantity, $max)}] updated_at [clock seconds]
        $it save
      } finally {
        $it destroy
        if {$p ne ""} { $p destroy }
      }
    }

    method remove {token product_id} {
      $::tcldb::ds exec {delete from cart_item where cart_token_ = :t and product_id_ = :p} [dict create t $token p $product_id]
    }

    method clear {token} {
      $::tcldb::ds exec {delete from cart_item where cart_token_ = :t} [dict create t $token]
    }

    # Remove the carts not changed for days: returns the rows removed
    method cleanup {days} {
      $::tcldb::ds exec {delete from cart_item where updated_at_ < :t} [dict create t [expr {[clock seconds] - $days * 86400}]]
    }
  }
}
