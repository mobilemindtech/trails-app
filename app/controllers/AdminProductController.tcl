namespace eval ::controllers {

  # /admin/products: the scaffold of Product (list, create, edit, delete),
  # with the price in reais and the upload of the image
  oo::class create AdminProductController {
    superclass AdminBase
    Controller {
      scaffold true
      route-path /admin/products
      domain ::domain::Product
      service ::services::ProductService
      inject {ProductService}
    }

    method index {req} {
      set page [my paginate $req $productService -orderby name -per 25 -objects 1]
      set products [dict get $page items]
      try {
        my render -model [dict create products [lmap p $products { $productService view $p }] page $page]
      } finally {
        foreach p $products { $p destroy }
      }
    }

    method delete {req} {
      set resp [my Scaffold_delete $req]
      $productService changed
      return $resp
    }

    method show {req} {
      my redirect [my base]/[req params $req id]/edit 303
    }

    method create {req} {
      my Form create {name "" description "" price_input "" stock 0 active 1 image_url ""} {}
    }

    method edit {req} {
      set p [$productService get [req params $req id]]
      if {$p eq ""} { return [my not_found] }
      try {
        my Form edit [$productService view $p] {}
      } finally {
        $p destroy
      }
    }

    # POST /admin/products (a multipart form)
    method save {req} {
      set values [my Values $req]
      try {
        if {[set upload [my Upload $req]] ne ""} {
          $productService check_image $upload
        }
        set p [$productService create [dict merge $values [dict create created_at [clock seconds]]]]
      } trap {TRAILS VALIDATION} {err opts} {
        return [my Form create [my Echo $values] [lindex [dict get $opts -errorcode] 2] 422]
      }
      my WithImage $req $p
    }

    # PUT /admin/products/:id (POST with _method=PUT)
    method update {req} {
      set id [req params $req id]
      set values [my Values $req]
      try {
        set p [$productService update $id $values]
      } trap {TRAILS VALIDATION} {err opts} {
        return [my Form edit [dict merge [my Echo $values] [dict create id $id image_url ""]] \
                  [lindex [dict get $opts -errorcode] 2] 422]
      }
      if {$p eq ""} { return [my not_found] }
      my WithImage $req $p
    }

    method WithImage {req p} {
      $productService changed
      try {
        set upload [my Upload $req]
        if {$upload ne ""} {
          try {
            $productService attach_image $p $upload
          } trap {TRAILS VALIDATION} {err opts} {
            return [my Form edit [$productService view $p] [lindex [dict get $opts -errorcode] 2] 422]
          }
        }
      } finally {
        $p destroy
      }
      my flash notice "Produto salvo"
      my redirect [my base] 303
    }

    # The file of the field image, or ""
    method Upload {req} {
      foreach f [req files $req] {
        if {[dict get $f name] eq "image" && [dict get $f filename] ne ""} { return $f }
      }
      return ""
    }

    # The fields of the form in their types (the box active unchecked is
    # 0), and the price in reais to cents (-1 when it is not a price: the
    # rule min 0 of the model tells it)
    method Values {req} {
      set values [my bind $req -permit {name description stock active}]
      set cents [::shop::to_cents [my param $req price]]
      dict set values price_cents [expr {$cents eq "" ? -1 : $cents}]
    }

    # The values back in the form
    method Echo {values} {
      set c [dict get $values price_cents]
      dict merge $values [dict create price_input [expr {$c < 0 ? "" : [format %d,%02d [expr {$c / 100}] [expr {$c % 100}]]}]]
    }

    method Form {view item errors {status 200}} {
      my render -status $status -view $view -model [dict create item $item messages [dict values $errors]]
    }
  }
}
