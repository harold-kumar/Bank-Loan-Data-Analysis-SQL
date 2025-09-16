USE [Bank Loan DB];
GO


-- APPLICANTS OVERVIEW---

-- Total Applicants
SELECT 
COUNT(id) AS Total_Applicants 
FROM bank_loan_data;

-- Applicants This Month (MTD)
SELECT 
COUNT(id) AS Applicants_MTD
FROM bank_loan_data
WHERE MONTH(issue_date) = 12;

-- Applicants Previous Month
SELECT 
COUNT(id) AS Applicants_Previous_Month
FROM bank_loan_data
WHERE MONTH(issue_date) = 11;


--FUNDING ANALYSIS---

-- Total Funded Amount
SELECT 
SUM(loan_amount) AS Total_Loan_Amount 
FROM bank_loan_data;

-- This Month Funded Amount
SELECT 
SUM(loan_amount) AS Loan_Amount_MTD
FROM bank_loan_data
WHERE MONTH(issue_date) = 12;

-- Previous Month Funded Amount
SELECT 
SUM(loan_amount) AS Loan_Amount_Previous_Month
FROM bank_loan_data
WHERE MONTH(issue_date) = 11;


--PAYMENT ANALYSIS---

-- Total Payments Received
SELECT 
SUM(total_payment) AS Total_Amount_Received 
FROM bank_loan_data;

-- Payments This Month (MTD)
SELECT 
SUM(total_payment) AS Amount_Received_MTD
FROM bank_loan_data
WHERE MONTH(issue_date) = 12;

-- Payments Previous Month (PMTD)
SELECT 
SUM(total_payment) AS Amount_Received_Previous_Month
FROM bank_loan_data
WHERE MONTH(issue_date) = 11;


--LOAN QUALITY ANALYSIS---

-- Good Applications (Fully Paid + Current)
SELECT 
COUNT(id) AS Good_Applications
FROM bank_loan_data
WHERE loan_status IN ('Fully Paid', 'Current');

-- Good Loan Percentage
SELECT 
(COUNT(
CASE 
WHEN loan_status IN ('Fully Paid','Current') 
THEN id 
END) * 100.0) 
/
COUNT(id) AS Good_Loan_Percentage
FROM bank_loan_data;

-- Funded Amount in Good Loans
SELECT SUM(loan_amount) AS Good_Loan_Funded
FROM bank_loan_data
WHERE loan_status IN ('Fully Paid','Current');

-- Payment Received from Good Loans
SELECT SUM(total_payment) AS Good_Loan_Received
FROM bank_loan_data
WHERE loan_status IN ('Fully Paid','Current');


--LOAN STATUS BREAKDOWN--

-- Loan status summary
SELECT loan_status,
       COUNT(id) AS Loan_Count,
       SUM(total_payment) AS Total_Received,
       SUM(loan_amount) AS Total_Funded,
       AVG(int_rate * 100) AS Avg_Interest_Rate,
       AVG(dti * 100) AS Avg_DTI
FROM bank_loan_data
GROUP BY loan_status;

-- Loan Status (MTD)
SELECT loan_status,
       SUM(total_payment) AS MTD_Received,
       SUM(loan_amount) AS MTD_Funded
FROM bank_loan_data
WHERE MONTH(issue_date) = 12
GROUP BY loan_status;



--DEMOGRAPHIC AND PURPOSE ANALYSIS----

-- By State
SELECT 
address_state, 
 COUNT(id) AS Total_Apps, 
 SUM(loan_amount) AS Funded, 
 SUM(total_payment) AS Received
FROM bank_loan_data
GROUP BY address_state
ORDER BY address_state;

-- By Term
SELECT 
term, 
 COUNT(id) AS Total_Apps, 
 SUM(loan_amount) AS Funded, 
 SUM(total_payment) AS Received
FROM bank_loan_data
GROUP BY term;

-- By Employee Length
SELECT 
 emp_length, 
 COUNT(id) AS Total_Apps, 
 SUM(loan_amount) AS Funded, 
 SUM(total_payment) AS Received
FROM bank_loan_data
GROUP BY emp_length;

-- By Purpose
SELECT 
 purpose, 
 COUNT(id) AS Total_Apps, 
 SUM(loan_amount) AS Funded, 
 SUM(total_payment) AS Received
FROM bank_loan_data
GROUP BY purpose;

-- By Home Ownership
SELECT  
 home_ownership, 
 COUNT(id) AS Total_Apps, 
 SUM(loan_amount) AS Funded, 
 SUM(total_payment) AS Received
FROM bank_loan_data
GROUP BY home_ownership;


---ADVANCE RISKSEGMENTATION---

-- Default Rate by Verification Status
SELECT verification_status,
       COUNT(
       CASE 
        WHEN loan_status <> 'Fully Paid' 
        THEN 1 
       END) * 100.0 
       /
       COUNT(*) AS Default_Rate
FROM bank_loan_data
GROUP BY verification_status;

-- Default Rate by Income Group
SELECT CASE 
           WHEN annual_income < 50000 THEN 'Low Income (<50k)'
           WHEN annual_income BETWEEN 50000 AND 100000 THEN 'Middle Income (50k-100k)'
           ELSE 'High Income (>100k)' 
       END AS Income_Group,
       COUNT(*) AS Total_Loans,
       SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END) AS Defaults
FROM bank_loan_data
GROUP BY CASE 
             WHEN annual_income < 50000 THEN 'Low Income (<50k)'
             WHEN annual_income BETWEEN 50000 AND 100000 THEN 'Middle Income (50k-100k)'
             ELSE 'High Income (>100k)' 
         END;



---Default Rate by Employment Length--
SELECT emp_length,
       COUNT(*) AS total_loans,
       SUM(CASE WHEN loan_status NOT IN ('Fully Paid','Current') THEN 1 ELSE 0 END) AS defaults,
       ROUND(SUM(CASE WHEN loan_status NOT IN ('Fully Paid','Current') THEN 1 ELSE 0 END) * 100.0 / COUNT(*),2) AS default_rate
FROM bank_loan_data
GROUP BY emp_length
ORDER BY default_rate DESC;


---TIME AND RISK TRENDS---

--Loans Issued per Month--
SELECT FORMAT(issue_date, 'yyyy-MM') AS issue_month,
       COUNT(*) AS loan_count,
       SUM(loan_amount) AS total_loan
FROM bank_loan_data
GROUP BY FORMAT(issue_date, 'yyyy-MM')
ORDER BY issue_month;

--Default Rate by Issue Year--
SELECT YEAR(issue_date) AS issue_year,
       ROUND(SUM(CASE WHEN loan_status NOT IN ('Fully Paid','Current') THEN 1 ELSE 0 END) * 100.0 / COUNT(*),2) AS default_rate
FROM bank_loan_data
GROUP BY YEAR(issue_date)
ORDER BY issue_year;


--RECOVERY AND PERFORMANCE--

--Recovery Rate by Loan Status
SELECT loan_status,
       SUM(total_payment) AS total_received,
       SUM(loan_amount) AS total_principal,
       ROUND(SUM(total_payment) * 1.0 / SUM(loan_amount),2) AS recovery_rate
FROM bank_loan_data
GROUP BY loan_status;

--Recovery Rate by Grade
SELECT grade,
       ROUND(SUM(total_payment) * 1.0 / SUM(loan_amount),2) AS recovery_rate
FROM bank_loan_data
GROUP BY grade
ORDER BY recovery_rate DESC;