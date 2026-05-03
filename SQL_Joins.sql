-- Table 1: Departments (parent)
CREATE TABLE departments (
    dept_id      NUMBER PRIMARY KEY,
    dept_name    VARCHAR2(50) NOT NULL,
    location     VARCHAR2(50)
);

-- Table 2: Employees (child)
CREATE TABLE employees (
    emp_id        NUMBER PRIMARY KEY,
    emp_name      VARCHAR2(50) NOT NULL,
    dept_id       NUMBER,
    manager_id    NUMBER,
    salary        NUMBER(10,2),
    hire_date     DATE,
    CONSTRAINT fk_emp_dept
        FOREIGN KEY (dept_id)
        REFERENCES departments(dept_id)
);

-- Departments (note: dept_id 50 has no employees)
INSERT INTO departments VALUES (10, 'Sales',      'Mumbai');
INSERT INTO departments VALUES (20, 'Engineering','Bengaluru');
INSERT INTO departments VALUES (30, 'HR',         'Delhi');
INSERT INTO departments VALUES (40, 'Finance',    'Pune');
INSERT INTO departments VALUES (50, 'Legal',      'Chennai');

-- Employees
-- One-to-many mapping example:
-- dept 20 has multiple employees
INSERT INTO employees VALUES (101, 'Asha',   10, 900, 60000, DATE '2022-01-10');
INSERT INTO employees VALUES (102, 'Bharat', 20, 901, 80000, DATE '2021-03-15');
INSERT INTO employees VALUES (103, 'Charu',  20, 901, 75000, DATE '2023-07-01');
INSERT INTO employees VALUES (104, 'Deep',   20, NULL, NULL, DATE '2024-02-20');
INSERT INTO employees VALUES (105, 'Esha',   30, 902, 50000, DATE '2020-11-05');
INSERT INTO employees VALUES (106, 'Farhan', NULL, 903, 45000, DATE '2024-01-12'); -- NULL dept
INSERT INTO employees VALUES (107, 'Gauri',  40, 904, 90000, DATE '2019-08-25');
INSERT INTO employees VALUES (108, 'Hari',   NULL, NULL, NULL, DATE '2025-01-01'); -- NULL dept + NULL salary

COMMIT;




1)Write a query to list employee name and department name for only matched rows;
SELECT e.emp_name,
       d.dept_name
FROM employees e
INNER JOIN departments d
ON e.dept_id = d.dept_id;

2)Write a query to show all employees even if department is missing;
SELECT e.emp_name,
       d.dept_name
FROM employees e
LEFT JOIN departments d
ON e.dept_id = d.dept_id;

3)Write a query to show all departments even if no employee exists.;
SELECT d.dept_name,
       e.emp_name
FROM departments d
LEFT JOIN employees e
ON d.dept_id = e.dept_id;

4)Write a query to show all rows from both sides (matched + unmatched);
SELECT e.emp_name,
       d.dept_name
FROM employees e
FULL OUTER JOIN departments d
ON e.dept_id = d.dept_id;

5)Find employees whose dept_id does not exist in departments;
SELECT e.emp_name, e.dept_id
FROM employees e
LEFT JOIN departments d
ON e.dept_id = d.dept_id
WHERE d.dept_id IS NULL;

6)Find departments that currently have zero employees.;
SELECT d.dept_name
FROM departments d
LEFT JOIN employees e
ON d.dept_id = e.dept_id
WHERE e.emp_id IS NULL;

7)Count number of employees in each department (include empty departments).;
SELECT d.dept_name,
       COUNT(e.emp_id) AS employee_count
FROM departments d
LEFT JOIN employees e
ON d.dept_id = e.dept_id
GROUP BY d.dept_name
ORDER BY d.dept_name;

8)Show average salary by department.;
SELECT d.dept_name,
       AVG(e.salary) AS avg_salary
FROM departments d
LEFT JOIN employees e
ON d.dept_id = e.dept_id
GROUP BY d.dept_name
ORDER BY d.dept_name;

9)Show highest salary by department (ignore NULL salaries).;
SELECT d.dept_name,
       MAX(e.salary) AS highest_salary
FROM departments d
LEFT JOIN employees e
ON d.dept_id = e.dept_id
GROUP BY d.dept_name
ORDER BY d.dept_name;

10)List employees hired in or after 2024 with their department names.;
SELECT e.emp_name,
       d.dept_name,
       e.hire_date
FROM employees e
LEFT JOIN departments d
ON e.dept_id = d.dept_id
WHERE e.hire_date >= DATE '2024-01-01';

11)Show each employee with department label as No Department when unmatched.;
SELECT e.emp_name,
       NVL(d.dept_name, 'No Department') AS dept_name
FROM employees e
LEFT JOIN departments d
ON e.dept_id = d.dept_id;

12)Find departments with more than one employee.;
SELECT d.dept_name,
       COUNT(e.emp_id) AS employee_count
FROM departments d
JOIN employees e
ON d.dept_id = e.dept_id
GROUP BY d.dept_name
HAVING COUNT(e.emp_id) > 1;

13)Show total salary by location using department-to-employee join.;
SELECT d.location,
       SUM(e.salary) AS total_salary
FROM departments d
LEFT JOIN employees e
ON d.dept_id = e.dept_id
GROUP BY d.location
ORDER BY d.location;

14)List employees from departments located in Bengaluru.;
SELECT e.emp_name,
       d.dept_name,
       d.location
FROM employees e
JOIN departments d
ON e.dept_id = d.dept_id
WHERE d.location = 'Bengaluru';

15)Return top paid employee from each department.;
SELECT emp_name,
       dept_name,
       salary
FROM (
    SELECT e.emp_name,
           d.dept_name,
           e.salary,
           ROW_NUMBER() OVER (PARTITION BY e.dept_id ORDER BY e.salary DESC) AS rn
    FROM employees e
    JOIN departments d
    ON e.dept_id = d.dept_id
) 
WHERE rn = 1;

16)Show departments where all employee salaries are NULL.;
SELECT d.dept_name
FROM departments d
JOIN employees e
ON d.dept_id = e.dept_id
GROUP BY d.dept_name
HAVING COUNT(e.emp_id) > 0
AND COUNT(e.salary) = 0;

17)Write a query using NOT EXISTS to find unassigned departments.;
SELECT d.dept_name
FROM departments d
WHERE NOT EXISTS (
    SELECT 1
    FROM employees e
    WHERE e.dept_id = d.dept_id
);

18)Show count of employees with NULL dept_id.;
SELECT COUNT(*) AS null_dept_count
FROM employees
WHERE dept_id IS NULL;

19)Produce a cartesian product of departments and employees.;
SELECT d.dept_name,
       e.emp_name
FROM departments d
CROSS JOIN employees e;

20)Compare results of INNER JOIN vs LEFT JOIN and explain missing rows.;
SELECT e.emp_name, d.dept_name
FROM employees e
INNER JOIN departments d
ON e.dept_id = d.dept_id;
