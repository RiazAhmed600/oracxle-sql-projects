#!/bin/bash

# The parameters passed to the script will be the view name and system ID
view_name=$1
system_id=$2

# Connection details
connection_string="cr_ohcp_ohaudit2/kasha67timer\$@(DESCRIPTION=(SOURCE_ROUTE=yes)(ADDRESS=(PROTOCOL=tcp)(HOST=spzcman.cit.health.nsw.gov.au)(PORT=1525))(ADDRESS=(PROTOCOL=tcp)(HOST=scxdd-scan.cit.health.nsw.gov.au)(PORT=1521))(CONNECT_DATA=(SERVICE_NAME=pcrp_ext)))"

# Construct the command to execute the SQL script via SQLcl
command="sql $connection_string @C:\Share\Generate_csv.sql '$view_name' '$system_id'"




# Print the command (for debugging)
echo "Executing: $command"

# Execute the command
$command
