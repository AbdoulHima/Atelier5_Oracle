# Architecture Data Guard — notions à expliquer

```text
   HÔTE PRIMARY (DGLAB/DGPRI)                 HÔTE STANDBY (DGLAB/DGSTBY)
  +----------------------------+             +--------------------------------+
  | application -> COMMIT      |             | PHYSICAL STANDBY               |
  | LGWR -> Online Redo Logs   |---redo----->| RFS -> Standby Redo Logs       |
  | ARCHIVELOG / FORCE LOGGING |  transport  | MRP -> Redo Apply / datafiles  |
  +----------------------------+             +--------------------------------+
                \                               /
                 \____ Data Guard Broker ______/
                           DGMGRL
```

## Vocabulaire
- **Primary** : base ouverte en lecture/écriture pour les transactions.
- **Physical standby** : copie physique maintenue par **Redo Apply**.
- **Redo transport** : expédition des changements depuis la Primary.
- **RFS** : processus qui réceptionne les redo sur la standby.
- **MRP** : Managed Recovery Process, applique les redo.
- **Standby redo logs (SRL)** : journaux redo côté standby pour la réception des changements.
- **DGMGRL / Broker** : configuration, surveillance, switchover, failover.
- **Switchover** : échange de rôles planifié quand les deux bases sont disponibles.
- **Failover** : promotion d'urgence d'une standby après indisponibilité de la primaire ; perte de données possible selon le mode et la synchronisation.
- **RPO** : volume/ancienneté de données pouvant être perdu ; **RTO** : durée nécessaire pour rétablir le service.

## Trois modes de protection
| Mode | Intention | Arbitrage |
|---|---|---|
| Maximum Performance | performance de la primaire | transport ASYNC usuel, RPO potentiellement > 0 |
| Maximum Availability | disponibilité + minimisation de la perte | transport SYNC adapté et prérequis réseau |
| Maximum Protection | empêcher perte de données validées | peut arrêter la primaire si protection impossible |

## Data Guard ≠ RMAN
RMAN gère **sauvegardes et restauration** ; Data Guard gère **une copie en veille et la continuité**. Data Guard ne remplace pas les sauvegardes : une suppression logique validée peut être répliquée.

## Points de licence
- Oracle XE / Free : pas de Data Guard standard.
- Oracle Active Data Guard ajoute des possibilités spécifiques sous licence (ex. requêtes sur physical standby ouverte pendant redo apply).
- Ne jamais assimiler une base clonée par script à un vrai Data Guard.

## Mesures et preuves
Afficher DATABASE_ROLE, OPEN_MODE, DB_UNIQUE_NAME des deux côtés, statut de Broker, indicateurs de transport/apply lag, séquences archivées/appliquées et résultat des insertions sur la nouvelle primaire après switchover.

Références : documentation Oracle 19c Data Guard Concepts, Data Guard Broker et RMAN.
