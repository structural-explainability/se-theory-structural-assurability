"""Run the documented experiment script, which checks its own results."""

import runpy


def test_run_experiment_assertions_pass(capsys) -> None:
    """Every assertion in run_experiment.py holds."""
    runpy.run_module(
        "se_theory_structural_assurability.run_experiment", run_name="__main__"
    )
    assert "ALL ASSERTIONS PASSED" in capsys.readouterr().out
