package require TclOO

namespace import ::trails::controllers::Controller

namespace eval ::controllers {

  oo::class create PersonController {
    Controller {
      scaffold true
    }

    # Actions: public methods that take the request, at /person/<action>
    # method hello {req} {
    #   my render -text "hello, [my param $req name]"
    # }

    # Filters of every action
    # method enter {req} { return $req }
    # method leave {req resp} { return $resp }
  }

  namespace export PersonController
}
