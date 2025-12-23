drop database project;
CREATE DATABASE project;
use project;

CREATE TABLE tbl_publisher (
    publisher_PublisherName VARCHAR(255) PRIMARY KEY,
    publisher_PublisherAddress TEXT,
    publisher_PublisherPhone VARCHAR(15)
);
select * from tbl_publisher;

-- Table: tbl_book
CREATE TABLE tbl_book (
    book_BookID INT PRIMARY KEY,
    book_Title VARCHAR(255),
    book_PublisherName VARCHAR(255),
    FOREIGN KEY (book_PublisherName) REFERENCES tbl_publisher(publisher_PublisherName)
);
select * from tbl_book;

-- Table: tbl_book_authors
DROP table tbl_book_authors ;
CREATE TABLE tbl_book_authors (
    book_authors_AuthorID INT AUTO_INCREMENT PRIMARY KEY,
    book_authors_BookID INT NOT NULL,
    book_authors_AuthorName VARCHAR(255)
);

select * from tbl_book_authors;

-- Table: tbl_library_branch
CREATE TABLE tbl_library_branch (
    library_branch_BranchID INT NOT NULL PRIMARY KEY AUTO_INCREMENT,
    library_branch_BranchName VARCHAR(255),
    library_branch_BranchAddress TEXT
);
SELECT * FROM tbl_library_branch;

-- Table: tbl_book_copies
truncate table tbl_book_copies;
CREATE TABLE tbl_book_copies (
    book_copies_CopiesID INT PRIMARY KEY AUTO_INCREMENT,
    book_copies_BookID INT NOT NULL,
    book_copies_BranchID INT NOT NULL,
    book_copies_No_Of_Copies INT UNSIGNED,
    FOREIGN KEY (book_copies_BookID) REFERENCES tbl_book(book_BookID),
    FOREIGN KEY (book_copies_BranchID) REFERENCES tbl_library_branch(library_branch_BranchID)
);

use project;
SELECT * FROM tbl_book_copies;


-- Table: tbl_borrower
CREATE TABLE tbl_borrower (
    borrower_CardNo INT PRIMARY KEY,
    borrower_BorrowerName VARCHAR(255),
    borrower_BorrowerAddress TEXT,
    borrower_BorrowerPhone VARCHAR(15)
);
select * from tbl_borrower;

-- Table: tbl_book_loans
DROP TABLE IF EXISTS tbl_book_loans;

CREATE TABLE tbl_book_loans (
    book_loans_LoansID INT AUTO_INCREMENT PRIMARY KEY,
    book_loans_BookID INT,
    book_loans_BranchID INT,
    book_loans_CardNo INT,
    book_loans_DateOut DATE,
    book_loans_DueDate DATE,
    FOREIGN KEY (book_loans_BookID) REFERENCES tbl_book(book_BookID),
    FOREIGN KEY (book_loans_BranchID) REFERENCES tbl_library_branch(library_branch_BranchID),
    FOREIGN KEY (book_loans_CardNo) REFERENCES tbl_borrower(borrower_CardNo)
);


use project;
SELECT * FROM tbl_book_loans;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/tbl_publisher.csv' INTO TABLE tbl_publisher FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS;
select * from tbl_book_loans;
SET FOREIGN_KEY_CHECKS = 0;
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/tbl_book.csv' INTO TABLE tbl_book FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS;
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/tbl_book_authors.csv' INTO TABLE tbl_book_authors FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS (book_authors_BookID,book_authors_AuthorName);
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/tbl_library_branch.csv' INTO TABLE tbl_library_branch FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS (library_branch_BranchName,library_branch_BranchAddress);
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/tbl_book_copies.csv' INTO TABLE tbl_book_copies FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS (book_copies_BookID,book_copies_BranchID,book_copies_No_Of_Copies);
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/tbl_borrower.csv' INTO TABLE tbl_borrower FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS;
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/tbl_book_loans.csv' INTO TABLE tbl_book_loans FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS (book_loans_BookID,book_loans_BranchID,book_loans_CardNo,@dateOut,@dueDate) SET book_loans_DateOut = CASE WHEN @dateOut LIKE '%/%' THEN STR_TO_DATE(@dateOut, '%m/%d/%Y') WHEN @dateOut LIKE '%-%' THEN STR_TO_DATE(@dateOut, '%d-%m-%Y') END, book_loans_DueDate = CASE WHEN @dueDate LIKE '%/%' THEN STR_TO_DATE(@dueDate, '%m/%d/%Y') WHEN @dueDate LIKE '%-%' THEN STR_TO_DATE(@dueDate, '%d-%m-%Y') END;
-- 1.How many copies of the book titled "The Lost Tribe" are owned by the library branch whose name is "Sharpstown"?

SELECT 
    b.book_Title, 
    lb.library_branch_BranchName, 
    bc.book_copies_No_Of_Copies
FROM 
    tbl_book_copies bc
JOIN 
    tbl_book b ON bc.book_copies_BookID = b.book_BookID
JOIN 
    tbl_library_branch lb ON bc.book_copies_BranchID = lb.library_branch_BranchID
WHERE 
    b.book_Title = 'The Lost Tribe' 
    AND lb.library_branch_BranchName = 'Sharpstown';


-- 2.How many copies of the book titled "The Lost Tribe" are owned by each library branch?

SELECT 
    lb.library_branch_BranchName AS Branch_Name, 
    bc.book_copies_No_Of_Copies AS Number_of_Copies
FROM 
    tbl_book_copies bc
JOIN 
    tbl_book b ON bc.book_copies_BookID = b.book_BookID
JOIN 
    tbl_library_branch lb ON bc.book_copies_BranchID = lb.library_branch_BranchID
WHERE 
    b.book_Title = 'The Lost Tribe';

-- 3.Retrieve the names of all borrowers who do not have any books checked out.

SELECT 
    br.borrower_BorrowerName
FROM 
    tbl_borrower br
LEFT JOIN 
    tbl_book_loans bl ON br.borrower_CardNo = bl.book_loans_CardNo
WHERE 
    bl.book_loans_CardNo IS NULL;

-- 4.For each book that is loaned out from the "Sharpstown" branch and whose DueDate is 2/3/18, retrieve the book title, the borrower's name, and the borrower's address.
SELECT 
    b.book_Title,
    br.borrower_BorrowerName,
    br.borrower_BorrowerAddress
FROM tbl_book_loans bl
JOIN tbl_book b 
    ON bl.book_loans_BookID = b.book_BookID
JOIN tbl_borrower br 
    ON bl.book_loans_CardNo = br.borrower_CardNo
JOIN tbl_library_branch lb 
    ON bl.book_loans_BranchID = lb.library_branch_BranchID
WHERE 
    lb.library_branch_BranchName = 'Sharpstown'
    AND bl.book_loans_DueDate = '2018-02-03';

-- 5.For each library branch, retrieve the branch name and the total number of books loaned out from that branch.

SELECT 
    lb.library_branch_BranchName AS Branch_Name,
    count(bl.book_loans_LoansID) AS Total_Books_Loaned
FROM tbl_library_branch lb
LEFT JOIN tbl_book_loans bl
    ON lb.library_branch_BranchID = bl.book_loans_BranchID
GROUP BY lb.library_branch_BranchName;

-- 6.Retrieve the names, addresses, and number of books checked out for all borrowers who have more than five books checked out.

SELECT 
    br.borrower_BorrowerName, 
    br.borrower_BorrowerAddress, 
    COUNT(bl.book_loans_LoansID) AS Number_of_Books_Checked_Out
FROM 
    tbl_borrower br
JOIN 
    tbl_book_loans bl ON br.borrower_CardNo = bl.book_loans_CardNo
GROUP BY 
    br.borrower_BorrowerName, 
    br.borrower_BorrowerAddress
HAVING 
    COUNT(bl.book_loans_LoansID) > 5;

-- 7.For each book authored by "Stephen King", retrieve the title and the number of copies owned by the library branch whose name is "Central".
SELECT 
    b.book_Title, 
    bc.book_copies_No_Of_Copies
FROM 
    tbl_book b
JOIN 
    tbl_book_authors ba ON b.book_BookID = ba.book_authors_BookID
JOIN 
    tbl_book_copies bc ON b.book_BookID = bc.book_copies_BookID
JOIN 
    tbl_library_branch lb ON bc.book_copies_BranchID = lb.library_branch_BranchID
WHERE 
    ba.book_authors_AuthorName = 'Stephen King' 
    AND lb.library_branch_BranchName = 'Central';