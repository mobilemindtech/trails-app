-- users: customers and admins (roles), for auth
create table app_user (
  id_ integer primary key autoincrement,
  username_ varchar(200) not null,
  password_ varchar(255) not null,
  roles_ varchar(255),
  active_ boolean not null default 1,
  totp_secret_ varchar(64),
  name_ varchar(200),
  created_at_ bigint
);
create unique index app_user_username on app_user (username_);
