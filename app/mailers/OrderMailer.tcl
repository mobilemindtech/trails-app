namespace eval ::mailers {

  # Templates: app/views/mailers/orderMailer/
  oo::class create OrderMailer {
    ::trails::mail::Mailer {
      inject {OrderService}
    }

    method confirmation {order_id} {
      set order [$orderService detail $order_id]
      if {$order eq ""} { return }
      my mail -to [dict get $order email] -subject "Pedido #$order_id recebido" \
        -view confirmation -model [dict create order $order items [dict get $order items] \
                                     shop [::trails::configs::config getdef shop name Loja]]
    }

    method shipped {order_id} {
      set order [$orderService detail $order_id]
      if {$order eq ""} { return }
      my mail -to [dict get $order email] -subject "Pedido #$order_id enviado" \
        -view shipped -model [dict create order $order shop [::trails::configs::config getdef shop name Loja]]
    }
  }

  oo::class create UserMailer {
    ::trails::mail::Mailer {}

    method welcome {email name} {
      my mail -to $email -subject "Bem-vindo(a)!" -view welcome \
        -model [dict create name $name shop [::trails::configs::config getdef shop name Loja] \
                  url [::trails::configs::config getdef shop url http://localhost:5151]]
    }
  }
}
