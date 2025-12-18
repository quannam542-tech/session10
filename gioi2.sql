create schema gioi2;
set search_path to gioi2;
-- Tạo bảng products
CREATE TABLE products (
                          id SERIAL PRIMARY KEY,
                          name VARCHAR(100) NOT NULL,
                          stock INT NOT NULL
);

-- Tạo bảng orders
CREATE TABLE orders (
                        id SERIAL PRIMARY KEY,
                        product_id INT NOT NULL,
                        quantity INT NOT NULL,
                        CONSTRAINT fk_product FOREIGN KEY (product_id) REFERENCES products(id)
);

-- Thêm dữ liệu mẫu vào bảng products
INSERT INTO products (name, stock) VALUES
                                       ('Laptop Dell', 50),
                                       ('iPhone 15', 30),
                                       ('Tai nghe Sony', 100),
                                       ('Chuột Logitech', 75);

-- Thêm dữ liệu mẫu vào bảng orders
INSERT INTO orders (product_id, quantity) VALUES
                                              (1, 2),   -- 2 chiếc Laptop Dell
                                              (2, 1),   -- 1 chiếc iPhone 15
                                              (3, 5),   -- 5 tai nghe Sony
                                              (4, 3);   -- 3 chuột Logitech


create or REPLACE function capnhat_them_sua_xoa()
returns trigger
language plpgsql

as $$
--     declare tonkho int;
    begin
    IF TG_OP = 'INSERT' THEN
     update gioi2.products SET stock=stock-new.quantity
        where id = new.product_id;

     ELSIF TG_OP = 'UPDATE' THEN
         update gioi2.products SET stock=stock+old.quantity
         where id = new.product_id;

         update gioi2.products SET stock=stock-new.quantity
         where id = new.product_id;
    ELSIF TG_OP = 'DELETE' THEN
        update gioi2.products SET stock=stock+old.quantity
        where id = new.product_id;

        end if;
    return NULL;
    end;


    $$;
CREATE OR REPLACE  TRIGGER nam
AFTER INSERT OR UPDATE OR DELETE ON orders
FOR EACH ROW
EXECUTE FUNCTION capnhat_them_sua_xoa() ;
