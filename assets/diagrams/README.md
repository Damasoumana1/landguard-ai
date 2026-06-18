# Assets diagrammes

Ce dossier contient les diagrammes et schémas du projet.

## Comment générer/exporter les diagrammes

Les diagrammes sont écrits au format **Mermaid** dans les fichiers Markdown.

1. **En ligne** : Copier le code dans [Mermaid Live Editor](https://mermaid.live/) pour exporter en PNG/SVG.
2. **VS Code** : 
   - Installer l'extension `Mermaid Editor`.
   - Ouvrir un fichier `.md` contenant un bloc mermaid.
   - Utiliser la commande `Mermaid: Export current diagram`.
3. **CLI** : 
   - Utiliser `mmdc -i <input.md> -o <output.png>`.
4. **Script Python (Export automatique)** :
   - Exécuter `python c:/Users/user/Desktop/LandGuard_AI/export_diagrams.py`.
   - Les images PNG (nommées selon les titres des sections) seront sauvegardées dans `c:/Users/user/Desktop/LandGuard_AI/assets/images/`.
   - Requis : `pip install requests`.
