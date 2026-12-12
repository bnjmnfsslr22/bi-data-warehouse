-- Berechtigungen: jede Rolle sieht nur, was sie braucht.
CREATE ROLE reporter_current;   -- fragt den laufenden Monat ab
CREATE ROLE reporter_all;       -- fragt die abgeschlossenen Monate ab
CREATE ROLE updater;            -- befüllt das DWH (ETL)
CREATE ROLE maintenance;        -- Backups, Optimierung, Aktualisieren der Materialized View

GRANT USAGE ON SCHEMA ad_dwh TO reporter_current, reporter_all, updater, maintenance;

GRANT SELECT ON ad_dwh.v_sales_current_month  TO reporter_current;
GRANT SELECT ON ad_dwh.mv_sales_closed_months TO reporter_all;

GRANT SELECT, INSERT, UPDATE ON
    ad_dwh.dim_customer, ad_dwh.dim_product, ad_dwh.dim_vendor,
    ad_dwh.dim_time, ad_dwh.fact_order_item
TO updater;
GRANT USAGE ON ALL SEQUENCES IN SCHEMA ad_dwh TO updater;

GRANT ALL ON ALL TABLES IN SCHEMA ad_dwh TO maintenance;
-- REFRESH MATERIALIZED VIEW darf nur der Besitzer der View ausführen.
ALTER MATERIALIZED VIEW ad_dwh.mv_sales_closed_months OWNER TO maintenance;
