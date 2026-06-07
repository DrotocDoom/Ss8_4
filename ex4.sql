CREATE TABLE products (
                          id SERIAL PRIMARY KEY,
                          name VARCHAR(100),
                          price NUMERIC,
                          discount_percent INT
);

INSERT INTO products (name, price, discount_percent) VALUES
('Laptop', 1000.00, 10),
('Smartphone', 500.00, 5),
('Headphones', 150.00, 20),
('Monitor', 300.00, 15);

CREATE PROCEDURE calculate_discount(p_id  INT, OUT p_final_price NUMERIC)
LANGUAGE plpgsql
AS $$
    DECLARE final_discount_percent INT;
BEGIN
    SELECT products.discount_percent INTO final_discount_percent FROM products WHERE products.id = p_id;
    IF final_discount_percent > 50 THEN
        final_discount_percent := 50;
    END IF;

    UPDATE products
    SET price = price - (price * (final_discount_percent / 100.0))
    WHERE id = p_id
    RETURNING price INTO p_final_price;
END;
$$;

DO
$$
    DECLARE p_final_price NUMERIC;
BEGIN
        CALL calculate_discount(2, p_final_price);
        RAISE NOTICE 'Final price after discount: %', p_final_price;
END;
$$;