-- the carts are anonymous: a token in a cookie
create table cart_item (
  id_ integer primary key autoincrement,
  cart_token_ varchar(64) not null,
  product_id_ integer not null references product (id_),
  quantity_ integer not null,
  updated_at_ bigint
);
create index cart_item_token on cart_item (cart_token_);
