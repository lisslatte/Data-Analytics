-- CLEAN DATA
UPDATE sales_history SET 
    Sales_Channel = CASE
        WHEN Sales_Channel = 'FÃ­sica' THEN 'Física'
        ELSE Sales_Channel
    END;
    
UPDATE sales_20807575 SET 
    `Sales Channel` = CASE
        WHEN `Sales Channel` = 'F??sica' THEN 'Física'
        ELSE `Sales Channel`
    END;
    
-- CHANGE COLUMN NAME TO BE BETTER & EASIER FOR MYSQL
ALTER TABLE sales_20807575 CHANGE `Unit Price` Unit_Price DOUBLE;
ALTER TABLE sales_20807575 CHANGE `Sale Date` Sale_Date VARCHAR(1024);
ALTER TABLE sales_20807575 CHANGE `Sales Channel` Sales_Channel VARCHAR(1024);

-- ADJUST DATETIME COLUMN
ALTER TABLE campaign ADD COLUMN Start_Date_DT DATETIME;
ALTER TABLE campaign ADD COLUMN End_Date_DT DATETIME;
UPDATE campaign SET Start_Date_DT = STR_TO_DATE(Start_Date, '%m/%d/%Y %H:%i%s');
UPDATE campaign SET End_Date_DT = STR_TO_DATE(End_Date, '%m/%d/%Y %H:%i%s');
ALTER TABLE campaign DROP COLUMN Start_Date;
ALTER TABLE campaign DROP COLUMN End_Date;
ALTER TABLE campaign CHANGE Start_Date_DT Start_Date DATETIME;
ALTER TABLE campaign CHANGE End_Date_DT End_Date DATETIME;

ALTER TABLE operational_costs ADD COLUMN Date_DT DATETIME;
UPDATE operational_costs SET Date_DT = STR_TO_DATE(Date, '%Y/%m/%d %H:%i:%s');
ALTER TABLE operational_costs DROP COLUMN Date;
ALTER TABLE operational_costs CHANGE Date_DT Date DATETIME;

ALTER TABLE purchase_orders ADD COLUMN Order_Date_DT DATETIME;
UPDATE purchase_orders SET Order_Date_DT = STR_TO_DATE(Order_Date, '%Y/%m/%d %H:%i:%s');
ALTER TABLE purchase_orders DROP COLUMN Order_Date;
ALTER TABLE purchase_orders CHANGE Order_Date_DT Order_Date DATETIME;

ALTER TABLE returns ADD COLUMN Return_Date_DT DATETIME;
UPDATE returns SET Return_Date_DT = STR_TO_DATE(Return_Date, '%Y/%m/%d %H:%i:%s');
ALTER TABLE returns DROP COLUMN Return_Date;
ALTER TABLE returns CHANGE Return_Date_DT Return_Date DATETIME;

ALTER TABLE sales_20807575 ADD COLUMN Sale_Date_DT DATETIME;
UPDATE sales_20807575 SET Sale_Date_DT = STR_TO_DATE(Sale_Date, '%Y/%m/%d %H:%i:%s');
ALTER TABLE sales_20807575 DROP COLUMN Sale_Date;
ALTER TABLE sales_20807575 CHANGE Sale_Date_DT Sale_Date DATETIME;

ALTER TABLE sales_history ADD COLUMN Sale_Date_DT DATETIME;
UPDATE sales_history SET Sale_Date_DT = STR_TO_DATE(Sale_Date, '%d/%m/%Y %H:%i:%s');
ALTER TABLE sales_history DROP COLUMN Sale_Date;
ALTER TABLE sales_history CHANGE Sale_Date_DT Sale_Date DATETIME;

ALTER TABLE satisfaction ADD COLUMN Survey_Date_DT DATETIME;
UPDATE satisfaction SET Survey_Date_DT = STR_TO_DATE(Survey_Date, '%Y/%m/%d %H:%i:%s');
ALTER TABLE satisfaction DROP COLUMN Survey_Date;
ALTER TABLE satisfaction CHANGE Survey_Date_DT Survey_Date DATETIME;

-- DATA CHECK
