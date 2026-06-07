-- CREATING DATABASE THEN USING THE DATABASE
CREATE DATABASE IF NOT EXISTS coursework;
USE coursework;

-- INDEX
-- 1. CAMPAIGN
-- 2. CUSTOMERS
-- 3. EMPLOYEES
-- 4. OPERATIONAL_COSTS
-- 5. PRODUCTS
-- 6. PURCHASED_ORDERS
-- 7. RATING
-- 8. RETURNS
-- 9. SALES_20807575
-- 10. SALES_HISTORY 
-- 11. SATISFACTION
-- 12. STOCK (MUST BE CLEANED AS THERE ARE DUPLICATES. RUN CLEAN_STOCK.PY. INSERT STOCK_CLEANED.CSV) 
-- 13. STORES
-- 14. SUPPLIERS

-- CREATING TABLES
DROP TABLE IF EXISTS `campaign`;
CREATE TABLE `campaign` (
    `Campaign_ID`	INT,
    `Store_ID`	INT,
    `Campaign_Name`	VARCHAR(512),
    `Marketing_Channel`	VARCHAR(512),
    `Investment`	DOUBLE,
    `Sales_Generated`	VARCHAR(512),
    `Start_Date`	VARCHAR(512),
    `End_Date`	VARCHAR(512),
    PRIMARY KEY (`Campaign_ID`)
);

DROP TABLE IF EXISTS `customers`;
CREATE TABLE `customers` (
    `Customer_ID`	INT,
    `Name`	VARCHAR(512),
    `Age`	INT,
    `Gender`	VARCHAR(512),
    `City`	VARCHAR(512),
    `Purchase_Channel`	VARCHAR(512),
    `Total_Spending`	DOUBLE,
    `Image`	VARCHAR(512),
    PRIMARY KEY (`Customer_ID`)
);

DROP TABLE IF EXISTS `employees`;
CREATE TABLE `employees` (
    `Employee_ID`	INT,
    `Store_ID`	INT,
    `Name`	VARCHAR(512),
    `Job_Role`	VARCHAR(512),
    `Working_Hours`	INT,
    `Performance_Rating`	DOUBLE,
    `Sales_Completed`	INT,
    `Place_of_Orign`	VARCHAR(512),
    `Image`	VARCHAR(512),
    PRIMARY KEY (`Employee_ID`)
);

DROP TABLE IF EXISTS `operational_costs`;
CREATE TABLE `operational_costs` (
    `Cost_ID`	INT,
    `Store_ID`	INT,
    `Cost_Type`	VARCHAR(512),
    `Cost_Amount`	DOUBLE,
    `Date`	VARCHAR(512),
    PRIMARY KEY (`Cost_ID`)
);

DROP TABLE IF EXISTS `products`;
CREATE TABLE `products` (
    `Product_ID`	INT,
    `Name`	VARCHAR(512),
    `Category`	VARCHAR(512),
    `Color`	VARCHAR(512),
    `Description`	VARCHAR(512),
    `Size`	VARCHAR(512),
    `Price`	DOUBLE,
    `Purchase_Cost`	DOUBLE,
    `Image`	VARCHAR(512),
    PRIMARY KEY (`Product_ID`)
);

DROP TABLE IF EXISTS `purchase_orders`;
CREATE TABLE `purchase_orders` (
    `Order_ID`	INT,
    `Supplier_ID`	INT,
    `Product_ID`	INT,
    `Quantity`	INT,
    `Order_Date`	VARCHAR(512),
    PRIMARY KEY (`Order_ID`)
);

DROP TABLE IF EXISTS `rating`;
CREATE TABLE `rating` (
	`Product_ID` BIGINT,
	`Evaluation` DOUBLE,
	`Comment` VARCHAR(1024),
	PRIMARY KEY (`Product_ID`)
);

DROP TABLE IF EXISTS `returns`;
CREATE TABLE `returns` (
    `Return_ID`	INT,
    `Sale_ID`	INT,
    `Product_ID`	INT,
    `Customer_ID`	INT,
    `Quantity`	INT,
    `Reason`	VARCHAR(512),
    `Return_Date`	VARCHAR(512),
    PRIMARY KEY (`Return_ID`)
);

-- SALES_20807575
DROP TABLE IF EXISTS `sales_20807575`;
CREATE TABLE `sales_20807575` (
  `Sale_ID` BIGINT,
  `Store_ID` BIGINT,
  `Product_ID` BIGINT,
  `Customer_ID` BIGINT,
  `Employee_ID` BIGINT,
  `Quantity` BIGINT,
  `Unit Price` DOUBLE,
  `Sale Date` VARCHAR(1024),
  `Sales Channel` VARCHAR(1024),
  PRIMARY KEY (`Sale_ID`)
);

-- SALES_HISTORY
DROP TABLE IF EXISTS `sales_history`;
CREATE TABLE `sales_history` (
  `Sale_ID` BIGINT,
  `Store_ID` BIGINT,
  `Product_ID` BIGINT,
  `Customer_ID` BIGINT,
  `Employee_ID` BIGINT,
  `Quantity` BIGINT,
  `Unit_Price` DOUBLE,
  `Sale_Date` VARCHAR(1024),
  `Sales_Channel` VARCHAR(1024),
  PRIMARY KEY (`Sale_ID`)
);

DROP TABLE IF EXISTS `satisfaction`;
CREATE TABLE `satisfaction` (
    `Customer_ID`	INT,
    `Survey_ID`	INT,
    `Score`	INT,
    `Comment`	VARCHAR(512),
    `Survey_Date`	VARCHAR(512),
    PRIMARY KEY (`Survey_ID`)
);

DROP TABLE IF EXISTS `stock`;
CREATE TABLE `stock` (
    `Product_ID`	INT,
    `Stock_Quantity`	INT,
    `Minimum_Level`	INT,
    `Maximum_Level`	INT,
    `Delivery_Time`	INT,
    PRIMARY KEY (`PRODUCT_ID`)
);

DROP TABLE IF EXISTS `stores`;
CREATE TABLE `stores` (
    `Store_ID`	INT,
    `Name`	VARCHAR(512),
    `Region`	VARCHAR(512),
    `City`	VARCHAR(512),
    `Type`	VARCHAR(512),
    PRIMARY KEY (`Store_ID`)
);

DROP TABLE IF EXISTS `suppliers`;
CREATE TABLE `suppliers` (
    `Supplier_ID`	INT,
    `Name`	VARCHAR(512),
    `Supply_History`	INT,
    `Transportation_Cost`	DOUBLE,
    `Delivery_Time`	INT,
    `City`	VARCHAR(512),
    `Logo`	VARCHAR(512),
    PRIMARY KEY (`Supplier_ID`)
);