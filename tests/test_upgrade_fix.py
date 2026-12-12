import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from upgrade_fix import (Doctor, build_env_example, ensure_gitignore_text,
                         fix_python_text, fix_requirements_text)


def make_project(tmp_path: Path) -> Path:
    (tmp_path / "app.py").write_text(
        "from datetime import datetime\n"
        "from collections import Mapping, OrderedDict\n"
        "x = datetime.utcnow()  \n", encoding="utf-8")
    (tmp_path / ".env").write_text("API_KEY=super-secret-123\nDB_URL=postgres://x\n", encoding="utf-8")
    (tmp_path / "requirements.txt").write_text("requests>=2\nFlask\nrequests>=2\n", encoding="utf-8")
    return tmp_path


def test_python_deprecated_fix():
    out, n = fix_python_text("from datetime import datetime\nx=datetime.utcnow()\n")
    assert "datetime.now(timezone.utc)" in out and "timezone" in out and n >= 1
    out2, _ = fix_python_text("from collections import Mapping, OrderedDict\n")
    assert "from collections.abc import Mapping" in out2
    assert "from collections import OrderedDict" in out2


def test_requirements_dedup_sort():
    out = fix_requirements_text("requests>=2\nFlask\nrequests>=2\n")
    assert out.count("requests") == 1 and out.index("Flask") < out.index("requests")


def test_env_example_never_leaks_secret():
    out = build_env_example("API_KEY=super-secret-123\n", ["TOKEN_X"])
    assert "super-secret" not in out and "API_KEY=CHANGE_ME" in out and "TOKEN_X=" in out


def test_gitignore_protects_env():
    out = ensure_gitignore_text("node_modules/\n")
    assert ".env" in out.splitlines() and "node_modules/" in out


def test_dry_run_does_not_modify(tmp_path):
    proj = make_project(tmp_path)
    before = (proj / "app.py").read_text(encoding="utf-8")
    Doctor(target=str(proj), dry_run=True, skip_audit=True).run()
    assert (proj / "app.py").read_text(encoding="utf-8") == before
    assert (proj / "FIX_REPORT.md").exists()


def test_apply_fixes_and_redacts(tmp_path):
    proj = make_project(tmp_path)
    Doctor(target=str(proj), dry_run=False, skip_audit=True).run()
    code = (proj / "app.py").read_text(encoding="utf-8")
    assert "datetime.now(timezone.utc)" in code
    assert "from collections.abc import Mapping" in code
    assert ".env" in (proj / ".gitignore").read_text(encoding="utf-8").splitlines()
    assert "super-secret" not in (proj / ".env.example").read_text(encoding="utf-8")
    data = (proj / "fix_report.json").read_text(encoding="utf-8")
    assert '"version": "2.0.0"' in data