# DigitalBank – Plateforme Sécurisée

## 1. Présentation
Application bancaire sécurisée avec API FastAPI et PostgreSQL.

## 2. Architecture
- Backend : FastAPI
- Database : PostgreSQL
- Sécurité : Chiffrement, RBAC, Fail2Ban
- Monitoring : Prometheus + Grafana

## 3. Installation
### Prérequis
- Docker
- Docker Compose

### Lancement
docker-compose up -d

## 4. Configuration
- Variables d’environnement
- Connexion PostgreSQL  -- PostgreSQL / root
- Sécurité

## 5. Monitoring
- Accès Prometheus : http://localhost:9090
- Accès Grafana : http://localhost:3000
(login: admin / admin)

## 6. API
- /auth/login
- /customers
- /transactions

## 7. Sécurité
- Chiffrement des données
- RBAC
- Logs & monitoring

## 8. Contributeurs
- Membre 1 …
- Membre 6 (Monitoring & documentation)
