create table product (
  id_ integer primary key autoincrement,
  name_ varchar(200) not null,
  description_ text,
  price_cents_ integer not null,
  stock_ integer not null default 0,
  image_ varchar(255),
  active_ boolean not null default 1,
  created_at_ bigint
);
