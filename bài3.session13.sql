create database bai3_session13;
use bai3_session13;

create table price_changes_log (
    log_id int auto_increment primary key,
    medicine_id int,
    old_price decimal(10,2),
    new_price decimal(10,2),
    status varchar(20),
    price_difference decimal(10,2),
    changed_at datetime default current_timestamp
);

delimiter //

create trigger trg_medicine_price_changes
before update on medicines
for each row
begin

    if new.price <= 0 then
        signal sqlstate '45000'
        set message_text = 'lỗi: giá thuốc mới không hợp lệ';
    end if;

end //

delimiter ;

delimiter //

create trigger trg_log_price_changes
after update on medicines
for each row
begin

    if old.price <> new.price then

        if new.price > old.price then

            insert into price_changes_log(
                medicine_id,
                old_price,
                new_price,
                status,
                price_difference
            )
            values(
                old.medicine_id,
                old.price,
                new.price,
                'tăng giá',
                new.price - old.price
            );

        elseif new.price < old.price then

            insert into price_changes_log(
                medicine_id,
                old_price,
                new_price,
                status,
                price_difference
            )
            values(
                old.medicine_id,
                old.price,
                new.price,
                'giảm giá',
                old.price - new.price
            );

        end if;

    end if;

end //

delimiter ;

update medicines
set price = 150000
where medicine_id = 1;

update medicines
set price = 120000
where medicine_id = 1;

update medicines
set stock_quantity = 300
where medicine_id = 1;

update medicines
set price = -5000
where medicine_id = 1;

-- bảng price_changes_log dùng để lưu lịch sử thay đổi giá thuốc
-- old.price là giá cũ trước khi cập nhật, new.price là giá mới sau cập nhật
-- nếu giá không thay đổi thì không ghi log
-- nếu giá mới <= 0 thì trigger sẽ chặn cập nhật và báo lỗi