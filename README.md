# Atelier 5 — Haute disponibilité avec Oracle Data Guard

**UPF · 5e année Génie Informatique · Examen DBA Oracle 2026–2027**

> **Statut : kit pédagogique prêt à adapter / laboratoire Data Guard réel non exécuté.** Aucune commande exécutée sur une instance Oracle n'est revendiquée ici.

## Objectif
Mettre en place et démontrer une architecture PRIMARY → PHYSICAL STANDBY avec transfert et application des redo, surveillance de la réplication et **switchover contrôlé**. Montrer aussi la différence avec le **failover** en cas de panne.

## Point critique : édition Oracle
Oracle Database XE / Free **ne prend pas en charge Oracle Data Guard**. La démonstration réelle nécessite deux environnements Oracle Enterprise Edition compatibles, configurés et autorisés. Le simulateur pédagogique n'est **pas** Oracle Data Guard et doit toujours être présenté comme une simulation. Ne jamais activer Active Data Guard (lecture sur standby pendant Redo Apply) sans licence correspondante.

## Livrables
- [Architecture et notions](docs/ARCHITECTURE.md)
- [Guide de laboratoire pas à pas](docs/LAB.md)
- [Script de démonstration 30 min / répartition de l'équipe](docs/PRESENTATION.md)
- [Questions de soutenance](docs/QUESTIONS.md)
- [Dépannage et sécurité](docs/TROUBLESHOOTING.md)
- [Scripts SQL / RMAN / DGMGRL](scripts/)
- [Simulateur pédagogique autonome](demo/simulateur.html)
- Présentation PowerPoint et rapport Word téléchargeables depuis le dossier de livrables remis avec le projet.

## Topologie de référence (à adapter)
| Composant | Hôte | Oracle service (TNS) | DB_NAME | DB_UNIQUE_NAME |
|---|---|---|---|---|
| PRIMARY | primary.lab | DGPRI | DGLAB | DGPRI |
| STANDBY | standby.lab | DGSTBY | DGLAB | DGSTBY |

Deux serveurs/VM distincts, même version et patch compatible d'Oracle EE, réseau TCP 1521 fonctionnel, fichiers et espace de stockage distincts. Les chemins du laboratoire sont des **exemples Linux**, pas des chemins à copier sur Windows ou Oracle XE.

## Démonstration attendue
1. `SELECT DB_UNIQUE_NAME, DATABASE_ROLE, OPEN_MODE FROM V$DATABASE;`
2. `DGMGRL> SHOW CONFIGURATION;` et `SHOW DATABASE VERBOSE 'DGSTBY';`
3. Sur la PRIMARY, insérer puis `COMMIT` sur une table de démonstration dans une PDB.
4. `ALTER SYSTEM ARCHIVE LOG CURRENT;` et vérifier le transport/l'application à l'aide des vues et du Broker.
5. `DGMGRL> VALIDATE DATABASE VERBOSE 'DGSTBY';` (si disponible pour la version).
6. `DGMGRL> SWITCHOVER TO 'DGSTBY';` **uniquement après validation de l'état HEALTHY**.
7. Vérifier les rôles inversés et relire la ligne sur la nouvelle PRIMARY.

**Important :** une PHYSICAL STANDBY montée n'autorise pas la lecture habituelle des données métier. L'ouverture en lecture pendant application des redo relève d'Active Data Guard (option sous licence). La preuve des données peut se faire **après** le switchover, lorsque la standby devient primaire.

## Sécurité et limites
- Pas de mots de passe, wallet, clés, fichiers Oracle ni sauvegardes dans Git.
- Pas de `rm` ou suppression de datafiles en démonstration. Pas de `FAILOVER` sur un environnement partagé.
- Aucun RPO=0 / RTO=0 garanti sans définir le mode de protection et mesurer le scénario.
- Travail sur machines/lab d'examen **uniquement** ; les changements de rôles peuvent interrompre les services.

## Références officielles
- [Oracle 19c : Concepts de Data Guard](https://docs.oracle.com/en/database/oracle/oracle-database/19/sbydb/introduction-to-oracle-data-guard-concepts.html)
- [Créer une physical standby avec RMAN](https://docs.oracle.com/en/database/oracle/oracle-database/19/sbydb/creating-data-guard-standby-database-using-RMAN.html)
- [Créer une configuration Broker](https://docs.oracle.com/en/database/oracle/oracle-database/19/dgbkr/examples-using-data-guard-broker-DGMGRL-utility.html)
- [Switchover et Failover avec Broker](https://docs.oracle.com/en/database/oracle/oracle-database/19/dgbkr/using-data-guard-broker-to-manage-switchovers-failovers.html)
- [Oracle 21c Licensing Information](https://docs.oracle.com/en/database/oracle/oracle-database/21/dblic/Licensing-Information.html)

## Évaluation
Énoncé enseignant : une phase théorique et une mise en pratique ; durée maximum **30 minutes**. Une exécution sur de vraies instances Oracle reste à réaliser et à documenter par des captures et logs.
