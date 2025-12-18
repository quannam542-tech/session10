create schema kha1;
set search_path to kha1;
CREATE TABLE products (
                          id SERIAL PRIMARY KEY,       -- Khóa chính, tự động tăng
                          name VARCHAR(100) NOT NULL,  -- Tên sản phẩm
                          price NUMERIC NOT NULL,      -- Giá sản phẩm
                          last_modified TIMESTAMP-- Thời điểm cập nhật cuối
);


INSERT INTO products (name, price)
VALUES
    ('Laptop Dell XPS 13', 25000000),
    ('Chuột Logitech MX Master 3', 1500000),
    ('Bàn phím cơ Keychron K2', 1800000),
    ('Màn hình LG UltraFine 4K', 12000000);


create function update_last_modified()
returns trigger
    language plpgsql
as $$
    begin

    new.last_modified := now();
    return new;
    end;

    $$;


create trigger  trg_update_last_modified
BEFORE UPDATE ON products
for EACH ROW
execute FUNCTION update_last_modified();
