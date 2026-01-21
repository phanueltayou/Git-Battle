# Database / Supabase Security Scripts

Ce dossier contient les scripts SQL utilisés pour sécuriser la base DigitalBank sur Supabase.

## Fichiers

- `01_schema_additions.sql`  
  Ajoute les tables nécessaires au projet (fraud_alerts, audit_logs, user_profiles) et la colonne `customers.auth_user_id`.

- `02_rls_roles.sql`  
  Active la Row Level Security (RLS) sur les tables sensibles et crée la fonction `app_current_role()`.

- `03_rls_policies.sql`  
  Définit les policies RLS par rôle (customer, customer_service, analyst, admin).

- `04_audit_triggers.sql`  
  Ajoute des triggers PostgreSQL pour tracer automatiquement les modifications (accounts/cards) dans `audit_logs`.

## Exécution
Exécuter les scripts dans l'ordre via Supabase SQL Editor.
