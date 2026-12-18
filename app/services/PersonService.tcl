package require TclOO

namespace import ::trails::services::Service

namespace eval ::services {

  oo::class create PersonService {
    Service {
      domain ::domain::Person
    }

    # Check an entity before it is saved
    # method validate {entity} {
    #   if {[$entity prop name] eq ""} {
    #     ::trails::services::invalid {name {name is required}}
    #   }
    # }
  }

  namespace export PersonService
}
