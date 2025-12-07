CREATE DATABASE retail_analysis_db;

SELECT * FROM
    customer;

SET SQL_SAFE_UPDATES = 0;

UPDATE customer
SET Gender = NULL
WHERE Gender = '';

UPDATE customer
SET Age = NULL
WHERE Age = '';

ALTER TABLE customer
MODIFY COLUMN Age INT NULL;

SET SQL_SAFE_UPDATES = 1;

DROP TABLE customer;

CREATE TABLE transactions
(Date_new DATE,
Id_check INT,
ID_client INT,
Count_products DECIMAL(10,3),
Sum_payment DECIMAL(10,2));

LOAD DATA INFILE "C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/TRANSACTIONS.csv"
INTO TABLE transactions
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

SHOW VARIABLES LIKE 'secure_file_priv';


WITH
CategorizedData AS (
    SELECT
        t.Id_check,
        t.Sum_payment,
        CONCAT(YEAR(t.Date_new), '-Q', QUARTER(t.Date_new)) AS Квартал,
        CASE
            WHEN c.Age IS NULL OR c.Age < 1 THEN 'NA/Отсутствует'
            WHEN c.Age BETWEEN 1 AND 9 THEN '0-9 лет'
            WHEN c.Age BETWEEN 10 AND 19 THEN '10-19 лет'
            WHEN c.Age BETWEEN 20 AND 29 THEN '20-29 лет'
            WHEN c.Age BETWEEN 30 AND 39 THEN '30-39 лет'
            WHEN c.Age BETWEEN 40 AND 49 THEN '40-49 лет'
            WHEN c.Age BETWEEN 50 AND 59 THEN '50-59 лет'
            ELSE '60+ лет'
        END AS Возрастная_Группа
    FROM
        transactions t
    INNER JOIN
        customer c ON t.ID_client = c.ID_client
    WHERE
        t.Date_new >= '2015-06-01' AND t.Date_new < '2016-06-01'
)

SELECT
    cd.Квартал,
    cd.Возрастная_Группа,
    
    ROUND(AVG(cd.Sum_payment), 2) AS Средний_Чек_Квартал,
    ROUND(COUNT(cd.Id_check) / 3.0, 2) AS Среднее_Колво_Операций_Месяц_Квартал, 

    ROUND(SUM(cd.Sum_payment) * 100.0 / 
          SUM(SUM(cd.Sum_payment)) OVER (PARTITION BY cd.Квартал), 2) AS Процент_Суммы_В_Квартале,
          
    ROUND(COUNT(cd.Id_check) * 100.0 / 
          SUM(COUNT(cd.Id_check)) OVER (PARTITION BY cd.Квартал), 2) AS Процент_Операций_В_Квартале
          
FROM
    CategorizedData cd
GROUP BY
    cd.Квартал,
    cd.Возрастная_Группа
ORDER BY
    cd.Квартал,
    cd.Возрастная_Группа;
    
SELECT
    CASE
        WHEN c.Age IS NULL OR c.Age < 1 THEN 'NA/Отсутствует'
        WHEN c.Age BETWEEN 1 AND 19 THEN '01-19 лет'
        WHEN c.Age BETWEEN 20 AND 39 THEN '20-39 лет'
        WHEN c.Age BETWEEN 40 AND 59 THEN '40-59 лет'
        ELSE '60+ лет'
    END AS Age_Group,
    
    ROUND(SUM(t.Sum_payment), 2) AS Total_Sum,
    COUNT(t.Id_check) AS Total_Transactions_Count
FROM
    transactions t
INNER JOIN
    customer c ON t.ID_client = c.ID_client
WHERE
    t.Date_new >= '2015-06-01' AND t.Date_new < '2016-06-01'
GROUP BY
    Age_Group
ORDER BY
    Total_Sum DESC;
    
