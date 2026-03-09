DECLARE
    v_view_name VARCHAR2(50);
BEGIN
    -- Set the view name
    v_view_name := '&1';

    -- Check if view name contains 'auditevent'
    IF INSTR(LOWER(v_view_name), 'auditevent') > 0 THEN
        -- Drop the materialized view using dynamic SQL
        EXECUTE IMMEDIATE 'DROP MATERIALIZED VIEW ' || v_view_name;
    ELSE
        -- Drop the dynamic view using dynamic SQL
        EXECUTE IMMEDIATE 'DROP VIEW ' || v_view_name;
    END IF;
EXCEPTION
    WHEN OTHERS THEN
        -- Handle exceptions such as trying to drop a non-existent view
        DBMS_OUTPUT.PUT_LINE('Error dropping view: ' || SQLERRM);
END;
/
