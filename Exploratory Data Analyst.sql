-- Exploratory Data Analyst

select *
from layoffs_staging2;

select max(total_laid_off), max(percentage_laid_off) -- checking max total and percentage laid off from selected column
from layoffs_staging2;

select *     -- looking for any percentage laid off more than 1%, order by funds raised column descending
from layoffs_staging2
where percentage_laid_off = 1
order by funds_raised_millions desc;

select company, sum(total_laid_off)   -- checking total laid off for each company order by total laid off
from layoffs_staging2
group by company
order by 2 desc;

select min(`date`), max(`date`)  -- checking for oldest date and latest date in tables
from layoffs_staging2;

select country, sum(total_laid_off) -- checking for total laid off for each country
from layoffs_staging2
group by country
order by 2 desc;

select year(`date`), sum(total_laid_off) -- total laid off order by year of date
from layoffs_staging2
group by year(`date`)
order by 1 desc;

select stage, sum(total_laid_off) -- total laid off based on stage order by total laid off
from layoffs_staging2
group by stage
order by 2 desc;

select company, avg(total_laid_off) -- average of total laid off, order by total laid off
from layoffs_staging2
group by company
order by 2 desc;

select substring(`date`,1,7) as `Month`, sum(total_laid_off) -- checking for total laid off for each month, order by date
from layoffs_staging2
where substring(`date`,1,7) is not null
group by `Month`
order by 1 asc;

with Rolling_Total as ( 					-- using CTE to see laid off from each month with total laid off for the next month
select substring(`date`,1,7) as `Month`, sum(total_laid_off) as total
from layoffs_staging2
where substring(`date`,1,7) is not null
group by `Month`
order by 1 asc)
select `Month`, total, sum(total) over(order by `Month`) as rolling_total
from Rolling_Total;

select company, year(`date`), sum(total_laid_off) -- knowing total laid off for each company based on year 
from layoffs_staging2
group by company, year(`date`)
order by 3 desc;

-- ranking of which year company they laid off the most, group by each year and order by top 5

with company_each_year (company, years, total_laid_off) as  -- First CTE to make a group of company, years, and total laid off order by year
(
select company, year(`date`), sum(total_laid_off) 
from layoffs_staging2
group by company, year(`date`)
), 
company_year_rank as                              -- Second CTE for ranking the first cte
(select *, dense_rank() over(partition by years order by total_laid_off desc) ranking
from company_each_year
where years is not null
)
select * 
from company_year_rank
where ranking <= 5;