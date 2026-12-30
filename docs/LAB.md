# Guide de laboratoire réel — à exécuter seulement sur Oracle Enterprise Edition compatible

**IMPORTANT :** exemples de travail à adapter aux noms, chemins, version, CDB/PDB, réseau et politique de licence de votre laboratoire. **Ne PAS exécuter sur XE/Free**, ni sur une instance de production. Ce guide n'atteste d'aucune exécution. Toutes les commandes de basculement sont conditionnées à des précontrôles concluants.

## 0. Fiche environnement
- Deux hôtes : `primary.lab` / `standby.lab`, résolution DNS ou hosts mutuelle.
- Oracle EE, versions/patchs compatibles, ORACLE_HOME fonctionnel, espace disque suffisant.
- `DB_NAME=DGLAB` identique ; `DB_UNIQUE_NAME=DGPRI` et `DGSTBY` distincts.
- Listener statique ou service de gestion Broker correctement configuré sur les deux serveurs ; port 1521 ouvert.
- Authentification SYSDBA distante fonctionnelle sur les deux hôtes ; password file compatible/synchronisé ; **aucun mot de passe dans le repo**.
- Choisir PDB cible et confirmer son nom; ne pas exécuter une création de table au CDB$ROOT.

## 1. Précontrôles — PRIMARY, SQL*Plus SYSDBA
```sql
SELECT name, db_unique_name, database_role, open_mode, log_mode, force_logging FROM v$database;
SELECT group#, thread#, bytes/1024/1024 mb, status FROM v$log ORDER BY group#;
SELECT group#, thread#, bytes/1024/1024 mb FROM v$standby_log ORDER BY group#;
SHOW PARAMETER spfile;
SHOW PARAMETER remote_login_passwordfile;
SHOW PARAMETER db_recovery_file_dest;
SHOW PDBS;
```
Exiger PRIMARY / READ WRITE, ARCHIVELOG, FORCE LOGGING, SPFILE utilisé, place FRA et connexion SYSDBA. En cas de NOARCHIVELOG, basculer en MOUNT et activer ARCHIVELOG avec une interruption planifiée (ne pas improviser devant le jury).

## 2. Préparer la PRIMARY — administrateur avec droits SYSDBA
```sql
ALTER DATABASE FORCE LOGGING;
ALTER SYSTEM SET LOG_ARCHIVE_CONFIG='DG_CONFIG=(DGPRI,DGSTBY)' SCOPE=BOTH;
ALTER SYSTEM SET STANDBY_FILE_MANAGEMENT=AUTO SCOPE=BOTH;
ALTER SYSTEM SET DG_BROKER_START=TRUE SCOPE=BOTH;
```
**Standby redo logs** : sur PRIMARY **et** STANDBY, créer suffisamment de groupes SRL pour chaque thread : au moins le nombre de groupes online redo + 1 par thread, taille au moins celle des online redo. Exemple conditionnel, *uniquement si les groupes 11 à 14 sont libres, que les online redo sont 50 MB et que l'emplacement existe* :
```sql
ALTER DATABASE ADD STANDBY LOGFILE THREAD 1 GROUP 11 ('/u02/oradata/DGLAB/srl11.log') SIZE 50M;
ALTER DATABASE ADD STANDBY LOGFILE THREAD 1 GROUP 12 ('/u02/oradata/DGLAB/srl12.log') SIZE 50M;
ALTER DATABASE ADD STANDBY LOGFILE THREAD 1 GROUP 13 ('/u02/oradata/DGLAB/srl13.log') SIZE 50M;
ALTER DATABASE ADD STANDBY LOGFILE THREAD 1 GROUP 14 ('/u02/oradata/DGLAB/srl14.log') SIZE 50M;
```
Ne pas relancer ces créations si les groupes existent déjà.

## 3. Réseau Oracle Net sur LES DEUX HÔTES
Exemple à adapter dans `tnsnames.ora` :
```ini
DGPRI =
 (DESCRIPTION=(ADDRESS=(PROTOCOL=TCP)(HOST=primary.lab)(PORT=1521))
 (CONNECT_DATA=(SERVICE_NAME=DGLABPRI)))
DGSTBY =
 (DESCRIPTION=(ADDRESS=(PROTOCOL=TCP)(HOST=standby.lab)(PORT=1521))
 (CONNECT_DATA=(SERVICE_NAME=DGLABSTBY)))
```
Configurer en plus les services statiques requis pour les redémarrages gérés par Broker. Vérifier `tnsping DGPRI`, `tnsping DGSTBY`, puis les connexions `sqlplus sys@DGPRI as sysdba` et `sqlplus sys@DGSTBY as sysdba` (mot de passe saisi à l'invite, jamais dans la commande ni dans un fichier). **`tnsping` seul ne prouve pas qu'une authentification SYSDBA réussit.**

## 4. Initialiser la STANDBY
Préparer un PFILE minimal avec `DB_NAME='DGLAB'`, `DB_UNIQUE_NAME='DGSTBY'` et les destinations locales appropriées; créer le répertoire et le password file, démarrer en `NOMOUNT`. Vérifier les connexions auxiliaires avant toute duplication. Suivre la procédure détaillée Oracle pour votre version; si les chemins diffèrent, configurer les conversions/OMF avant la duplication.

Exemple pédagogique de RMAN active duplicate **à adapter** après validation réseau/fichiers :
```rman
CONNECT TARGET sys@DGPRI
CONNECT AUXILIARY sys@DGSTBY
DUPLICATE TARGET DATABASE FOR STANDBY
  FROM ACTIVE DATABASE
  DORECOVER
  SPFILE
    SET db_unique_name='DGSTBY'
    SET log_archive_config='DG_CONFIG=(DGPRI,DGSTBY)'
    SET standby_file_management='AUTO'
  NOFILENAMECHECK;
```
⚠️ `NOFILENAMECHECK` est dangereux si primaire/standby utilisent des chemins partagés; ici il n'est acceptable **que sur hôtes/stockages distincts contrôlés**. Préférer une configuration explicite des chemins et vérifier les fichiers avant de lancer. Le succès dépend de prérequis supplémentaires, y compris dossiers, paramètres d'archivage, listener et noms d'instance.

## 5. Broker — seulement après création et validation des deux bases
Sur chaque instance :
```sql
ALTER SYSTEM SET DG_BROKER_START=TRUE SCOPE=BOTH;
```
Dans DGMGRL connecté à la primaire avec un compte autorisé :
```text
CREATE CONFIGURATION 'DG_LAB' AS PRIMARY DATABASE IS 'DGPRI' CONNECT IDENTIFIER IS DGPRI;
ADD DATABASE 'DGSTBY' AS CONNECT IDENTIFIER IS DGSTBY;
ENABLE CONFIGURATION;
SHOW CONFIGURATION;
SHOW DATABASE VERBOSE 'DGSTBY';
VALIDATE DATABASE VERBOSE 'DGSTBY';
```
Si une configuration Broker existe déjà, **ne pas** recréer aveuglément. Diagnostiquer les warnings/erreurs avant tout switchover.

## 6. Démonstration mesurable
**Sur PRIMARY (PDB choisie, via compte d'application de démonstration déjà autorisé)** :
```sql
CREATE TABLE dg_demo_events (id NUMBER PRIMARY KEY, note VARCHAR2(100), created_at TIMESTAMP DEFAULT SYSTIMESTAMP);
INSERT INTO dg_demo_events(id,note) VALUES (1,'Test Data Guard - avant switchover');
COMMIT;
SELECT * FROM dg_demo_events;
```
**Sur le CDB root PRIMARY** :
```sql
ALTER SYSTEM ARCHIVE LOG CURRENT;
SELECT db_unique_name, database_role, open_mode FROM v$database;
```
**Sur la STANDBY, SYSDBA (même si elle est MOUNTED)** :
```sql
SELECT name, value, unit FROM v$dataguard_stats
 WHERE name IN ('transport lag','apply lag');
SELECT thread#, MAX(sequence#) FROM v$archived_log WHERE applied='YES' GROUP BY thread#;
```
Le résultat des lags dépend de la configuration et du moment; aucune valeur '0' n'est présumée.

**Sur DGMGRL** : `SHOW CONFIGURATION;` et `VALIDATE DATABASE VERBOSE 'DGSTBY';`

## 7. Switchover contrôlé (opération réelle avec interruption de service)
**Préconditions obligatoires** : configuration HEALTHY, pas de transport/apply lag bloquant, connexion aux 2 hôtes, accord sur l'interruption et la remise en route de l'application.
```text
SWITCHOVER TO 'DGSTBY';
SHOW CONFIGURATION;
```
Puis sur la NOUVELLE PRIMARY, vérifier `DATABASE_ROLE=PRIMARY`, `OPEN_MODE=READ WRITE`, et lire la table `dg_demo_events` avec le compte/PDB approprié. **Ne pas faire de FAILOVER lors de l'évaluation** sans environnement totalement jetable et accord du responsable.

## 8. Captures obligatoires après exécution
Capture A : versions/éditions, rôles initiaux. B : status Broker. C : INSERT + COMMIT. D : transport/apply lag et séquences. E : precheck VALIDATE. F : roles après switchover + SELECT de la ligne.

## Références
- https://docs.oracle.com/en/database/oracle/oracle-database/19/sbydb/creating-data-guard-standby-database-using-RMAN.html
- https://docs.oracle.com/en/database/oracle/oracle-database/19/dgbkr/examples-using-data-guard-broker-DGMGRL-utility.html
- https://docs.oracle.com/en/database/oracle/oracle-database/19/dgbkr/using-data-guard-broker-to-manage-switchovers-failovers.html
