namespace import ::trails::services::Service

namespace eval ::services {

  oo::class create ProductService {
    Service { domain ::domain::Product }

    variable ImageTypes
    constructor {args} {
      next {*}$args
      set ImageTypes {image/jpeg jpg image/png png image/webp webp image/gif gif}
    }

    method validate {p} {
      set errors {}
      if {[string trim [$p prop name]] eq ""} {
        dict set errors name "o nome é obrigatório"
      }
      if {![string is integer -strict [$p prop price_cents]] || [$p prop price_cents] < 0} {
        dict set errors price "preço inválido"
      }
      if {![string is integer -strict [$p prop stock]] || [$p prop stock] < 0} {
        dict set errors stock "estoque inválido"
      }
      if {[dict size $errors]} {
        ::trails::services::invalid $errors
      }
    }

    # The products of the shop: active, by name
    method visible {} {
      my list {active = 1} {} -orderby name
    }

    # Save an uploaded image (a dict of req files: name filename type data)
    # as the image of the product, at /public/products/<file>
    # Raise a validation error when the upload is not an image we take
    method check_image {upload} {
      if {![dict exists $ImageTypes [string tolower [dict get $upload type]]]} {
        ::trails::services::invalid {image "a imagem deve ser JPEG, PNG, WebP ou GIF"}
      }
      if {[string length [dict get $upload data]] > 2 * 1024 * 1024} {
        ::trails::services::invalid {image "a imagem deve ter até 2 MB"}
      }
    }

    method attach_image {product upload} {
      my check_image $upload
      set type [string tolower [dict get $upload type]]
      set data [dict get $upload data]
      set dir [::shop::uploads_dir]/products
      file mkdir $dir
      set name [$product prop id]-[::trails::auth::crypto::random_token 6].[dict get $ImageTypes $type]
      set fd [open $dir/$name wb]
      puts -nonewline $fd $data
      close $fd
      set old [$product prop image]
      $product prop image products/$name
      $product save
      if {$old ne "" && [file isfile [::shop::uploads_dir]/$old]} {
        file delete [::shop::uploads_dir]/$old
      }
    }

    # A product as the templates use it
    method view {p} {
      set d [::trails::domain::to_dict $p]
      dict set d price [::shop::money [$p prop price_cents]]
      dict set d price_input [format %d,%02d [expr {[$p prop price_cents] / 100}] [expr {[$p prop price_cents] % 100}]]
      dict set d image_url [expr {[$p prop image] eq "" ? "" : "/public/[$p prop image]"}]
      dict set d available [expr {[$p prop active] && [$p prop stock] > 0}]
      return $d
    }
  }
}

namespace eval ::shop {
  proc uploads_dir {} {
    ::trails::configs::config getdef shop uploads ./data/uploads
  }
}
