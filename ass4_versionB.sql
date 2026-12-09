SET SERVEROUTPUT ON;

CREATE TABLE O_RollCall (
    Roll_no NUMBER PRIMARY KEY,
    Name    VARCHAR2(30)
);

CREATE TABLE N_RollCall (
    Roll_no NUMBER,
    Name    VARCHAR2(30)
);

INSERT INTO O_RollCall VALUES (1, 'Manoj');
INSERT INTO O_RollCall VALUES (3, 'Amit');
INSERT INTO O_RollCall VALUES (6, 'Karan');

INSERT INTO N_RollCall VALUES (1, 'Manoj');
INSERT INTO N_RollCall VALUES (2, 'Riya');
INSERT INTO N_RollCall VALUES (3, 'Amit');
INSERT INTO N_RollCall VALUES (4, 'Sneha');
INSERT INTO N_RollCall VALUES (5, 'Rahul');
COMMIT;

DECLARE
    CURSOR c_new IS
        SELECT Roll_no, Name FROM N_RollCall;

    -- Parameterized cursor: roll number is passed in when it is opened
    CURSOR c_old (p_roll NUMBER) IS
        SELECT Roll_no FROM O_RollCall WHERE Roll_no = p_roll;

    v_exists  BOOLEAN;
    v_ins     NUMBER := 0;
    v_skip    NUMBER := 0;
BEGIN
    FOR n_rec IN c_new LOOP                      -- auto OPEN/FETCH/CLOSE
        v_exists := FALSE;

        FOR o_rec IN c_old(n_rec.Roll_no) LOOP   -- pass the parameter
            v_exists := TRUE;                    -- body runs only if a row matched
        END LOOP;

        IF v_exists THEN
            v_skip := v_skip + 1;
            DBMS_OUTPUT.PUT_LINE('Skipped (already exists): ' || n_rec.Roll_no || ' ' || n_rec.Name);
        ELSE
            INSERT INTO O_RollCall VALUES (n_rec.Roll_no, n_rec.Name);
            v_ins := v_ins + 1;
            DBMS_OUTPUT.PUT_LINE('Inserted: ' || n_rec.Roll_no || ' ' || n_rec.Name);
        END IF;
    END LOOP;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Merge done. Inserted = ' || v_ins || ', Skipped = ' || v_skip);

EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error: ' || SQLERRM);
        ROLLBACK;
END;
/

PROMPT ---- O_RollCall after merge ----
SELECT * FROM O_RollCall ORDER BY Roll_no;
