# Loaded by each test: the application, in the environment test
cd [file dirname [file dirname [file normalize [info script]]]]
# ./.tcl once, at the start: its packages win over installed ones
set local [file normalize ./.tcl]
set ::auto_path [linsert [lsearch -all -inline -not -exact $::auto_path $local] 0 $local]
package require trails
package require tcltest
namespace import ::tcltest::*
::trails::testing::boot
namespace import ::trails::testing::*

proc st {resp} { dict get $resp status }
proc body {resp} { dict get $resp body }
proc location {resp} { ::trails::testing::header $resp location }

# The cookie of the session of the server in an answer ("" : none), as a
# Cookie header value
proc sid_of {resp} {
  foreach {k v} [dict get $resp headers] {
    if {[string equal -nocase $k set-cookie] && [regexp {^(trails_sid=[^;]*)} $v -> c]} { return $c }
  }
  return ""
}

# A user (and the cookie of its session)
proc make_user {email {roles customer} {totp ""}} {
  set u [::trails::auth::create_user $email senha-1234 $roles [dict create name "User $email" totp_secret $totp]]
  set token [::trails::auth::token $u]
  $u destroy
  return "trails_session=$token"
}

proc make_product {name price stock {active 1}} {
  set p [::domain::Product new name $name price_cents $price stock $stock active $active created_at 0]
  $p save
  set id [$p prop id]
  $p destroy
  return $id
}

proc stock_of {id} {
  $::tcldb::ds select_one {select stock_ from product where id_ = :id} [dict create id $id]
}

proc fresh {} {
  reset_database
  ::trails::cache::clear
  clear_mails
}
