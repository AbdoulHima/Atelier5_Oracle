-- 03_verify_roles.sql : exécutable sur chacun des deux serveurs comme SYSDBA
SET LINESIZE 180 PAGESIZE 80
SELECT name,db_unique_name,database_role,open_mode,protection_mode,protection_level FROM v$database;
SELECT name,value,unit,time_computed FROM v$dataguard_stats
 WHERE name IN ('transport lag','apply lag');
SELECT thread#, MAX(sequence#) AS last_applied_archived
 FROM v$archived_log WHERE applied='YES' GROUP BY thread#;
