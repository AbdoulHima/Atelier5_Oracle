-- 05_demo_primary_pdb.sql
-- Lancer dans UNE PDB en lecture/écriture sur PRIMARY, avec un utilisateur
-- de laboratoire autorisé à créer une table.
-- Ce script n'est pas idempotent : exécuter une seule fois.
CREATE TABLE dg_demo_events (
 id NUMBER PRIMARY KEY,
 note VARCHAR2(100) NOT NULL,
 created_at TIMESTAMP DEFAULT SYSTIMESTAMP
);
INSERT INTO dg_demo_events(id,note) VALUES
 (1,'Test Data Guard - avant switchover');
COMMIT;
SELECT id,note,created_at FROM dg_demo_events ORDER BY id;
-- Sur la connexion SYSDBA au CDB ROOT, exécuter séparément:
-- ALTER SYSTEM ARCHIVE LOG CURRENT;
