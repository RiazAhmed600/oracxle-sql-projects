-- generate_csv.sql

-- Declare variables
DEFINE v_systemid = '&1'
DEFINE v_view_name = '&2'

-- Adjusting the settings to prevent saving the SQL query to the CSV file
SET TERMOUT OFF
SET VERIFY OFF

-- Extract the date value for the filename directly from v_view_name
COLUMN tmp_date NEW_VALUE v_datetime_format NOPRINT
SELECT SUBSTR('&&v_view_name', INSTR('&&v_view_name', '_', -1) + 1) AS tmp_date FROM DUAL;

-- Format the filename with the extracted date, system ID, and additional strings
COLUMN formatted_filename NEW_VALUE v_formatted_filename NOPRINT
SELECT 
  CASE 
    WHEN '&&v_systemid' = 'SWAHS' THEN 'hn_swahsau_'
     WHEN '&&v_systemid' = 'NCAHS' THEN 'hn_ncahau_'
    WHEN '&&v_systemid' = 'CHW' THEN 'hn_alexau_'
    WHEN '&&v_systemid' = 'SSWAHS' THEN 'hn_sswhau_'
    WHEN '&&v_systemid' IN ('NSCCAHS', 'NSCCH') THEN 'hn_nscchau_'
    ELSE 'hn_' || LOWER(REGEXP_REPLACE('&&v_systemid', 'AHS$', '')) || 'au_'
  END || '&&v_datetime_format' AS formatted_filename FROM DUAL;

-- Start spooling with the dynamic name
SPOOL C:\Share\P2Seintinel\&&v_systemid\&v_formatted_filename..csv


-- Script settings for CSV generation
SET PAGESIZE 0
SET FEEDBACK OFF
SET HEADING OFF
SET TRIMOUT ON
SET TRIMSPOOL ON
SET TAB OFF
SET LINESIZE 32767
SET WRAP OFF

-- Generate the CSV content
SELECT 'STARTTIME,USERID,USERFIRSTNAME,USERLASTNAME,USERROLE,PATIENTID,PATIENTIDASSIGNINGAUTHORITY,PATIENTLASTNAME,PATIENTFIRSTNAME,PATIENTOTHERNAME,PATIENTDOB,VISITID,VISITIDASSIGNINGAUTHORITY,VISITFACILITYCODE,EVENT,DESCRIPTION'
FROM DUAL 
UNION ALL 
SELECT 
   -- SYSTEMID || ',' || 
    STARTTIME || ',' || 
    USERID || ','||
    USERFIRSTNAME || ',' || 
    USERLASTNAME || ',' || 
    USERROLE || ','|| 
    PATIENTID || ',' || 
    PATIENTIDASSIGNINGAUTHORITY || ',' || 
    PATIENTLASTNAME || ','||
    PATIENTFIRSTNAME || ',' || 
    PATIENTOTHERNAME || ','|| 
    PATIENTDOB || ',' || 
    VISITID || ','||
    VISITIDASSIGNINGAUTHORITY || ',' || 
    VISITFACILITYCODE || ',' || 
    EVENT || ','||
     '"' || NVL(REPLACE(DESCRIPTION, '"', '""'), 'NA') || '"' 
FROM &&v_view_name
WHERE systemid = '&&v_systemid';

-- End spooling
SPOOL OFF;

-- Exit SQL*Plus
EXIT;