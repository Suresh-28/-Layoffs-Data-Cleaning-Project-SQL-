
select *
from layoffs;

#step1 remove duplicates
#step2 standarized the data (finding issues and fixing)
#step3 null values or blank values
#step4 remove any columns






#-------------------step1 remove duplicates-------------------------------------#


create table layoffs_stagging		#creating copy table 
Like layoffs;

select * 
from layoffs_stagging;				#verifying table create

insert layoffs_stagging
select *							#Inserting values from raw table
from layoffs;

select *							#Verifying copy table
from layoffs_stagging;


select *,
row_number() over(partition by company,industry,total_laid_off,percentage_laid_off,'date')as row_num
from layoffs_stagging; 					#assigning row_num to the copy table

select  *							#verifying row_num
from layoffs_stagging;


with duplicate_cte as
(
select *,
row_number() over(partition by company,industry,total_laid_off,percentage_laid_off,'date')as row_num
from layoffs_stagging
)									#creating cte and filtering row_num
select *
from duplicate_cte
where row_num > 1 ;

select *
from layoffs_stagging				#checking random row to check duplication
where company = 'Cerebral';



with duplicate_cte as
(
select *,
row_number() over(partition by company,industry,total_laid_off,percentage_laid_off,'date')as row_num
from layoffs_stagging
)									#Trying to delete where row_num > 1
delete 
from duplicate_cte
where row_num > 1 ;



CREATE TABLE `layoffs_stagging2` (
  `company` text,
  `location` text,
  `industry` text,
  `total_laid_off` int DEFAULT NULL,				#creating table with create statement as layoffs_stagging2
  `percentage_laid_off` text,
  `date` text,
  `stage` text,
  `country` text,
  `funds_raised_millions` int DEFAULT NULL,
  `row_num` INT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
select *
from layoffs_stagging2;
													#inserting values form layoffs_stagging to layoffs_stagging2
                                                    #table
insert into layoffs_stagging2
select *,									
row_number() over(partition by company,industry,total_laid_off,percentage_laid_off,'date')as row_num
from layoffs_stagging;

select *
from layoffs_stagging2							#filtering layoffs_stagging2 table with row_num
where row_num > 1;

delete 
from layoffs_stagging2							#deleting row_num > 1
where row_num > 1;

select *										#verifying duplicates are deleted
from layoffs_stagging2;



#-------------------------step2 standarized the data (finding issues and fixing)---------------#

select distinct company
from layoffs_stagging2;							# checking distinct comapanies

update layoffs_stagging2
set company = trim(company);                    # updating comapnies with trim

select distinct company
from layoffs_stagging2;                         #verifying company values

select distinct industry
from layoffs_stagging2                          #ordering the comapanies
order by 1;

select *
from layoffs_stagging2							#filtering industry with like function
where industry like "cry%" ;

UPDATE layoffs_stagging2 lay2
JOIN layoffs_stagging lay1 
  ON lay2.total_laid_off = lay1.total_laid_off   #updating the industru colum from original data because i modified whole data as crypto industry
SET lay2.industry = lay1.industry;



select distinct industry
from layoffs_stagging2 							#selcting the unique industry values
order by 1;

update layoffs_stagging2
set industry = 'Crypto'							#updating the crypto industry with using like function
where industry like 'cry%';

select distinct industry
from layoffs_stagging2;							#verifying the industry values

select distinct location
from layoffs_stagging2            				#selcting the location with order
order by 1;

select distinct country
from layoffs_stagging2							#selecting the country with order
order by 1;

select distinct country
from layoffs_stagging2							#selecting the country with like function
where country like "united%" ;

update layoffs_stagging2
set country = trim(trailing '.' from country)			#updating the country with trim find with like
where country like 'united states%' ;


select `date` ,
STR_TO_DATE(`date`,'%d/%m/%Y')
from layoffs_stagging2;							#modifing the date format using str_to_date

UPDATE layoffs_stagging2
SET `date` = STR_TO_DATE(`date` , '%m/%d/%Y');		#updating the date

select `date` 										#checking the date
from layoffs_stagging2;


alter table layoffs_stagging2					#altering the table to modify the colum as a date
modify column `date` DATE ;


select *
from layoffs_stagging2
where total_laid_off is null					#checking the null in the columns
and percentage_laid_off is null ;

update layoffs_stagging2
set industry = null								#updating the industry to null from empty
where industry ='';

select *
from layoffs_stagging2
where industry is null							#selecting the industry null or empty
or industry = '';

select * 
from layoffs_stagging2						 	#checking the company
where company = 'Airbnb';

select lay1.industry, lay2.industry
from layoffs_stagging2 lay2
join layoffs_stagging2 lay1
	on lay1.company = lay2.company						#joining the same table with the company and check null and empty
where (lay1.industry is null or lay1.industry  = '')
and lay2.industry is not null;

update layoffs_stagging2 lay2
join layoffs_stagging2 lay1
	on lay1.company = lay2.company						#updating the same table industry values with the comapny equal and while checking the 
set lay1.industry = lay2.industry						#industry null and empty
 where (lay1.industry is null or lay1.industry  = '')
and lay2.industry is not null;   
    



select *						#Final Data Cleaned table
from layoffs_stagging2;













