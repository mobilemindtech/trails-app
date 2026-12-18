-- users of auth
create table app_user (
  id_ integer primary key autoincrement,
  username_ varchar(100) not null,
  password_ varchar(255) not null,
  roles_ varchar(255),
  active_ boolean not null default 1,
  totp_secret_ varchar(64)
);
create unique index app_user_username on app_user (username_);
