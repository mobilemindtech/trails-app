-- refuse a TOTP code used twice; end sessions on logout
alter table app_user add column totp_step_ bigint;
alter table app_user add column session_version_ integer not null default 0;
