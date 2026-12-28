-- Star schema for the supply chain dataset (T-SQL / SQL Server compatible)
-- Grain: Fact_Orders = one row per order line.

CREATE TABLE Dim_Products (
    Product_Key            VARCHAR(10) PRIMARY KEY,
    Product_Name           VARCHAR(100) NOT NULL,
    Category_Clean         VARCHAR(50),
    SUB_Category_Clean     VARCHAR(50),
    Reorder_Level          INT,
    Lead_Time_Days         INT
);

CREATE TABLE Dim_Suppliers (
    Supplier_Key           VARCHAR(10) PRIMARY KEY,
    Supplier_Name          VARCHAR(100) NOT NULL,
    Supplier_Rating        DECIMAL(3,1),
    Contract_Terms         VARCHAR(50),
    Country                VARCHAR(50)
);

CREATE TABLE Dim_Warehouses (
    Warehouse_Key          VARCHAR(10) PRIMARY KEY,
    Warehouse_Name         VARCHAR(100) NOT NULL,
    City                   VARCHAR(50)
);

CREATE TABLE Dim_Locations (
    Customer_Location_Key  VARCHAR(10) PRIMARY KEY,
    Location_Full          VARCHAR(150),
    Country                VARCHAR(50)
);

CREATE TABLE Fact_Orders (
    Order_ID               VARCHAR(20) PRIMARY KEY,
    Order_Date             DATE,
    Ship_Date              DATE,
    Product_Key            VARCHAR(10) NOT NULL,
    Supplier_Key           VARCHAR(10) NOT NULL,
    Warehouse_Key          VARCHAR(10) NOT NULL,
    Customer_Location_Key  VARCHAR(10) NOT NULL,
    Quantity_Ordered       INT,
    Quantity_Received      INT,
    Quantity_Delivered     INT,
    Unit_Cost              DECIMAL(18,2),
    Selling_Price          DECIMAL(18,2),
    Shipping_Cost          DECIMAL(18,2),
    Total_Revenue          DECIMAL(18,2),
    Total_Cost             DECIMAL(18,2),
    Total_Profit           DECIMAL(18,2),
    Fulfillment_Rate       DECIMAL(6,4),
    Order_Status           VARCHAR(20),
    Include_In_KPI         VARCHAR(3),
    Quantity_Quality_Flag  VARCHAR(30),
    Shipping_Cost_Quality  VARCHAR(30),
    Date_Logic_Quality     VARCHAR(60),
    CONSTRAINT FK_Fact_Product   FOREIGN KEY (Product_Key)           REFERENCES Dim_Products(Product_Key),
    CONSTRAINT FK_Fact_Supplier  FOREIGN KEY (Supplier_Key)          REFERENCES Dim_Suppliers(Supplier_Key),
    CONSTRAINT FK_Fact_Warehouse FOREIGN KEY (Warehouse_Key)         REFERENCES Dim_Warehouses(Warehouse_Key),
    CONSTRAINT FK_Fact_Location  FOREIGN KEY (Customer_Location_Key) REFERENCES Dim_Locations(Customer_Location_Key)
);

CREATE INDEX IX_Fact_Orders_Date      ON Fact_Orders(Order_Date);
CREATE INDEX IX_Fact_Orders_Product   ON Fact_Orders(Product_Key);
CREATE INDEX IX_Fact_Orders_Warehouse ON Fact_Orders(Warehouse_Key);
