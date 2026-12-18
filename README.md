# trails-app

An app that tests [Trails](.tcl/trails/Readme.md) (TCL on Rails), on tfast,
tcldb, sjson, tools and SimpleTemplater.

Needs Tcl 9 with tjit, Thread, tcllib and tdbc::sqlite3 (tdbc::mysql in prod).
The packages of `./.tcl` come before the installed ones.

## Run

	$ ./app.tcl dev          # http://localhost:5151, restarts when a source file changes
	$ ./app.tcl routes
	$ ./app.tcl test
	$ ./app.tcl migrate prod
	$ ./app.tcl help

In dev, the database is `./data/dev.db` (SQLite) and the migrations are applied
when the server starts. The tests use an in-memory database.

## Generate

	$ ./app.tcl generate scaffold Person name:string email:string age:int active:bool

Domain, migration, service, controller, views and tests. `Person` was made this way.
