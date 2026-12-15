-- PostgreSQL 14+ schema for the 12-table Zomato BI training dataset.
-- Create tables first; load cleaned CSVs in FK dependency order.
CREATE TABLE cities(
 CityID INTEGER PRIMARY KEY, City VARCHAR(100) NOT NULL UNIQUE,
 Population BIGINT CHECK(Population>0), Region VARCHAR(50), AverageIncome NUMERIC(12,2)
);
CREATE TABLE customers(
 CustomerID INTEGER PRIMARY KEY, Name VARCHAR(150), Age SMALLINT CHECK(Age BETWEEN 0 AND 100),
 Gender VARCHAR(20), Phone VARCHAR(15), Email VARCHAR(150), City VARCHAR(100) NOT NULL,
 State VARCHAR(100), Pincode VARCHAR(10), RegistrationDate DATE, Membership VARCHAR(30),
 TotalOrders INTEGER DEFAULT 0 CHECK(TotalOrders>=0), PreferredCuisine VARCHAR(50),
 FOREIGN KEY(City) REFERENCES cities(City)
);
CREATE TABLE restaurants(
 RestaurantID INTEGER PRIMARY KEY, RestaurantName VARCHAR(150) NOT NULL, Cuisine VARCHAR(50),
 City VARCHAR(100) NOT NULL, Area VARCHAR(100), OpeningTime TIME, ClosingTime TIME,
 Rating NUMERIC(2,1) CHECK(Rating BETWEEN 1 AND 5), AverageCost NUMERIC(10,2) CHECK(AverageCost>=0),
 OwnerName VARCHAR(150), RestaurantType VARCHAR(50), Latitude NUMERIC(9,6), Longitude NUMERIC(9,6),
 FOREIGN KEY(City) REFERENCES cities(City)
);
CREATE TABLE menu(
 FoodItemID INTEGER PRIMARY KEY, RestaurantID INTEGER NOT NULL, FoodName VARCHAR(150) NOT NULL,
 Category VARCHAR(50), Price NUMERIC(10,2) CHECK(Price>=0), PreparationTime SMALLINT CHECK(PreparationTime>=0),
 Calories SMALLINT, Availability VARCHAR(5), FOREIGN KEY(RestaurantID) REFERENCES restaurants(RestaurantID)
);
CREATE TABLE delivery_partners(
 DeliveryPartnerID INTEGER PRIMARY KEY, Name VARCHAR(150) NOT NULL, Age SMALLINT CHECK(Age BETWEEN 16 AND 70),
 Gender VARCHAR(20), VehicleType VARCHAR(30), JoiningDate DATE, City VARCHAR(100) NOT NULL,
 Rating NUMERIC(2,1) CHECK(Rating BETWEEN 1 AND 5), CompletedDeliveries INTEGER DEFAULT 0 CHECK(CompletedDeliveries>=0),
 AverageDeliveryTime NUMERIC(6,2) CHECK(AverageDeliveryTime>=0), FOREIGN KEY(City) REFERENCES cities(City)
);
CREATE TABLE promotions(
 PromotionID INTEGER PRIMARY KEY, CouponCode VARCHAR(20) NOT NULL UNIQUE,
 DiscountPercentage SMALLINT CHECK(DiscountPercentage BETWEEN 0 AND 100),
 CampaignName VARCHAR(150), StartDate DATE NOT NULL, EndDate DATE NOT NULL,
 CHECK(EndDate>=StartDate)
);
CREATE TABLE orders(
 OrderID INTEGER PRIMARY KEY, CustomerID INTEGER NOT NULL, RestaurantID INTEGER NOT NULL,
 DeliveryPartnerID INTEGER NOT NULL, OrderDate DATE NOT NULL, OrderTime TIME NOT NULL,
 DeliveryTimeMinutes SMALLINT CHECK(DeliveryTimeMinutes>=0), FoodCost NUMERIC(10,2) CHECK(FoodCost>=0),
 DeliveryFee NUMERIC(8,2) CHECK(DeliveryFee>=0), Discount NUMERIC(8,2) DEFAULT 0 CHECK(Discount>=0),
 CouponCode VARCHAR(20), GST NUMERIC(8,2) DEFAULT 0 CHECK(GST>=0), FinalAmount NUMERIC(10,2) CHECK(FinalAmount>=0),
 OrderStatus VARCHAR(30) NOT NULL, PaymentMethod VARCHAR(30),
 FOREIGN KEY(CustomerID) REFERENCES customers(CustomerID),
 FOREIGN KEY(RestaurantID) REFERENCES restaurants(RestaurantID),
 FOREIGN KEY(DeliveryPartnerID) REFERENCES delivery_partners(DeliveryPartnerID),
 FOREIGN KEY(CouponCode) REFERENCES promotions(CouponCode)
);
CREATE TABLE order_items(
 OrderItemID INTEGER PRIMARY KEY, OrderID INTEGER NOT NULL, FoodItemID INTEGER NOT NULL,
 Quantity SMALLINT CHECK(Quantity>0), UnitPrice NUMERIC(10,2) CHECK(UnitPrice>=0),
 TotalPrice NUMERIC(10,2) CHECK(TotalPrice>=0),
 FOREIGN KEY(OrderID) REFERENCES orders(OrderID), FOREIGN KEY(FoodItemID) REFERENCES menu(FoodItemID)
);
CREATE TABLE payments(
 PaymentID INTEGER PRIMARY KEY, OrderID INTEGER NOT NULL, PaymentMethod VARCHAR(30),
 PaymentStatus VARCHAR(20), TransactionID VARCHAR(30), PaymentDate DATE,
 FOREIGN KEY(OrderID) REFERENCES orders(OrderID)
);
CREATE TABLE customer_feedback(
 FeedbackID INTEGER PRIMARY KEY, OrderID INTEGER NOT NULL,
 CustomerRating SMALLINT CHECK(CustomerRating BETWEEN 1 AND 5),
 DeliveryRating SMALLINT CHECK(DeliveryRating BETWEEN 1 AND 5),
 FoodRating SMALLINT CHECK(FoodRating BETWEEN 1 AND 5), Review TEXT, Sentiment VARCHAR(20),
 FOREIGN KEY(OrderID) REFERENCES orders(OrderID)
);
CREATE TABLE weather(
 WeatherID INTEGER PRIMARY KEY, City VARCHAR(100) NOT NULL, Date DATE NOT NULL,
 Temperature NUMERIC(5,2), Rainfall NUMERIC(6,2), Humidity SMALLINT,
 WeatherCondition VARCHAR(30), FOREIGN KEY(City) REFERENCES cities(City)
);
CREATE TABLE traffic(
 TrafficID INTEGER PRIMARY KEY, City VARCHAR(100) NOT NULL, Date DATE NOT NULL,
 Time TIME NOT NULL, TrafficLevel VARCHAR(20), AverageSpeed NUMERIC(5,2),
 FOREIGN KEY(City) REFERENCES cities(City)
);
CREATE INDEX idx_orders_customer_date ON orders(CustomerID,OrderDate);
CREATE INDEX idx_orders_restaurant_date ON orders(RestaurantID,OrderDate);
CREATE INDEX idx_weather_city_date ON weather(City,Date);
CREATE INDEX idx_traffic_city_date ON traffic(City,Date);
