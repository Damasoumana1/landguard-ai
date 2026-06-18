from pathlib import Path
from problog.program import PrologFile
from problog import get_evaluatable

ROOT = Path(__file__).resolve().parent
MODEL_FILE = ROOT / 'probabilistic_rules.pl'
OUTPUT_FILE = ROOT / 'rapport_inference_prob.txt'


def run():
    program = PrologFile(str(MODEL_FILE))
    result = get_evaluatable().create_from(program).evaluate()

    with open(OUTPUT_FILE, 'w', encoding='utf-8') as f:
        f.write('Rapport d\'inférence ProbLog\n\n')
        for q, p in sorted(result.items()):
            f.write(f"{q} : {p:.6f}\n")

    print(f'Inference terminée. Résultats écrits dans {OUTPUT_FILE}')


if __name__ == '__main__':
    run()
