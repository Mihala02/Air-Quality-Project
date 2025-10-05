CREATE DATABASE airquality;
use airquality;
drop table air_quality;
CREATE TABLE air_quality (Unique_ID INT PRIMARY KEY, Indicator_ID INT, Name VARCHAR(255), Measure VARCHAR(255), Measure_Info VARCHAR(255),
Geo_Type_Name VARCHAR(255), Geo_Join_ID VARCHAR(50), Geo_Place_Name VARCHAR(255), Time_Period VARCHAR(50), Start_Date DATE, Data_Value DECIMAL(10,2));

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/Air_quality1.csv'
IGNORE
INTO TABLE air_quality
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(Unique_ID, Indicator_ID, Name, Measure, Measure_Info, Geo_Type_Name, Geo_Join_ID, Geo_Place_Name, Time_Period, @Start_Date, @Data_Value)
SET
  start_date = STR_TO_DATE(@start_date, '%Y-%m-%d'),
  Data_Value = NULLIF(TRIM(REGEXP_REPLACE(@Data_Value, '[^0-9.+-]', '')), '');
  select * from air_quality;

#null value  
select 'Unique_id' as table_name, count(*) as count from air_quality where unique_id is null union all 
select 'indicator_id', count(*) as count from air_quality where indicator_id is null union all
select 'Name', count(*) as count from air_quality where name is null union all
select 'Measure', count(*) as count from air_quality where measure is null union all
select 'Measure_Info', count(*) as count from air_quality where measure_info is null union all
select 'Geo Type Name', count(*) as count from air_quality where geo_type_name is null union all
select 'Geo_Join_id', count(*) as count from air_quality where geo_join_id is null union all
select 'Geo_Place_Name', count(*) as count from air_quality where geo_place_name is null union all
select 'Time_Period', count(*) as count from air_quality where time_period is null union all
select 'Start_Date', count(*) as count from air_quality where start_date is null union all
select 'Data_Value', count(*) as count from air_quality where data_value is null ;

# Month Trend table
CREATE TABLE monthly_air_quality_trends AS
SELECT indicator_id, Name, YEAR(Start_Date) AS year, MONTH(Start_Date) AS month, cast(avg(data_value) as decimal(10,2)) AS average_value,
MIN(data_value) AS min_value, MAX(data_value) AS max_value, COUNT(*) AS num_readings FROM air_quality
GROUP BY indicator_id, Name, YEAR(Start_Date), MONTH(Start_Date) ORDER BY indicator_id, year, month;
select * from monthly_air_quality_trends;

create table station_wise_air_quality as 
select geo_join_id, geo_place_name, name ,time_period ,avg(data_value)  AS average_value,
MIN(data_value) AS min_value, MAX(data_value) AS max_value, COUNT(*) AS num_readings FROM air_quality
group by geo_join_id, geo_place_name,name, time_period;
select * from station_wise_air_quality;

#geo type
select geo_type_name, year(start_date) as year,min(data_value) as minimum, max(data_value) as maximum, avg(data_value) as Average 
from air_quality group by geo_type_name, year order by geo_type_name;

#tables
#station
CREATE TABLE Station ( station_id INT PRIMARY KEY AUTO_INCREMENT, geo_join_id INT,
    geo_type_name VARCHAR(50), geo_place_name VARCHAR(100));
insert into Station (geo_join_id, geo_type_name, geo_place_name)
select distinct geo_join_id, geo_type_name, geo_place_name from air_quality;
select * from station;

#Pollutant
create table Pollutant(Pollutant_ID INT primary key auto_increment , Indicator_ID int,
 name varchar(100), measure varchar(50), measure_info varchar(50));
insert into Pollutant (indicator_id, name, measure,measure_info)
select distinct indicator_id, name, measure, measure_info from air_quality;
select * from pollutant;

# normalized table
create table N_air_quality(ID int primary key auto_increment ,Unique_id int, Pollutant_id int, Station_Id int, 
Time_Period varchar(50), Start_Date Date, Data_Value decimal(10,2), foreign key(Station_Id) references Station(station_id),
foreign key(Pollutant_id) references Pollutant(Pollutant_ID));
insert into N_air_quality (unique_id, pollutant_id,Station_Id,Time_Period, Start_Date, Data_Value)
select distinct a.Unique_ID,p.Pollutant_ID,s.station_id,a.time_period, a.start_date, a.data_value from air_quality a 
left join  (
    select Indicator_ID, min(Pollutant_ID) as Pollutant_ID
    from pollutant
    group by Indicator_ID
)  p on a.Indicator_ID = p.Indicator_ID
left join (
    select geo_join_id, min(station_id) as station_id
    from station
    group by geo_join_id
) s on a.Geo_Join_ID = s.geo_join_id;
select * from n_air_quality;

select * from air_quality where data_value=(select max(data_value) from air_quality) ;




















