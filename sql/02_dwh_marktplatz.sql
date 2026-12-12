-- Data Warehouse für die Bestelldaten eines Apotheken-Marktplatzes (Star-Schema)
-- Überarbeitete Fassung des Praktikumsentwurfs: eigene Dimensionen für Kunde,
-- Produkt, Händler und Zeit, Umsatz als Menge mal Preis in Cent.
--
-- Stammdaten zu Kunden, Produkten und Händlern sind im Datensatz nicht enthalten.
-- Die Dimensionen tragen deshalb nur die IDs aus dem Quellsystem und lassen sich
-- später um Attribute erweitern.

CREATE SCHEMA IF NOT EXISTS ad_dwh;

-- Ladeinformationen für alle Tabellen über Tabellen-Ableitung (INHERITS):
-- jede Tabelle erbt Ladezeitpunkt und Quelle, ohne die Spalten zu wiederholen.
CREATE TABLE ad_dwh.load_info (
    insertdate    TIMESTAMP WITHOUT TIME ZONE NOT NULL DEFAULT now(),
    insertsource  VARCHAR(200) NOT NULL
);

CREATE TABLE ad_dwh.dim_customer (
    customer_key  SERIAL PRIMARY KEY,
    customer_id   INT NOT NULL UNIQUE
) INHERITS (ad_dwh.load_info);

CREATE TABLE ad_dwh.dim_product (
    product_key   SERIAL PRIMARY KEY,
    product_id    INT NOT NULL UNIQUE
) INHERITS (ad_dwh.load_info);

CREATE TABLE ad_dwh.dim_vendor (
    vendor_key    SERIAL PRIMARY KEY,
    vendor_id     INT NOT NULL UNIQUE
) INHERITS (ad_dwh.load_info);

CREATE TABLE ad_dwh.dim_time (
    time_key      SERIAL PRIMARY KEY,
    order_hour    TIMESTAMP NOT NULL UNIQUE,   -- Bestellzeitpunkt, auf die Stunde gekürzt
    order_date    DATE NOT NULL,
    year          SMALLINT NOT NULL,
    month         SMALLINT NOT NULL,
    hour_of_day   SMALLINT NOT NULL
) INHERITS (ad_dwh.load_info);

CREATE TABLE ad_dwh.fact_order_item (
    order_item_id    INT PRIMARY KEY,           -- Bestellposition aus dem Quellsystem
    order_id         INT NOT NULL,              -- Bestellnummer (degenerierte Dimension)
    customer_key     INT NOT NULL REFERENCES ad_dwh.dim_customer,
    product_key      INT NOT NULL REFERENCES ad_dwh.dim_product,
    vendor_key       INT NOT NULL REFERENCES ad_dwh.dim_vendor,
    time_key         INT NOT NULL REFERENCES ad_dwh.dim_time,
    quantity         INT NOT NULL CHECK (quantity > 0),
    unit_price_cent  INT NOT NULL CHECK (unit_price_cent >= 0),
    revenue_cent     INT GENERATED ALWAYS AS (quantity * unit_price_cent) STORED
) INHERITS (ad_dwh.load_info);
