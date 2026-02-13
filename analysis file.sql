SELECT * FROM `empyrean-maxim-457912-r9.mydata.User_events` LIMIT 1000;


-- define sales funnel and the different stages

with funnel_stages as (
  select
    count(distinct case when event_type="page_view" then user_id end) as Stage_1_views,
    count(distinct case when event_type="add_to_cart" then user_id end) as Stage_2_cart,
    count(distinct case when event_type="checkout_start" then user_id end) as Stage_3_checkout,
    count(distinct case when event_type="payment_info" then user_id end) as Stage_4_payment,
    count(distinct case when event_type="purchase" then user_id end) as Stage_5_purchase   
  from `empyrean-maxim-457912-r9.mydata.User_events`
  where event_date >= TIMESTAMP(DATE_SUB(CURRENT_DATE(),INTERVAL 30 DAY))
)

SELECT   * from funnel_stages;

-- conversion rates through the funnel

with funnel_stages as (
  select
    count(distinct case when event_type="page_view" then user_id end) as Stage_1_views,
    count(distinct case when event_type="add_to_cart" then user_id end) as Stage_2_cart,
    count(distinct case when event_type="checkout_start" then user_id end) as Stage_3_checkout,
    count(distinct case when event_type="payment_info" then user_id end) as Stage_4_payment,
    count(distinct case when event_type="purchase" then user_id end) as Stage_5_purchase   
  from `empyrean-maxim-457912-r9.mydata.User_events`
  where event_date >= TIMESTAMP(DATE_SUB(CURRENT_DATE(),INTERVAL 30 DAY))
)

SELECT   
  Stage_1_views,
  Stage_2_cart,
  round(Stage_2_cart*100/Stage_1_views) as view_to_cart_rate,

  Stage_3_checkout,
  round(Stage_3_checkout*100/Stage_2_cart) as cart_to_checkout_rate,

  Stage_4_payment,
  round(Stage_4_payment*100/Stage_3_checkout) as checkout_to_payment_rate,

  Stage_5_purchase,
  round(Stage_5_purchase*100/Stage_4_payment) as payment_to_purchase_rate,

  round(Stage_5_purchase*100/Stage_1_views) as overall_conversion_rate

from funnel_stages;


-- funnel by source

with source_funnel as (
  select
  traffic_source,
    count(distinct case when event_type="page_view" then user_id end) as views,
    count(distinct case when event_type="add_to_cart" then user_id end) as carts,
    count(distinct case when event_type="purchase" then user_id end) as purchases   
  from `empyrean-maxim-457912-r9.mydata.User_events`
  where event_date >= TIMESTAMP(DATE_SUB(CURRENT_DATE(),INTERVAL 30 DAY))
  group by traffic_source

)
select
  traffic_source,
  views,
  carts,
  purchases,
  round(carts*100/views) as cart_conversion_rate,
  round(purchases*100/carts) as cart_to_purchase_conversion_rate,  
  round(purchases*100/views) as view_to_purchase_conversion_rate
from source_funnel
order by purchases DESC;

-- time to conversion analysis

with user_journey as (
  select
  user_id,
    min(case when event_type="page_view" then event_date end) as views_time,
    min(case when event_type="add_to_cart" then event_date end) as carts_time,
    min(case when event_type="purchase" then event_date end) as purchases_time   
  from `empyrean-maxim-457912-r9.mydata.User_events`
  where event_date >= TIMESTAMP(DATE_SUB(CURRENT_DATE(),INTERVAL 30 DAY))
  group by user_id
  having min(case when event_type="purchase" then event_date end) is not null
)
select
  count(*) as converted_users,
  round(avg(timestamp_diff(carts_time,views_time,minute)),2) as avg_view_to_cart_minutes,
  round(avg(timestamp_diff(purchases_time,carts_time,minute)),2) as avg_cart_to_purchase_minutes,
  round(avg(timestamp_diff(purchases_time,views_time,minute)),2) as avg_total_jurney_minutes
from user_journey;


-- revenue funnel analysis


with funnel_revenue as (
  select
    count(distinct case when event_type="page_view" then user_id end) as total_visitors,
    count(distinct case when event_type="purchase" then user_id end) as total_buyers,
    sum(case when event_type="purchase" then amount end) as total_revenue,
    count(case when event_type="purchase" then 1 end) as total_orders     
  from `empyrean-maxim-457912-r9.mydata.User_events`
  where event_date >= TIMESTAMP(DATE_SUB(CURRENT_DATE(),INTERVAL 30 DAY))
)

select
  total_visitors,
  total_buyers,
  total_orders,
  total_revenue,
  total_revenue/total_orders as avg_order_values,
  total_revenue/total_buyers as revenue_per_buyer,
  total_revenue/total_visitors as revenue_per_visitors,
from funnel_revenue;
  








