create schema xuatsac1;
set search_path to xuatsac1;

CREATE TABLE customers (
                           id SERIAL PRIMARY KEY,
                           name VARCHAR(100) NOT NULL,
                           email VARCHAR(150) UNIQUE NOT NULL,
                           phone VARCHAR(20),
                           address TEXT
);
INSERT INTO customers(name, email, phone, address)
VALUES ('Nguyen Van A', 'vana@example.com', '0123456789', 'Hà Nội');
CREATE TABLE customers_log (
                               log_id SERIAL PRIMARY KEY,
                               customer_id INT,
                               operation VARCHAR(10),          -- INSERT, UPDATE, DELETE
                               old_data JSONB,                 -- dữ liệu trước khi thay đổi
                               new_data JSONB,                 -- dữ liệu sau khi thay đổi
                               changed_by TEXT,                -- người thực hiện thay đổi
                               change_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


create or REPLACE FUNCTION hehehe()
RETURNs trigger
language plpgsql
as $$
    begin
if tg_op='insert' then
insert into customers_log (customer_id, operation, old_data, new_data, changed_by)
VALUES (new.id,'insert',null,to_json(new),'Nam'

                                                                                          );
elsif tg_op='update' then
    insert into customers_log (customer_id, operation, old_data, new_data, changed_by)
    VALUES (new.id, 'update', to_json(old), to_json(new), 'Nam');
elsif tg_op='dalete' then
        insert into customers_log (customer_id, operation, old_data, new_data, changed_by)
        VALUES (new.id, 'delete', to_json(old), null, 'Nam');
    end if;
return null;



    end;

    $$;
CREATE TRIGGER hohoho
    AFTER INSERT OR UPDATE OR DELETE ON customers
    FOR EACH ROW
EXECUTE FUNCTION hehehe();
