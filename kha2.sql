create schema kha2;
set search_path to kha2;
CREATE TABLE customers (
                           id SERIAL PRIMARY KEY,
                           name VARCHAR(100) NOT NULL,
                           credit_limit NUMERIC(12,2)
);
CREATE TABLE orders (
                        id SERIAL PRIMARY KEY,
                        customer_id INT,
                        order_amount NUMERIC(12,2),
                        CONSTRAINT fk_customer
                            FOREIGN KEY (customer_id)
                                REFERENCES customers(id)
);
INSERT INTO customers (name, credit_limit) VALUES
                                               ('Nguyen Van A', 10000000),
                                               ('Tran Thi B', 15000000),
                                               ('Le Van C', 8000000);
INSERT INTO orders (customer_id, order_amount) VALUES
                                                   (1, 2000000),
                                                   (1, 3000000),
                                                   (2, 5000000),
                                                   (3, 1000000);


create OR REPLACE function check_credit_limit()
returns trigger
language plpgsql
as $$

    declare gioihan numeric(12,2);sotiendangco numeric(12,2);
    begin
        SELECT credit_limit INTO gioihan
        FROM kha2.customers c
        WHERE c.id = NEW.customer_id;


        SELECT COALESCE(SUM(o.order_amount),0) INTO sotiendangco
        FROM kha2.orders o
        WHERE o.customer_id = NEW.customer_id;

  sotiendangco := sotiendangco + new.order_amount;
   if gioihan is null  then
       RAISE EXCEPTION 'Không hợp lệ';
    elsif gioihan < sotiendangco then
        raise exception 'vươt quá hạn mức';

   end if;
   return new;
    end;
    $$;

create OR REPLACE trigger  trg_check_credit
before INSERT ON orders
for EACH ROW
execute FUNCTION check_credit_limit();
