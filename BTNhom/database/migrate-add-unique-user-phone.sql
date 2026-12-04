USE hotel_management;

UPDATE users
SET phone = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(phone, '+', ''), ' ', ''), '-', ''), '(', ''), ')', '');

ALTER TABLE users
    ADD CONSTRAINT uq_users_phone UNIQUE (phone);