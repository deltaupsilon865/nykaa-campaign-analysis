select * 
from nykaa_campaign_data;

-- avg scores

select Campaign_Type, 
avg(Revenue) as avg_revenue
from nykaa_campaign_data
group by Campaign_Type 
order by Campaign_Type desc;

select Target_Audience, 
avg(Revenue) as avg_revenue
from nykaa_campaign_data
group by Target_Audience 
order by avg_revenue desc;

-- overview 

select Target_Audience, 
Campaign_Type,
avg(revenue) as avg_revenue, 
sum(Revenue) as total_revenue, 
max(Revenue) as max_revenue,
min(Revenue) as min_revenue
from nykaa_campaign_data
group by Target_Audience, Campaign_Type
order by Target_Audience, total_revenue desc; 

-- campaigns with highest roi

with campaign_roi as (
select Campaign_Type,
Target_Audience, 
avg(ROI) as avg_roi,
avg(revenue) as avg_revenue
from nykaa_campaign_data
group by Campaign_Type, Target_Audience
)
select * 
from campaign_roi
where avg_roi >= 2.65
order by avg_roi desc;

-- funnel analysis n metrics
select Target_Audience, 
Campaign_Type, 
avg(Clicks/Impressions)*100 as avg_CTR, 
avg(Conversions/Leads)*100 as avg_lead_conversion_rate,
avg(Conversions/Clicks)*100 as avg_conversion_rate, 
avg(Acquisition_Cost/Conversions)*100 as avg_CAC, 
avg(Revenue/Acquisition_Cost)*100 as avg_ROAS
from nykaa_campaign_data
group by Target_Audience, Campaign_Type
order by Target_Audience asc;



select
Campaign_ID, 
Customer_Segment,
Revenue,
max(Revenue) over(partition by Customer_Segment) as max_revenue,
max(Revenue) over(partition by Customer_Segment) - Revenue as revenue_gap
from nykaa_campaign_data;


-- business metrics 

select Target_Audience, 
Campaign_Type, 
round(
(sum(Revenue)/sum(Conversions))
,2) as value_per_acquisition
from nykaa_campaign_data
group by Target_Audience, Campaign_Type
order by Target_Audience, value_per_acquisition desc; 

select Target_Audience, 
Campaign_Type, 
round((avg(Acquisition_Cost/Conversions)*100), 2) as avg_CAC, 
round((avg(Revenue/Acquisition_Cost)*100),2) as avg_ROAS
from nykaa_campaign_data
group by Target_Audience, Campaign_Type
order by Target_Audience, avg_CAC asc;

select 
Campaign_Type,
`Date`,
sum(Revenue) OVER(order by `Date`) as Cumulative_Revenue
from nykaa_campaign_data; 

with segment_wise_revenue as (
select `Date`, 
Customer_Segment, 
sum(Revenue) as daily_revenue
from nykaa_campaign_data
group by `Date`, Customer_Segment
) 
select *,
sum(daily_revenue) over(partition by Customer_Segment 
order by `Date`
) as cumulative_revenue
from segment_wise_revenue
order by Customer_Segment, `Date`;


with ranked as (
select 
Campaign_Type, 
Channel_Used, 
avg(ROI) as avg_roi, 
rank() over(
partition by Campaign_Type
order by avg(ROI) desc
) as rnk
from nykaa_campaign_data
group by Campaign_Type, Channel_Used
)
select *
from ranked
where rnk>=1;

select
Customer_Segment,
avg(Revenue) as avg_revenue,
dense_rank() over(
order by avg(Revenue) desc
) as dense_rank_revenue
from nykaa_campaign_data
group by Customer_Segment;

select 
Campaign_Type,
Customer_Segment, 
round(avg(Acquisition_Cost),2) as avg_acq_cost,
round(avg(Engagement_Score), 2) as avg_engagement,
round((avg(Engagement_Score))/(avg(Acquisition_Cost)),2) as engagement_eff
from nykaa_campaign_data
group by Campaign_Type, Customer_Segment
order by engagement_eff desc;

with ranked_campaign as (
select 
Campaign_ID,
Campaign_Type, 
Customer_Segment,
`Language`,
ROI, 
rank() over(
partition by
Campaign_Type, 
Customer_Segment,
`Language`
order by ROI desc
) as rnk
from nykaa_campaign_data
)
select * 
from ranked_campaign
where rnk>=1
order by Campaign_Type, Customer_Segment, rnk asc;

select 
Campaign_ID,
Campaign_Type, 
Customer_Segment, 
round(
((((Clicks)/(Impressions))*((Conversions)/(Impressions))*(ROI))/((Acquisition_Cost)/(Conversions))),
4)
as campaign_efficiency
from nykaa_campaign_data
order by campaign_efficiency desc;

with campaign_summary as (
    select
        Customer_Segment,
        Language,
        Campaign_Type,
        AVG(Revenue) AS avg_revenue,
        AVG(ROI) AS avg_roi,
        AVG(Conversions * 1.0 / NULLIF(Clicks,0)) AS avg_conversion_rate
    from nykaa_campaign_data
    group by
        Customer_Segment,
        Language,
        Campaign_Type
)

select
    a.Customer_Segment,
    a.Language,

    a.Campaign_Type as Current_Campaign,
    ROUND(a.avg_roi,2) as Current_ROI,

    b.Campaign_Type as Best_Campaign,
    ROUND(b.avg_roi,2) as Best_ROI,

    ROUND(b.avg_roi-a.avg_roi,2) as ROI_Gap,

    ROUND(b.avg_revenue-a.avg_revenue,2) as Revenue_Opportunity

from campaign_summary a

inner join campaign_summary b
on a.Customer_Segment = b.Customer_Segment
and a.Language = b.Language
and b.avg_roi > a.avg_roi

order by
Customer_Segment,
Language,
ROI_Gap desc;
















