#!/usr/bin/env tclsh
cd [file dirname [file normalize [info script]]]
source deps.tcl
# the packages of ./.tcl come before the ones installed in the system
set ::auto_path [linsert $::auto_path 0 [file normalize ./.tcl]]

package require trails 0.2

namespace import ::trails::*

run_app
