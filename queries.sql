use my_workspace;
-- Create and populate Departments
CREATE TABLE departments (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(50)
);

INSERT INTO departments (dept_id, dept_name) VALUES
(101, 'Engineering'),
(102, 'HR'),
(103, 'Sales');

-- Create and populate Employees
DROP TABLE employees;
CREATE TABLE employees (
    emp_id INT PRIMARY KEY,
    name VARCHAR(50),
    dept_id INT,
    salary INT,
    hire_date DATE
);

INSERT INTO employees (emp_id, name, dept_id, salary, hire_date) VALUES
(1, 'Alice', 101, 95000, '2021-01-15'),
(2, 'Bob', 101, 78000, '2021-03-22'),
(3, 'Charlie', 101, 105000, '2020-11-05'),
(4, 'Diana', 102, 65000, '2022-02-10'),
(5, 'Evan', 102, 58000, '2022-06-15'),
(6, 'Fiona', 103, 82000, '2021-08-30'),
(7, 'George', 103, 115000, '2019-12-01'),
(8, 'Hannah', 103, 71000, '2023-01-20'),
(9, 'Ian', 103, 68000, '2023-03-11');

SELECT * FROM employees;
-- df_emp

SELECT name, salary FROM employees;
-- df_emp[['name', 'salary']]

SELECT * FROM employees WHERE salary > 50000;
-- df_emp[df_emp['salary'] > 50000]

SELECT * FROM employees WHERE salary > 50000 AND dept_id = 1;
-- df_emp[(df_emp['salary'] > 50000) & (df_emp['dept_id'] == 1)]

SELECT * FROM employees ORDER BY hire_date DESC LIMIT 5;
-- df_emp.sort_values('hire_date', ascending=False).head(5)

SELECT e.name, d.dept_name FROM employees e INNER JOIN departments d ON e.dept_id = d.dept_id;
-- pd.merge(df_emp, df_dept, on='dept_id', how='inner')[['name', 'dept_name']]

SELECT * FROM employees e LEFT JOIN departments d ON e.dept_id = d.dept_id;
-- pd.merge(df_emp, df_dept, on='dept_id', how='left')

SELECT * FROM employees e JOIN departments d ON e.dept_id = d.dept_id;
-- pd.merge(df_emp, df_dept, left_on='dept_id', right_on='id', how='inner')

SELECT e.name FROM employees e JOIN departments d ON e.dept_id = d.dept_id WHERE d.dept_name = 'IT';
-- merged = pd.merge(df_emp, df_dept, on='dept_id')
-- merged.loc[merged['dept_name'] == 'IT', ['name']]

SELECT * FROM employees CROSS JOIN departments;
-- pd.merge(df_emp, df_dept, how='cross')

SELECT COUNT(*), AVG(salary) FROM employees;
-- df_emp['salary'].agg(['count', 'mean'])

SELECT dept_id, SUM(salary) FROM employees GROUP BY dept_id;
-- df_emp.groupby('dept_id')['salary'].sum().reset_index()

SELECT dept_id, MIN(salary), MAX(salary) FROM employees GROUP BY dept_id;
-- df_emp.groupby('dept_id')['salary'].agg(['min', 'max']).reset_index()

SELECT dept_id, hire_date, AVG(salary) FROM employees GROUP BY dept_id, hire_date;
-- df_emp.groupby(['dept_id', 'hire_date'])['salary'].mean().reset_index()

SELECT dept_id, AVG(salary) as avg_sal FROM employees GROUP BY dept_id HAVING AVG(salary) > 60000;
-- grouped = df_emp.groupby('dept_id')['salary'].mean().reset_index(name='avg_sal')
-- grouped[grouped['avg_sal'] > 60000]

-- Create and populate Sales (For Running Totals)

-- ADVANCED QUERIES
use my_workspace;
CREATE TABLE sales (
    sale_id INT PRIMARY KEY,
    emp_id INT,
    sale_date DATE,
    amount INT
);

INSERT INTO sales (sale_id, emp_id, sale_date, amount) VALUES
(1, 7, '2023-01-05', 15000),
(2, 6, '2023-01-12', 12000),
(3, 7, '2023-01-18', 18000),
(4, 8, '2023-02-02', 10000),
(5, 6, '2023-02-14', 22000),
(6, 9, '2023-02-28', 14000),
(7, 7, '2023-03-05', 25000),
(8, 8, '2023-03-15', 16000);

-- Create and populate Monthly Sales (For MoM Growth / LAG functions)
CREATE TABLE monthly_sales (
    month_date DATE PRIMARY KEY,
    total_sales INT
);

INSERT INTO monthly_sales (month_date, total_sales) VALUES
('2023-01-01', 45000),
('2023-02-01', 46000),
('2023-03-01', 41000),
('2023-04-01', 55000);

SELECT sale_date, amount,
SUM(amount) OVER (ORDER BY sale_date) as running_total
FROM sales;
-- df_sales_sorted = df_sales.sort_values('sale_date')
-- df_sales_sorted['running_total'] = df_sales_sorted['amount'].cumsum()

SELECT name, dept_id, salary
FROM (
    SELECT name, dept_id, salary,
           DENSE_RANK() OVER (PARTITION BY dept_id ORDER BY salary DESC) AS emp_rank
    FROM employees
) AS ranked_emp
WHERE emp_rank <= 3;
-- df_emp['rank'] = df_emp.groupby('dept_id')['salary'].rank(method='dense', ascending=False)
-- top_3 = df_emp[df_emp['rank'] <= 3].sort_values(['dept_id', 'rank'])

SELECT month_date, total_sales,
       LAG(total_sales) OVER (ORDER BY month_date) as prev_month_sales,
       total_sales - LAG(total_sales) OVER (ORDER BY month_date) as growth
FROM monthly_sales;
-- df_monthly = df_monthly.sort_values('month_date')
-- df_monthly['prev_month_sales'] = df_monthly['total_sales'].shift(1)
-- df_monthly['growth'] = df_monthly['total_sales'] - df_monthly['prev_month_sales']

WITH CompanyAvg AS (
    SELECT AVG(salary) as comp_avg FROM employees
),
DeptAvg AS (
    SELECT dept_id, AVG(salary) as dept_avg FROM employees GROUP BY dept_id
)
SELECT d.dept_id, d.dept_avg
FROM DeptAvg d
CROSS JOIN CompanyAvg c
WHERE d.dept_avg > c.comp_avg;

-- comp_avg = df_emp['salary'].mean()
-- dept_avg = df_emp.groupby('dept_id')['salary'].mean().reset_index(name='dept_avg')
-- result = dept_avg[dept_avg['dept_avg'] > comp_avg]

SELECT e1.name, e1.salary, e1.dept_id
FROM employees e1
WHERE e1.salary > (
    SELECT AVG(salary) 
    FROM employees e2 
    WHERE e1.dept_id = e2.dept_id
);

# Calculate the department average and broadcast it to every row
-- df_emp['dept_avg'] = df_emp.groupby('dept_id')['salary'].transform('mean')

# Filter where salary > department average
above_avg = df_emp[df_emp['salary'] > df_emp['dept_avg']][['name', 'salary', 'dept_id']]