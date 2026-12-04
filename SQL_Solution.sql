SELECT * FROM books ;
SELECT * FROM issued_status;
SELECT * FROM return_status;
SELECT * FROM branch;
SELECT * FROM employees;
SELECT * FROM members;



-- Project Task

-- Task 1. Create a New Book Record -- "978-1-60129-456-2', 'To Kill a Mockingbird', 'Classic', 6.00, 'yes', 'Harper Lee', 'J.B. Lippincott & Co.'

insert into books(isbn,book_title,category,rental_price,status,author,publisher)
values
('978-7-60158-485-2','To Kill a Mockingbird', 'Classic', 6.00, 'yes', 'Harper Lee', 'J.B. Lippincott & Co.')

select * from books


-- Task 2: Update an Existing Member's Address

UPDATE members
SET member_address = '123 Main St'
where member_id = 'C103';

SELECT * FROM members;



-- Task 3: Delete a Record from the Issued Status Table 
-- Objective: Delete the record with issued_id = 'IS121' from the issued_status table.

SELECT * FROM issued_status

Delete from issued_status
where issued_id = 'IS121'





-- Task 4: Retrieve All Books Issued by a Specific Employee -- Objective: Select all books issued by the employee with emp_id = 'E101'.
SELECT * FROM issued_status
where issued_emp_id = 'E101'


-- Task 5: List Members Who Have Issued More Than One Book -- Objective: Use GROUP BY to find members who have issued more than one book.
select issued_emp_id
from issued_status
group by issued_emp_id
having count (issued_id )> 1


-- Task 6: Create Summary Tables: Used CTAS to generate new tables based on query results - each book and total book_issued_cnt**


CREATE TABLE BOOK_COUNT
AS
SELECT  
  b.isbn,
  b.book_title,
  count(ist.issued_id) as no_issued
FROM books as b
join issued_status as ist 
on ist.issued_book_isbn = b.isbn
group by 1,2

SELECT * FROM BOOK_COUNT


-- Task 7. Retrieve All Books in a Specific Category:
SELECT * FROM books
WHERE category = 'Classic'


-- Task 8: Find Total Rental Income by Category:
SELECT
    category,
    SUM(rental_price),
    COUNT(*)
FROM books 
group by 1

--Task 9: List Members Who Registered in the Last 180 Days:
SELECT * FROM members;



insert into members(member_id,member_name,member_address,reg_date)
values
('C144', 'sam', '145 Main St', '2026-11-01'),
('C122', 'john', '133 Main St', '2026-10-01');


SELECT * FROM members
where reg_date >= CURRENT_DATE - INTERVAL '180 DAYS'

--TASK: 10 List Employees with Their Branch Manager's Name and their branch details:
select 
    e1.*,
	b.manager_id,
	e2.emp_name as manager
from employees as e1
JOIN  
branch as b
ON b.branch_id = e1.branch_id
JOIN
employees as e2
ON b.manager_id = e2.emp_id


-- Task 11. Create a Table of Books with Rental Price Above a Certain Threshold 7USD:
CREATE TABLE books_price_greater_than_seven
AS
select * from books
where rental_price = 7

SELECT * FROM books_price_greater_than_seven


-- Task 12: Retrieve the List of Books Not Yet Returned
SELECT * FROM return_status
SELECT * FROM issued_status


select distinct ist.issued_book_name
from 
issued_status as ist 
left join  
return_status as rs
on 
ist.issued_id = rs.issued_id
where rs.return_id is null







