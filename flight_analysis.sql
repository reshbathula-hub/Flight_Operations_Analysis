USE flight_operations_analysis_complete;


------------------------------- KPIs-------------------
select count(aircraft_id) as number_of_aeroplanes from air_crafts;
select count(airline_id) as number_of_airline_companies from air_line_table;
select count(airport_id) as number_of_airports from air_ports;
select count(route_id) as number_of_available_routes from routes;
select count(flight_id) as number_of_journeys from flights;
select count(distinct flight_id) as number_of_delayed_journeys from flight_delays;
select count(distinct flight_id) as number_of_cancelled_journeys from flight_cancellations;
with total_journeys as(select count(distinct flight_id) as number_of_journeys from flights),delayed_journeys as(select count(distinct flight_id) as number_of_delayed_journeys from flight_delays),delayed_percentage as (select (number_of_delayed_journeys/number_of_journeys)*100.0 as delay_percentage from total_journeys cross join delayed_journeys) select * from delayed_percentage;
with total_journeys as (select count(distinct flight_id) as number_of_journeys  from flights),cancelled_journeys as (select count(distinct flight_id) as number_of_cancelled_journeys from flight_cancellations),cancel_percentage as( select (number_of_cancelled_journeys/number_of_journeys)*100.0 as cancel_percent  from total_journeys cross join  cancelled_journeys) select * from cancel_percentage;
select sum(case when diverted=1 then 1 else 0 end) as diverted_flights,sum(case when diverted=0 then 1 else 0 end) as not_diverted_flights from flight_operations;
with total_journeys as (select count(flight_id) as number_of_journeys from flights),diverted_journeys as(select sum(case when diverted=1 then 1 else 0 end) as diverted_journeys from flight_operations),diverted_percentage as (select (diverted_journeys/number_of_journeys)*100.0 as diverted_percent from total_journeys cross join diverted_journeys) select * from diverted_percentage;
select avg(departure_delay_min) as departure_delay_min_avg from flight_operations;
select avg(arrival_delay_min) as arrival_delay_min_avg from flight_operations;
select sum(case when flight_status='Operated' then 1 else 0 end ) as completed_flights from flights;



---------------------------------------------- flight cancel analysis -----------------------------
select distinct cancellation_reason from flight_cancellations;
select date_format(cancellation_timestamp,'%M-%Y') as month_year,count(distinct flight_id) as number_of_journeys from flight_cancellations group by year(cancellation_timestamp),month(cancellation_timestamp),month_year;
select month_year as most_cancelled_journeys_month_year from (select date_format(cancellation_timestamp,'%M-%Y') as month_year,count(distinct flight_id) as number_of_journeys,dense_rank() over(order by count(distinct flight_id) desc) as cancel_rank from flight_cancellations group by year(cancellation_timestamp),month(cancellation_timestamp),month_year) as info where cancel_rank=1;
select month_year as least_cancelled_joueneys_month_year from (select date_format(cancellation_timestamp,'%M-%Y') as month_year,count(distinct flight_id) as number_of_journeys,dense_rank() over(order by count(distinct flight_id) asc) as cancel_rank from flight_cancellations group by year(cancellation_timestamp),month(cancellation_timestamp),month_year) as info where cancel_rank=1;
select cancellation_reason,date_format(cancellation_timestamp,'%M-%Y') as month_year,count(distinct flight_id) as number_of_journeys from flight_cancellations group by cancellation_reason,month_year;
select sum(case when passenger_rebooking_required=1 then 1 else 0 end) as rebooking_required,sum(case when passenger_rebooking_required=0 then 1 else 0 end) as rebooking_not_required from flight_cancellations;
select air.airline_id,air.airline_name,count(distinct fc.flight_id) as number_of_cancelled_journeys from air_line_table air inner join flights f on f.airline_id=air.airline_id inner join flight_cancellations fc on fc.flight_id=f.flight_id group by air.airline_id,air.airline_name;
with company_with_number_of_cancelled_journeys as (select air.airline_id,air.airline_name,count(distinct fc.flight_id) as number_of_cancelled_journeys from air_line_table air inner join flights f on f.airline_id=air.airline_id left join flight_cancellations fc on fc.flight_id=f.flight_id group by air.airline_id,air.airline_name),ranking as(select *,dense_rank() over(order by number_of_cancelled_journeys desc) as cancel_rank from company_with_number_of_cancelled_journeys) select airline_id,airline_name,number_of_cancelled_journeys from ranking where cancel_rank=1;
with company_with_number_of_cancelled_journeys as (select air.airline_id,air.airline_name,count(distinct fc.flight_id) as number_of_cancelled_journeys from air_line_table air inner join flights f on f.airline_id=air.airline_id left join flight_cancellations fc on fc.flight_id=f.flight_id group by air.airline_id,air.airline_name),ranking as(select *,dense_rank() over(order by number_of_cancelled_journeys asc) as cancel_rank from company_with_number_of_cancelled_journeys) select airline_id,airline_name,number_of_cancelled_journeys from ranking where cancel_rank=1;
select air.aircraft_id,count(distinct fc.flight_id) as number_of_cancelled_journeys from air_crafts air inner join flights f on f.aircraft_id=air.aircraft_id inner join flight_cancellations fc on fc.flight_id=f.flight_id group by air.aircraft_id;
select r.route_id,count(distinct f.flight_id) as number_of_cancelled_journeys from routes r inner join flights f on f.route_id=r.route_id inner join flight_cancellations fc on fc.flight_id=f.flight_id group by r.route_id;
with routes_and_cancel_journeys as(select r.route_id as most_cancelled_routes,count(distinct f.flight_id) as number_of_cancelled_journeys from routes r inner join flights f on f.route_id=r.route_id inner join flight_cancellations fc on fc.flight_id=f.flight_id group by r.route_id),ranking as(select *,dense_rank() over(order by number_of_cancelled_journeys desc) as rankk from routes_and_cancel_journeys) select most_cancelled_routes,number_of_cancelled_journeys from ranking where rankk=1;
with routes_and_cancel_journeys as(select r.route_id as least_cancelled_routes,count(distinct f.flight_id) as number_of_cancelled_journeys from routes r inner join flights f on f.route_id=r.route_id inner join flight_cancellations fc on fc.flight_id=f.flight_id group by r.route_id),ranking as(select *,dense_rank() over(order by number_of_cancelled_journeys asc) as rankk from routes_and_cancel_journeys) select least_cancelled_routes,number_of_cancelled_journeys from ranking where rankk=1;


------------------------------------------------- routes analysis-----------------------------------
select route_id as highest_distance_route,distance_km from routes where distance_km=(select max(distance_km) as high_distance_km from  routes);
select route_id as lowest_distance_route, distance_km from routes where distance_km=(select min(distance_km) as low_distance_km from  routes);


--------------------------------------------------- aircraft analysis ------------------------------------------------------
select air.airline_id,air.airline_name,count(distinct a.aircraft_id) as number_of_aeroplanes from air_line_table air inner join air_crafts a on a.airline_id=air.airline_id group by air.airline_id,air.airline_name;
select distinct aircraft_type as types_of_aeroplanes from air_crafts;
select aircraft_type,count(distinct aircraft_id) as number_of_aeroplanes from air_crafts group by aircraft_type;
select aircraft_id,seat_capacity from air_crafts where seat_capacity=(select max(seat_capacity) from air_crafts);
select air.airline_id, air.airline_name, a.aircraft_type,count(distinct a.aircraft_id) as number_of_aeroplanes from air_line_table air inner join air_crafts a on a.airline_id=air.airline_id group by air.airline_id,air.airline_name,a.aircraft_type;




----------------------------------------------------- flight delay analysis ---------------------------------------------
select distinct primary_delay_reason from flight_delays;
select primary_delay_reason,avg(reported_delay_min) as avg_delay_in_min from flight_delays group by primary_delay_reason;
select distinct delay_category from flight_delays;
select delay_category,avg(reported_delay_min) as avg_delay_in_min from flight_delays group by delay_category;
select air.airline_id,air.airline_name,count(distinct fd.flight_id) as number_of_delay_journeys from air_line_table air inner join flights f on f.airline_id=air.airline_id inner join flight_delays fd on fd.flight_id=f.flight_id group by air.airline_id,air.airline_name;
select primary_delay_reason,count(distinct flight_id) as number_of_delayed_journeys from flight_delays group by primary_delay_reason;
select distinct weather_condition from flight_operations;
select weather_condition,sum(case when diverted=1 then 1 else 0 end) as diverted from flight_operations group by weather_condition;
select weather_condition,avg(departure_delay_min) as departure_delay from flight_operations group by weather_condition;
select weather_condition,avg(arrival_delay_min) as arrival_delay from flight_operations group by weather_condition;
select avg(taxi_out_min) as avg_mins_on_road_before_fly from flight_operations;
select avg(taxi_in_min) as avg_mins_on_road_after_fly from flight_operations;
select avg(air_time_min) as avg_mins_in_air from flight_operations;


-------------------------------------------------------- flights and flight operations analysis ---------------------------------------------
select distinct flight_status from flights;
select sum(case when flight_status='Operated' then 1 else 0 end) as operated_journeys,sum(case when flight_status='Diverted' then 1 else 0 end) as diverted_journeys,sum(case when flight_status='Cancelled' then 1 else 0 end) as cancelled_journeys from flights;
select route_id,flight_status,count(distinct flight_id) as number_of_journeys from flights group by route_id,flight_status;
select air.airline_id,air.airline_name,f.flight_status,count(distinct f.flight_id) as number_of_journeys from flights f inner join air_line_table air on air.airline_id=f.airline_id group by air.airline_id,air.airline_name,f.flight_status;
select date_format(flight_flight_date,'%M-%Y') as month_year,count(distinct flight_id) as number_of_journeys from flights group by year(flight_flight_date),month(flight_flight_date),month_year;
with most_journeys_month_year as(select date_format(flight_flight_date,'%M-%Y') as month_year,count(distinct flight_id) as number_of_journeys from flights group by month(flight_flight_date),year(flight_flight_date),month_year),ranking as(select *,dense_rank() over(order by number_of_journeys desc)  as journeys_rank from most_journeys_month_year) select * from ranking where journeys_rank=1;
with least_journeys_month_year as(select date_format(flight_flight_date,'%M-%Y') as month_year,count(distinct flight_id) as number_of_journeys from flights group by month(flight_flight_date),year(flight_flight_date),month_year),ranking as(select *,dense_rank() over(order by number_of_journeys asc)  as journeys_rank from least_journeys_month_year) select * from ranking where journeys_rank=1;



------------------------------------------------ airline analysis-------------------------------------
select distinct business_model from air_line_table;
select air.business_model,count(distinct f.flight_id) as number_of_journeys from air_line_table air inner join flights f on f.airline_id=air.airline_id group by air.business_model;
select air.business_model,count(distinct a.aircraft_id) as number_of_aeroplanes from air_line_table air inner join air_crafts a on a.airline_id=air.airline_id group by air.business_model;



--------------------------------------- air_port analysis ----------------------------------------------
select city,count(distinct airport_id) as number_of_airports from air_ports group by city;
select region,count(distinct airport_id) as number_of_airports from air_ports group by region;
select state,count(distinct airport_id) as number_of_airports from air_ports group by state;
select ap.airport_id,ap.airport_name,count(r.route_id) as number_of_routes from air_ports ap left join routes r on r.origin_airport_id=ap.airport_id group by ap.airport_id,ap.airport_name;
select ap.airport_id,ap.airport_name,count(r.route_id) as number_of_routes from air_ports ap left join routes r on r.destination_airport_id=ap.airport_id group by ap.airport_id,ap.airport_name;
with airports_with_routes as(select ap.airport_id,ap.airport_name,count(r.route_id) as number_of_routes from air_ports ap inner join routes r on r.origin_airport_id=ap.airport_id group by ap.airport_id,ap.airport_name),ranking as(select *,dense_rank() over(order by  number_of_routes desc) as rankk from airports_with_routes) select airport_id,airport_name,number_of_routes from ranking where rankk=1;