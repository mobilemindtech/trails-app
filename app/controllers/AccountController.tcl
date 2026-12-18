namespace eval ::controllers {

  # /account: sign up (public), the orders and the security of the user
  oo::class create AccountController {
    superclass ShopController
    Controller {
      roles {* * signup {}}
      allowed-methods {signup get,post enable_2fa post disable_2fa post}
      inject {OrderService}
    }

    # GET /account: the orders
    method index {req} {
      my render -model [dict create orders [$orderService views [req get $req user_id]]]
    }

    # GET /account/order/:id
    method order {req} {
      set order [$orderService detail [req params $req id] [req get $req user_id]]
      if {$order eq ""} { return [my not_found] }
      my render -model [dict create order $order items [dict get $order items] \
                          placed [expr {[req query $req placed] ne ""}]]
    }

    # GET and POST /account/signup
    method signup {req} {
      if {[req method $req] eq "GET"} {
        return [my render -model [dict create info {name "" email ""} messages {}]]
      }
      set in [my input $req]
      set info [dict create name [string trim [dict getdef $in name ""]] email [string trim [dict getdef $in email ""]]]
      set errors {}
      if {[dict get $info name] eq ""} { lappend errors "informe o nome" }
      if {![regexp {^[^@\s]+@[^@\s]+\.[^@\s]+$} [dict get $info email]]} { lappend errors "e-mail inválido" }
      if {[dict getdef $in password ""] ne [dict getdef $in password2 ""]} { lappend errors "as senhas não conferem" }
      if {![llength $errors]} {
        try {
          set user [::trails::auth::create_user [dict get $info email] [dict getdef $in password ""] customer \
                      [dict create name [dict get $info name] created_at [clock seconds]]]
        } trap {TRAILS AUTH EXISTS} {} {
          lappend errors "já existe uma conta com esse e-mail"
        } trap {TRAILS AUTH PASSWORD} {} {
          lappend errors "a senha deve ter 8 caracteres ou mais"
        }
      }
      if {[llength $errors]} {
        return [my render -status 422 -model [dict create info $info messages $errors]]
      }
      try {
        set resp [::trails::auth::start_session [my redirect / 303] $user]
      } finally {
        $user destroy
      }
      ::trails::mail::later UserMailer welcome [dict get $info email] [dict get $info name]
      return $resp
    }

    # GET /account/security: the second factor (Google Authenticator...)
    method security {req} {
      set user [::trails::auth::current_user $req]
      set on [expr {[$user prop totp_secret] ne ""}]
      set email [$user prop username]
      $user destroy
      my SecurityPage $req $on $email
    }

    method SecurityPage {req on email {error ""} {status 200}} {
      set secret ""
      set uri ""
      if {!$on} {
        set secret [req form $req secret [::trails::auth::totp::secret]]
        set uri [::trails::auth::totp::uri $secret $email [::trails::configs::config getdef auth issuer Loja]]
      }
      my render -status $status -view security -model [dict create totp_on $on secret $secret uri $uri \
        error $error required [expr {[req query $req required] ne ""}]]
    }

    # POST /account/enable_2fa: the secret and a code of the app
    method enable_2fa {req} {
      set secret [req form $req secret]
      set user [::trails::auth::current_user $req]
      try {
        if {![regexp {^[A-Z2-7]{16,64}$} $secret] || ![::trails::auth::totp::verify $secret [req form $req code]]} {
          return [my SecurityPage $req 0 [$user prop username] "código inválido: confira o relógio do celular" 422]
        }
        $user prop totp_secret $secret
        $user save
      } finally {
        $user destroy
      }
      my redirect /account/security 303
    }

    # POST /account/disable_2fa: needs a code of the app
    method disable_2fa {req} {
      set user [::trails::auth::current_user $req]
      try {
        if {![::trails::auth::totp::verify [$user prop totp_secret] [req form $req code]]} {
          return [my SecurityPage $req 1 [$user prop username] "código inválido" 422]
        }
        $user prop totp_secret ""
        $user save
      } finally {
        $user destroy
      }
      my redirect /account/security 303
    }
  }
}
