CREATE TABLE SuratReal_estate (
    Property_Name            VARCHAR(100),
    Locality                 VARCHAR(100),
    Area_With_Type           VARCHAR(100),
    Transactions             VARCHAR(50),
    Status                   VARCHAR(50),
    Floor_For_Sale           INT,
    Total_Floors             INT,
    Furnishing               VARCHAR(50),
    Facing                   VARCHAR(50),
    Given_price_per_sqft     DECIMAL(15,2),
    Clean_total_price        DECIMAL(15,2),
    Clean_sqft               DECIMAL(15,2),
    Calculated_price_sqft    DECIMAL(15,2),
    Price_Deviation_Percent  DECIMAL(10,2),
    Reliability_Category     VARCHAR(50)
);

Select * from SuratReal_estate;
--1.Master Fact Table
SELECT 
    Property_Name,
    Locality,
    Transactions as Transaction,
    Status,
    Floor_For_Sale,
    Total_Floors,
    Furnishing,
    Facing,
    Clean_total_price,
    Clean_sqft,
    Calculated_price_sqft,
    Price_Deviation_Percent,
    Reliability_Category,
    
    -- Property Category
    CASE 
        WHEN Property_Name ILIKE '%shop%' OR 
             Property_Name ILIKE '%office%' OR 
             Property_Name ILIKE '%showroom%' OR 
             Property_Name ILIKE '%plot%' OR 
             Property_Name ILIKE '%land%' OR
             Property_Name ILIKE '%industrial%' OR
             Property_Name ILIKE '%warehouse%'
        THEN 'Commercial' 
        ELSE 'Residential' 
    END AS Property_Category,
    
    -- BHK Type
    CASE 
        WHEN Property_Name ILIKE '%1 bhk%' OR Property_Name ILIKE '%1bhk%' THEN '1 BHK'
        WHEN Property_Name ILIKE '%2 bhk%' OR Property_Name ILIKE '%2bhk%' THEN '2 BHK'
        WHEN Property_Name ILIKE '%3 bhk%' OR Property_Name ILIKE '%3bhk%' THEN '3 BHK'
        WHEN Property_Name ILIKE '%4 bhk%' OR Property_Name ILIKE '%4bhk%' THEN '4 BHK'
        WHEN Property_Name ILIKE '%5 bhk%' OR Property_Name ILIKE '%5bhk%' THEN '5+ BHK'
        ELSE 'Other'
    END AS BHK_Type,
    
    -- Price Segment
    CASE 
        WHEN Clean_total_price <= 5000000 THEN 'Budget (<50L)'
        WHEN Clean_total_price <= 10000000 THEN 'Mid (50L-1Cr)'
        WHEN Clean_total_price <= 20000000 THEN 'Premium (1-2Cr)'
        ELSE 'Luxury (>2Cr)'
    END AS Price_Segment,
    
    -- Size Segment
    CASE 
        WHEN Clean_sqft <= 1000 THEN 'Small (<1000)'
        WHEN Clean_sqft <= 2000 THEN 'Medium (1000-2000)'
        ELSE 'Large (>2000)'
    END AS Size_Segment,
    
    -- Floor Category
    CASE 
        WHEN Floor_For_Sale < 0 THEN 'Basement'
        WHEN Floor_For_Sale = 0 THEN 'Ground'
        WHEN Floor_For_Sale BETWEEN 1 AND 4 THEN 'Low (1-4)'
        WHEN Floor_For_Sale BETWEEN 5 AND 9 THEN 'Mid (5-9)'
        WHEN Floor_For_Sale >= 10 THEN 'High (10+)'
        ELSE 'Unknown'
    END AS Floor_Category
FROM SuratReal_estate
WHERE Clean_sqft > 0 
  AND Clean_total_price > 0;


  --2.Locality Price Summary

SELECT 
    Locality,
    COUNT(*) AS Properties,
    ROUND(AVG(Clean_total_price), 0) AS Avg_Price,
    ROUND(AVG(Calculated_price_sqft), 0) AS Avg_Price_Sqft,
    ROUND(AVG(Clean_sqft), 0) AS Avg_Area,
    ROUND(AVG(Price_Deviation_Percent), 1) AS Avg_Deviation,
    SUM(CASE WHEN Reliability_Category = 'Reliable' THEN 1 ELSE 0 END) AS Reliable_Count
FROM SuratReal_estate
WHERE Clean_sqft > 0 AND Clean_total_price > 0
GROUP BY Locality
HAVING COUNT(*) >= 10
ORDER BY Properties DESC
LIMIT 50;

--3.Overall Market Summary
SELECT 
    COUNT(*) as Total_Properties,
    COUNT(DISTINCT Locality) as Total_Localities,
    ROUND(AVG(Clean_total_price), 0) as Avg_Price,
    ROUND(AVG(Calculated_price_sqft), 0) as Avg_Price_Sqft,
    ROUND(AVG(Clean_sqft), 0) as Avg_Area,
    ROUND(AVG(Price_Deviation_Percent), 1) as Avg_Deviation,
    SUM(CASE WHEN Transaction ILIKE '%new%' THEN 1 ELSE 0 END) as New_Properties,
    SUM(CASE WHEN Transaction ILIKE '%resale%' THEN 1 ELSE 0 END) as Resale_Properties,
    SUM(CASE WHEN Reliability_Category = 'Reliable' THEN 1 ELSE 0 END) as Reliable_Properties
FROM SuratReal_estate
WHERE Clean_sqft > 0 AND Clean_total_price > 0;

--4.Commercial vs Residential
SELECT 
    CASE 
        WHEN Property_Name ILIKE '%shop%' OR 
             Property_Name ILIKE '%office%' OR 
             Property_Name ILIKE '%showroom%' OR 
             Property_Name ILIKE '%plot%' OR 
             Property_Name ILIKE '%land%'
        THEN 'Commercial' 
        ELSE 'Residential' 
    END as Category,
    COUNT(*) as Count,
    ROUND(AVG(Clean_total_price), 0) as Avg_Price,
    ROUND(AVG(Calculated_price_sqft), 0) as Avg_Price_Sqft,
    ROUND(AVG(Clean_sqft), 0) as Avg_Area,
    ROUND(AVG(Price_Deviation_Percent), 1) as Avg_Deviation
FROM SuratReal_estate
WHERE Clean_sqft > 0 AND Clean_total_price > 0
GROUP BY Category;


--5:Price trends by BHK configuration
SELECT 
    CASE 
        WHEN Property_Name ILIKE '%1 bhk%' THEN '1 BHK'
        WHEN Property_Name ILIKE '%2 bhk%' THEN '2 BHK'
        WHEN Property_Name ILIKE '%3 bhk%' THEN '3 BHK'
        WHEN Property_Name ILIKE '%4 bhk%' THEN '4 BHK'
        ELSE 'Other'
    END as BHK,
    COUNT(*) as Count,
    ROUND(AVG(Clean_total_price), 0) as Avg_Price,
    ROUND(AVG(Calculated_price_sqft), 0) as Avg_Price_Sqft,
    ROUND(AVG(Clean_sqft), 0) as Avg_Area
FROM SuratReal_estate
WHERE Clean_sqft > 0 AND Clean_total_price > 0 AND Property_Name ILIKE '%bhk%'
GROUP BY BHK
ORDER BY BHK;


--6.Deviation Distribution

SELECT 
    CASE 
        WHEN Price_Deviation_Percent <= 10 THEN 'Low (<=10%)'
        WHEN Price_Deviation_Percent <= 20 THEN 'Moderate (10-25%)'
        ELSE 'High (>25%)'
    END as Deviation_Level,
    COUNT(*) as Count,
    ROUND(AVG(Calculated_price_sqft), 0) as Avg_Price_Sqft,
    ROUND(AVG(Price_Deviation_Percent), 1) as Avg_Deviation,
    SUM(CASE WHEN Reliability_Category = 'Reliable' THEN 1 ELSE 0 END) as Reliable_Count
FROM SuratReal_estate
WHERE Clean_sqft > 0 AND Clean_total_price > 0 AND Price_Deviation_Percent IS NOT NULL
GROUP BY 1
ORDER BY 
    CASE 
        WHEN CASE 
            WHEN Price_Deviation_Percent <= 10 THEN 'Low (<=10%)'
            WHEN Price_Deviation_Percent <= 20 THEN 'Moderate (10-25%)'
            ELSE 'High (>25%)'
        END = 'Low (<=10%)' THEN 1
        WHEN CASE 
            WHEN Price_Deviation_Percent <= 10 THEN 'Low (<=10%)'
            WHEN Price_Deviation_Percent <= 20 THEN 'Moderate (10-25%)'
            ELSE 'High (>25%)'
        END = 'Moderate (10-25%)' THEN 2
        ELSE 3
    END;
	
--7. Locality Deviation Ranking
	SELECT 
    Locality,
    COUNT(*) as Properties,
    ROUND(AVG(Price_Deviation_Percent), 1) as Avg_Deviation,
    ROUND(AVG(Calculated_price_sqft), 0) as Avg_Price_Sqft,
    ROUND(100.0 * SUM(CASE WHEN Reliability_Category = 'Reliable' THEN 1 ELSE 0 END) / COUNT(*), 1) as Reliable_Pct
FROM SuratReal_estate
WHERE Clean_sqft > 0 AND Clean_total_price > 0 AND Price_Deviation_Percent IS NOT NULL
GROUP BY Locality
HAVING COUNT(*) >= 10
ORDER BY Avg_Deviation
LIMIT 15;


--8: Locality Premium Calculator

WITH Market_Avg AS (
    SELECT AVG(Calculated_price_sqft) as Market_Avg
    FROM Real_Estate
    WHERE Clean_sqft > 0 AND Clean_total_price > 0
)
SELECT 
    Locality,
    COUNT(*) as Properties,
    ROUND(AVG(Calculated_price_sqft), 0) as Locality_Avg_Sqft,
    (SELECT ROUND(Market_Avg, 0) FROM Market_Avg) as Market_Avg_Sqft,
    ROUND(100.0 * (AVG(Calculated_price_sqft) - (SELECT Market_Avg FROM Market_Avg)) / 
          (SELECT Market_Avg FROM Market_Avg), 1) as Premium_Percentage,
    CASE 
        WHEN AVG(Calculated_price_sqft) > (SELECT Market_Avg FROM Market_Avg) * 1.2 THEN 'Premium (>20%)'
        WHEN AVG(Calculated_price_sqft) > (SELECT Market_Avg FROM Market_Avg) * 0.8 THEN 'Average'
        ELSE 'Affordable (<-20%)'
    END as Locality_Class
FROM SuratReal_estate
WHERE Clean_sqft > 0 AND Clean_total_price > 0
GROUP BY Locality
HAVING COUNT(*) >= 10
ORDER BY Premium_Percentage DESC;


--9: Floor Impact/ Price by floor level
SELECT 
    CASE 
        WHEN Floor_For_Sale = 0 THEN 'Ground'
        WHEN Floor_For_Sale BETWEEN 1 AND 4 THEN 'Low (1-4)'
        WHEN Floor_For_Sale >= 5 THEN 'High (5+)'
    END as Floor_Level,
    COUNT(*) as Count,
    ROUND(AVG(Calculated_price_sqft), 0) as Avg_Price_Sqft
FROM SuratReal_estate
WHERE Clean_sqft > 0 AND Clean_total_price > 0 AND Floor_For_Sale >= 0
GROUP BY Floor_Level
ORDER BY Avg_Price_Sqft DESC;

--10: Price Segment Distribution/Market distribution by price range
SELECT 
    CASE 
        WHEN Clean_total_price <= 5000000 THEN 'Budget (<50L)'
        WHEN Clean_total_price <= 10000000 THEN 'Mid (50L-1Cr)'
        WHEN Clean_total_price <= 20000000 THEN 'Premium (1-2Cr)'
        ELSE 'Luxury (>2Cr)'
    END as Price_Segment,
    COUNT(*) as Count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) as Market_Share_Pct,
    ROUND(AVG(Calculated_price_sqft), 0) as Avg_Price_Sqft
FROM SuratReal_estate
WHERE Clean_sqft > 0 AND Clean_total_price > 0
GROUP BY Price_Segment
ORDER BY MIN(Clean_total_price);

--11. -- New vs Resale distribution to identify emerging vs established areas
SELECT 
    Locality,
    COUNT(*) as Total_Properties,
    
    -- Transaction Type Breakdown
    SUM(CASE WHEN Transactions ILIKE '%new%' THEN 1 ELSE 0 END) as New_Properties,
    SUM(CASE WHEN Transactions ILIKE '%resale%' THEN 1 ELSE 0 END) as Resale_Properties,
    ROUND(100.0 * SUM(CASE WHEN Transactions ILIKE '%new%' THEN 1 ELSE 0 END) / COUNT(*), 1) as New_Percentage,
    
    -- Market Maturity Classification
    CASE 
        WHEN 100.0 * SUM(CASE WHEN Transactions ILIKE '%new%' THEN 1 ELSE 0 END) / COUNT(*) >= 70 
        THEN 'Emerging (70%+ New)'
        WHEN 100.0 * SUM(CASE WHEN Transactions ILIKE '%new%' THEN 1 ELSE 0 END) / COUNT(*) >= 40 
        THEN 'Developing (40-70% New)'
        ELSE 'Mature (<40% New)'
    END as Market_Stage,
    
    -- Price Comparison
    ROUND(AVG(CASE WHEN Transactions ILIKE '%new%' THEN Calculated_price_sqft END), 0) as Avg_New_Price_Sqft,
    ROUND(AVG(CASE WHEN Transactions ILIKE '%resale%' THEN Calculated_price_sqft END), 0) as Avg_Resale_Price_Sqft,
    ROUND(AVG(CASE WHEN Transactions ILIKE '%new%' THEN Calculated_price_sqft END) - 
          AVG(CASE WHEN Transactions ILIKE '%resale%' THEN Calculated_price_sqft END), 0) as Price_Gap,
    
    ROUND(AVG(Calculated_price_sqft), 0) as Overall_Avg_Price_Sqft
    
FROM SuratReal_estate
WHERE Clean_sqft > 0 AND Clean_total_price > 0
GROUP BY Locality
HAVING COUNT(*) >= 10
ORDER BY New_Percentage DESC;

---12.Commercial vs Residential concentration by area
SELECT 
    Locality,
    COUNT(*) as Total_Properties,
    
    -- Property Category Breakdown
    SUM(CASE 
        WHEN Property_Name ILIKE '%shop%' OR Property_Name ILIKE '%office%' OR 
             Property_Name ILIKE '%showroom%' OR Property_Name ILIKE '%plot%' OR 
             Property_Name ILIKE '%land%'
        THEN 1 ELSE 0 
    END) as Commercial_Count,
    
    SUM(CASE 
        WHEN Property_Name ILIKE '%bhk%' OR Property_Name ILIKE '%apartment%' OR
             Property_Name ILIKE '%flat%'
        THEN 1 ELSE 0 
    END) as Residential_Count,
    
    -- Percentage Split
    ROUND(100.0 * SUM(CASE 
        WHEN Property_Name ILIKE '%shop%' OR Property_Name ILIKE '%office%' OR 
             Property_Name ILIKE '%showroom%' OR Property_Name ILIKE '%plot%' OR 
             Property_Name ILIKE '%land%'
        THEN 1 ELSE 0 
    END) / COUNT(*), 1) as Commercial_Percentage,
    
    -- Locality Type
    CASE 
        WHEN 100.0 * SUM(CASE 
            WHEN Property_Name ILIKE '%shop%' OR Property_Name ILIKE '%office%' OR 
                 Property_Name ILIKE '%showroom%' OR Property_Name ILIKE '%plot%'
            THEN 1 ELSE 0 
        END) / COUNT(*) >= 30 THEN 'Commercial Hub'
        WHEN 100.0 * SUM(CASE 
            WHEN Property_Name ILIKE '%bhk%' OR Property_Name ILIKE '%apartment%'
            THEN 1 ELSE 0 
        END) / COUNT(*) >= 80 THEN 'Residential Zone'
        ELSE 'Mixed Use'
    END as Locality_Type,
    
    -- Average Prices
    ROUND(AVG(Calculated_price_sqft), 0) as Avg_Price_Sqft
    
FROM SuratReal_estate
WHERE Clean_sqft > 0 AND Clean_total_price > 0
GROUP BY Locality
HAVING COUNT(*) >= 10
ORDER BY Commercial_Percentage DESC;




-- 13.Determine if larger properties offer better price per sqft
SELECT 
    CASE 
        WHEN Clean_sqft <= 500 THEN 'Compact (<500)'
        WHEN Clean_sqft <= 1000 THEN 'Small (500-1000)'
        WHEN Clean_sqft <= 1500 THEN 'Medium (1000-1500)'
        WHEN Clean_sqft <= 2000 THEN 'Large (1500-2000)'
        WHEN Clean_sqft <= 3000 THEN 'Very Large (2000-3000)'
        ELSE 'Spacious (>3000)'
    END as Size_Category,
    
    COUNT(*) as Properties,
    ROUND(AVG(Clean_sqft), 0) as Avg_Area,
    ROUND(AVG(Clean_total_price), 0) as Avg_Total_Price,
    ROUND(AVG(Calculated_price_sqft), 0) as Avg_Price_Sqft,
    
    -- Price Efficiency (compared to smallest segment)
    ROUND(AVG(Calculated_price_sqft) - 
          (SELECT AVG(Calculated_price_sqft) 
           FROM RealEstate_Surat 
           WHERE Clean_sqft <= 500 AND Clean_total_price > 0), 0) as Price_Diff_vs_Smallest,
    
    ROUND(AVG(Price_Deviation_Percent), 1) as Avg_Deviation,
    
    -- Property Mix
    SUM(CASE WHEN Property_Name ILIKE '%bhk%' THEN 1 ELSE 0 END) as Residential_Count,
    SUM(CASE 
        WHEN Property_Name ILIKE '%shop%' OR Property_Name ILIKE '%office%'
        THEN 1 ELSE 0 
    END) as Commercial_Count

FROM SuratReal_estate
WHERE Clean_sqft > 0 AND Clean_total_price > 0
GROUP BY Size_Category
ORDER BY AVG(Clean_sqft);




--14.-- Best value properties (low price, low deviation, high reliability)
SELECT 
    Locality,
    CASE 
        WHEN Property_Name ILIKE '%1 bhk%' THEN '1 BHK'
        WHEN Property_Name ILIKE '%2 bhk%' THEN '2 BHK'
        WHEN Property_Name ILIKE '%3 bhk%' THEN '3 BHK'
        WHEN Property_Name ILIKE '%4 bhk%' THEN '4 BHK'
        ELSE 'Other'
    END as BHK_Type,
    COUNT(*) as Properties,
    ROUND(AVG(Calculated_price_sqft), 0) as Avg_Price_Sqft,
    ROUND(AVG(Price_Deviation_Percent), 1) as Avg_Deviation,
    ROUND(100.0 * SUM(CASE WHEN Reliability_Category = 'Reliable' THEN 1 ELSE 0 END) / COUNT(*), 1) as Reliable_Pct,
    
    -- Value Score (lower price, lower deviation, higher reliability = better)
    ROUND(
        (1.0 - (AVG(Calculated_price_sqft) / (SELECT MAX(Calculated_price_sqft) FROM RealEstate_Surat WHERE Clean_total_price > 0))) * 40 +
        (1.0 - (AVG(Price_Deviation_Percent) / 100)) * 30 +
        (SUM(CASE WHEN Reliability_Category = 'Reliable' THEN 1 ELSE 0 END) / COUNT(*)) * 30
    , 1) as Value_Score,
    
    CASE 
        WHEN ROUND(
            (1.0 - (AVG(Calculated_price_sqft) / (SELECT MAX(Calculated_price_sqft) FROM RealEstate_Surat WHERE Clean_total_price > 0))) * 40 +
            (1.0 - (AVG(Price_Deviation_Percent) / 100)) * 30 +
            (SUM(CASE WHEN Reliability_Category = 'Reliable' THEN 1 ELSE 0 END) / COUNT(*)) * 30
        , 1) >= 70 THEN 'Excellent Value'
        WHEN ROUND(
            (1.0 - (AVG(Calculated_price_sqft) / (SELECT MAX(Calculated_price_sqft) FROM RealEstate_Surat WHERE Clean_total_price > 0))) * 40 +
            (1.0 - (AVG(Price_Deviation_Percent) / 100)) * 30 +
            (SUM(CASE WHEN Reliability_Category = 'Reliable' THEN 1 ELSE 0 END) / COUNT(*)) * 30
        , 1) >= 50 THEN 'Good Value'
        ELSE 'Average Value'
    END as Value_Rating

FROM SuratReal_estate
WHERE Clean_sqft > 0 AND Clean_total_price > 0 
  AND Property_Name ILIKE '%bhk%'
  AND Price_Deviation_Percent IS NOT NULL
GROUP BY Locality, BHK_Type
HAVING COUNT(*) >= 5
ORDER BY Value_Score DESC
LIMIT 20;


--Market Intelligence & Investment Analysis
--For: Investors, Analysts, Business Strategy
--Focus: Market trends, locality comparison, investment opportunities
