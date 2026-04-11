create database EcommerceDB;
use EcommerceDB ;

CREATE TABLE Categories (
    CategoryId INT PRIMARY KEY IDENTITY(1,1),
    ParentCategoryId INT NULL,
    Name NVARCHAR(50) NOT NULL,
    Slug NVARCHAR(150),
    IsDeleted BIT NOT NULL DEFAULT 0,
    CreatedAt DATETIME2 NOT NULL DEFAULT GETDATE(),
    UpdatedAt DATETIME2 NOT NULL DEFAULT GETDATE(),
    CONSTRAINT FK_Category_Parent FOREIGN KEY (ParentCategoryId) REFERENCES Categories(CategoryId)
);
CREATE TABLE Users (
    UserId INT PRIMARY KEY IDENTITY(1,1),
    FirstName NVARCHAR(50) NOT NULL, 
    LastName NVARCHAR(50) NOT NULL,
    Email NVARCHAR(100) NOT NULL UNIQUE, 
    PhoneNumber NVARCHAR(20),
    IsDeleted BIT NOT NULL DEFAULT 0,
    CreatedAt DATETIME2 NOT NULL DEFAULT GETDATE(),
    UpdatedAt DATETIME2 NOT NULL DEFAULT GETDATE()
);

CREATE TABLE Products (
    ProductId INT PRIMARY KEY IDENTITY(1,1),
    CategoryId INT NOT NULL,
    Name NVARCHAR(20) NOT NULL,
    Description NVARCHAR(50),
    Price DECIMAL(10, 2) NOT NULL,
    SKU NVARCHAR(50) UNIQUE,

    IsDeleted BIT NOT NULL DEFAULT 0,
    CreatedAt DATETIME2 NOT NULL DEFAULT GETDATE(),
    UpdatedAt DATETIME2 NOT NULL DEFAULT GETDATE(),
    CONSTRAINT FK_Product_Category FOREIGN KEY (CategoryId) REFERENCES Categories(CategoryId)
);

CREATE TABLE Inventory (
    InventoryId INT PRIMARY KEY IDENTITY(1,1),
    ProductId INT NOT NULL UNIQUE,
    StockQuantity INT NOT NULL DEFAULT 0,
    LowStockThreshold INT DEFAULT 5,
    CreatedAt DATETIME2 NOT NULL DEFAULT GETDATE(),
    UpdatedAt DATETIME2 NOT NULL DEFAULT GETDATE(),
    CONSTRAINT FK_Inventory_Product FOREIGN KEY (ProductId) REFERENCES Products(ProductId)
);

CREATE TABLE Orders (
    OrderId INT PRIMARY KEY IDENTITY(1,1),
    UserId INT NOT NULL,
    Status NVARCHAR(50) DEFAULT 'Pending', 
    TotalAmount DECIMAL(10, 2) NOT NULL,
    ShippingAddress NVARCHAR(40) NOT NULL,

    CreatedAt DATETIME2 NOT NULL DEFAULT GETDATE(),
    UpdatedAt DATETIME2 NOT NULL DEFAULT GETDATE(),
    CONSTRAINT FK_Order_User FOREIGN KEY (UserId) REFERENCES Users(UserId)
);


CREATE TABLE ProductOrders (
    OrderId INT NOT NULL,
    ProductId INT NOT NULL,
    Quantity INT NOT NULL,
    PriceAtPurchase DECIMAL(10, 2) NOT NULL, 
    CreatedAt DATETIME2 NOT NULL DEFAULT GETDATE(),
    PRIMARY KEY (OrderId, ProductId),
    CONSTRAINT FK_PO_Order FOREIGN KEY (OrderId) REFERENCES Orders(OrderId),
    CONSTRAINT FK_PO_Product FOREIGN KEY (ProductId) REFERENCES Products(ProductId)
);

CREATE TABLE Payments (
    PaymentId INT PRIMARY KEY IDENTITY(1,1),
    OrderId INT NOT NULL unique,
    TransactionId NVARCHAR(20),
    PaymentMethod NVARCHAR(30),
    Status NVARCHAR(50) DEFAULT 'Pending', 
    AmountPaid DECIMAL(10, 2) NOT NULL,
    CreatedAt DATETIME2 NOT NULL DEFAULT GETDATE(),
    UpdatedAt DATETIME2 NOT NULL DEFAULT GETDATE(),
    CONSTRAINT FK_Payment_Order FOREIGN KEY (OrderId) REFERENCES Orders(OrderId)
);

CREATE TABLE Wishlist (
    WishlistId INT PRIMARY KEY IDENTITY(1,1),
    UserId INT NOT NULL,     -- Removed UNIQUE so a user can have multiple items
    ProductId INT NOT NULL,  -- Removed UNIQUE so multiple users can wish for the same item
    CreatedAt DATETIME2 NOT NULL DEFAULT GETDATE(),
    CONSTRAINT FK_Wishlist_User FOREIGN KEY (UserId) REFERENCES Users(UserId),
    CONSTRAINT FK_Wishlist_Product FOREIGN KEY (ProductId) REFERENCES Products(ProductId)
);

CREATE TABLE ProductReviews (
    ReviewId INT PRIMARY KEY IDENTITY(1,1),
    ProductId INT NOT NULL,
    UserId INT NOT NULL,
    Rating TINYINT NOT NULL CHECK (Rating >= 1 AND Rating <= 5),
    Comment NVARCHAR(MAX),
    IsDeleted BIT NOT NULL DEFAULT 0,
    CreatedAt DATETIME2 NOT NULL DEFAULT GETDATE(),
    UpdatedAt DATETIME2 NOT NULL DEFAULT GETDATE(),
    CONSTRAINT FK_Review_Product FOREIGN KEY (ProductId) REFERENCES Products(ProductId),
    CONSTRAINT FK_Review_User FOREIGN KEY (UserId) REFERENCES Users(UserId),
    CONSTRAINT UQ_User_Product_Review UNIQUE (UserId, ProductId) -- One review per user/product
);



INSERT INTO Categories (Name, Slug) VALUES 
('Electronics', 'electronics'),
('Laptops', 'laptops'), -- We can set ParentCategoryId later
('Accessories', 'accessories');

INSERT INTO Users (FirstName, LastName, Email) VALUES 
('Ahmad', 'Krarha', 'ahmad@example.com'),
('Sara', 'Smith', 'sara.s@example.com'),
('John', 'Doe', 'j.doe@example.com');


INSERT INTO Products (CategoryId, Name, Description, Price, SKU) VALUES 
(2, 'MacBook Pro 14', 'M3 Chip, 16GB RAM', 1999.99, 'AAPL-MBP-14'),
(2, 'Dell XPS 13', 'Intel i7, 512GB SSD', 1100.00, 'DELL-XPS-13'),
(3, 'Wireless Mouse', 'Ergonomic 2.4GHz Mouse', 25.50, 'LOGI-W-MS');

INSERT INTO Inventory (ProductId, StockQuantity) VALUES (1, 10), (2, 5), (3, 50);

INSERT INTO Orders (UserId, TotalAmount, ShippingAddress, Status) VALUES (1, 2025.49, '123 Tech Street, Amman', 'Delivered');
INSERT INTO Payments (OrderId, TransactionId, PaymentMethod, Status, AmountPaid) VALUES (1, 'TXN_998877', 'Credit Card', 'Success', 2025.49);

INSERT INTO ProductOrders (OrderId, ProductId, Quantity, PriceAtPurchase) VALUES (1, 1, 1, 1999.99), (1, 3, 1, 25.50);


INSERT INTO Wishlist (UserId, ProductId) VALUES (1, 2);
INSERT INTO ProductReviews (ProductId, UserId, Rating, Comment) VALUES (1, 2, 5, 'Amazing performance!');

UPDATE Users SET PhoneNumber = '+962-700000000', 
UpdatedAt = GETDATE()
WHERE Email = 'j.doe@example.com';


UPDATE Products
SET IsDeleted = 1,
    UpdatedAt = GETDATE()
WHERE ProductId = 3;
--------------------------------------------
SELECT * FROM Products 
WHERE IsDeleted = 0 
ORDER BY Price ASC;
-------------------------scenario one 
SELECT O.OrderId, U.FirstName, U.LastName, U.Email, O.TotalAmount, O.Status
FROM Orders O
JOIN Users U ON O.UserId = U.UserId;
-------------------------scenario two 
SELECT Name, Price, SKU
FROM Products
WHERE IsDeleted = 0
ORDER BY Price ASC;
-------------------------scenario three
SELECT P.Name, AVG(R.Rating) AS AverageRating, COUNT(R.ReviewId) AS ReviewCount
FROM Products P
LEFT JOIN ProductReviews R ON P.ProductId = R.ProductId
WHERE P.IsDeleted = 0
GROUP BY P.ProductId, P.Name;
------------------------scenario four 
SELECT U.FirstName, P.Name AS Wishlist_Item, P.Price
FROM Wishlist W
JOIN Users U ON W.UserId = U.UserId
JOIN Products P ON W.ProductId = P.ProductId
WHERE W.UserId = 1;
-----------------------scenario five 
SELECT U.FirstName, U.LastName, SUM(O.TotalAmount) AS TotalSpent
FROM Users U
JOIN Orders O ON U.UserId = O.UserId
WHERE O.Status != 'Cancelled'
GROUP BY U.UserId, U.FirstName, U.LastName;
---------------------scenario six
SELECT Name, Price
FROM Products
WHERE Price BETWEEN 50.00 AND 2000.00
AND IsDeleted = 0;
--------------------scenario seven 
SELECT TOP 5 OrderId, TotalAmount, CreatedAt
FROM Orders
ORDER BY CreatedAt DESC;

