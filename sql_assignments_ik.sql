--DBName: SQL_Assignment Query 1. 
--Fetch the names of all venues in the city 'Washington,' arranging them alphabetically using the venue table.

SELECT venuename 
FROM venue 
WHERE venuecity='Washington' 
ORDER BY venuename ASC;

--Query 2. 
--Craft a SQL query to identify and rank the top 10 events 
--with the highest attendance (assume each sold ticket is an attendance count). 
--Utilize the event table to extract key details, including event names and attendance figures, 
--presenting them in descending order based on attendance.

--select * from event limit 5;
--select * from sales;

select 
	e.eventname, 
	e.eventid, 
	sum(s.qtysold) as total_sold 
from event as e
join  sales as s  on e.eventid=s.eventid
group by e.eventid,e.eventname
order by total_sold desc 
limit 10 ;

--(Alternate costly way 
--select DISTINCT en.eventname ,en.eventid,sum(s.qtysold) over (partition by en.eventid ) as total_sold
--from event as en, sales as s 
--where en.eventid=s.eventid
--order by total_sold DESC limit 10;

--Construct a SQL query to retrieve events that occurred on ‘2008-08-21’, 
--leveraging both the event and date tables. The query should extract event details, 
--including names and start times, associated with the specified date.

select 
	e.eventname,e.starttime 
from event  as e 
join   date as d 
	on e.dateid=d.dateid 
where caldate='2008-08-21';

-- Identify the sellers who has listed the highest number of tickets utilizing the listing table. 

select * from listing where numtickets=(select max(numtickets) from listing);
-Alternative best one
WITH R_LIST AS (
	SELECT *, 
			DENSE_RANK() OVER( order by numtickets  DESC) as ticket_rank
	FROM listing
)
SELECT * 
FROM R_LIST 
WHERE   ticket_rank=1;
-- Identify the seller who has listed the highest number(total) of tickets utilizing the listing table. 
select sellerid, sum(numtickets)as sold
from listing 
group by  sellerid
order by sold desc 
limit 1;

--Create a SQL query to list categories alongside the total number of events in each category. 
--Utilize the category and event tables to extract and aggregate relevant information.
select * from event;
select * from category;

select c.catname ,count(e.eventid)
from category as c
left join event as e on c.catid=e.catid
group by c.catname;

--Formulate a SQL query to calculate the total commission earned by all sellers combined for all events 
--in 'Kansas City’ utilizing the 
--sales, event and venue tables to extract relevant information required.
select * from venue;
select * from sales;
--venueid :event , venue  .  commission , eventid ,sales id: sales , eventid,venueid event

SELECT SUM(sales.commission) AS total_commission
FROM Sales
INNER JOIN Event ON Sales.eventid = Event.eventid
INNER JOIN Venue ON Event.venueid = Venue.venueid
WHERE Venue.venuecity = 'Kansas City';

--7. Devise a SQL query to calculate the average ticket price for each event category. Utilizing the 
--category, event, and sales tables, extract relevant information and compute the average ticket price by considering 
--the ratio of total price paid* to the quantity sold for each event.
--* Interpret for each individual row ‘pricepaid’ as total price paid for ‘qtysold’ number of tickets*
select * from category limit 2;
select * from event limit 2;
select * from sales limit 2;

select  category.catid,category.catname,AVG(pricepaid/NULLIF (qtysold,0)) as average_ticket_price 
From sales
inner join event on event.eventid=sales.eventid
inner join category on category.catid=event.catid
group by category.catid,category.catname;

--should it be as  ask on Thursday
SELECT 
    c.catid,
    c.catname,
    (SUM(s.pricepaid) / NULLIF(SUM(s.qtysold), 0)) AS average_ticket_price 
FROM sales AS s
INNER JOIN event AS e ON e.eventid = s.eventid 
INNER JOIN category AS c ON c.catid = e.catid 
GROUP BY c.catid, c.catname;

--8.Find the second highest sales commission? Utilized the sales table to extract information.

--select * from sales order by commission desc limit 2; 

with rank_commission as (
select *,  dense_rank() over (order by commission desc ) as commission_rank
from sales
)select * from rank_commission where commission_rank=2;

--Alternate way without window and CTE function 
select * from Sales 
where commission=(select max(commission) from sales where commission <(select max(commission) from sales) )

--9.Find the sales id, buyerid, seller id and price paid for the second highest sales commission ? Use the sales table to extract information.
select salesid,buyerid,sellerid,commission from sales 
where commission=(select max(commission) from sales where commission <(select max(commission) from sales) )

--modern way with dense_rank
with rank_commission as (
select *, dense_rank() over (order by commission desc) as commission_rank from sales
)select salesid,buyerid,sellerid,commission from rank_commission where commission_rank=2;

--Find the event name with second highest commission? utilize sales and event tables to extract information. 
--We need to join the tables to find the relevant details.
select e.eventid,e.eventname,s.commission from event as e
join sales as s on e.eventid=s.eventid
where commission=(select max(commission) from sales where commission <(select max(commission) from sales) );

--modern way with rank
with rank_commission as (
select *, dense_rank() over (order by commission desc) as commission_rank from sales
)select e.eventid,e.eventname,rc.commission from rank_commission as rc
join event e on rc.eventid=e.eventid
where commission_rank=2;

--If the interviewer clarifies that they want the second-highest commission for each individual event, 
--you can change your code instantly by adding PARTITION BY into your window function:
with rank_commission as (
select *, dense_rank() over (partition by eventid order by commission desc) as commission_rank from sales
)select e.eventid,e.eventname,rc.commission from rank_commission as rc
join event e on rc.eventid=e.eventid
where commission_rank=2;

--Calculate the running total/cumulative total of the term ‘total price’  using the listing table and 
--order it  by the listtime column. 
--Display the seller id, listtime along with the running total

select l.sellerid, 
	l.listtime,
	l.totalprice, 
	sum(l.totalprice) over(order by l.listtime) as running_total 
	from 
		listing l 
limit 10;

--Calculate the running total/cumulative total (total over the window)  of price paid from the SALES table 
--for each row partition by the quantity sold (qtysold) column. 
--Please sort the results by the salestime in descending order.
--Display salestime, qtysold columns too.
select saletime,qtysold,pricepaid,sum(pricepaid)over (partition by qtysold order by saletime desc)
from sales
limit 20;

--Compute the average commission paid from the SALES table for each row partition by the quantity sold (qtysold).
--Display the results ordered by saletime like the last Query and also 
--display the ‘salestime’, ‘qtysold’ and  ‘pricepaid’ columns.
select saletime,qtysold,pricepaid,commission, avg(commission)over(partition by qtysold order by saletime desc )
from sales 
limit 20;

--From the Sales table assign rank (running rank) to each commission partition by the quantity sold. 
--Please order the result by commission in descending order.
--Display the salesid, qtysold and commission column too. 
select salesid,qtysold,commission,  dense_rank() over(partition by qtysold order by  commission  desc)
from sales
limit 20;

--Suppose now an overhead tax amount is also imposed on the sales. 
--Compute the total_commission for each group of quantities sold from the SALES table. 
--Along with it calculate the overhead commission tax for each group of quantity sold, 
--where over tax is 5% for quantity <=2, 10% for quantity <=4, and 15% for above 4.
select qtysold,
case 
	when qtysold<=2 then sum(commission)*.05
	when qtysold<=6 then sum(commission)*.1 
	else sum(commission)*.15
end as overhead_tax,
sum(commission)
from sales
group by qtysold
limit 10;

--The government has decided to tax categories with 5 or more than 5  category groups . 
--Compute the categories which will be tax-free from the category table based on the count of catgroup. 
--The final decision will be taken on the parameter that if the sum of catgroup >= 5 then 'Impose Tax' else 'Tax Free' 
select catgroup ,count(catgroup),
case 
	when count(catgroup) >= 5 then 'Impose Tax' 
	else 'Tax Free'
end as tax_decision
from category
group by catgroup;

-- Imporve to display only tax free rows

with tax_free_category as (
select catgroup ,count(catgroup),
case 
	when count(catgroup) >= 5 then 'Impose Tax' 
	else 'Tax Free'
end as tax_decision
from category
group by catgroup)
select * from tax_free_category where tax_decision='Tax Free';

--The DATE table contains information of holidays as rows, along with day name in rows and week number in rows. 
--Compute the total holidays grouped by per week and day. 
--Also pivot the output where week number(integer) and day names (MO, TU etc) are now column headers. 

--first lets do it before pivoting
select * from date;

select  week,day,holiday,count(holiday),sum(holiday) from date 
group by week,day, holiday;
--now lets create pivot changing rows to columns 

CREATE EXTENSION IF NOT EXISTS tablefunc; --to use crosstab 

select * from crosstab(
$query1$
	select  week,day,sum(holiday) from date
	group by week,day
	order by week,day /*have to use order by else it randomly assigns */
$query1$,
$query2$ values ('MO'), ('TU'), ('WE'), ('TH'), ('FR'), ('SA'), ('SU')$query2$
)
AS pivoted_data(
    week INT, 
    MO INT, 
    TU INT, 
    WE INT, 
    TH INT, 
    FR INT, 
    SA INT, 
    SU INT
);

--From the event table create a sql VIEW such that 
--the highest dateid and its corresponding eventname are displayed on top. 
--The output should contain only dateid and eventname.

--DROP VIEW IF EXISTS event_view;
create or replace view event_view as 
select dateid,eventname from event
group by 1,2
order by dateid desc;

select * from event_view;

--Find out the category name and its corresponding event id from the CATEGORY and EVENT table. 
--Fetch information multiple times efficiently so we cannot run the join sql command repeatedly.
--Create a sql command such that it computes this information and stores it.

DROP materialized VIEW IF EXISTS event_category_view;

create  materialized view event_category_view as 
select catname, eventid 
from event
left join category on category.catid =event.catid;

select * from event_category_view;


--Determine the total number of sales and average commission for each event category by creating an SQL subquery
--using ‘WITH’. Make use of the category, event, and sales tables strategically to calculate both total sales 
--and average commission.

select category.catname,count(sales.salesid), avg(sales.commission)
from sales 
inner join event on sales.eventid=event.eventid
inner join category on category.catid=event.catid
group by category.catid,category.catname;

--using with clause, plus optimized way to join required tables first compute sum and avg then join with cte 
with total_and_avg_sales as (
select 
	category.catid,
	count(sales.salesid) as total_sales , 
	avg(sales.commission) as avg_commission
from 
	sales 
inner join 
	event on sales.eventid=event.eventid
inner join 
	category on category.catid=event.catid
group by 
	category.catid
)
select 
	category.catname,
	total_and_avg_sales.total_sales,
	total_and_avg_sales.avg_commission 
from 
	total_and_avg_sales
inner join 
	category on category.catid=total_and_avg_sales.catid;



