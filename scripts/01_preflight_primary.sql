-- 01_preflight_primary.sql : exécuter sous SQL*Plus, connecté SYSDBA au CDB ROOT
SET LINESIZE 180 PAGESIZE 80
PROMPT === VERSION / EDITION ===
SELECT banner_full FROM v$version WHERE banner_full LIKE 'Oracle Database%';
PROMPT === DATABASE ROLE ET MODE ===
SELECT name, db_unique_name, database_role, open_mode, log_mode, force_logging FROM v$database;
PROMPT === PDB ===
SHOW PDBS
PROMPT === PARAMETRES ===
SHOW PARAMETER spfile
SHOW PARAMETER remote_login_passwordfile
SHOW PARAMETER db_recovery_file_dest
SHOW PARAMETER dg_broker_start
PROMPT === REDO ONLINE ===
SELECT group#,thread#,bytes/1024/1024 AS MB,status FROM v$log ORDER BY group#;
PROMPT === STANDBY REDO ===
SELECT group#,thread#,bytes/1024/1024 AS MB,status FROM v$standby_log ORDER BY group#;
PROMPT === NOMBRE DE DATAFILES ===
SELECT COUNT(*) AS nb_datafiles FROM v$datafile;
