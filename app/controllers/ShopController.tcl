namespace import ::trails::controllers::Controller

namespace eval ::controllers {

  # The base of the controllers of the shop (abstract: no routes of its own).
  # The cart is anonymous: a token in the cookie cart. Every template gets
  # the user, whether it is an admin and the number of items in the cart
  oo::class create ShopController {
    Controller {
      abstract true
      inject {CartService}
    }

    method enter {req} {
      set token [req cookies $req cart ""]
      if {![regexp {^[A-Za-z0-9_-]{16,64}$} $token]} {
        set token [::trails::auth::crypto::random_token 18]
        set req [req set $req new_cart 1]
      }
      req set $req cart $token
    }

    method leave {req resp} {
      if {[req get $req new_cart] ne ""} {
        set resp [resp cookie $resp cart [req get $req cart] -maxage [expr {30 * 86400}] -httponly 1 -samesite Lax -path /]
      }
      return $resp
    }

    method view_context {req} {
      dict create \
        user [req get $req user] \
        is_admin [expr {"admin" in [req get $req roles]}] \
        cart_count [$cartService count [req get $req cart]] \
        shop [::trails::configs::config getdef shop name Loja]
    }

    method Cart {req} {
      req get $req cart
    }
  }

  # The admin: role admin and the second factor (TOTP) on
  oo::class create AdminBase {
    superclass ShopController
    Controller {
      abstract true
      roles admin
    }

    method enter {req} {
      set req [next $req]
      set user [::trails::auth::current_user $req]
      if {$user eq ""} { return $req }
      set totp [$user prop totp_secret]
      $user destroy
      if {$totp eq ""} {
        return [redirect /account/security?required=1 303]
      }
      return $req
    }
  }
}
