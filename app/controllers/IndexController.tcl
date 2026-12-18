package require TclOO

namespace import ::trails::controllers::Controller

namespace eval ::controllers {

  # Answers at /: the actions are /<action> and /<action>/:id
  oo::class create IndexController {
    # /admin needs the role admin, /me any user; the rest is public
    Controller {
      allowed-methods {data post}
      roles {admin admin me *}
    }

    constructor {} {
      next
      # the state of a controller belongs to its worker (each worker
      # thread has its own instance)
      my prop counter 0
    }

    # views/index.html
    method index {req} {
      my render -model [dict create x 1 y 2 people [::domain::Person count]]
    }

    method count {req} {
      set counter [my propapply counter {{it} {expr {$it + 1}}}]
      my render -text "counter = $counter"
    }

    method hello {req} {
      my render -text "hello, [my param $req name world]!"
    }

    # the body sent back, as JSON
    method data {req} {
      my render -json [req body $req]
    }

    # an action can also return a list
    method x1 {req} {
      return {200 x1 text/plain}
    }

    method x2 {req} {
      return {text x2}
    }

    method x3 {req} {
      return {json {[{"x": 3}]}}
    }

    method x4 {req} {
      return {html {<html><body><h1>hello, trails!</h1></body></html>}}
    }

    method admin {req} {
      my render -html [document -title Admin {
        h1 - "Admin"
        p - "Hello, [req get $req user]: roles [join [req get $req roles] {, }]"
        form -method post -action /logout { button - Logout }
      }]
    }

    method me {req} {
      my json [dict create user [req get $req user] roles [req get $req roles]] {user str roles {list str}}
    }

    # JSON from a dict, with a template of sjson
    method info {req} {
      my json [dict create name trails version $::trails::version env [::trails::configs::getenv]] \
        {name str version str env str}
    }

    method tpl {req} {
      my render -tpl-text {
        <html>
        <head><title>Hello, TCL</title></head>
        <body>Hello, {{name}}. Are you {{age}} years old?</body>
        </html>
      } -model {name Ricardo age 37}
    }
  }

  namespace export IndexController
}
