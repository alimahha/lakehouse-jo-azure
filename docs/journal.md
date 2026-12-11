# Journal de bord

| Date | Étape | Blocage | Cause | Solution | Temps perdu |
|------|-------|---------|-------|----------|-------------|
| 11/12 | 0 | `docker compose` inconnu, daemon injoignable | Docker Desktop installé mais jamais lancé | `open -a Docker` | 5 min |
| 11/12 | 0 | psql bloqué sur un écran avec des `~` | Résultat trop large, ouvert dans le pager `less` | `q` pour sortir, option `-P pager=off` | 2 min |
| 11/12 | 0 | MongoDB : Authentication failed | Mot de passe mal saisi | Lire les identifiants depuis `.env` avec `source .env` | 3 min |
