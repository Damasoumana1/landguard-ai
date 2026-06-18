# Diagramme des Concepts — LandGuard Neuro-Symbolic AI

Ce diagramme représente la taxonomie complète du domaine foncier formalisée en Logique de Description.

## Hiérarchie des Concepts (TBox)

```mermaid
classDiagram
    class Acteur {
        <<abstract>>
    }
    class Citoyen {
        +nb_parcelles : int
        +age_premier_achat : int
    }
    class AgentPublic {
        +service : string
    }
    class Promoteur {
        +adresse_stable : bool
    }
    class Notaire {
        +registre : string
    }

    class Parcelle {
        <<abstract>>
    }
    class ParcelleUrbaine {
        +zone : string
        +valeur : float
    }
    class ParcelleRurale {
        +superficie : float
    }

    class Affectation {
        <<abstract>>
    }
    class Attribution
    class Revente {
        +delai_jours : int
        +plus_value : float
    }
    class Heritage

    class Dossier {
        <<abstract>>
        +id : string
    }
    class DossierActif
    class DossierSuspect {
        +motif_suspicion : string
    }

    class LienSocial {
        <<abstract>>
    }
    class Familial
    class Professionnel
    class Financier

    Acteur <|-- Citoyen
    Acteur <|-- AgentPublic
    Acteur <|-- Promoteur
    Acteur <|-- Notaire

    Parcelle <|-- ParcelleUrbaine
    Parcelle <|-- ParcelleRurale

    Affectation <|-- Attribution
    Affectation <|-- Revente
    Affectation <|-- Heritage

    Dossier <|-- DossierActif
    Dossier <|-- DossierSuspect

    LienSocial <|-- Familial
    LienSocial <|-- Professionnel
    LienSocial <|-- Financier
```

## Concepts Dérivés (Inférés par la TBox)

```mermaid
classDiagram
    class AccapareurUrbain {
        <<inferred>>
        nb_parcelles_urbaines ≥ 4
    }
    class MultiproprietaireUrbain {
        <<inferred>>
        nb_parcelles_urbaines ≥ 3
    }
    class ConflitInteret {
        <<inferred>>
        est AgentPublic
        traite un Dossier
        est beneficiaire
    }
    class ConflitInteretFamilial {
        <<inferred>>
        est AgentPublic
        lienFamilial avec Acteur
        traite Dossier
    }
    class PreteNomSuspect {
        <<inferred>>
        partage telephone
        partage adresse
    }
    class ReseauCirculaire {
        <<inferred>>
        cycle vendA de longueur ≥ 2
    }
    class PromoteurFantome {
        <<inferred>>
        est Promoteur
        aucune adresse stable
    }
    class ActeurHautRisque {
        <<inferred>>
        AccapareurUrbain OU
        Speculateur OU
        PreteNomSuspect
    }

    AccapareurUrbain --|> ActeurHautRisque
    PreteNomSuspect --|> ActeurHautRisque
```

## Relations (Rôles DL)

```mermaid
graph LR
    Acteur -->|possede| Parcelle
    AgentPublic -->|traite| Dossier
    Notaire -->|traite| Dossier
    Acteur -->|beneficiaire| Affectation
    Acteur -->|lienFamilial| Acteur
    Acteur -->|lienProfessionnel| Acteur
    Acteur -->|vendA| Acteur
    Acteur -->|partageTelephone| Telephone[(Telephone)]
    Acteur -->|partageAdresse| Adresse[(Adresse)]
    Acteur -->|partageIban| IBAN[(IBAN)]

    style Telephone fill:#f9f,stroke:#333
    style Adresse fill:#f9f,stroke:#333
    style IBAN fill:#f9f,stroke:#333
```

## Graphe des Contraintes d'Intégrité

```mermaid
graph TD
    CI1["CI-1: Agent ≠ Bénéficiaire<br/>de son propre dossier"]
    CI2["CI-2: Max 3 parcelles urbaines<br/>par citoyen"]
    CI3["CI-3: Dossier suspect →<br/>bénéficiaire vérifié uniquement"]
    CI4["CI-4: Même téléphone<br/>entre 2 acheteurs → prête-nom"]
    CI5["CI-5: Même adresse<br/>entre 2 acheteurs → prête-nom"]
    CI6["CI-6: Parcelle urbaine →<br/>un seul détenteur"]
    CI7["CI-7: Agent/Notaire ≠<br/>bénéficiaire direct"]
    CI8["CI-8: Max 2 reventes rapides<br/>par citoyen"]

    style CI1 fill:#ff6b6b,color:#fff
    style CI2 fill:#ff6b6b,color:#fff
    style CI4 fill:#ffa94d,color:#fff
    style CI5 fill:#ffa94d,color:#fff
    style CI6 fill:#ff6b6b,color:#fff
    style CI7 fill:#ff6b6b,color:#fff
```

## Pipeline Neuro-Symbolique

```mermaid
flowchart TD
    A[Dataset CSV\n50 dossiers] --> B[Moteur Prolog\nRègles symboliques]
    A --> C[Réseau PyTorch\nClassification neuronale]
    B --> D[Faits ABox\nInstances détectées]
    C --> E[Prédiction\nSTANDARD/ATYPIQUE/\nSPECULATEUR/FRAUDEUR]
    D --> F[DeepProbLog\nFusion Neuro-Symbolique]
    E --> F
    F --> G[ProbLog\nQuantification Risque]
    G --> H{Niveau de Risque}
    H -->|< 0.30| I[Faible]
    H -->|0.30-0.60| J[Moyen]
    H -->|0.60-0.80| K[Élevé]
    H -->|> 0.80| L[Critique]
    I --> M[Rapport XAI\nTrace logique]
    J --> M
    K --> M
    L --> M
```
