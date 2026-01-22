use world_layoffs;

select * 
from layoffs_staging2;

-- step 1: start looking at total laid off
select max(total_laid_off), max(percentage_laid_off)
from layoffs_staging2; -- entire company got laid off

-- lets see which companies closed down or had the max laid off  %
select *
from layoffs_staging2
where percentage_laid_off = 1
order by total_laid_off desc;

-- lets look at funds raised in millions column
select *
from layoffs_staging2
where percentage_laid_off = 1
order by funds_raised_millions desc;


select company, sum(total_laid_off)
from layoffs_staging2
group by company 
order by 2 desc; -- 2 here stands for the new column in the results, the sum column

-- lets look at date range

select min(`date`), max(`date`)
from layoffs_staging2; -- data is from 11th March 2020 till 6th March 2023 (early start of covid 19 )

-- lets look at what industry got the most lay offs
select industry, sum(total_laid_off)
from layoffs_staging2
group by industry
order by 2 desc; -- results show that consumer and retail industries got hit hard the most; makes sense because stores were closing during covid19 lockdown

select *
from layoffs_staging2;

-- lets now look at the country column
select country, sum(total_laid_off)
from layoffs_staging2
group by country
order by 2 desc; -- uited states got hit the most, followed by india where tons of people lost their jobs

-- lets now look at lay offs by year

select year(`date`), sum(total_laid_off)
from layoffs_staging2
group by year(`date`)
order by 1 desc; -- 2022 was the worst year so far, however...2023 is going to surpass it since the recorded data is only for the first 3 months and its already almost as much as 2022's entire year

-- while looking at group by , lets look at nr of layoffs by stage
select stage, sum(total_laid_off)
from layoffs_staging2
group by stage
order by 2 desc; -- post ipo are google like big companies 


-- step 2: start looking at percentage laid off of the above stats

select company, avg(percentage_laid_off)
from layoffs_staging2
group by company 
order by 2 desc; -- look at average and not sums since we dont have company total employees data, but total laid off stats are better


-- step 3: lets look at proggression of lay offs; aka rolling sum...starting from earliest of layoffs to and rolling sum until the end

-- rolling totals of lay offs
-- lets do it by month

select substring(`date`,6,2) as month, sum(total_laid_off)
from layoffs_staging2
group by month;

select substring(`date`,1,7) as month, sum(total_laid_off)
from layoffs_staging2
group by month
order by 1 asc;

select substring(`date`,1,7) as month, sum(total_laid_off)
from layoffs_staging2
where substring(`date`,1,7) is not null
group by month
order by 1 asc;

-- use cte for rolling motnly layoffs

with rolling_total as
(
select substring(`date`,1,7) as `month`, sum(total_laid_off) as total_loff
from layoffs_staging2
where substring(`date`,1,7) is not null
group by `month`
order by 1 asc
)
select `month`, total_loff
,sum(total_loff) over(order by `month`) as Rolling_Total
from rolling_total; -- 2022 numbers started sky rocketing faster

-- lets now look at companies and how much they were laying off per year; so break down by year
select *
from layoffs_staging2;

select company, substring(`date`,1,4) as `year`, sum(total_laid_off) as total_loff
from layoffs_staging2
group by `year`, company 
order by 1 asc;

-- lets now use cte and turn the above query to a rolling over

with Rolling_layoffs_by_Year as
(
select company, substring(`date`,1,4) as `year`, sum(total_laid_off) as total_loff
from layoffs_staging2
group by `year`, company
having sum(total_laid_off) is not null 
order by 1 asc
)
select company, `year`, total_loff,
sum(total_loff) over(order by company) as rolling_total
from Rolling_layoffs_by_Year;

-- lets use year again and rank which year they laid off the most

select company, year(`date`) as `year`, sum(total_laid_off) as total_loff
from layoffs_staging2
group by `year`, company
having sum(total_laid_off) is not null 
order by 3 desc; -- some companies like microsoft let go of people in different years

-- for companies that laid off in different years, only use the highest laid of year 
with Company_year (company, years, total_laid_off) as
(
select company, year(`date`), sum(total_laid_off) 
from layoffs_staging2
group by company, year(`date`)
)
select *,
dense_rank() over(partition by years order by total_laid_off desc) as ranking
from Company_year
where years is not null
order by ranking;

-- filter by top 5 companies per year by adding another cte

with Company_year (company, years, total_laid_off) as
(
select company, year(`date`), sum(total_laid_off) 
from layoffs_staging2
group by company, year(`date`)
),
company_year_rank as
(
select *,
dense_rank() over(partition by years order by total_laid_off desc) as ranking
from Company_year
where years is not null
order by ranking
)
select *
from company_year_rank
where ranking <= 5; -- we have uber laying most people of in 2020, and also top 5 of that year 

-- we can also se the above query to cheack per month or per industry