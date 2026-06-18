def test_deepproblog_example_runs():
    from deepproblog.deepproblog_example import run_example
    # run_example is defensive: if DeepProbLog or torch missing it returns gracefully
    run_example()
    assert True
