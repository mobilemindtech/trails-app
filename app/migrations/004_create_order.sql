create table shop_order (
  id_ integer primary key autoincrement,
  user_id_ integer not null references app_user (id_),
  status_ varchar(20) not null,
  total_cents_ integer not null,
  name_ varchar(200) not null,
  email_ varchar(200) not null,
  address_ varchar(300) not null,
  city_ varchar(100) not null,
  zip_ varchar(20) not null,
  created_at_ bigint
);
create table order_item (
  id_ integer primary key autoincrement,
  order_id_ integer not null references shop_order (id_),
  product_id_ integer not null references product (id_),
  name_ varchar(200) not null,
  price_cents_ integer not null,
  quantity_ integer not null
);
create index order_item_order on order_item (order_id_);
