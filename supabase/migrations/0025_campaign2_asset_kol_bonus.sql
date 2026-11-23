-- 0025 — Lumus 2027: thêm Campaign 2 Asset (Video/TVC) + dòng dự phòng
-- Thưởng biến đổi KOL (Zac duyệt thêm 23/11/2026).
--
-- 1) "Campaign 2 Asset — Video / TVC": ngân sách chương trình Campaign 2,
--    200.000.000đ ở T10/2027 (chi sản xuất tư liệu truyền thông Campaign 2
--    theo draft Lumus). Chi phí thuần, không sinh phễu — cùng cách ghi
--    như Campaign 2 Booster (migration 0024).
--
-- 2) "Thưởng biến đổi KOL (dự phòng)": dòng DỰ PHÒNG riêng ngoài ngân sách
--    cố định, theo đúng draft (draft tách ngân sách cố định $107.764,90 và
--    all-in $133.068,74; thưởng gồm Đợt 1 $8.342,30 + Đợt 2 $16.961,54 =
--    $25.303,84 = 657.899.840đ theo tháng, quy đổi 26.000đ/$). Kênh này
--    không có tỉ lệ/CPR nên forecast = 0; nó chỉ cộng vào tổng chi khi
--    xem all-in. Ngân sách theo tháng (VNĐ):
--    T1 6.000.020 · T2 8.199.880 · T3 14.499.940 · T4 25.699.960
--    T5 35.400.040 · T6 50.099.920 · T7 60.799.960 · T8 71.500.000
--    T9 80.200.120 · T10 91.999.960 · T11 108.500.080 · T12 104.999.960
--
-- Cách làm: clone benchmark của Referral (xoá mọi tỉ lệ/đơn giá) cho cả
-- 2 kênh; plan rows clone từ 1 dòng Referral mẫu, tháng + ngân sách lấy
-- theo bảng giá trị dưới đây, phase_id tra theo tháng trong bảng phases.
-- Chạy lại an toàn (guard NOT EXISTS).
--
-- Cách chạy: Supabase Dashboard > SQL Editor (project
-- sava-marketing-workspace), dán toàn bộ file và Run.

-- ===== 1. BENCHMARKS =====
insert into public.benchmarks (
  workspace_id, brand_id, segment, channel, channel_group, unit_price,
  currency, output_per_unit, view_to_visit, visit_to_signup, signup_to_first,
  first_to_paid, paid_to_b2b, lead_to_account, demo_to_account,
  visit_to_freemium, freemium_to_paid, cost_per_result, direct_budget,
  confidence, source
)
select
  b.workspace_id, b.brand_id, 'b2c', 'Campaign 2 Asset — Video / TVC',
  b.channel_group, null, 'VND', null, null, null, null, null, null, null,
  null, null, null, '{}'::jsonb, true, 'B — theo draft',
  'Ngân sách chương trình Campaign 2 (draft Lumus, Zac duyệt 23/11/2026): sản xuất Video/TVC cho Campaign 2, 200trđ ở T10/2027; chi phí thuần, không sinh phễu.'
from public.benchmarks b
where b.channel = 'Referral'
  and b.brand_id = (select id from public.brands where name ilike '%Lumus%' order by created_at limit 1)
  and b.archived_at is null
  and not exists (
    select 1 from public.benchmarks x
    where x.channel = 'Campaign 2 Asset — Video / TVC'
      and x.brand_id = b.brand_id and x.archived_at is null
  )
limit 1;

insert into public.benchmarks (
  workspace_id, brand_id, segment, channel, channel_group, unit_price,
  currency, output_per_unit, view_to_visit, visit_to_signup, signup_to_first,
  first_to_paid, paid_to_b2b, lead_to_account, demo_to_account,
  visit_to_freemium, freemium_to_paid, cost_per_result, direct_budget,
  confidence, source
)
select
  b.workspace_id, b.brand_id, 'b2c', 'Thưởng biến đổi KOL (dự phòng)',
  b.channel_group, null, 'VND', null, null, null, null, null, null, null,
  null, null, null, '{}'::jsonb, true, 'B — theo draft',
  'Dòng DỰ PHÒNG ngoài ngân sách cố định (draft Lumus, Zac duyệt 23/11/2026): thưởng biến đổi KOL Đợt 1 $8.342,30 + Đợt 2 $16.961,54 = $25.303,84 = 657.899.840đ/năm theo tháng; chỉ chi khi KOL đạt chỉ tiêu; không sinh phễu.'
from public.benchmarks b
where b.channel = 'Referral'
  and b.brand_id = (select id from public.brands where name ilike '%Lumus%' order by created_at limit 1)
  and b.archived_at is null
  and not exists (
    select 1 from public.benchmarks x
    where x.channel = 'Thưởng biến đổi KOL (dự phòng)'
      and x.brand_id = b.brand_id and x.archived_at is null
  )
limit 1;

-- ===== 2. PLAN ROWS =====
-- Template: 1 dòng Referral bất kỳ của Brand Lumus.
-- Asset: chỉ T10/2027, 200.000.000đ.
insert into public.plan_rows (
  workspace_id, brand_id, segment, month, channel, channel_group, unit,
  qty, audience, b2b_split_pct, unit_price, budget, objective, phase_id,
  campaign_id, activity_id
)
select
  t.workspace_id, t.brand_id, t.segment, '2027-10',
  'Campaign 2 Asset — Video / TVC', t.channel_group, 'Gói', 1,
  t.audience, null, null, 200000000, null,
  (select p.id from public.phases p
   where p.brand_id = t.brand_id and p.start_month <= '2027-10'
     and p.end_month >= '2027-10'
   order by p.start_month limit 1),
  null, null
from (
  select * from public.plan_rows
  where channel = 'Referral'
    and brand_id = (select id from public.brands where name ilike '%Lumus%' order by created_at limit 1)
    and archived_at is null
  order by created_at limit 1
) t
where not exists (
  select 1 from public.plan_rows x
  where x.channel = 'Campaign 2 Asset — Video / TVC'
    and x.month = '2027-10' and x.brand_id = t.brand_id
    and x.archived_at is null
);

-- Thưởng KOL: 12 tháng theo bảng giá trị (tháng, ngân sách VNĐ).
insert into public.plan_rows (
  workspace_id, brand_id, segment, month, channel, channel_group, unit,
  qty, audience, b2b_split_pct, unit_price, budget, objective, phase_id,
  campaign_id, activity_id
)
select
  t.workspace_id, t.brand_id, t.segment, m.month,
  'Thưởng biến đổi KOL (dự phòng)', t.channel_group, 'Tháng', 1,
  t.audience, null, null, m.budget, null,
  (select p.id from public.phases p
   where p.brand_id = t.brand_id and p.start_month <= m.month
     and p.end_month >= m.month
   order by p.start_month limit 1),
  null, null
from (
  select * from public.plan_rows
  where channel = 'Referral'
    and brand_id = (select id from public.brands where name ilike '%Lumus%' order by created_at limit 1)
    and archived_at is null
  order by created_at limit 1
) t
join (values
  ('2027-01', 6000020), ('2027-02', 8199880), ('2027-03', 14499940),
  ('2027-04', 25699960), ('2027-05', 35400040), ('2027-06', 50099920),
  ('2027-07', 60799960), ('2027-08', 71500000), ('2027-09', 80200120),
  ('2027-10', 91999960), ('2027-11', 108500080), ('2027-12', 104999960)
) as m(month, budget) on true
where not exists (
  select 1 from public.plan_rows x
  where x.channel = 'Thưởng biến đổi KOL (dự phòng)'
    and x.month = m.month and x.brand_id = t.brand_id
    and x.archived_at is null
);

-- ===== KIỂM TRA SAU =====
select channel, segment, direct_budget, cost_per_result
from public.benchmarks
where channel in ('Campaign 2 Asset — Video / TVC', 'Thưởng biến đổi KOL (dự phòng)')
  and archived_at is null
order by channel;

select channel, month, qty, unit_price, budget
from public.plan_rows
where channel in ('Campaign 2 Asset — Video / TVC', 'Thưởng biến đổi KOL (dự phòng)')
  and archived_at is null
order by channel, month;

select channel, sum(budget) as tong_nam
from public.plan_rows
where channel in ('Campaign 2 Asset — Video / TVC', 'Thưởng biến đổi KOL (dự phòng)')
  and archived_at is null
group by channel
order by channel;
