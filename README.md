# API d'analyse de sentiment : mise en production

Mini-projet « Mettre en production une API de machine learning » (Master IA & Data Computing, M1, module Big data et architecture d'externalisation).

**Groupe :** NOM Prénom, NOM Prénom, ...

L'API (FastAPI + scikit-learn) classe un avis de film en français comme `positif` ou `negatif`, avec un score de confiance. Ce dépôt la rend déployable, livrée automatiquement et exécutable sur Kubernetes.

## Étape 1 : lancer toute la stack avec Docker Compose

Prérequis : Docker Desktop.

```bash
docker compose up -d --build
```

Cela démarre PostgreSQL 16 (volume `pgdata`, health check) et l'API sur http://localhost:8000. L'API attend que la base soit saine avant de démarrer et s'exécute avec un utilisateur non-root.

Tester une prédiction :

```bash
curl -X POST http://localhost:8000/predict \
  -H "Content-Type: application/json" \
  -d '{"text": "Un film magnifique, je le recommande !"}'
```

Autres routes : `GET /history`, `GET /health`, `GET /health/live`, `GET /metrics`.

Arrêter la stack (l'historique est conservé dans le volume) :

```bash
docker compose down
```

## Étape 2 : intégration et livraison continues

Le workflow `.github/workflows/ci.yml` se déclenche à chaque push et à chaque pull request :

1. **test** : installation de `requirements-dev.txt`, lint (`ruff check .`), tests (`python -m pytest -q`).
2. **build** : construction de l'image Docker, une fois les tests réussis.
3. **publication** : uniquement sur un push vers `main`, l'image est poussée sur GitHub Container Registry.

Image : `ghcr.io/remibennadji/tdtp_docker_bennadji`, avec deux tags par publication : `sha-<commit>` et `1.0.<numéro d'exécution>`.

```bash
docker pull ghcr.io/remibennadji/tdtp_docker_bennadji:<tag>
```

La branche `main` est protégée : pas de push direct, fusion uniquement par pull request avec les checks `test` et `build` au vert, sans contournement possible, même pour les administrateurs.

Lancer lint et tests en local :

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements-dev.txt
ruff check .
python -m pytest -q
```

## Étapes suivantes

Étape 3 (Kubernetes), étape 4 (observabilité) et étape 5 (note d'architecture) : à compléter.
