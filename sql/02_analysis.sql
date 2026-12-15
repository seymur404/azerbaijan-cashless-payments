-- Nağdsız ödənişlərin təhlili (SQLite)
-- Əvvəlcə 01_create_and_load.sql faylını icra edin.
-- Həcmlər milyon manatla, yalnız ölkə daxili əməliyyatlar.
-- COALESCE boş xananı 0 sayır: köhnə illərdə bəzi kanallar üzrə məlumat yoxdur.

-- Təkrarlanan hesablamaları bir yerdə saxlayan görünüş (VIEW).
-- payments_mln = köçürmələrsiz nağdsız ödənişlər; 2022-dən əvvəl NULL olur.
DROP VIEW IF EXISTS v_monthly;
CREATE VIEW v_monthly AS
SELECT
    month,
    substr(month, 1, 4) AS year,
    cash_atm_mln + COALESCE(cash_pos_mln, 0) AS cash_mln,
    COALESCE(noncash_atm_mln, 0) + COALESCE(noncash_pos_mln, 0)
        + COALESCE(online_mln, 0) + COALESCE(noncash_kiosk_mln, 0) AS noncash_mln,
    online_transfer_mln AS transfer_mln,
    COALESCE(noncash_atm_mln, 0) + COALESCE(noncash_pos_mln, 0)
        + COALESCE(online_mln, 0) + COALESCE(noncash_kiosk_mln, 0)
        - online_transfer_mln AS payments_mln
FROM card_transactions;

-- SUAL 1. Hər ilin oktyabrında nağdsız payı neçə faiz olub?
SELECT
    year,
    ROUND(100.0 * noncash_mln / (cash_mln + noncash_mln), 1) AS noncash_share_pct
FROM v_monthly
WHERE month LIKE '%-10-01'
ORDER BY year;

-- SUAL 2. İllər üzrə POS və onlayn ödənişlərin cəmi nə qədərdir?
-- HAVING natamam ili (2026) çıxarır.
SELECT
    substr(month, 1, 4) AS year,
    ROUND(SUM(noncash_pos_mln), 1) AS pos_mln,
    ROUND(SUM(online_mln), 1) AS online_mln
FROM card_transactions
GROUP BY substr(month, 1, 4)
HAVING COUNT(*) = 12
ORDER BY year;

-- SUAL 3. Onlayn həcmin neçə faizi kartdan karta köçürmədir?
SELECT
    substr(month, 1, 4) AS year,
    ROUND(100.0 * SUM(online_transfer_mln) / SUM(online_mln), 1) AS transfer_share_pct
FROM card_transactions
WHERE online_transfer_mln IS NOT NULL
GROUP BY substr(month, 1, 4)
ORDER BY year;

-- SUAL 4. Köçürmələri çıxsaq, nağdsız payı neçə olur?
SELECT
    month,
    ROUND(100.0 * noncash_mln / (cash_mln + noncash_mln), 1) AS noncash_share_pct,
    ROUND(100.0 * payments_mln / (cash_mln + payments_mln), 1) AS share_without_transfers_pct
FROM v_monthly
WHERE payments_mln IS NOT NULL
ORDER BY month;

-- SUAL 5. Ödənişlər və köçürmələr əvvəlki ilin eyni ayına nisbətən neçə faiz dəyişib?
-- LAG(..., 12) 12 sətir, yəni 12 ay əvvəlki dəyəri götürür.
WITH y AS (
    SELECT
        month,
        payments_mln,
        transfer_mln,
        LAG(payments_mln, 12) OVER (ORDER BY month) AS payments_prev,
        LAG(transfer_mln, 12) OVER (ORDER BY month) AS transfer_prev
    FROM v_monthly
    WHERE transfer_mln IS NOT NULL
)
SELECT
    month,
    ROUND(100.0 * (payments_mln / payments_prev - 1), 1) AS payments_yoy_pct,
    ROUND(100.0 * (transfer_mln / transfer_prev - 1), 1) AS transfer_yoy_pct
FROM y
WHERE payments_prev IS NOT NULL
ORDER BY month;

-- SUAL 6. Bakı və regionlarda POS-terminalların sayı necə artıb? (hər ilin oktyabrı)
SELECT
    substr(month, 1, 4) AS year,
    pos_baku,
    pos_regions,
    ROUND(100.0 * pos_regions / pos, 1) AS regions_share_pct
FROM terminals
WHERE month LIKE '%-10-01' AND month >= '2018'
ORDER BY year;

-- SUAL 7. Hansı regionda bankomat həcmi POS həcmindən neçə dəfə çoxdur?
SELECT
    region,
    ROUND(atm_volume_mln / pos_volume_mln, 1) AS atm_to_pos_ratio
FROM regions_2026_10
ORDER BY atm_volume_mln / pos_volume_mln DESC;

-- SUAL 8. Bir POS-terminala düşən aylıq dövriyyə nə qədərdir? (manat)
SELECT
    region,
    ROUND(pos_volume_mln * 1000000 / pos) AS azn_per_pos
FROM regions_2026_10
ORDER BY azn_per_pos DESC;

-- SUAL 9. Bir bankomata və bir POS-terminala ayda neçə əməliyyat düşür? (hər ilin oktyabrı)
SELECT
    c.month,
    ROUND((c.cash_atm_count_k + COALESCE(c.noncash_atm_count_k, 0)) * 1000 / t.atm) AS ops_per_atm,
    ROUND((c.noncash_pos_count_k + COALESCE(c.cash_pos_count_k, 0)) * 1000 / t.pos) AS ops_per_pos
FROM card_transactions AS c
JOIN terminals AS t ON t.month = c.month
WHERE c.month LIKE '%-10-01' AND c.month >= '2018'
ORDER BY c.month;

-- SUAL 10. Yanvar-oktyabr: artım ödənişlərdən, yoxsa köçürmələrdən gəlir?
-- Bir aya baxmaqdan etibarlıdır, çünki 10 ayın cəmini müqayisə edir.
SELECT
    year,
    ROUND(SUM(cash_mln), 0) AS cash_mln,
    ROUND(SUM(payments_mln), 0) AS payments_mln,
    ROUND(SUM(transfer_mln), 0) AS transfer_mln,
    ROUND(100.0 * SUM(noncash_mln) / SUM(cash_mln + noncash_mln), 1) AS noncash_share_pct,
    ROUND(100.0 * SUM(payments_mln) / SUM(cash_mln + payments_mln), 1) AS share_without_transfers_pct
FROM v_monthly
WHERE transfer_mln IS NOT NULL AND substr(month, 6, 2) <= '10'
GROUP BY year
ORDER BY year;
