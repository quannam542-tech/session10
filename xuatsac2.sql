create schema xuatsac2;
set search_path to xuatsac2;
CREATE TABLE products (
                          id SERIAL PRIMARY KEY,
                          name VARCHAR(100) NOT NULL,
                          stock INT NOT NULL
);
CREATE TABLE orders (
                        id SERIAL PRIMARY KEY,
                        product_id INT NOT NULL,
                        quantity INT NOT NULL,
                        order_status VARCHAR(20) NOT NULL,   -- trạng thái đơn hàng
                        CONSTRAINT fk_product FOREIGN KEY (product_id) REFERENCES products(id)
);
INSERT INTO products (name, stock) VALUES
                                       ('Laptop Dell', 50),
                                       ('iPhone 15', 30),
                                       ('Tai nghe Sony', 100),
                                       ('Chuột Logitech', 75);
INSERT INTO orders (product_id, quantity, order_status) VALUES
                                                            (1, 2, 'Pending'),     -- 2 Laptop Dell, trạng thái chờ xử lý
                                                            (2, 1, 'Completed'),   -- 1 iPhone 15, đã hoàn tất
                                                            (3, 5, 'Pending'),     -- 5 Tai nghe Sony, chờ xử lý
                                                            (4, 3, 'Cancelled');   -- 3 Chuột Logitech, đơn bị hủy
create or REPLACE function capnhat_them_sua_xoa()
    returns trigger
    language plpgsql

as $$
declare tonkho int;tongsaukhiupdate int;

begin



    IF TG_OP = 'INSERT' THEN
        select stock into tonkho from xuatsac2.products where id = new.product_id;
        if tonkho<new.quantity then
            RAISE EXCEPTION 'Không đủ tồn kho để tạo đơn hàng';
        else
            update xuatsac2.products SET stock=stock-new.quantity
            where id =new.product_id;
        end if;
        return new ;
end if;



    IF TG_OP = 'UPDATE' THEN
        tongsaukhiupdate:= NEW.quantity - OLD.quantity;
        if tongsaukhiupdate >0 then


        select stock into tonkho from xuatsac2.products where id = new.product_id;
        IF tonkho < tongsaukhiupdate THEN
            RAISE EXCEPTION 'Không đủ tồn kho để cập nhật đơn hàng';
        ELSE

            update xuatsac2.products SET stock=stock+old.quantity
            where id = new.product_id;

            update xuatsac2.products SET stock=stock-new.quantity
            where id = new.product_id;
        END IF;
        ELSIF tongsaukhiupdate < 0 THEN
            update xuatsac2.products SET stock=stock+old.quantity
            where id = new.product_id;

            update xuatsac2.products SET stock=stock-new.quantity
            where id = new.product_id;
        END IF;

        RETURN NEW;
    END IF;


    IF TG_OP = 'DELETE' THEN
        update xuatsac2.products SET stock=stock+old.quantity
        where id = new.product_id;

return old;
    end if;
    return NULL;
end;


$$;
CREATE or REPLACE TRIGGER hohoho
    AFTER INSERT OR UPDATE OR DELETE ON orders
    FOR EACH ROW
EXECUTE FUNCTION capnhat_them_sua_xoa();
