# Soutenance — 30 minutes maximum

## Les cinq membres (noms issus du PPT RMAN partagé — orthographe à confirmer)
1. **Asmae Merabti** — introduction, enjeux, RPO/RTO et présentation de l'architecture (4 min).
2. **Ousseini Hima Abdoul Rachid** — concepts PRIMARY / STANDBY, transport, application, éditions et limites (5 min).
3. **Meryem Naciri** — démonstration : contrôles et réplication d'une ligne (6 min).
4. **Fatima Zohra Ouardi** — Broker, surveillance et validation avant changement de rôle (5 min).
5. **Ahmed Boubé Ismaël** — switchover réel si le laboratoire est opérationnel, preuves et conclusion (6 min).
**Total : 26 min** + 4 min de marge questions/incidents. Le minutage correspond au groupe et non à une validation effective.

## Chemin critique en séance
- Avant de commencer : disposer d'une configuration saine, deux machines testées, PDB et compte de démonstration prêts.
- Capture/commande 1 : DB roles et open mode.
- Capture/commande 2 : SHOW CONFIGURATION.
- Capture/commande 3 : insertion avec COMMIT.
- Capture/commande 4 : transport lag/apply lag et statut Broker.
- Capture/commande 5 : VALIDATE DATABASE.
- Capture/commande 6 : SWITCHOVER (sur environnement de laboratoire uniquement).
- Capture/commande 7 : rôles inversés et ligne récupérée sur nouvelle PRIMARY.

## Plan B
Sans Oracle Enterprise Edition compatible et opérationnel, **ne pas faire passer la simulation pour une vraie réplication Oracle**. Présenter l'architecture, une vidéo/captures d'un laboratoire réellement exécuté (si elles existent) et ouvrir le [simulateur pédagogique](../demo/simulateur.html) en précisant qu'il mime le mécanisme et non les commandes Oracle.

## Messages-clés
- Data Guard = continuité d'activité ; RMAN = sauvegarde/restauration, les deux sont complémentaires.
- Réplication des redo et application sont deux étapes distinctes.
- Switchover planifié ≠ failover d'urgence.
- Les RPO/RTO sont des objectifs/mesures, pas des garanties universelles.
- Ne pas oublier la validation avant et après le basculement.
