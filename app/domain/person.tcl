package require TclOO

namespace import ::trails::domain::ActiveRecord

namespace eval ::domain {

  oo::class create Person {
    ActiveRecord {
      table_name person
      fields {
        id {{id_ int key} {json id int}}
        name {{name_ string} {json name str}}
        email {{email_ string} {json email str}}
        age {{age_ int} {json age int}}
        active {{active_ bool} {json active bool}}
      }
    }
  }

  namespace export Person
}
