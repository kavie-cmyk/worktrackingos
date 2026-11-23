-- 0026 — Lumus 2027: Free churn Phase Preparation = 30% (Zac chốt 23/11/2026).
--
-- Zac xác nhận bộ churn chuẩn: Free churn phase đầu 30% rồi giảm dần qua
-- các phase sau (File 1 đang để 30 / 28 / 26 / 25); Paid churn 10% và
-- B2B churn 7% giữ đều qua các kỳ. File 1 trước đó để Free churn
-- Preparation = 7% (lệch) — đã sửa ở File 1 cùng ngày; migration này sửa
-- phía app cho khớp. Chỉ động vào free_churn_rate của phase bắt đầu
-- 2027-01 (Preparation) của Brand Lumus.
--
-- Cách chạy: Supabase Dashboard > SQL Editor (project
-- sava-marketing-workspace), dán toàn bộ file và Run.

-- Kiểm tra TRƯỚC
select name, start_month, free_churn_rate, paid_churn_rate, b2b_churn_rate
from public.phases
where brand_id = (select id from public.brands where name ilike '%Lumus%' order by created_at limit 1)
order by start_month;

update public.phases
set free_churn_rate = 0.30
where brand_id = (select id from public.brands where name ilike '%Lumus%' order by created_at limit 1)
  and start_month = '2027-01';

-- Kiểm tra SAU
select name, start_month, free_churn_rate, paid_churn_rate, b2b_churn_rate
from public.phases
where brand_id = (select id from public.brands where name ilike '%Lumus%' order by created_at limit 1)
order by start_month;
