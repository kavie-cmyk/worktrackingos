-- 0027 — Lumus 2027 (Base case): áp bộ chi phí MỚI của Ban Nguyễn
-- (Slack 24/11/2026, thay bảng 18/11; Zac duyệt cùng ngày: "base dùng
-- số bình quân, conservative để nguyên").
--
-- Ban gửi mức dùng BÌNH QUÂN (mức max $9,17/$32,01 chính là 260k/780k
-- đang dùng — giữ cho kịch bản xấu/Conservative, không đổi ở đây):
--   COGS Free       $0,77/user/tháng (token 0,55 + hạ tầng 0,22)
--   COGS Solo       $3,47/gói/tháng  (bình quân)
--   COGS Department $16,35/gói 3 người/tháng (bình quân)
--   Fixed cost      689,7tr/tháng = 670,7 + 19,0tr model/server đội ngũ
-- Quy đổi theo tỷ giá Ban dùng 26.500đ/$:
--   Free 20.405đ · Paid (Solo) 91.955đ · B2B (Department) 433.275đ
-- Áp cho cả 4 Phase của Brand Lumus. Giá bán giữ nguyên (390.000đ /
-- 1.170.000đ — theo tỷ giá 26.000 của mô hình).
--
-- Cách chạy: Supabase Dashboard > SQL Editor (project
-- sava-marketing-workspace), dán toàn bộ file và Run.

-- Kiểm tra TRƯỚC
select name, start_month, cogs_per_free_user, cogs_per_paid_user,
       cogs_per_b2b_account, fixed_cost
from public.phases
where brand_id = (select id from public.brands where name ilike '%Lumus%' order by created_at limit 1)
order by start_month;

update public.phases
set cogs_per_free_user = 20405,
    cogs_per_paid_user = 91955,
    cogs_per_b2b_account = 433275,
    fixed_cost = 689700000
where brand_id = (select id from public.brands where name ilike '%Lumus%' order by created_at limit 1);

-- Kiểm tra SAU
select name, start_month, cogs_per_free_user, cogs_per_paid_user,
       cogs_per_b2b_account, fixed_cost
from public.phases
where brand_id = (select id from public.brands where name ilike '%Lumus%' order by created_at limit 1)
order by start_month;
