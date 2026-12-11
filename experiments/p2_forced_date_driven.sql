-- Supplementary P2 measurement: forced date-driven join order with a covering (cal_date, available) index.
-- Not part of run_experiments.py. Run once on 2026-12-09 after the main suite; single run, not a median.
-- Output captured in results/experiments/plans/P2__supplementary_forced_date_driven.txt
-- Usage: mysql -u dsci -pdsci551 airbnb_la < experiments/p2_forced_date_driven.sql

ALTER TABLE calendar ADD INDEX xp_date_avail (cal_date, available);

-- Q4, all neighbourhoods: force calendar -> listing -> neighbourhood, driven by the covering date index
EXPLAIN ANALYZE
SELECT /*+ JOIN_ORDER(c, l, n) INDEX(c xp_date_avail) */ n.name, COUNT(*) AS listings_marked_available
FROM calendar c JOIN listing l ON l.listing_id = c.listing_id
JOIN neighbourhood n ON n.neighbourhood_id = l.neighbourhood_id
WHERE c.cal_date = '2026-12-31' AND c.available = 1
GROUP BY n.name ORDER BY listings_marked_available DESC;

-- Q4b, one neighbourhood (Venice), same forced plan
EXPLAIN ANALYZE
SELECT /*+ JOIN_ORDER(c, l, n) INDEX(c xp_date_avail) */ n.name, COUNT(*) AS listings_marked_available
FROM calendar c JOIN listing l ON l.listing_id = c.listing_id
JOIN neighbourhood n ON n.neighbourhood_id = l.neighbourhood_id
WHERE c.cal_date = '2026-12-31' AND c.available = 1 AND n.name = 'Venice'
GROUP BY n.name;

-- Restore the baseline design
ALTER TABLE calendar DROP INDEX xp_date_avail;
