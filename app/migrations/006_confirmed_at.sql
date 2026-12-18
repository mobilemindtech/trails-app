-- the confirmation of the e-mail of an account (auth.confirm_email)
alter table app_user add column confirmed_at_ bigint;

-- down
alter table app_user drop column confirmed_at_;
