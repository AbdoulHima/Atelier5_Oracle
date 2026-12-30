# Dépannage et garde-fous

| Symptôme | Contrôle | Action suggérée |
|---|---|---|
| ORA-01031 / connexion SYSDBA | privilège, OS group, password file | corriger comptes/authentification; ne pas partager de mot de passe |
| ORA-12514 / TNS | service_name, listener, `lsnrctl status` | vérifier enregistrement et services statiques |
| ORA-01033 | instance en démarrage ou arrêt | `SELECT STATUS FROM V$INSTANCE` en accès admin local si possible |
| Broker WARNING | `SHOW DATABASE VERBOSE`, alert log | analyser erreur avant action |
| Transport lag croissant | réseau, SRL, archive destination, processus | réparer transport, ne pas annoncer RPO=0 |
| Apply lag croissant | récupération managée, stockage, état MRP | diagnostiquer avant switchover |
| `ORA-16000` sur standby | accès écrit à base non-PRIMARY | écrire uniquement sur PRIMARY |
| Manque espace FRA | `V$RECOVERY_FILE_DEST` | ne pas purger les journaux aveuglément |

## Garde-fous non négociables
- Aucune commande destructrice sur une base personnelle, d'entreprise ou de l'école sans autorisation.
- Préparer l'environnement avant la soutenance ; conserver un accès admin indépendant.
- Un simple `PING` ou `TNSPING` n'atteste ni la réussite des connexions SYSDBA ni celle de la réplication.
- Une standby non ouverte ne permet pas d'inspecter librement les tables métier pendant Redo Apply.
- Un `SWITCHOVER` n'est pas un `FAILOVER` : ce dernier peut être irréversible ou exiger une réinstanciation.
- Ne jamais déposer fichiers *.ora contenant identifiants, mots de passe, wallets, redo logs ou données dans GitHub.
