SET SERVEROUTPUT ON;

-- ---------- Tables ----------
CREATE TABLE Library (
    book_id   NUMBER PRIMARY KEY,
    book_name VARCHAR2(40),
    author    VARCHAR2(30),
    copies    NUMBER
);

CREATE TABLE Library_Audit (
    book_id     NUMBER,
    book_name   VARCHAR2(40),
    author      VARCHAR2(30),
    copies      NUMBER,
    action      VARCHAR2(10),
    action_date DATE,
    action_by   VARCHAR2(30)
);

INSERT INTO Library VALUES (1, 'DBMS',              'Korth',     10);
INSERT INTO Library VALUES (2, 'Database Concepts', 'Korth',      8);
INSERT INTO Library VALUES (3, 'Operating Systems', 'Galvin',     6);
INSERT INTO Library VALUES (4, 'Computer Networks', 'Tanenbaum',  4);
COMMIT;

-- ---------- 1. BEFORE statement-level trigger (fires once per statement) ----------
CREATE OR REPLACE TRIGGER trg_lib_before_stmt
BEFORE INSERT OR UPDATE OR DELETE ON Library
BEGIN
    DBMS_OUTPUT.PUT_LINE('BEFORE STATEMENT trigger fired');
END;
/

-- ---------- 2. BEFORE row-level trigger (validation) ----------
CREATE OR REPLACE TRIGGER trg_lib_before_row
BEFORE INSERT OR UPDATE ON Library
FOR EACH ROW
BEGIN
    IF :NEW.copies < 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'Copies cannot be negative');
    END IF;
END;
/

-- ---------- 3. AFTER row-level trigger (audit: saves OLD values) ----------
CREATE OR REPLACE TRIGGER trg_lib_audit_row
AFTER UPDATE OR DELETE ON Library
FOR EACH ROW
BEGIN
    IF UPDATING THEN
        INSERT INTO Library_Audit
        VALUES (:OLD.book_id, :OLD.book_name, :OLD.author, :OLD.copies,
                'UPDATE', SYSDATE, USER);
        DBMS_OUTPUT.PUT_LINE('Audit saved: book ' || :OLD.book_id || ' (UPDATE)');
    ELSIF DELETING THEN
        INSERT INTO Library_Audit
        VALUES (:OLD.book_id, :OLD.book_name, :OLD.author, :OLD.copies,
                'DELETE', SYSDATE, USER);
        DBMS_OUTPUT.PUT_LINE('Audit saved: book ' || :OLD.book_id || ' (DELETE)');
    END IF;
END;
/

-- ---------- 4. AFTER statement-level trigger ----------
CREATE OR REPLACE TRIGGER trg_lib_after_stmt
AFTER INSERT OR UPDATE OR DELETE ON Library
BEGIN
    DBMS_OUTPUT.PUT_LINE('AFTER STATEMENT trigger fired');
END;
/

-- ---------- Demo ----------
-- Update 2 rows: row trigger fires twice, statement triggers once
UPDATE Library SET copies = copies + 5 WHERE author = 'Korth';

-- Delete 1 row
DELETE FROM Library WHERE book_id = 3;

-- Validation trigger: this fails with ORA-20001, nothing is changed
UPDATE Library SET copies = -1 WHERE book_id = 1;

COMMIT;

SET LINESIZE 150;
COL book_name FORMAT A20;
COL author FORMAT A12;

SELECT * FROM Library ORDER BY book_id;
SELECT * FROM Library_Audit;
