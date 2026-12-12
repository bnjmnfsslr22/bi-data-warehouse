-- Welcher Kunde hat welches Produkt zu welcher Stunde bei welchem Händler
-- in welcher Bestellung gekauft?
SELECT c.customer_id, p.product_id, t.order_hour, v.vendor_id, f.order_id
FROM ad_dwh.fact_order_item f
JOIN ad_dwh.dim_customer c USING (customer_key)
JOIN ad_dwh.dim_product p  USING (product_key)
JOIN ad_dwh.dim_vendor v   USING (vendor_key)
JOIN ad_dwh.dim_time t     USING (time_key)
ORDER BY c.customer_id, t.order_hour;

-- Mit welchen und wie vielen Produkten wurde wie viel Umsatz erzielt?
SELECT p.product_id,
       SUM(f.quantity)            AS menge,
       ROUND(SUM(f.revenue_cent) / 100.0, 2) AS umsatz_eur
FROM ad_dwh.fact_order_item f
JOIN ad_dwh.dim_product p USING (product_key)
GROUP BY p.product_id
ORDER BY umsatz_eur DESC;

-- Top 5 Bestellungen nach Bestellwert
SELECT f.order_id, ROUND(SUM(f.revenue_cent) / 100.0, 2) AS bestellwert_eur
FROM ad_dwh.fact_order_item f
GROUP BY f.order_id
ORDER BY bestellwert_eur DESC
LIMIT 5;

-- Wie viele Bestellungen kommen im Mittel zu jeder Stunde des Tages?
SELECT hour_of_day, ROUND(AVG(bestellungen), 2) AS bestellungen_im_mittel
FROM (
    SELECT t.hour_of_day, t.order_date, COUNT(DISTINCT f.order_id) AS bestellungen
    FROM ad_dwh.fact_order_item f
    JOIN ad_dwh.dim_time t USING (time_key)
    GROUP BY t.hour_of_day, t.order_date
) je_tag
GROUP BY hour_of_day
ORDER BY hour_of_day;

-- ABC-Analyse der Produkte nach verkaufter Menge (A: mindestens 20, B: mindestens 10)
SELECT klasse, COUNT(*) AS produkte
FROM (
    SELECT p.product_id,
           CASE WHEN SUM(f.quantity) >= 20 THEN 'A'
                WHEN SUM(f.quantity) >= 10 THEN 'B'
                ELSE 'C' END AS klasse
    FROM ad_dwh.fact_order_item f
    JOIN ad_dwh.dim_product p USING (product_key)
    GROUP BY p.product_id
) k
GROUP BY klasse
ORDER BY klasse;
