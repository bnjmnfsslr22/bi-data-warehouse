-- Data Warehouse für die Preisdaten eines Schuh-Vergleichsportals (Star-Schema)
-- Entwurf aus dem Praktikum, für dieses Repo nach PostgreSQL übertragen.

CREATE SCHEMA IF NOT EXISTS dwh_shoes;

CREATE TABLE dwh_shoes.dim_brand (
    brand_id      SERIAL PRIMARY KEY,
    brand         TEXT NOT NULL,
    manufacturer  TEXT
);

CREATE TABLE dwh_shoes.dim_product (
    product_id          SERIAL PRIMARY KEY,
    name                TEXT,
    manufacturernumber  TEXT,
    colors              TEXT,
    categories          TEXT,
    weight              TEXT,
    imageurls           TEXT
);

CREATE TABLE dwh_shoes.dim_date (
    date_id      SERIAL PRIMARY KEY,
    dateadded    TIMESTAMP,
    dateupdated  TIMESTAMP
);

CREATE TABLE dwh_shoes.dim_merchant (
    merchant_id    SERIAL PRIMARY KEY,
    merchant_name  TEXT NOT NULL
);

CREATE TABLE dwh_shoes.fact_price (
    price_id          SERIAL PRIMARY KEY,
    brand_id          INT NOT NULL REFERENCES dwh_shoes.dim_brand,
    product_id        INT NOT NULL REFERENCES dwh_shoes.dim_product,
    date_id           INT NOT NULL REFERENCES dwh_shoes.dim_date,
    merchant_id       INT NOT NULL REFERENCES dwh_shoes.dim_merchant,
    prices_amountmin  NUMERIC(10, 2),
    prices_amountmax  NUMERIC(10, 2),
    prices_currency   CHAR(3),
    prices_condition  TEXT
);

-- Frage des Managements: Bei welcher Marke gibt es die größte Preisspanne (USD)?
SELECT b.brand,
       MAX(f.prices_amountmax) - MIN(f.prices_amountmin) AS preisspanne_usd
FROM dwh_shoes.fact_price f
JOIN dwh_shoes.dim_brand b USING (brand_id)
WHERE f.prices_currency = 'USD'
GROUP BY b.brand
ORDER BY preisspanne_usd DESC
LIMIT 5;
