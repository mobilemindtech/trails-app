namespace import ::trails::services::Service

namespace eval ::services {

  oo::class create ProductService {
    Service { domain ::domain::Product }

    variable ImageTypes
    constructor {args} {
      next {*}$args
      set ImageTypes {image/jpeg jpg image/png png image/webp webp image/gif gif}
    }

    # the rules of the fields are in the model (validate of ActiveRecord)

    # The products of the shop: active, by name
    method visible {} {
      my list {active = 1} {} -orderby name
    }

    # A page of the catalog (views of the products), kept in the cache for a
    # minute. The key has the version of the catalog: a change of a product
    # (changed) makes every page new at once, in every worker
    method catalog {req} {
      set v [::trails::cache::get catalog:version 0]
      lassign [::trails::pagination::of $req 12] page per
      set r [::trails::cache::fetch catalog:$v:$page:$per 60 {
        set r [my paginate $page $per {active = 1} {} -orderby name]
        dict set r items [lmap p [dict get $r items] {
          set view [my view $p]
          $p destroy
          set view
        }]
        set r
      }]
      ::trails::pagination::links $req $r
    }

    method changed {} {
      ::trails::cache::incr catalog:version
    }

    # Save an uploaded image (a dict of req files: name filename type data)
    # as the image of the product, at /public/products/<file>
    # Raise a validation error when the upload is not an image we take
    # The type comes from the bytes, not from what the browser said: a file
    # that is not one of these images is refused, whatever its name
    method check_image {upload} {
      set data [dict get $upload data]
      if {[string length $data] > 2 * 1024 * 1024} {
        ::trails::services::invalid {image "a imagem deve ter até 2 MB"}
      }
      set type [::shop::image_type $data]
      if {$type eq ""} {
        ::trails::services::invalid {image "a imagem deve ser JPEG, PNG, WebP ou GIF"}
      }
      return $type
    }

    method attach_image {product upload} {
      set type [my check_image $upload]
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
  # The MIME type of an image from its first bytes, or ""
  proc image_type {data} {
    if {[string range $data 0 2] eq "\xff\xd8\xff"} { return image/jpeg }
    if {[string range $data 0 7] eq "\x89PNG\r\n\x1a\n"} { return image/png }
    if {[string range $data 0 5] in {GIF87a GIF89a}} { return image/gif }
    if {[string range $data 0 3] eq "RIFF" && [string range $data 8 11] eq "WEBP"} { return image/webp }
    return ""
  }

  proc uploads_dir {} {
    ::trails::configs::config getdef shop uploads ./data/uploads
  }
}
