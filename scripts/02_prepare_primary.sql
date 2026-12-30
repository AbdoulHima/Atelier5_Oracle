-- 02_prepare_primary.sql : exemple de préparation, NE PAS lancer sans précontrôles
-- Les changements exigent une instance Oracle EE compatible et SYSDBA.
-- Vérifier ARCHIVELOG ; activer à froid séparément si nécessaire.
ALTER DATABASE FORCE LOGGING;
ALTER SYSTEM SET LOG_ARCHIVE_CONFIG='DG_CONFIG=(DGPRI,DGSTBY)' SCOPE=BOTH;
ALTER SYSTEM SET STANDBY_FILE_MANAGEMENT=AUTO SCOPE=BOTH;
ALTER SYSTEM SET DG_BROKER_START=TRUE SCOPE=BOTH;
-- Les Standby Redo Logs doivent être dimensionnés à partir des Online Redo Logs
-- Exemple ci-dessous volontairement NON EXÉCUTABLE automatiquement :
-- ALTER DATABASE ADD STANDBY LOGFILE THREAD 1 GROUP 11
-- ('/u02/oradata/DGLAB/srl11.log') SIZE 50M;
