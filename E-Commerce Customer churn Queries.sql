USE ecomm;
SELECT * FROM customer_churn;
SET SQL_SAFE_UPDATES=0;


/**➢Impute mean for the following columns, and round off to the nearest integer if
 required: WarehouseToHome, HourSpendOnApp, OrderAmountHikeFromlastYear,
 DaySinceLastOrder.**/

/**Handling Missing Values & Imputation in WarehouseToHome**/
SET @WarehouseToHomeAvg=(SELECT ROUND(AVG(WarehouseToHome)) FROM customer_churn);
SELECT @WarehouseToHomeAvg;
UPDATE customer_churn 
SET WarehouseToHome=@WarehouseToHomeAvg
WHERE WarehouseToHome IS NULL;

/**➢Rename the column"HourSpendOnApp" to "HoursSpentOnApp".**/
ALTER TABLE customer_churn
RENAME COLUMN HourSpendOnApp TO HoursSpentOnApp;

/** Handling Missing Vaues: & Imputation in HourSpendOnApp **/

 SET @HoursSpentAvg=(SELECT ROUND(AVG(HoursSpentOnApp)) FROM customer_churn);
 SELECT @HoursSpentAvg;
  UPDATE customer_churn
 SET HoursSpentOnApp=@HoursSpentAvg
 WHERE HoursSpentOnApp IS NULL ;
 
/**Handling Missing Values & Imputation On OrderAmountHikeFromlastYear**/

SET @OrderAmountHikeFromlastAvg=(SELECT ROUND(AVG( OrderAmountHikeFromlastYear)) FROM customer_churn);
SELECT @OrderAmountHikeFromlastAvg;
UPDATE customer_churn
SET OrderAmountHikeFromlastYear=@OrderAmountHikeFromlastAvg
WHERE OrderAmountHikeFromlastYear IS NULL;

/**Handling Missing Values &  Imputation On DaySinceLastOrder **/

SET @DaySinceLastOrderAvg=(SELECT ROUND(AVG(DaySinceLastOrder)) FROM customer_churn);
 SELECT @DaySinceLastOrderAvg;
 UPDATE customer_churn
 SET DaySinceLastOrder=@DaySinceLastOrderAvg
 WHERE DaySinceLastOrder IS NULL;
 
 -- Imputemodeforthefollowing columns: Tenure, CouponUsed, OrderCount
 
 /** Handling Missing Vaues: & Imputation in Tenure **/ 
 SET @Tenuremode=(SELECT Tenure FROM customer_churn GROUP BY Tenure ORDER BY Count(*) DESC LIMIT 1);
SELECT @Tenuremode;
UPDATE   customer_churn
SET Tenure=@Tenuremode
WHERE Tenure IS NULL;
 
/** Handling Missing Vaues: & Imputation in Couponused**/

SET @CouponUsedmode=(SELECT CouponUsed FROM customer_churn GROUP BY CouponUsed  ORDER BY COUNT(*) DESC LIMIT 1);
 SELECT @CouponUsedmode;
 UPDATE customer_churn
 SET CouponUsed=@CouponUsedmode
 WHERE CouponUsed IS NULL ;
 
/**Handling Missing Values & Imputation On OrderCount**/

SET @OrderCountmode=(SELECT OrderCount FROM customer_churn GROUP BY OrderCount ORDER BY COUNT(*) DESC LIMIT 1 );
SELECT @OrderCountmode;
UPDATE customer_churn
SET OrderCount=@OrderCountmode
WHERE OrderCount IS NULL;
 
/**Handle outliers in the 'WarehouseToHome' column by deleting rows where the
 values are greater than 100**/
 
 DELETE FROM customer_churn
WHERE WarehouseToHome>100 ;

 SELECT * from customer_churn;
 
 /**Replace occurrences of “Phone” in the 'PreferredLoginDevice' column and
 “Mobile” in the 'PreferedOrderCat' column with “Mobile Phone” to ensure
 uniformity.**/
 
UPDATE customer_churn
SET PreferredLoginDevice  = CASE
	WHEN  PreferredLoginDevice='Phone' THEN 'Mobile Phone'
	ELSE PreferredLoginDevice
END;

UPDATE customer_churn
SET PreferedOrderCat  = CASE
	WHEN  PreferedOrderCat='Mobile' THEN 'Mobile Phone'
	ELSE PreferedOrderCat
    
END;

 SELECT * FROM customer_churn;
  
/**Standardize payment mode values: Replace "COD" with "Cash on Delivery" and
 "CC" with "Credit Card" in the PreferredPaymentMode column**/
  
UPDATE customer_churn
 SET PreferredPaymentMode = CASE
	WHEN PreferredPaymentMode = 'CC' THEN 'Credit Card'
    WHEN PreferredPaymentMode = 'COD' THEN 'Cash on Delivery'
	ELSE PreferredPaymentMode
END;

/** Data Transformation:**/
 /**Column Renaming:**/
 
 /**➢Rename the column"PreferedOrderCat" to "PreferredOrderCat".**/
 
ALTER TABLE customer_churn
RENAME COLUMN  PreferedOrderCat TO  PreferredOrderCat ;

 /**Creating New Columns:**/
 
 /**➢Create a new column named ‘ComplaintReceived’ with values "Yes" if the
 corresponding value in the ‘Complain’ is 1, and "No" otherwise**/
 
ALTER TABLE customer_churn
ADD COLUMN ComplaintReceived ENUM ('Yes','No');

UPDATE customer_churn
SET ComplaintReceived=IF(Complain='1','Yes','No');

/**Create a new column named 'ChurnStatus'. Set its value to “Churned” if the
 corresponding value in the 'Churn' column is 1, else assign “Active”*/
 
ALTER TABLE customer_churn
ADD COLUMN ChurnStatus ENUM ('Churned','Active');

UPDATE customer_churn
SET ChurnStatus=IF(Churn='1','Churned','Active');

SELECT Churn,ChurnStatus FROM customer_churn;
/**Drop the columns"Churn" and "Complain" from the table**/
ALTER TABLE customer_churn
DROP  COLUMN Churn;

ALTER TABLE customer_churn
DROP COLUMN Complain ;
select * from Customer_churn;
/** Data Exploration and Analysis:**/

 /**➢ Retrieve the count of churned and active customers from the dataset**/
 
SELECT ChurnStatus,COUNT(*) ChurnedStatusCount FROM customer_churn GROUP BY ChurnStatus;

/**Display the average tenure and total cashback amount of customers who
 churned**/

SELECT  ChurnStatus,AVG( tenure) Avg_Tenure ,SUM(CashbackAmount) Total_cashback FROM customer_churn WHERE ChurnStatus='Churned';

SELECT * FROM customer_churn;

/** Determine the percentage of churned customers who complained**/

SELECT CONCAT(ROUND(COUNT(*)/(SELECT COUNT(*) FROM customer_churn) *100,2),'%') AS churned_percentage
FROM customer_churn
 WHERE ChurnStatus='Churned' AND ComplaintReceived='Yes'
GROUP BY ComplaintReceived;

/** Find the gender distribution of customers who complained.**/
SELECT  Gender,COUNT(Gender) GenderCount FROM customer_churn WHERE ComplaintReceived='Yes'  GROUP BY Gender;


/** Identify the city tier with the highest number of churned customers whose
 preferred order category is Laptop & Accessory**/

 
 SELECT CityTier,COUNT(CityTier) CityTierCount
 FROM customer_churn 
WHERE PreferredOrderCat = 'Laptop & Accessory' AND ChurnStatus='Churned'
GROUP BY CityTier ORDER BY CityTierCount DESC LIMIT 1;


/**Identify the most preferred payment mode among active customers.**/

SELECT PreferredPaymentMode,COUNT(*) PreferredPaymentModeCount 
FROM customer_churn WHERE ChurnStatus='Active'GROUP BY PreferredPaymentMode ORDER BY PreferredPaymentModeCount DESC LIMIT 1;

/**Calculate the total order amount hike from last year for customers who are single
 and prefer mobile phones for ordering**/
 
 SELECT SUM(OrderAmountHikeFromlastYear) AS Total_order_amount_hike_from_last_year
 FROM customer_churn
 WHERE PreferredOrderCat='Mobile Phone' AND MaritalStatus='Single';

 /**Find theaveragenumberofdevices registered among customers who used UPI as
 their preferred payment mode.**/
 
 SELECT ROUND(AVG(NumberOfDeviceRegistered)) AVG_NumberOfDeviceRegistered FROM customer_churn
 WHERE PreferredPaymentMode='UPI';
 
 SELECT * from customer_churn;
 
 /** Determine thecity tier with the highest number of customers**/
 
 SELECT COUNT(CityTier)  HighCountCityTier FROM customer_churn GROUP BY CityTier ORDER BY CityTier DESC LIMIT 1 ;
 
  /**Identify the gender that utilized the highest number of coupons**/
  
  SELECT Gender,SUM(CouponUsed) TotalCouponUsed FROM customer_churn GROUP BY  Gender ORDER BY TotalCouponUsed DESC LIMIT 1  ;
  
  /**List the number of customers and the maximum hours spent on the app in each
 preferred order category.**/
 
 SELECT PreferredOrderCat,COUNT(*) CustomersCount ,MAX(HoursSpentOnApp) MAX_HourSpentOnApp FROM customer_churn GROUP BY PreferredOrderCat;
 
 SELECT * FROM customer_churn;
 
 /** Calculate the total order count for customers who prefer using credit cards and
 have the maximum satisfaction score**/
 
 SELECT SUM(OrderCount) Total_OrderCount,MAX(SatisfactionScore) Max_SatisfactionScore FROM customer_churn WHERE PreferredPaymentMode='Credit Card';
 
   /**How many customers are there who spent only one hour on the app and days
 since their last order was more than 5**/
 SELECT  COUNT(*) CustomersCount FROM customer_churn 
 WHERE HoursSpentOnApp=1 AND DaySinceLastOrder>5;


SELECT * FROM customer_churn;

/**What is the average satisfaction score of customers who have complained?**/

SELECT ROUND(AVG(SatisfactionScore)) AVG_SatisfactionScore FROM customer_churn
WHERE ComplaintReceived='Yes';

/**List the preferred order category among customers who used more than 5
 coupons.**/
 
 SELECT PreferredOrderCat,COUNT(PreferredOrderCat) CategoryCount FROM customer_churn WHERE CouponUsed>5 GROUP BY PreferredOrderCat ORDER BY CategoryCount DESC  ; 
 
 SELECT * FROM customer_churn;
 
  /**List the top 3 preferred order categories with the highest average cashback
 amount**/
 
 /**SELECT AVG(CashbackAmount)FROM customer_churn ;**/
 SELECT PreferredOrderCat ,ROUND(avg(CashbackAmount)) AVG_CashbackAmount FROM customer_churn   GROUP BY PreferredOrderCat  ORDER BY AVG_CashbackAmount  DESC LIMIT 3 ;
 
/** Find the preferred payment modes of customers whose average tenure is 10
 months and have placed more than 500 orders**/
 
SELECT PreferredPaymentMode,SUM(ordercount) AS totalordercount,ROUND(AVG(Tenure)) AS AvgTenure
FROM customer_churn
GROUP BY PreferredPaymentMode
HAVING  totalordercount>500 AND AvgTenure=10;
 
SELECT * FROM customer_churn;

/**Categorize customers based on their distance from the warehouse to home such
 as 'Very Close Distance' for distances <=5km, 'Close Distance' for <=10km,
 'Moderate Distance' for <=15km, and 'Far Distance' for >15km. Then, display the
 churn status breakdown for each distance category**/
 
 SELECT 
	CASE
		WHEN WarehouseToHome<=5 THEN 'Very Close Distance'
        WHEN  WarehouseToHome<=10 THEN ' Close Distance'
        WHEN  WarehouseToHome<=15 THEN ' Moderate Distance'
		ELSE 'Far Distance'
	END AS distancecategory,
    COUNT(ChurnStatus) AS Churned_Customers
        FROM customer_churn
        WHERE ChurnStatus='Churned'
        GROUP BY distancecategory;
     
        
/**List the customer’s order details who are married, live in City Tier-1, and their
 order counts are more than the average number of orders placed by all
 customers**/
 -- SELECT AVG(OrderCount) FROM customer_churn;
 SELECT CustomerID,MaritalStatus, CityTier,OrderCount 
 FROM customer_churn 
 WHERE MaritalStatus='Married' AND CityTier=1
 GROUP BY CustomerID
 Having  OrderCount>(SELECT AVG(OrderCount) FROM customer_churn );
 
  /*Create a ‘customer_returns’ table in the ‘ecomm’ database and insert the
 following data:*/
 CREATE TABLE customer_returns(
 ReturnID INT  PRIMARY KEY,
 CustomerID INT,
 ReturnDate DATE,
 RefundAmount INT,
 FOREIGN KEY (CustomerID) REFERENCES customer_churn(CustomerID )
 );
 
 INSERT INTO customer_returns VALUES
 (1001, 50022,'2023-01-01',2130) ,
 (1002,50316,'2023-01-23',2000),
 (1003,51099,'2023-02-14',2290),
(1004,52321,'2023-03-08',2510),
 (1005,52928,'2023-03-20',3000),
  (1006,53749,'2023-04-17',1740),
 (1007,54206 ,'2023-04-21',3250),
 (1008,54838 ,'2023-04-30',1990);

/**b) Display the return details along with the customer details of those who have churned and have made complaints**/

SELECT r.*,c.CustomerID,c.ChurnStatus,c.ComplaintReceived FROM customer_returns r
INNER JOIN customer_churn c
ON r.CustomerID=c.CustomerID
WHERE c.ComplaintReceived='Yes'AND ChurnStatus="Churned";
 
 
 SELECT * FROM customer_churn;
        
 
 
 
 
 
 
 
 
 
 

 
 