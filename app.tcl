#!/usr/bin/env tclsh
cd [file dirname [file normalize [info script]]]
source deps.tcl

# the packages of ./.tcl before the ones installed in the system, even of
# the same version: ./.tcl once, at the start of auto_path (the search reads
# auto_path from its end, and a later folder wins)
set local [file normalize ./.tcl]
set ::auto_path [linsert [lsearch -all -inline -not -exact $::auto_path $local] 0 $local]

package require trails

namespace import ::trails::*

run_app
