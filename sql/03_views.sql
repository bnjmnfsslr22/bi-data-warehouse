-- Abgeschlossene Monate ändern sich nicht mehr und werden oft abgefragt:
-- Materialized View, die zu Monatsbeginn einmal aktualisiert wird.
CREATE MATERIALIZED VIEW ad_dwh.mv_sales_closed_months AS
SELECT f.order_item_id, f.order_id, t.order_hour,
       c.customer_id, p.product_id, v.vendor_id,
       f.quantity, f.unit_price_cent, f.revenue_cent
FROM ad_dwh.fact_order_item f
JOIN ad_dwh.dim_time t     USING (time_key)
JOIN ad_dwh.dim_customer c USING (customer_key)
JOIN ad_dwh.dim_product p  USING (product_key)
JOIN ad_dwh.dim_vendor v   USING (vendor_key)
WHERE t.order_hour < date_trunc('month', now());

-- Der laufende Monat wird noch häufig korrigiert:
-- normale View, die immer den aktuellen Stand zeigt.
CREATE VIEW ad_dwh.v_sales_current_month AS
SELECT f.order_item_id, f.order_id, t.order_hour,
       c.customer_id, p.product_id, v.vendor_id,
       f.quantity, f.unit_price_cent, f.revenue_cent
FROM ad_dwh.fact_order_item f
JOIN ad_dwh.dim_time t     USING (time_key)
JOIN ad_dwh.dim_customer c USING (customer_key)
JOIN ad_dwh.dim_product p  USING (product_key)
JOIN ad_dwh.dim_vendor v   USING (vendor_key)
WHERE t.order_hour >= date_trunc('month', now());

-- Zu Monatsbeginn:
-- REFRESH MATERIALIZED VIEW ad_dwh.mv_sales_closed_months;
