import base64
import requests
import re
from pathlib import Path

def export_mermaid_diagrams():
    """
    Parcourt le fichier de concepts, extrait les diagrammes Mermaid,
    et les convertit en fichiers PNG via l'API mermaid.ink.
    Les noms de fichiers sont basés sur les titres H2 du Markdown.
    """
    # Définition des chemins absolus
    root = Path(__file__).resolve().parent
    input_md = root / "assets" / "diagramme_concepts.md"
    output_dir = root / "assets" / "images"

    if not input_md.exists():
        print(f"[ERREUR] Fichier source introuvable : {input_md}")
        return

    output_dir.mkdir(parents=True, exist_ok=True)

    with open(input_md, "r", encoding="utf-8") as f:
        content = f.read()

    # Regex pour capturer le titre H2 optionnel suivi du bloc Mermaid
    pattern = r"(?:##\s*(.*?)\n)?\s*```mermaid\s*\n(.*?)\n\s*```"
    matches = re.findall(pattern, content, re.DOTALL)

    if not matches:
        print(f"[INFO] Aucun bloc Mermaid trouvé dans {input_md.name}")
        return

    print(f"[PROCESS] Exportation de {len(matches)} diagrammes vers {output_dir}...")

    for i, (title, code) in enumerate(matches):
        # Génération du nom de fichier propre
        if title:
            # Nettoyage du titre pour en faire un nom de fichier valide
            clean_title = title.strip().lower().replace(" ", "_")
            clean_title = re.sub(r'[^\w\-]', '', clean_title)
            filename = f"{clean_title}.png"
        else:
            filename = f"diagramme_{i+1}.png"

        # Préparation de l'URL mermaid.ink (base64)
        encoded_code = base64.b64encode(code.strip().encode("utf-8")).decode("utf-8")
        url = f"https://mermaid.ink/img/{encoded_code}"

        try:
            response = requests.get(url, timeout=15)
            if response.status_code == 200:
                dest = output_dir / filename
                with open(dest, "wb") as img_file:
                    img_file.write(response.content)
                print(f"  [OK] Exporté : {filename}")
            else:
                print(f"  [ERREUR] '{filename}' : HTTP {response.status_code}")
        except Exception as e:
            print(f"  [ERREUR] '{filename}' : {e}")

if __name__ == "__main__":
    export_mermaid_diagrams()