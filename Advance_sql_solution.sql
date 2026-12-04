--SQL Project Libarary mangement System
SELECT * FROM books;
SELECT * FROM branch;
SELECT * FROM employees;
SELECT * FROM issued_status;
SELECT * FROM return_status;
SELECT * FROM members;


/*
Task 13: 
Identify Members with Overdue Books
Write a query to identify members who have overdue books (assume a 90-day return period). 
Display the member's_id, member's name, book title, issue date, and days overdue.
*/

-- issued_status == members == books == return_status
-- filter books which is return
-- overdue > 30 

Select 
    ist.issued_member_id,
	m.member_name,
	bk.book_title,
	current_date -  ist.issued_date as over_dues_days

from issued_status as ist 
join
members as m 
on  
m.member_id = ist.issued_member_id 
join
books  as bk
on bk.isbn = ist.issued_book_isbn
left join
return_status as rs
on rs.issued_id = ist.issued_id
where
 rs.return_date is null
 and
 (current_date -  ist.issued_date) > 90
 order by 1





-- 
/*    
Task 14: Update Book Status on Return
Write a query to update the status of books in the books table to "Yes" when they are returned (based on entries in the return_status table).
*/
Select * from issued_status
where issued_book_isbn = '978-0-330-25864-8'


Select * from books
where isbn = '978-0-451-52994-2';

update books
set status = 'no'
where isbn = '978-0-451-52994-2';


SELECT * FROM return_status
WHERE issued_id = 'IS130';

INSERT INTO return_status(return_id, issued_id, return_date, book_quality)
VALUES
('RS125', 'IS130', CURRENT_DATE, 'Good');
SELECT * FROM return_status
WHERE issued_id = 'IS130';




-- Stored Procedures Creation 

CREATE OR REPLACE PROCEDURE add_return_record(p_return_id varchar(10),p_issued_id varchar(10),p_book_quality varchar(10))
LANGUAGE plpgsql
AS $$
Declare
     v_isbn varchar(50);
	 v_book_name varchar(50);



Begin
     
    -- all your logic and code
    -- inserting into returns based on users input
     insert into return_status(return_id, issued_id, return_date, book_quality)
     values
	 (p_return_id ,p_issued_id ,current_date,p_book_quality);



	 select 
	     issued_book_isbn,
	     issued_book_name
	     into
	     v_isbn,
	     v_book_name
     from issued_status
	 where issued_id = p_issued_id;

     update books
	 set status = 'yes'
	 where isbn = v_isbn;

	 RAISE NOTICE 'Thank you for the returning the book: % ' ,v_book_name;
END;
$$
--TESTING function
978-0-330-25864-8
select * from books
select * from issued_status
select * from return_status

call add_return_record('RS138','IS135','Good')



/*
Task 15: Branch Performance Report
Create a query that generates a performance report for each branch, showing the number of books issued, the number of books returned, and the total revenue generated from book rentals.
*/
SELECT * FROM branch;

SELECT * FROM issued_status;

SELECT * FROM employees;

SELECT * FROM books;

SELECT * FROM return_status;


CREATE TABLE  BRANCH_PERFORMANCE_REPORT
AS
SELECT 
    b.branch_id,
	b.manager_id,
	count(ist.issued_id) as number_of_book_that_is_issued,
	count(rs.return_id) as number_of_book_that_is_return,
	sum(bk.rental_price)

from
issued_status as ist
join 
employees as e
on 
e.emp_id = ist.issued_emp_id
join
branch as b
on
e.branch_id = b.branch_id
left join
return_status as rs
on
rs.issued_id = ist.issued_id
join
books as bk
on
ist.issued_book_isbn = bk.isbn
group by 1 , 2;


select * from BRANCH_PERFORMANCE_REPORT;


select * from issued_status


-- Task 16: CTAS: Create a Table of Active Members
-- Use the CREATE TABLE AS (CTAS) statement to create a new table active_members containing members who have issued at least one book in the last 2 months

CREATE TABLE active_members
as
select * from members
where member_id IN(SELECT
                    distinct issued_member_id
					from issued_status
                     where
					 issued_date >= current_date - interval '2 month'
)

select * from active_members




-- 
-- Task 17: Find Employees with the Most Book Issues Processed
-- Write a query to find the top 3 employees who have processed the most book issues. Display the employee name, number of books processed, and their branch.


select 
   e.emp_name,
   b.*,
   count(ist.issued_id) as number_of_book_issued
from 
issued_status as ist
join
employees as e
on 
e.emp_id = ist.issued_emp_id
join
branch as b
on 
e.branch_id = b.branch_id
group by 1,2
order by 2
limit 3;



/*
Task 18: Stored Procedure Objective: 

Create a stored procedure to manage the status of books in a library system. 

Description: Write a stored procedure that updates the status of a book in the library based on its issuance. 

The procedure should function as follows: 

The stored procedure should take the book_id as an input parameter. 

The procedure should first check if the book is available (status = 'yes'). 

If the book is available, it should be issued, and the status in the books table should be updated to 'no'. 

If the book is not available (status = 'no'), the procedure should return an error message indicating that the book is currently not available.
*/


SELECT * FROM books;

SELECT * FROM issued_status;


CREATE OR REPLACE PROCEDURE issue_book(p_issued_id VARCHAR(10), p_issued_member_id VARCHAR(30), p_issued_book_isbn VARCHAR(30), p_issued_emp_id VARCHAR(10))
LANGUAGE plpgsql
AS $$

DECLARE
-- all the variabable
    v_status VARCHAR(10);

BEGIN
-- all the code
    -- checking if book is available 'yes'
    SELECT 
        status 
        INTO
        v_status
    FROM books
    WHERE isbn = p_issued_book_isbn;

    IF v_status = 'yes' THEN

        INSERT INTO issued_status(issued_id, issued_member_id, issued_date, issued_book_isbn, issued_emp_id)
        VALUES
        (p_issued_id, p_issued_member_id, CURRENT_DATE, p_issued_book_isbn, p_issued_emp_id);

        UPDATE books
            SET status = 'no'
        WHERE isbn = p_issued_book_isbn;

        RAISE NOTICE 'Book records added successfully for book isbn : %', p_issued_book_isbn;


    ELSE
        RAISE NOTICE 'Sorry to inform you the book you have requested is unavailable book_isbn: %', p_issued_book_isbn;
    END IF;

    
END;
$$


SELECT * FROM books;
-- "978-0-553-29698-2" -- yes
-- "978-0-375-41398-8" -- no
SELECT * FROM issued_status;


CALL issue_book('IS155', 'C108', '978-0-553-29698-2', 'E104');



CALL issue_book('IS156', 'C108', '978-0-375-41398-8', 'E104');


SELECT * FROM books
WHERE isbn = '978-0-375-41398-8'

    




