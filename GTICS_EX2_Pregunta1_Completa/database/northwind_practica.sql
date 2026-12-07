-- GTICS - Practica REST, esquema adaptado a las entidades Java del curso.
-- No elimina bases de datos ni tablas existentes.
CREATE DATABASE IF NOT EXISTS northwind CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE northwind;

CREATE TABLE IF NOT EXISTS categories (
    CategoryID INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    CategoryName VARCHAR(15) NOT NULL,
    Description TEXT,
    Picture LONGBLOB
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS suppliers (
    SupplierID INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    CompanyName VARCHAR(40) NOT NULL,
    ContactName VARCHAR(30),
    ContactTitle VARCHAR(30),
    Address VARCHAR(60),
    City VARCHAR(15),
    Region VARCHAR(15),
    PostalCode VARCHAR(10),
    Country VARCHAR(15),
    Phone VARCHAR(24),
    Fax VARCHAR(24),
    HomePage TEXT
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS products (
    ProductID INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    ProductName VARCHAR(40) NOT NULL,
    SupplierID INT,
    CategoryID INT,
    QuantityPerUnit VARCHAR(20),
    UnitPrice DECIMAL(10,4) DEFAULT 0,
    UnitsInStock INT DEFAULT 0,
    UnitsOnOrder INT DEFAULT 0,
    ReorderLevel INT DEFAULT 0,
    Discontinued BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT fk_product_supplier FOREIGN KEY (SupplierID) REFERENCES suppliers(SupplierID),
    CONSTRAINT fk_product_category FOREIGN KEY (CategoryID) REFERENCES categories(CategoryID)
) ENGINE=InnoDB;

INSERT IGNORE INTO categories (CategoryID, CategoryName, Description) VALUES
(1, 'Beverages', 'Soft drinks, coffees, teas, beers, and ales'),
(2, 'Condiments', 'Sauces, seasonings and spreads'),
(3, 'Confections', 'Desserts and sweets'),
(4, 'Dairy Products', 'Cheeses'),
(5, 'Grains/Cereals', 'Bread and cereals'),
(6, 'Meat/Poultry', 'Prepared meats'),
(7, 'Produce', 'Dried fruit and vegetables'),
(8, 'Seafood', 'Fish and seafood');

INSERT IGNORE INTO suppliers (SupplierID, CompanyName, ContactName, ContactTitle, Address, City, PostalCode, Country) VALUES
(1, 'Exotic Liquids', 'Charlotte Cooper', 'Purchasing Manager', '49 Gilbert St.', 'London', 'EC1 4SD', 'UK'),
(2, 'New Orleans Cajun Delights', NULL, NULL, NULL, 'New Orleans', NULL, 'USA'),
(3, 'Grandma Kellys Homestead', NULL, NULL, NULL, NULL, NULL, 'USA'),
(4, 'Tokyo Traders', NULL, NULL, NULL, 'Tokyo', NULL, 'Japan');

INSERT IGNORE INTO products (ProductID, ProductName, SupplierID, CategoryID, QuantityPerUnit, UnitPrice, UnitsInStock, UnitsOnOrder, ReorderLevel, Discontinued) VALUES
(1, 'Chai', 1, 1, '10 boxes x 20 bags', 18, 39, 0, 10, FALSE),
(2, 'Chang', 1, 1, '24 - 12 oz bottles', 19, 17, 40, 25, FALSE),
(3, 'Aniseed Syrup', 1, 2, '12 - 550 ml bottles', 10, 13, 70, 25, FALSE),
(4, 'Chef Anton Cajun Seasoning', 2, 2, '48 - 6 oz jars', 22, 53, 0, 0, FALSE),
(5, 'Chef Anton Gumbo Mix', 2, 2, '36 boxes', 21.35, 0, 0, 0, TRUE),
(6, 'Grandmas Boysenberry Spread', 3, 2, '12 - 8 oz jars', 25, 120, 0, 25, FALSE),
(7, 'Uncle Bobs Organic Dried Pears', 3, 7, '12 - 1 lb pkgs.', 30, 15, 0, 10, FALSE),
(8, 'Northwoods Cranberry Sauce', 3, 2, '12 - 12 oz jars', 40, 6, 0, 0, FALSE),
(9, 'Mishi Kobe Niku', 4, 6, '18 - 500 g pkgs.', 97, 29, 0, 0, TRUE),
(10, 'Ikura', 4, 8, '12 - 200 ml jars', 31, 31, 0, 0, FALSE);

SHOW TABLES;
SELECT * FROM products;
