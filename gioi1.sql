create schema gioi1;
    set search_path to gioi1;
    CREATE TABLE employees (
                               id SERIAL PRIMARY KEY,
                               name VARCHAR(100) NOT NULL,
                               position VARCHAR(50),
                               salary NUMERIC(10,2)
    );
    INSERT INTO employees (name, position, salary) VALUES
                                                       ('Nguyen Van A', 'Manager', 20000000),
                                                       ('Tran Thi B', 'Developer', 15000000),
                                                       ('Le Van C', 'Tester', 12000000),
                                                       ('Pham Van D', 'HR', 10000000),
                                                       ('Hoang Thi E', 'Developer', 16000000);

CREATE TABLE employees_log (
                               log_id SERIAL PRIMARY KEY,
                               employee_id INT,
                               operation VARCHAR(10),
                               old_data TEXT,
                               new_data TEXT,
                               change_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

create OR REPLACE function insert_update_delete ()
    returns trigger
    language plpgsql
as $$


begin


    IF TG_OP = 'INSERT' THEN
        INSERT INTO gioi1.employees_log(employee_id, operation, old_data, new_data, change_time)
        VALUES (
                   NEW.id,
                   'INSERT',
                   NULL,
                   row_to_json(NEW)::text,
                   CURRENT_TIMESTAMP
               );

    ELSIF TG_OP = 'UPDATE' THEN
        INSERT INTO gioi1.employees_log(employee_id, operation, old_data, new_data, change_time)
        VALUES (
                   NEW.id,
                   'UPDATE',
                   row_to_json(OLD)::text,
                   row_to_json(NEW)::text,
                   CURRENT_TIMESTAMP
               );

    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO gioi1.employees_log(employee_id, operation, old_data, new_data, change_time)
        VALUES (
                   OLD.id,
                   'DELETE',
                   row_to_json(OLD)::text,
                   NULL,
                   CURRENT_TIMESTAMP
               );
    END IF;
    return null;
end;
$$;
CREATE OR REPLACE  TRIGGER themsuaxoa
    AFTER INSERT OR UPDATE OR DELETE ON employees
    FOR EACH ROW
EXECUTE FUNCTION insert_update_delete ();