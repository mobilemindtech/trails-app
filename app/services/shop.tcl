# Helpers of the shop
namespace eval ::shop {

  # 1234 -> "R$ 12,34"
  proc money {cents} {
    if {$cents eq ""} { set cents 0 }
    set neg [expr {$cents < 0 ? "-" : ""}]
    set cents [expr {abs($cents)}]
    set int [expr {$cents / 100}]
    set s ""
    while {$int >= 1000} {
      set s [format .%03d%s [expr {$int % 1000}] $s]
      set int [expr {$int / 1000}]
    }
    format "%sR\$ %d%s,%02d" $neg $int $s [expr {$cents % 100}]
  }

  # "12,34", "12.34", "1.234,56" -> cents, or "" when it is not a price
  proc to_cents {text} {
    set t [string trim [string map {"R\$" "" " " ""} $text]]
    if {[regexp {^(\d{1,3}(?:\.\d{3})*|\d+)(?:,(\d{1,2}))?$} $t -> int dec]
        || [regexp {^(\d+)(?:\.(\d{1,2}))?$} $t -> int dec]} {
      set int [string map {. ""} $int]
      set dec [string range "${dec}00" 0 1]
      return [expr {[scan $int %d] * 100 + [scan $dec %d]}]
    }
    return ""
  }

  proc date {epoch} {
    if {$epoch eq ""} { return "" }
    clock format $epoch -format {%d/%m/%Y %H:%M}
  }

  variable status_names {pending Pendente paid Pago shipped Enviado delivered Entregue canceled Cancelado}

  proc status_name {status} {
    variable status_names
    dict getdef $status_names $status $status
  }
}

namespace eval ::shop {
  proc urlenc {s} {
    set out ""
    foreach b [split [encoding convertto utf-8 $s] ""] {
      if {[string is alnum -strict $b] && [scan $b %c] < 128 || $b in {. _ ~ -}} {
        append out $b
      } else {
        append out [format %%%02X [scan $b %c]]
      }
    }
    return $out
  }
}
