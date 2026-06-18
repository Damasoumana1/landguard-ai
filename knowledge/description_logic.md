# Modélisation en Logique de Description — LandGuard Neuro-Symbolic AI

## 1. Introduction

Ce document formalise la **TBox** (terminologie) du domaine foncier selon la syntaxe standard de la Logique de Description (style ALC/SHOIN simplifié). Les axiomes définissent les concepts, leurs sous-classes et les contraintes structurelles. La correspondance ABox (instances) est implémentée dans `knowledge_base.pl` et `prolog/facts.pl`.

---

## 2. Concepts principaux (Hiérarchie TBox)

```
Acteur
├── Citoyen
├── AgentPublic
├── Promoteur
└── Notaire

Parcelle
├── ParcelleUrbaine
└── ParcelleRurale

Affectation
├── Attribution
├── Revente
└── Héritage

Dossier
├── DossierActif
└── DossierSuspect

LienSocial
├── Familial
├── Professionnel
└── Financier
```

---

## 3. Rôles (Relations binaires)

| Rôle | Domaine | Portée | Description |
|------|---------|--------|-------------|
| `possede(X, Y)` | Acteur | Parcelle | X possède la parcelle Y |
| `traite(X, Y)` | AgentPublic ⊔ Notaire | Dossier | X instruit le dossier Y |
| `beneficiaire(X, Y)` | Acteur | Affectation | X bénéficie de l'affectation Y |
| `lienFamilial(X, Y)` | Acteur | Acteur | X a un lien familial avec Y |
| `lienProfessionnel(X, Y)` | Acteur | Acteur | X a un lien professionnel avec Y |
| `vendA(X, Y)` | Acteur | Acteur | X a vendu une parcelle à Y |
| `partageTelephone(X, T)` | Acteur | Téléphone | X utilise le numéro T |
| `partageAdresse(X, A)` | Acteur | Adresse | X est associé à l'adresse A |
| `partageIban(X, I)` | Acteur | IBAN | X utilise le compte I |

**Contraintes Domain/Range** :
- `Domain(traite) = AgentPublic ⊔ Notaire`, `Range(traite) = Dossier`
- `Domain(possede) = Acteur`, `Range(possede) = Parcelle`
- `Domain(vendA) = Acteur`, `Range(vendA) = Acteur`

---

## 4. Axiomes TBox formels (10 axiomes requis)

Les axiomes ci-dessous utilisent la notation DL standard :
- `⊑` : inclusion (subsomption)
- `≡` : équivalence (définition)
- `⊓` : intersection (ET logique)
- `⊔` : union (OU logique)
- `¬` : négation
- `∃ r.C` : restriction existentielle
- `≥ n r.C` : restriction de cardinalité (au moins n)
- `⊥` : concept vide (contradiction)

---

### Axiome 1 — Accapareur Urbain *(Catégorie A)*

```
AccapareurUrbain ≡ Citoyen ⊓ (≥ 4 possede.ParcelleUrbaine)
```

> Un citoyen qui possède au moins 4 parcelles urbaines est défini comme *AccapareurUrbain*. C'est une définition nécessaire et suffisante (≡).

**Traduction Prolog** : `axiome_accapareur_urbain/1` — `findall` + `length ≥ 4`.

---

### Axiome 2 — Multipropriétaire Urbain Significatif *(Catégorie A)*

```
MultiproprietaireUrbain ⊑ Citoyen ⊓ (≥ 3 possede.ParcelleUrbaine)
```

> Condition nécessaire (⊑) : tout multipropriétaire urbain est un citoyen avec au moins 3 parcelles. Seuil d'alerte préventive avant accaparement déclaré.

---

### Axiome 3 — Conflit d'Intérêt Structurel *(Catégorie C)*

```
ConflitInteret ⊑ AgentPublic ⊓ (∃ traite.Dossier) ⊓ (∃ beneficiaire.Affectation)
```

> Un agent public qui instruit un dossier ET en est bénéficiaire est en situation de conflit d'intérêt. La coexistence de ces deux rôles est illicite.

---

### Axiome 4 — Prête-Nom Suspect (Double Indice) *(Catégorie D)*

```
PreteNomSuspect ⊑ Citoyen ⊓ (∃ partageTelephone.{tel}) ⊓ (∃ partageAdresse.{addr})
```

> Un citoyen partageant à la fois un numéro de téléphone **et** une adresse avec un autre acteur est suspect de servir de prête-nom. La co-occurrence des deux indices renforce la suspicion.

---

### Axiome 5 — Réseau Transactionnel Circulaire *(Catégorie D)*

```
ReseauCirculaire ⊑ ∃ vendA.(∃ vendA⁻.Self)
```

> Existence d'un cycle dans le graphe transactionnel : A vend à B, B vend à C, ..., Z revend à A. Ce schéma est caractéristique du blanchiment foncier circulaire.

**Extension** : chemin de longueur variable détecté par `chemin_circulaire/3` (algorithme DFS en Prolog).

---

### Axiome 6 — Promoteur Fantôme *(Catégorie D)*

```
PromoteurFantome ⊑ Promoteur ⊓ (¬ ∃ partageAdresse.AdresseValide)
```

> Un promoteur sans adresse déclarée est qualifié de *promoteur fantôme*. L'absence d'adresse stable est un indicateur fort d'identité instable ou fictive.

---

### Axiome 7 — Non-Conflictualité Agent/Bénéficiaire *(Contrainte globale)*

```
⊤ ⊑ ¬(AgentPublic ⊓ (∃ traite.Dossier) ⊓ (∃ beneficiaire.Self))
```

> Axiome universel (⊤ ⊑) : **aucun** agent public ne doit être simultanément instructeur ET bénéficiaire d'un même dossier. Violation = auto-attribution directe.

---

### Axiome 8 — Disjonction Attribution / Héritage *(Cohérence ontologique)*

```
Attribution ⊓ Héritage ⊑ ⊥
```

> Une affectation ne peut pas être à la fois une attribution administrative et un héritage successoral. Ces deux modalités sont mutuellement exclusives par nature juridique.

---

### Axiome 9 — Acteur à Haut Risque *(Synthèse)*

```
ActeurHautRisque ≡ (AccapareurUrbain ⊔ Speculateur) ⊔ PreteNomSuspect
```

> Un acteur est classé *à haut risque* s'il satisfait au moins l'un des profils critiques : accapareur urbain, spéculateur avéré, ou prête-nom suspecté. Classification de synthèse multi-critères.

---

### Axiome 10 — Conflit d'Intérêt Familial Indirect *(Catégorie C)*

```
ConflitInteretFamilial ⊑ (∃ lienFamilial.Acteur) ⊓ AgentPublic ⊓ (∃ traite.Dossier)
```

> Un agent public qui traite un dossier impliquant un membre de sa famille (lien familial direct ou indirect) est en situation de conflit d'intérêt **indirect**. Distinct du conflit direct (AX3) car le bénéficiaire est un tiers lié.

---

## 5. Contraintes d'Intégrité (CI-1 à CI-8)

Les contraintes d'intégrité sont des axiomes négatifs qui expriment des situations **impossibles** dans un système foncier correct.

| ID | Formulation DL | Description | Prolog |
|----|----------------|-------------|--------|
| **CI-1** | `AgentPublic ⊓ (∃ traite.D) ⊓ (∃ possede.D) ⊑ ⊥` | Un agent ne peut traiter son propre dossier | `violer_ci1/1` |
| **CI-2** | `Citoyen ⊓ (≥4 possede.ParcelleUrbaine) ⊑ ⊥` | Max 3 parcelles urbaines par citoyen | `violer_ci2/2` |
| **CI-3** | `DossierSuspect ⊓ (∃ beneficiaire.Citoyen) ⊑ ⊥` | Dossier suspect ne bénéficie pas à un citoyen sans vérification | `violer_ci3/1` |
| **CI-4** | `(∃ partageTelephone.{t}) ⊓ Citoyen₁ ⊓ Citoyen₂ ⊑ ⊥` (X≠Y) | Même téléphone entre deux acheteurs → prête-nom | `violer_ci4/3` |
| **CI-5** | `(∃ partageAdresse.{a}) ⊓ Citoyen₁ ⊓ Citoyen₂ ⊑ ⊥` (X≠Y) | Même adresse entre deux acheteurs → prête-nom | `violer_ci5/3` |
| **CI-6** | `ParcelleUrbaine ⊓ (≥2 possede⁻.Acteur) ⊑ ⊥` | Parcelle ne peut appartenir à deux détenteurs simultanément | `violer_ci6/3` |
| **CI-7** | `AgentPublic ⊓ Notaire ⊓ (∃ beneficiaire.Affectation) ⊑ ⊥` | Agent/Notaire ne peut être bénéficiaire direct | `violer_ci7/1` |
| **CI-8** | `Citoyen ⊓ (≥3 traite.DossierReventeRapide) ⊑ ⊥` | Max 2 reventes rapides par citoyen | `violer_ci8/1` |

---

## 6. Correspondance TBox ↔ ABox ↔ Prolog

| Niveau | Contenu | Fichier |
|--------|---------|---------|
| **TBox** | Axiomes, hiérarchies, contraintes | `knowledge/description_logic.md` (ce doc) |
| **TBox → Prolog** | Axiomes traduits en prédicats | `knowledge/knowledge_base.pl` |
| **ABox** | Instances (faits terrain) | `prolog/facts.pl` |
| **Moteur** | Inférence sur ABox via TBox | `prolog/inference_engine.pl` |

---

## 8. Note technique pour la visualisation
Pour visualiser les diagrammes `.puml` associés à cette TBox :
1. Installer l'extension **PlantUML** dans VS Code.
2. Installer Graphviz (version 12+) sur votre machine.
3. Vérifier la présence de Graphviz dans le terminal : `dot -V`. 
4. En cas d'erreur "commande non reconnue" :
    - Ajouter `C:\Program Files\Graphviz\bin` au PATH système.
    - OU configurer `plantuml.graphvizDotExecutable` dans les réglages VS Code.

---

## 7. Notes sur la Logique de Description utilisée

Le fragment DL employé est proche de **ALC** (Attributive Concept Language with Complements) enrichi de :
- Restrictions de cardinalité (≥ n r.C) → Fragment **ALCN**
- Rôles inverses (vendA⁻) → Fragment **ALCI**
- Nominaux ({abdou}, {tel}) → Fragment **ALCO**

Le système LandGuard utilise donc un fragment **ALCINO**, expressif mais décidable, compatible avec une implémentation Prolog efficace par résolution SLD.
