from pathlib import Path

PROGRAM = Path(__file__).resolve().parent / 'deepproblog_program.pl'


def run():
    try:
        # DeepProbLog imports are optional; user must have deepproblog installed
        from deepproblog.model import Model
        from deepproblog.network import Network
        from deepproblog.structure import ProbLogFile
        from deepproblog import get_logger
    except Exception as e:
        print('DeepProbLog non installé ou environnement incompatible:', e)
        print('Pour installer DeepProbLog: pip install deepproblog (voir docs officiels)')
        return

    print('DeepProbLog detecté — chargement du programme:', PROGRAM)
    # The actual DeepProbLog execution steps depend on the installed API and
    # may require a separate training step for the NN. This function is a
    # placeholder demonstrating where to hook DeepProbLog evaluation.
    print('Exécution DeepProbLog: veuillez utiliser un script spécialisé selon votre version de DeepProbLog')


if __name__ == '__main__':
    run()
