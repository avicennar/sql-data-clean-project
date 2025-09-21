-- DATA CLEANING

use world_layoffs;

select * from layoffs;

-- 1. Remove duplicate if any
-- 2. Standardize the data
-- 3. Null or blank values
-- 4. Remove any columns unnecessary (depends on situation and consideration)

-- Make sure to NOT QUERRY THE RAW DATA, better copy and make a new table based on raw data and you can do whatever you want with the copied table

create table layoffs_staging -- copy the table header
like layoffs;

select * from layoffs_staging; -- check the copied table, prepare to insert the raw data into copied table

insert layoffs_staging -- insert all the data into copied table
select * from layoffs; 

select *,   -- create partition for row number, to check if there is a duplicate indicated with count of row > 1
row_number() over(partition by company, industry, total_laid_off, percentage_laid_off, `date`) as row_num
from layoffs_staging;

with duplicate_cte as  -- Checking if there any duplicate using CTE WITH
(
select *,
row_number() over(partition by company, location , industry, total_laid_off, percentage_laid_off, `date`, stage, country, funds_raised_millions) as row_num
from layoffs_staging
)
select * from duplicate_cte
where row_num > 1;

CREATE TABLE `layoffs_staging2` (  -- from copied table, we can see that definition in some column are not supposed to be (date as string)
  `company` text,    -- i create the 2nd table for the real data clean
  `location` text,   -- this is the copied table structure from raw data
  `industry` text,
  `total_laid_off` int DEFAULT NULL,
  `percentage_laid_off` text,
  `date` text,
  `stage` text,
  `country` text,
  `funds_raised_millions` int DEFAULT NULL,
  `row_num` INT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

select * from layoffs_staging2;  -- checking the 2nd table 

insert into layoffs_staging2 -- insert data from layoff_staging to layoffs_staging2
select *,
row_number() over(
partition by company, location , industry, total_laid_off, percentage_laid_off, `date`, stage, country, funds_raised_millions) as row_num
from layoffs_staging;

select * from layoffs_staging2 -- to see duplicate data which shown by number of row if more than 1 
where row_num > 1;

delete from layoffs_staging2 -- delete duplicate data based on row count more than 1
where row_num > 1;

-- Standardizing Data

select company, (trim(company)) -- trim data to remove extra space
from layoffs_staging2;

update layoffs_staging2 -- update the result of trim into the table
set company = trim(company);

select distinct industry -- checking duplicates, null, lookalike data
from layoffs_staging2
order by 1;

select *  -- found the lookalike data in industry
from layoffs_staging2
where industry like 'Crypto%';

update layoffs_staging2 -- update industry column and make Crypto% all same
set industry = 'Crypto'
where industry like 'Crypto%';

select distinct country -- checking duplicates in country, found united states had a dot and need to remove it
from layoffs_staging2
order by 1;

select distinct country, trim(trailing '.' from country) -- check and trim using trailing to remove the dot
from layoffs_staging2
order by 1;

update layoffs_staging2 -- update the United States from having dot and remove the dot 
set country = trim(trailing '.' from country)
where country like 'United States%';

select `date`,  -- date in table valued as text or string, change into date and update as we want
str_to_date(`date`, '%m/%d/%Y')
from layoffs_staging2;

update layoffs_staging2 -- update the date column and make it all same
set `date` = str_to_date(`date`, '%m/%d/%Y');

select `date` -- check if the update was clean enough
from layoffs_staging2
order by 1;

alter table layoffs_staging2 -- modify the date column from string to date
modify column `date` date;

select * -- check the selected column to see about the null inside the column to determine wether i do something about it or not
from layoffs_staging2
where total_laid_off is null
and percentage_laid_off is null;

select * -- check industry column for empty row
from layoffs_staging2
where industry is null
or industry = '';

select * -- check company airbn because it has null in column industry, found that there are another column that had string in industry
from layoffs_staging2
where company = 'Airbnb';

select t1.industry, t2.industry -- check the table for company industry column to see empty row
from layoffs_staging2 as t1
join layoffs_staging2 as t2
	on t1.company = t2.company
where (t1.industry is null or t1.industry = '')
and t2.industry is not null;

update layoffs_staging2 as t1 -- update the table for company and industry with specific condition but failed
join layoffs_staging2 as t2
	on t1.company = t2.company
set  t1.industry = t2.industry
where (t1.industry is null or t1.industry = '')
and t2.industry is not null;

update layoffs_staging2 -- before, the industry column are blank and the querry doesnt run, change the blank into null make it works
set industry = null
where industry = '';

update layoffs_staging2 as t1 -- update the table for company and industry column 
join layoffs_staging2 as t2
	on t1.company = t2.company
set  t1.industry = t2.industry
where t1.industry is null
and t2.industry is not null;

select *  -- checking the null from industry column
from layoffs_staging2
where industry is null;

select * -- checking if the null in the selected column are hindrance or not
from layoffs_staging2
where total_laid_off is null
and percentage_laid_off is null;

delete -- remove the null from selected column after checking the data is not usable
from layoffs_staging2
where total_laid_off is null
and percentage_laid_off is null;

select * from layoffs_staging2; -- check the full table

alter table layoffs_staging2 -- drop row num from previous checking duplicate
drop column row_num;

select * from layoffs_staging2; -- last check table

-- Data Cleaning is done --