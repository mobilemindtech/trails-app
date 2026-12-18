namespace import ::trails::services::Service

namespace eval ::services {

  oo::class create OrderService {
    Service {
      domain ::domain::Order
      inject {CartService}
    }

    # Turn the cart into an order: checks the data and the stock, lowers
    # the stock, empties the cart and sends the confirmation (by a job).
    # Returns the id of the order
    method place {token user_id info} {
      set errors {}
      foreach {f label} {name nome email e-mail address endereço city cidade zip CEP} {
        if {[string trim [dict getdef $info $f ""]] eq ""} {
          dict set errors $f "informe $label"
        }
      }
      if {![dict exists $errors email] && [::trails::mail::addr_spec [dict get $info email]] ne [dict get $info email]} {
        dict set errors email "e-mail inválido"
      }
      set items [$cartService items $token]
      if {![llength $items]} {
        dict set errors cart "o carrinho está vazio"
      }
      if {[dict size $errors]} {
        ::trails::services::invalid $errors
      }
      ::domain::Order with_transaction {
        set order [::domain::Order new user_id $user_id status pending \
          total_cents [$cartService total $items] created_at [clock seconds] \
          {*}[::trails::domain::pick ::domain::Order [dict filter $info key name email address city zip]]]
        try {
          $order save
          set id [$order prop id]
        } finally {
          $order destroy
        }
        foreach it $items {
          set pid [dict get $it product_id]
          set q [dict get $it quantity]
          # the stock, again, inside the transaction
          if {[$::tcldb::ds exec {update product set stock_ = stock_ - :q where id_ = :p and stock_ >= :q and active_ = 1} \
                 [dict create q $q p $pid]] != 1} {
            # throw, not invalid (a return): the transaction must see an error
            set e [dict create cart "sem estoque de [dict get $it name]"]
            throw [list TRAILS VALIDATION $e] "invalid: [dict get $e cart]"
          }
          set oi [::domain::OrderItem new order_id $id product_id $pid name [dict get $it name] \
                    price_cents [dict get $it price_cents] quantity $q]
          try {
            $oi save
          } finally {
            $oi destroy
          }
        }
        $cartService clear $token
      }
      ::trails::mail::later OrderMailer confirmation $id
      return $id
    }

    # An order as the templates use it, with its items: "" when there is
    # none (or it is not of the user, when user_id is given)
    method detail {id {user_id ""}} {
      set o [my get $id]
      if {$o eq ""} { return "" }
      try {
        if {$user_id ne "" && [$o prop user_id] != $user_id} { return "" }
        set d [my view $o]
      } finally {
        $o destroy
      }
      set items {}
      foreach it [::domain::OrderItem find_all {order_id = :o} [dict create o $id] -orderby id] {
        set sub [expr {[$it prop price_cents] * [$it prop quantity]}]
        lappend items [dict merge [::trails::domain::to_dict $it] [dict create \
          price [::shop::money [$it prop price_cents]] subtotal [::shop::money $sub]]]
        $it destroy
      }
      dict set d items $items
      return $d
    }

    method view {o} {
      dict merge [::trails::domain::to_dict $o] [dict create \
        total [::shop::money [$o prop total_cents]] \
        date [::shop::date [$o prop created_at]] \
        status_name [::shop::status_name [$o prop status]]]
    }

    # Orders as the templates use them: of a user, or all of them
    method views {{user_id ""}} {
      if {$user_id eq ""} {
        set orders [my list -orderby {id desc}]
      } else {
        set orders [my list {user_id = :u} [dict create u $user_id] -orderby {id desc}]
      }
      set result [lmap o $orders { my view $o }]
      foreach o $orders { $o destroy }
      return $result
    }

    method set_status {id status} {
      if {$status ni {pending paid shipped delivered canceled}} {
        ::trails::services::invalid {status "status inválido"}
      }
      set o [my get $id]
      if {$o eq ""} { return 0 }
      try {
        $o prop status $status
        $o save
      } finally {
        $o destroy
      }
      return 1
    }
  }
}
