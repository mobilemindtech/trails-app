namespace import ::trails::controllers::Controller

namespace eval ::controllers {

  # A websocket at /ws: an echo and a chat between the clients (of the
  # same worker). With roles {websocket *} only users that are logged in
  # could open it.
  oo::class create WsController {
    Controller {
      websocket true
    }

    method on_open {sock info} {
      set who [my socket_user $sock]
      if {$who eq ""} { set who anonymous }
      my send $sock "welcome, $who"
      my broadcast "$who joined" text $sock
    }

    method on_message {sock text} {
      my send $sock "echo: $text"
      my broadcast $text text $sock
    }

    method on_close {sock} {
      my broadcast "someone left"
    }

    # GET /ws/online: how many clients are connected
    method online {req} {
      my json [dict create online [llength [my sockets]]] {online int}
    }
  }
}
