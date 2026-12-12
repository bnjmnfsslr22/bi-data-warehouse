# Business Intelligence: Data Warehouse und ETL mit PostgreSQL und KNIME

Studienprojekt aus dem Modul Business Intelligence (B.Sc. Informatik, FH Aachen), im Zweierteam. Im Praktikum haben wir als fiktive BI-Beratung Aufgaben für Kunden gelöst: Daten importieren und auswerten, Data Warehouses im Star-Schema entwerfen, Ladestrecken (ETL) bauen und Berichte für die Geschäftsleitung erstellen. Jeder der fünf Meilensteine wurde in einer Abnahme geprüft.

*English summary: University project (team of two). We designed star-schema data warehouses in PostgreSQL, built ETL pipelines in KNIME, set up views, materialized views and role-based access, and analysed the data with SQL and spreadsheets (pivot tables, ABC, Pareto and break-even analysis).*

> Die Datensätze und Aufgabenblätter gehören der Hochschule bzw. Dritten und sind deshalb nicht enthalten. Die SQL-Dateien in diesem Repo sind aufgeräumt und an einigen Stellen überarbeitet (siehe unten).

## Überblick

| Teil | Was wir gemacht haben | Werkzeuge |
|---|---|---|
| Datenimport und SQL | Preisdaten eines Schuh-Vergleichsportals (CSV) importiert, Datentypen festgelegt, Fragen per SQL beantwortet, z. B. Top-Marken, Gewichte in g und lbs vereinheitlicht, Währungen, Händler | PostgreSQL |
| Data Warehouse | Star-Schemas für die Schuhpreise und für die Bestelldaten eines Apotheken-Marktplatzes entworfen (ER-Modell nach Chen) und angelegt | PostgreSQL |
| ETL | CSV-Dateien mit KNIME in PostgreSQL geladen: Euro in Cent, Datumswerte in TIMESTAMP, „NULL“-Texte zu echten NULL-Werten, bestehende Datensätze beim erneuten Laden aktualisiert, Start über die Kommandozeile mit Variablen | KNIME |
| Betrieb | eigenes Schema, Ladezeitpunkt und Quelle über Tabellen-Ableitung (INHERITS), Materialized View für abgeschlossene Monate, View für den laufenden Monat, Rollen mit Berechtigungsmatrix | PostgreSQL |
| Berichte | Pivot-Tabellen und Cube-Operationen, Tabellen und Diagramme für die Geschäftsleitung, Tabellenkalkulation direkt an das DWH angebunden, ABC-Analyse, Pareto-Prüfung, Break-even-Analyse | LibreOffice Calc |

## Star-Schema für die Bestelldaten

Ein Kunde bestellt auf dem Marktplatz Produkte von mehreren Apotheken (Händlern). Die Geschäftsleitung wollte wissen, wer wann was bei wem gekauft hat und mit welchen Produkten wie viel Umsatz entsteht. Eine Zeile der Faktentabelle ist deshalb eine Bestellposition.

```mermaid
erDiagram
    DIM_CUSTOMER ||--o{ FACT_ORDER_ITEM : "Kunde"
    DIM_PRODUCT  ||--o{ FACT_ORDER_ITEM : "Produkt"
    DIM_VENDOR   ||--o{ FACT_ORDER_ITEM : "Händler"
    DIM_TIME     ||--o{ FACT_ORDER_ITEM : "Zeit"
    FACT_ORDER_ITEM {
        int order_item_id PK
        int order_id
        int customer_key FK
        int product_key FK
        int vendor_key FK
        int time_key FK
        int quantity
        int unit_price_cent
        int revenue_cent
    }
    DIM_TIME {
        int time_key PK
        timestamp order_hour
        date order_date
        smallint year
        smallint month
        smallint hour_of_day
    }
```

Alle Tabellen erben `insertdate` und `insertsource` von einer gemeinsamen Tabelle `load_info`. So sieht man bei jedem Datensatz, wann und aus welcher Quelle er geladen wurde, ohne die Spalten in jeder Tabelle zu wiederholen. Schema und Tabellen: [`sql/02_dwh_marktplatz.sql`](sql/02_dwh_marktplatz.sql)

## ETL mit KNIME

Vereinfachter Ablauf des Workflows, der die Bestellpositionen ins Data Warehouse lädt:

```mermaid
flowchart LR
    A[CSV Reader] --> B[String to Date/Time]
    B --> C[Math Formula und<br/>Double to Integer<br/>Euro in Cent]
    C --> D[Joiner]
    D --> E[Column Filter<br/>und Renamer]
    E --> F[Constant Value Column<br/>insertsource = csv]
    F --> G[(DB Insert<br/>PostgreSQL)]
```

Ein zweiter Workflow lädt die Bestellungen so, dass ein erneuter Lauf bestehende Datensätze aktualisiert, statt sie doppelt anzulegen (DB Merge). Workflows lassen sich außerdem ohne Oberfläche über die Kommandozeile starten. Im Praktikum haben wir dabei den Namen der Ausgabedatei als Variable übergeben.

## Views und Berechtigungen

Daten des laufenden Monats ändern sich noch häufig, abgeschlossene Monate nicht mehr. Deshalb gibt es eine normale View für den laufenden Monat und eine Materialized View für alle abgeschlossenen Monate, die zu Monatsbeginn einmal aktualisiert wird: [`sql/03_views.sql`](sql/03_views.sql)

| Rolle | Darf |
|---|---|
| reporter_current | den laufenden Monat lesen |
| reporter_all | die abgeschlossenen Monate lesen |
| updater | Dimensionen und Fakten lesen, einfügen, ändern (ETL) |
| maintenance | alles, inklusive Aktualisieren der Materialized View |

Umsetzung: [`sql/04_rollen.sql`](sql/04_rollen.sql)

## Auswertungen

[`sql/05_auswertungen.sql`](sql/05_auswertungen.sql) beantwortet die Fragen der Geschäftsleitung: Käufe nach Kunde, Produkt, Händler und Stunde, Umsatz je Produkt, die fünf größten Bestellungen und die mittlere Zahl der Bestellungen je Tageszeit. Die ABC-Analyse haben wir im Praktikum in LibreOffice Calc gemacht, hier steht sie zusätzlich als SQL.

Das Star-Schema für die Schuhpreise und die Abfrage zur größten Preisspanne je Marke: [`sql/01_dwh_schuhpreise.sql`](sql/01_dwh_schuhpreise.sql)

## Was ich heute anders mache

- **Eigene Dimensionen statt IDs in der Faktentabelle.** Unser erster Entwurf für den Marktplatz hatte Kunde, Produkt und Händler nur als IDs in der Faktentabelle. Für dieses Repo habe ich das Schema mit eigenen Dimensionen und künstlichen Schlüsseln überarbeitet.
- **Kennzahlen direkt im Modell.** Der Umsatz steht jetzt als berechnete Spalte (Menge mal Preis in Cent) in der Faktentabelle, damit jede Auswertung dieselbe Definition nutzt.
- **Ergebnisse gegen die Quelle prüfen.** Summen und Zeilenzahlen nach jedem Laden mit den Quelldaten abgleichen, bevor sie in einen Bericht gehen.
- **Ladestrecken als Code.** KNIME eignet sich gut zum Lernen. In Projekten würde ich Ladestrecken heute eher in Python oder SQL mit Tests schreiben, damit sie versioniert und nachvollziehbar sind.

## Ausführen

Die Skripte laufen auf PostgreSQL 12 oder neuer, in der Reihenfolge der Dateinamen:

```bash
createdb bi
for f in sql/0*.sql; do psql -d bi -f "$f"; done
```
