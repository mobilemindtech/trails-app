package require TclOO

namespace import ::trails::domain::ActiveRecord

namespace eval ::domain {

  # Customers and admins (roles customer, admin). auth uses username,
  # password, roles, active, totp_secret, totp_step (a code is not used
  # twice) and session_version (the logout ends the session on the server)
  oo::class create User {
    ActiveRecord {
      table_name app_user
      fields {
        id          {{id_ int key}          {json id int}}
        username    {{username_ string}     {json email str}}
        password    {{password_ string}}
        roles       {{roles_ string}        {json roles str}}
        active      {{active_ bool}         {json active bool}}
        totp_secret {{totp_secret_ string}}
        totp_step   {{totp_step_ int}}
        session_version {{session_version_ int}}
        name        {{name_ string}         {json name str}}
        created_at  {{created_at_ int}}
        confirmed_at {{confirmed_at_ int}}
      }
    }
  }

  oo::class create Product {
    ActiveRecord {
      table_name product
      fields {
        id          {{id_ int key}          {json id int}}
        name        {{name_ string}         {json name str}}
        description {{description_ string}  {json description str}}
        price_cents {{price_cents_ int}     {json price_cents int}}
        stock       {{stock_ int}           {json stock int}}
        image       {{image_ string}        {json image str}}
        active      {{active_ bool}         {json active bool}}
        created_at  {{created_at_ int}}
      }
      validate {
        name        {required {max_length 120} {label {o nome}}}
        description {{max_length 2000} {label {a descrição}}}
        price_cents {required {min 0 -message {preço inválido}}}
        stock       {required {min 0} {label {o estoque}}}
      }
    }
  }

  oo::class create CartItem {
    ActiveRecord {
      table_name cart_item
      fields {
        id          {{id_ int key}}
        cart_token  {{cart_token_ string}}
        product_id  {{product_id_ int}}
        quantity    {{quantity_ int}}
        updated_at  {{updated_at_ int}}
      }
      belongs_to {
        product {class Product fk product_id}
      }
    }
  }

  oo::class create Order {
    ActiveRecord {
      table_name shop_order
      fields {
        id          {{id_ int key}          {json id int}}
        user_id     {{user_id_ int}         {json user_id int}}
        status      {{status_ string}       {json status str}}
        total_cents {{total_cents_ int}     {json total_cents int}}
        name        {{name_ string}         {json name str}}
        email       {{email_ string}        {json email str}}
        address     {{address_ string}      {json address str}}
        city        {{city_ string}         {json city str}}
        zip         {{zip_ string}          {json zip str}}
        created_at  {{created_at_ int}      {json created_at int}}
      }
      validate {
        name    {required {max_length 120} {label nome}}
        email   {required email {label e-mail}}
        address {required {max_length 200} {label endereço}}
        city    {required {max_length 80} {label cidade}}
        zip     {required {max_length 10} {label CEP}}
      }
      belongs_to {
        user {class User fk user_id}
      }
    }
  }

  oo::class create OrderItem {
    ActiveRecord {
      table_name order_item
      fields {
        id          {{id_ int key}          {json id int}}
        order_id    {{order_id_ int}}
        product_id  {{product_id_ int}      {json product_id int}}
        name        {{name_ string}         {json name str}}
        price_cents {{price_cents_ int}     {json price_cents int}}
        quantity    {{quantity_ int}        {json quantity int}}
      }
      belongs_to {
        order {class Order fk order_id}
      }
    }
  }

  namespace export User Product CartItem Order OrderItem
}
