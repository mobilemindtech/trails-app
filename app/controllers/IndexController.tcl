namespace eval ::controllers {

  # The shop: / and /product/:id
  oo::class create IndexController {
    superclass ShopController
    Controller {
      inject {ProductService}
    }

    method index {req} {
      set products [$productService visible]
      try {
        my render -model [dict create products [lmap p $products { $productService view $p }]]
      } finally {
        foreach p $products { $p destroy }
      }
    }

    method product {req} {
      set p [$productService get [req params $req id]]
      if {$p eq ""} { return [my not_found] }
      try {
        if {![$p prop active]} { return [my not_found] }
        my render -model [dict create product [$productService view $p]]
      } finally {
        $p destroy
      }
    }
  }
}
