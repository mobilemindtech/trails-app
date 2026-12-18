namespace eval ::jobs {

  # Every hour: carts not changed for 30 days
  oo::class create CleanCarts {
    ::trails::jobs::Job {
      every 3600
      inject {CartService}
    }

    method perform {} {
      set n [$cartService cleanup 30]
      if {$n} {
        ${::trails::jobs::log}::info "carts: $n old item(s) removed"
      }
    }
  }
}
