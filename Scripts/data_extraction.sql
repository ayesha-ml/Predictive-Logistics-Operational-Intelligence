CREATE DATABASE IF NOT EXISTS supply_chain_project2;
USE supply_chain_project2;

-- ------------------------------------------------------
-- CUSTOMER DIMENSION
-- ------------------------------------------------------
CREATE TABLE IF NOT EXISTS Dim_Customers (
    Customer_Id INT PRIMARY KEY,
    Customer_Fname VARCHAR(255),
    Customer_Lname VARCHAR(255),
    Customer_Segment VARCHAR(255),
    Customer_City VARCHAR(255),
    Customer_State VARCHAR(255),
    Customer_Country VARCHAR(255)
);

INSERT IGNORE INTO Dim_Customers
SELECT DISTINCT 
    `Customer Id`, 
    TRIM(`Customer Fname`), 
    TRIM(`Customer Lname`), 
    UPPER(TRIM(`Customer Segment`)),
    TRIM(`Customer City`), 
    TRIM(`Customer State`), 
    TRIM(`Customer Country`)
FROM supply_chain_dataset;

-- ------------------------------------------------------
-- PRODUCT DIMENSION
-- ------------------------------------------------------
CREATE TABLE IF NOT EXISTS Dim_Products (
    Product_Card_Id INT PRIMARY KEY,
    Product_Name VARCHAR(255),
    Category_Id INT,
    Category_Name VARCHAR(255),
    Department_Name VARCHAR(255),
    Product_Price DECIMAL(10,2)
);

INSERT IGNORE INTO Dim_Products
SELECT DISTINCT 
    `Product Card Id`, 
    TRIM(`Product Name`), 
    `Category Id`, 
    TRIM(`Category Name`), 
    TRIM(`Department Name`), 
    `Product Price`
FROM supply_chain_dataset;

-- ------------------------------------------------------
-- LOCATION DIMENSION
-- ------------------------------------------------------
DROP TABLE IF EXISTS Dim_Location;

CREATE TABLE Dim_Location (
    Order_City VARCHAR(255),
    Order_State VARCHAR(255),
    Order_Country VARCHAR(255),
    Order_Region VARCHAR(255),
    Market VARCHAR(255),
    -- We define the PK as a combination of these 3 columns
    PRIMARY KEY (Order_City, Order_State, Order_Country)
);

INSERT IGNORE INTO Dim_Location (Order_City, Order_State, Order_Country, Order_Region, Market)
SELECT 
    TRIM(`Order City`), 
    TRIM(`Order State`), 
    TRIM(`Order Country`), 
    MAX(TRIM(`Order Region`)), 
    MAX(TRIM(`Market`))
FROM supply_chain_dataset
GROUP BY TRIM(`Order City`), TRIM(`Order State`), TRIM(`Order Country`);

-- ------------------------------------------------------
-- FACT TABLE 
-- ------------------------------------------------------
DROP TABLE IF EXISTS Fact_Orders;

CREATE TABLE Fact_Orders (
    Fact_ID INT AUTO_INCREMENT PRIMARY KEY, 
    Order_Id INT,
    Customer_Id INT,
    Product_Card_Id INT,
    Sales DECIMAL(10,2),
    Order_Item_Quantity INT,
    Days_Actual INT,
    Days_Scheduled INT,
    Late_delivery_risk INT,
    Benefit_per_order DECIMAL(10,2),
    Order_Profit_Per_Order DECIMAL(10,2),
    Shipping_Mode VARCHAR(100),
    Delivery_Status VARCHAR(100),
    Order_Status VARCHAR(100),
    Order_City VARCHAR(255),
    Order_State VARCHAR(255), 
    Order_Country VARCHAR(255),
    Order_Date_Date DATE 
);

INSERT INTO Fact_Orders (
    Order_Id, Customer_Id, Product_Card_Id, Sales, Order_Item_Quantity, 
    Days_Actual, Days_Scheduled, Late_delivery_risk, Benefit_per_order, 
    Order_Profit_Per_Order, Shipping_Mode, Delivery_Status, Order_Status, 
    Order_City, Order_State, Order_Country, Order_Date_Date
)
SELECT 
    `Order Id`, `Customer Id`, `Product Card Id`,
    `Sales`, `Order Item Quantity`, 
    `Days for shipping (real)`, `Days for shipment (scheduled)`, 
    `Late_delivery_risk`, `Benefit per order`, `Order Profit Per Order`,
    TRIM(`Shipping Mode`), TRIM(`Delivery Status`), TRIM(`Order Status`),
    TRIM(`Order City`), TRIM(`Order State`),
    TRIM(`Order Country`),
    STR_TO_DATE(`order date (DateOrders)`, '%m/%d/%Y %H:%i')
FROM supply_chain_dataset
WHERE `Order Status` NOT IN ('CANCELED', 'SUSPECTED_FRAUD') 
AND `Sales` > 0 
AND `Order Profit Per Order` <= `Sales`;

-- ------------------------------------------------------
-- THE ANALYTICAL VIEW 
-- ------------------------------------------------------
CREATE OR REPLACE VIEW v_Clean_Master_Data AS
SELECT 
    f.*,
    p.Category_Name,
    c.Customer_Segment,
    l.Order_Region,
    l.Market
FROM Fact_Orders f
LEFT JOIN Dim_Products p ON f.Product_Card_Id = p.Product_Card_Id
LEFT JOIN Dim_Customers c ON f.Customer_Id = c.Customer_Id
LEFT JOIN Dim_Location l ON f.Order_City = l.Order_City 
                         AND f.Order_State = l.Order_State     
                         AND f.Order_Country = l.Order_Country;