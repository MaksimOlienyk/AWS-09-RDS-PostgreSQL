\conninfo

CREATE TABLE IF NOT EXISTS parcels (
    id integer PRIMARY KEY,
    recipient text NOT NULL,
    status text NOT NULL
);

INSERT INTO parcels (id, recipient, status)
VALUES (1, 'Olga', 'pending'), (2, 'Ivan', 'delivered')
ON CONFLICT (id) DO NOTHING;

SELECT id, recipient, status FROM parcels ORDER BY id;
