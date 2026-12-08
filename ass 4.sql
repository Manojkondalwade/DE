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
    CURSOR c_new IS SELECT Roll_no, Name FROM N_RollCall;
    v_roll  N_RollCall.Roll_no%TYPE;
    v_name  N_RollCall.Name%TYPE;
    v_count NUMBER;
    v_ins   NUMBER := 0;
    v_skip  NUMBER := 0;
BEGIN
    OPEN c_new;
    LOOP
        FETCH c_new INTO v_roll, v_name;
        EXIT WHEN c_new%NOTFOUND;

        SELECT COUNT(*) INTO v_count FROM O_RollCall WHERE Roll_no = v_roll;

        IF v_count = 0 THEN
            INSERT INTO O_RollCall VALUES (v_roll, v_name);
            IF SQL%ROWCOUNT = 1 THEN
                v_ins := v_ins + 1;
                DBMS_OUTPUT.PUT_LINE('Inserted: ' || v_roll || ' ' || v_name);
            END IF;
        ELSE
            v_skip := v_skip + 1;
            DBMS_OUTPUT.PUT_LINE('Skipped (already exists): ' || v_roll || ' ' || v_name);
        END IF;
    END LOOP;
    DBMS_OUTPUT.PUT_LINE('Rows fetched: ' || c_new%ROWCOUNT);
    CLOSE c_new;
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Inserted = ' || v_ins || ', Skipped = ' || v_skip);
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error: ' || SQLERRM);
        ROLLBACK;
END;
/

SELECT * FROM O_RollCall ORDER BY Roll_no;
