/*================
EMPLOYEE PAYROLL MANAGEMENT SYSTEM
==================

Domain: HR / Corporate
Features
Employee details management
Salary calculation (basic + HRA + bonus − tax)
Monthly payslip generation
Department-wise salary report
PL/SQL Concepts Used
Packages (payroll_pkg)
Procedures (calculate_salary)
Functions (tax calculation)
Cursors (monthly report)
Triggers (audit salary changes)
Tables
employees
departments
salary_details

==========================================================*/


/*========================
1. TABLE CREATION
========================*/

CREATE TABLE departments (
    dept_id   NUMBER PRIMARY KEY,
    dept_name VARCHAR2(50)
);

CREATE TABLE employees (
    emp_id     NUMBER PRIMARY KEY,
    emp_name   VARCHAR2(100),
    dept_id    NUMBER,
    basic_salary NUMBER(10,2),
    hire_date  DATE DEFAULT SYSDATE,
    CONSTRAINT fk_dept
    FOREIGN KEY (dept_id)
    REFERENCES departments(dept_id)
);

CREATE TABLE salary_details (
    salary_id   NUMBER PRIMARY KEY,
    emp_id      NUMBER,
    basic       NUMBER(10,2),
    hra         NUMBER(10,2),
    bonus       NUMBER(10,2),
    tax         NUMBER(10,2),
    net_salary  NUMBER(10,2),
    salary_month VARCHAR2(20),
    created_at  DATE DEFAULT SYSDATE,
    CONSTRAINT fk_emp
    FOREIGN KEY (emp_id)
    REFERENCES employees(emp_id)
);

CREATE TABLE salary_audit (
    audit_id   NUMBER PRIMARY KEY,
    emp_id     NUMBER,
    old_salary NUMBER(10,2),
    new_salary NUMBER(10,2),
    change_date DATE DEFAULT SYSDATE
);


/*========================
2. SEQUENCES
========================*/

CREATE SEQUENCE dept_seq   START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE emp_seq    START WITH 101 INCREMENT BY 1;
CREATE SEQUENCE salary_seq START WITH 1001 INCREMENT BY 1;
CREATE SEQUENCE audit_seq  START WITH 5001 INCREMENT BY 1;


/*========================
3. TAX CALCULATION FUNCTION
========================*/

CREATE OR REPLACE FUNCTION calculate_tax (
    p_basic IN NUMBER
)
RETURN NUMBER
IS
BEGIN
    IF p_basic <= 30000 THEN
        RETURN p_basic * 0.05;
    ELSIF p_basic <= 60000 THEN
        RETURN p_basic * 0.10;
    ELSE
        RETURN p_basic * 0.15;
    END IF;
END;
/
    

/*========================
4. PACKAGE SPECIFICATION
========================*/

CREATE OR REPLACE PACKAGE payroll_pkg AS
    PROCEDURE calculate_salary (
        p_emp_id IN NUMBER,
        p_month  IN VARCHAR2
    );

    PROCEDURE department_salary_report (
        p_dept_id IN NUMBER
    );
END payroll_pkg;
/
    

/*========================
5. PACKAGE BODY
========================*/

CREATE OR REPLACE PACKAGE BODY payroll_pkg AS

    PROCEDURE calculate_salary (
        p_emp_id IN NUMBER,
        p_month  IN VARCHAR2
    )
    IS
        v_basic NUMBER;
        v_hra   NUMBER;
        v_bonus NUMBER;
        v_tax   NUMBER;
        v_net   NUMBER;
    BEGIN
        SELECT basic_salary
        INTO v_basic
        FROM employees
        WHERE emp_id = p_emp_id;

        v_hra   := v_basic * 0.20;
        v_bonus := v_basic * 0.10;
        v_tax   := calculate_tax(v_basic);

        v_net := v_basic + v_hra + v_bonus - v_tax;

        INSERT INTO salary_details
        VALUES (
            salary_seq.NEXTVAL,
            p_emp_id,
            v_basic,
            v_hra,
            v_bonus,
            v_tax,
            v_net,
            p_month,
            SYSDATE
        );

        COMMIT;
    END calculate_salary;


    PROCEDURE department_salary_report (
        p_dept_id IN NUMBER
    )
    IS
        CURSOR c_emp IS
            SELECT e.emp_name, s.net_salary
            FROM employees e
            JOIN salary_details s ON e.emp_id = s.emp_id
            WHERE e.dept_id = p_dept_id;

        v_name employees.emp_name%TYPE;
        v_salary salary_details.net_salary%TYPE;
    BEGIN
        OPEN c_emp;
        LOOP
            FETCH c_emp INTO v_name, v_salary;
            EXIT WHEN c_emp%NOTFOUND;

            DBMS_OUTPUT.PUT_LINE(
                'Employee: ' || v_name || ' | Salary: ' || v_salary
            );
        END LOOP;
        CLOSE c_emp;
    END department_salary_report;

END payroll_pkg;
/
    

/*========================
6. TRIGGER – SALARY AUDIT
========================*/

CREATE OR REPLACE TRIGGER trg_salary_audit
AFTER UPDATE OF basic_salary ON employees
FOR EACH ROW
BEGIN
    INSERT INTO salary_audit
    VALUES (
        audit_seq.NEXTVAL,
        :OLD.emp_id,
        :OLD.basic_salary,
        :NEW.basic_salary,
        SYSDATE
    );
END;
/
    

/*========================
7. TESTING SECTION
========================*/

-- Insert department
INSERT INTO departments VALUES (dept_seq.NEXTVAL, 'IT');

-- Insert employee
INSERT INTO employees
VALUES (emp_seq.NEXTVAL, 'Rohit Verma', 1, 50000, SYSDATE);

COMMIT;

-- Calculate salary
EXEC payroll_pkg.calculate_salary(101, 'JAN-2025');

-- Department-wise salary report
EXEC payroll_pkg.department_salary_report(1);

-- Update salary (to test trigger)
UPDATE employees SET basic_salary = 55000 WHERE emp_id = 101;
COMMIT;


