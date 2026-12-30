# 25 questions orales — réponses courtes

1. **Data Guard ?** Technologie Oracle de maintien de bases de secours, avec transport et application des redo.
2. **Primary ?** Base qui traite les écritures applicatives.
3. **Physical standby ?** Copie physique synchronisée par Redo Apply.
4. **Logical standby ?** Base synchronisée par SQL Apply; contraintes spécifiques.
5. **Transport ?** Envoi des redo depuis Primary.
6. **Apply ?** Application des changements sur la standby.
7. **RFS ?** Processus qui reçoit les redo.
8. **MRP ?** Managed Recovery Process, applique les redo sur physical standby.
9. **SRL ?** Standby Redo Logs, reçoivent les changements.
10. **ARCHIVELOG ?** Préserve les redo archivés pour la récupération.
11. **FORCE LOGGING ?** Réduit les opérations non journalisées incompatibles avec une réplication fiable.
12. **RMAN vs Data Guard ?** Sauvegarde/restauration vs copie en veille/continuité.
13. **Broker ?** Gestion, surveillance et opérations de rôles via DGMGRL.
14. **Switchover ?** Échange de rôles planifié et coordonné.
15. **Failover ?** Promotion d'urgence si PRIMARY indisponible.
16. **Fast-start failover ?** Automatisation conditionnelle avec observateur et prérequis.
17. **RPO ?** Quantité de données acceptable à perdre.
18. **RTO ?** Délai acceptable pour restaurer le service.
19. **Maximum Performance ?** Favorise performances, souvent ASYNC.
20. **Maximum Availability ?** Recherche haute disponibilité et réduction de perte avec SYNChronisation adaptée.
21. **Maximum Protection ?** Privilégie absence de perte de données confirmées, au prix de disponibilité possible.
22. **Pourquoi SRL sur les deux hôtes ?** Pour que les rôles puissent être inversés.
23. **Lecture sur standby montée ?** Pas de requête métier ordinaire; Active Data Guard permet l'ouverture lecture avec redo apply sous licence.
24. **Comment prouver la réplication sans ADG ?** Vérifier l'application des redo puis lire les données après switchover.
25. **Pourquoi vérifier le mode/licence ?** Data Guard standard n'est pas supporté sur XE/Free.
