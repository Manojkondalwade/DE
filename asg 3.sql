-- ============================================================
-- Assignment 3 : Unnamed PL/SQL block (Library Fine)
-- Run in SQL*Plus:  @block3.sql      (run it once per test case)
--
-- Fine rule used (say this to the examiner):
--   days <= 15      : no fine
--   16 to 30 days   : Rs 5 per day for days beyond 15
--   more than 30    : Rs 75 (for days 16-30) + Rs 50 per day beyond 30
-- ============================================================
SET SERVEROUTPUT ON;
SET VERIFY OFF;

CREATE TABLE BORROWER(
  roll_no NUMBER PRIMARY KEY,
  name VARCHAR2(50),
  book VARCHAR2(50),
  issue DATE,
  status CHAR(1)
);

CREATE TABLE FINE(
  roll_no NUMBER,
  fdate DATE,
  Amt NUMBER
);

INSERT INTO BORROWER VALUES(101,'manoj','harry potter',SYSDATE-40,'I');
INSERT INTO BORROWER VALUES(102,'riya','java',SYSDATE-20,'I');
INSERT INTO BORROWER VALUES(103,'amit','os',SYSDATE-10,'I');
COMMIT;

ACCEPT p_roll PROMPT 'Enter Roll No: '
ACCEPT p_book PROMPT 'Enter Name of Book: '

DECLARE
    v_roll    Borrower.Roll_no%TYPE;
    v_book    Borrower.NameofBook%TYPE;
    v_issue   Borrower.DateofIssue%TYPE;
    v_status  Borrower.Status%TYPE;
    v_days    NUMBER;
    v_fine    NUMBER := 0;

    e_already_returned EXCEPTION;          -- user-defined exception
BEGIN
    v_roll := &p_roll;
    v_book := '&p_book';

    -- Fetch issue date and status of this borrower's book
    SELECT DateofIssue, Status
    INTO   v_issue, v_status
    FROM   Borrower
    WHERE  Roll_no = v_roll AND NameofBook = v_book;

    IF v_status = 'R' THEN
        RAISE e_already_returned;
    END IF;

    -- Number of days since issue
    v_days := TRUNC(SYSDATE) - TRUNC(v_issue);
    DBMS_OUTPUT.PUT_LINE('Days since issue: ' || v_days);

    -- Fine calculation
    IF v_days > 30 THEN
        v_fine := (15 * 5) + ((v_days - 30) * 50);
    ELSIF v_days >= 15 THEN
        v_fine := (v_days - 15) * 5;
    ELSE
        v_fine := 0;
    END IF;

    -- Book submitted: status I -> R
    UPDATE Borrower
    SET    Status = 'R'
    WHERE  Roll_no = v_roll AND NameofBook = v_book;

    -- Store in Fine table only if a fine applies
    IF v_fine > 0 THEN
        INSERT INTO Fine VALUES (v_roll, SYSDATE, v_fine);
        DBMS_OUTPUT.PUT_LINE('Fine = Rs ' || v_fine || ' (saved in Fine table)');
    ELSE
        DBMS_OUTPUT.PUT_LINE('No fine. Book returned on time.');
    END IF;

    COMMIT;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Error: No such record for this Roll No and Book.');
    WHEN e_already_returned THEN
        DBMS_OUTPUT.PUT_LINE('Error: This book is already returned.');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Unexpected error: ' || SQLERRM);
        ROLLBACK;
END;
/

PROMPT ---- Borrower table ----
SELECT * FROM Borrower;
PROMPT ---- Fine table ----
SELECT * FROM Fine;
