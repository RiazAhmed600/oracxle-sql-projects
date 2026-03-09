-- execute_procedure.sql
DEFINE input_date = '&1';

DECLARE
  input_date DATE;
  auditevent_view_name VARCHAR2(50);
  session_view_name VARCHAR2(50);
  patient_view_name VARCHAR2(50);
  extract_view_name VARCHAR2(50);
BEGIN
  input_date := TO_DATE('&input_date', 'YYYY-MM-DD');
  Daily_View_and_Report_Generation_Batch(input_date, auditevent_view_name, session_view_name, patient_view_name, extract_view_name);

END;
/
exit;