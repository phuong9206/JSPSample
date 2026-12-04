USE hotel_management;

ALTER TABLE rooms DROP COLUMN image_url;
ALTER TABLE bookings
    DROP COLUMN guest_name,
    DROP COLUMN guest_email,
    DROP COLUMN guest_phone,
    DROP COLUMN guests;

ALTER TABLE bookings DROP FOREIGN KEY fk_bookings_user;

ALTER TABLE bookings
    ADD CONSTRAINT fk_bookings_user_cascade FOREIGN KEY (user_id)
        REFERENCES users(id) ON DELETE CASCADE;