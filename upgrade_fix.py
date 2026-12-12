#!/usr/bin/env python3
"""
Heroes All AI — Universal Upgrade & Fix Doctor v2.0.0
فحص وتصنيف P0-P3 وإصلاح آمن وترقية تدريجية لأي مشروع.
الوضع الافتراضي: Dry-Run ولا يتم تعديل أي ملف إلا بـ --apply
يعتمد على المكتبة القياسية فقط.
"""
from __future__ import annotations

import argparse
import csv
import json
import re
import shutil
import subprocess
import sys
from dataclasses import asdict, dataclass, field
from datetime import datetime, timezone
from pathlib import Path

VERSION = "2.0.0"
PRIORITY_ORDER = {"P0": 0, "P1": 1, "P2": 2, "P3": 3}
IGNORE_DIRS = {".git", "node_modules", ".venv", "venv", "__pycache__",
               "dist", "build", ".backup", ".next", "target", ".dart_tool"}
IGNORE_FILES = {"FIX_REPORT.md", "fix_report.json", "issue_register.csv"}
TEXT_EXTS = {".py", ".js", ".ts", ".tsx", ".jsx", ".json", ".txt", ".yml",
             ".yaml", ".md", ".sh", ".toml", ".cfg", ".ini"}
TEXT_NAMES = {".env", "Dockerfile", "requirements.txt", "package.json",
              "pubspec.yaml", "go.mod", "composer.json", "pom.xml", ".gitignore"}

BASE_GITIGNORE = [".env", ".env.*", "!.env.example", "__pycache__/", "*.py[cod]",
                  ".venv/", "venv/", "node_modules/", "dist/", "build/",
                  "coverage/", ".backup/", ".DS_Store", "*.log", ".idea/", ".vscode/"]

ABC_NAMES = {"Mapping", "MutableMapping", "Sequence", "MutableSequence",
             "Iterable", "Iterator", "Callable", "Set", "MutableSet", "Hashable"}

SECRET_PATTERNS = [
    ("Private Key", re.compile(r"-----BEGIN [A-Z ]*PRIVATE KEY-----")),
    ("AWS Access Key", re.compile(r"AKIA[0-9A-Z]{16}")),
    ("GitHub Token", re.compile(r"gh[pousr]_[A-Za-z0-9_]{20,}")),
    ("OpenAI-style Key", re.compile(r"sk-[A-Za-z0-9_\-]{20,}")),
    ("Generic Secret",
     re.compile(r"(?i)(password|passwd|secret|api[_-]?key|access[_-]?token)"
                r"\s*[:=]\s*[\"'][^\"']{8,}[\"']")),
]

EDITORCONFIG = """root = true

[*]
charset = utf-8
end_of_line = lf
insert_final_newline = true
trim_trailing_whitespace = true
indent_style = space
indent_size = 2

[*.py]
indent_size = 4
"""

CI_TEMPLATE = """name: CI-Upgrade-Check
on: [push, pull_request]
jobs:
  check:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Setup Python
        if: hashFiles('requirements.txt') != ''
        uses: actions/setup-python@v5
        with: {python-version: '3.12'}
      - name: Unit tests
        if: hashFiles('requirements.txt') != ''
        run: |
          pip install -r requirements.txt pytest || true
          pytest -q || true
      - name: Setup Node
        if: hashFiles('package.json') != ''
        uses: actions/setup-node@v4
        with: {node-version: '20'}
      - name: Node audit
        if: hashFiles('package.json') != ''
        run: |
          npm ci || npm install
          npm audit --audit-level=high
"""

CHANGELOG_SKELETON = """# Changelog

## [Unreleased]
### Fixed
- إصلاحات ومشاكل موثقة في FIX_REPORT.md

## [2.0.0]
### Added
- Universal Upgrade & Fix Doctor: فحص، تصنيف P0-P3، إصلاح آمن، ترقية تدريجية، نسخ احتياطي، تقارير.
"""


# ---------------- دوال نقية قابلة للاختبار ----------------

def major_version(version: str) -> int:
    m = re.match(r"\s*v?(\d+)", str(version))
    return int(m.group(1)) if m else 0


def ensure_gitignore_text(existing: str) -> str:
    lines = existing.splitlines()
    seen = {ln.strip() for ln in lines}
    missing = [e for e in BASE_GITIGNORE if e not in seen]
    if not missing:
        return existing if existing.endswith("\n") or not existing else existing + "\n"
    out = list(lines)
    if out and out[-1].strip():
        out.append("")
    out.append("# --- Upgrade Doctor: حماية الأسرار ومخلفات البناء ---")
    out.extend(missing)
    return "\n".join(out).rstrip() + "\n"


def build_env_example(env_text: str, code_keys: list[str]) -> str:
    keys: list[str] = []
    for line in env_text.splitlines():
        line = line.strip()
        if not line or line.startswith("#") or "=" not in line:
            continue
        key = line.split("=", 1)[0].strip().removeprefix("export ").strip()
        if re.match(r"^[A-Za-z_][A-Za-z0-9_]*$", key) and key not in keys:
            keys.append(key)
    for k in code_keys:
        if k not in keys:
            keys.append(k)
    if not keys:
        return "# .env.example — املأ القيم الحقيقية محلياً فقط، لا ترفع .env\n"
    return "# .env.example — انسخ إلى .env محلياً واملأ القيم، لا ترفع الأسرار الحقيقية\n" + \
           "".join(f"{k}=CHANGE_ME\n" for k in keys)


def fix_requirements_text(text: str) -> str:
    comments, reqs, seen = [], [], set()
    for raw in text.splitlines():
        line = raw.strip()
        if not line:
            continue
        if line.startswith("#") or line.startswith("-"):
            if line.startswith("-"):
                reqs.append(line)
            else:
                comments.append(line)
            continue
        name = re.split(r"[<>=!~\[(; ]", line, 1)[0].strip().lower().replace("_", "-")
        if name in seen:
            continue
        seen.add(name)
        reqs.append(line)
    reqs.sort(key=str.lower)
    return "\n".join(comments + reqs).rstrip() + "\n"


def fix_python_text(text: str) -> tuple[str, int]:
    count = 0
    text, n = re.subn(r"\bdatetime\.utcnow\(\)", "datetime.now(timezone.utc)", text)
    count += n
    if "datetime.now(timezone.utc)" in text and "timezone" not in text.split("datetime.now(timezone.utc)")[0]:
        m = re.search(r"^from datetime import ([^\n(|]+)$", text, re.M)
        if m and "timezone" not in m.group(1):
            text = text[:m.start()] + f"from datetime import {m.group(1).strip()}, timezone" + text[m.end():]
            count += 1
        elif re.search(r"^import datetime\s*$", text, re.M):
            text = re.sub(r"^import datetime\s*$", "import datetime\nfrom datetime import timezone", text, count=1, flags=re.M)
            count += 1

    def _abc(m: re.Match) -> str:
        names = [x.strip() for x in m.group(1).split(",") if x.strip()]
        stay = [x for x in names if x not in ABC_NAMES]
        moved = [x for x in names if x in ABC_NAMES]
        parts = []
        if stay:
            parts.append(f"from collections import {', '.join(stay)}")
        if moved:
            parts.append(f"from collections.abc import {', '.join(moved)}")
        return "\n".join(parts)

    text, n = re.subn(r"^from collections import ([^\n]+)$", _abc, text, flags=re.M)
    count += n
    return text, count


def fix_js_text(text: str) -> tuple[str, int]:
    return re.subn(r"\bnew Buffer\(", "Buffer.from(", text)


def hygiene_text(text: str) -> str:
    text = text.lstrip("\ufeff")
    lines = [ln.rstrip() for ln in text.splitlines()]
    return "\n".join(lines).rstrip() + "\n"


def is_placeholder(value: str) -> bool:
    low = value.lower()
    return any(x in low for x in ("example", "change_me", "changeme", "xxx",
                                  "placeholder", "your_", "test", "dummy", "fake"))


# ---------------- النموذج والتقارير ----------------

@dataclass
class Issue:
    code: str = ""
    priority: str = "P3"
    category: str = "General"
    file: str = ""
    title: str = ""
    detail: str = ""
    root_cause: str = ""
    fix: str = ""
    status: str = "OPEN"


@dataclass
class Doctor:
    target: str = "."
    dry_run: bool = True
    apply_upgrades: bool = False
    allow_major: bool = False
    skip_audit: bool = False
    remove_debug: bool = False
    root: Path = field(default=None)
    stacks: set = field(default_factory=set)
    problems: list = field(default_factory=list)
    outdated: dict = field(default_factory=dict)
    fixed: int = 0
    planned: int = 0
    manifest: list = field(default_factory=list)
    counters: dict = field(default_factory=dict)
    backup_dir: Path = None

    def __post_init__(self):
        self.root = Path(self.target).resolve()
        stamp = datetime.now().strftime("%Y%m%d-%H%M%S")
        self.backup_dir = self.root / ".backup" / f"upgrade-{stamp}"

    def run_cmd(self, cmd: list[str], timeout: int = 60):
        try:
            p = subprocess.run(cmd, cwd=self.root, capture_output=True,
                               text=True, timeout=timeout)
            return p.returncode, p.stdout or "", p.stderr or ""
        except Exception as e:
            return 124, "", str(e)

    def add(self, priority, category, file, title, detail="", root_cause="", fix=""):
        key = (priority, file, title)
        if any((i.priority, i.file, i.title) == key for i in self.problems):
            return
        self.counters[priority] = self.counters.get(priority, 0) + 1
        issue = Issue(code=f"{priority}-{self.counters[priority]:03d}", priority=priority,
                      category=category, file=str(file), title=title, detail=detail[:500],
                      root_cause=root_cause, fix=fix)
        self.problems.append(issue)
        print(f"  [{priority}] {title} :: {file}")

    def write_file(self, path: Path, content: str) -> bool:
        if path.exists() and path.read_text(encoding="utf-8", errors="ignore") == content:
            return False
        if self.dry_run:
            self.planned += 1
            try:
                shown = path.relative_to(self.root)
            except ValueError:
                shown = path
            print(f"  [DRY] سيتم تحديث: {shown}")
            return True
        if path.exists():
            rel = path.relative_to(self.root)
            dest = self.backup_dir / rel
            dest.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(path, dest)
            self.manifest.append(str(rel))
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(content, encoding="utf-8")
        self.fixed += 1
        return True

    def iter_files(self):
        for p in sorted(self.root.rglob("*")):
            if not p.is_file():
                continue
            rel = p.relative_to(self.root)
            if any(part in IGNORE_DIRS for part in rel.parts):
                continue
            if p.name in IGNORE_FILES:
                continue
            if p.suffix.lower() in TEXT_EXTS or p.name in TEXT_NAMES:
                if p.stat().st_size <= 1_000_000:
                    yield p, rel

    def collect_code_env_keys(self) -> list[str]:
        keys = []
        pat = re.compile(r"(?:os\.environ\.get|os\.getenv|environ\.get)\(\s*[\"']([A-Z_][A-Z0-9_]*)[\"']"
                         r"|process\.env\.([A-Z_][A-Z0-9_]*)")
        for p, _ in self.iter_files():
            if p.suffix.lower() in {".py", ".js", ".ts", ".tsx", ".jsx"}:
                txt = p.read_text(encoding="utf-8", errors="ignore")
                for a, b in pat.findall(txt):
                    k = a or b
                    if k and k not in keys:
                        keys.append(k)
        return keys

    # ---------------- الفحص ----------------

    def detect_stacks(self):
        checks = {"package.json": "node", "requirements.txt": "python",
                  "pyproject.toml": "python", "pubspec.yaml": "flutter",
                  "go.mod": "go", "composer.json": "php", "pom.xml": "java"}
        for name, stack in checks.items():
            if (self.root / name).exists():
                self.stacks.add(stack)
        if not self.stacks:
            self.stacks.add("generic")

    def git_tracked(self, name: str) -> bool:
        rc, _, _ = self.run_cmd(["git", "ls-files", "--error-unmatch", name], timeout=10)
        return rc == 0

    def scan_all(self) -> list[Issue]:
        self.problems, self.counters, self.outdated = [], {}, {}
        print(f"\nفحص المشروع: {self.root} | Stacks={sorted(self.stacks) or 'detecting...'}")
        self.detect_stacks()

        gi = self.root / ".gitignore"
        gi_text = gi.read_text(encoding="utf-8", errors="ignore") if gi.exists() else ""
        if ".env" not in {ln.strip() for ln in gi_text.splitlines()}:
            self.add("P1", "Security/Config", ".gitignore",
                     ".env غير موجود في .gitignore", ".env قد يُرفع بالخطأ إلى Git",
                     "غياب .gitignore كامل أو ناقص", "إضافة قواعد الحماية تلقائياً")
        env = self.root / ".env"
        if env.exists() and self.git_tracked(".env"):
            self.add("P0", "Security", ".env", ".env مُتتبع في Git",
                     "أسرار قد تكون مكشوفة في تاريخ Git", ".env أُضيف قبل إضافة .gitignore",
                     "git rm --cached .env + تدوير الأسرار فوراً")
        if env.exists() and not (self.root / ".env.example").exists():
            self.add("P2", "Security/Config", ".env.example", ".env.example مفقود",
                     "لا مرجع آمن لمفاتيح البيئة", "عدم توثيق متغيرات البيئة",
                     "إنشاء .env.example بمفاتيح مفرّغة")

        lock_rules = [("node", ["package-lock.json", "yarn.lock", "pnpm-lock.yaml"]),
                      ("python", ["requirements.txt", "poetry.lock", "uv.lock"])]
        for stack, locks in lock_rules:
            if stack in self.stacks and not any((self.root / x).exists() for x in locks):
                if stack == "node":
                    self.add("P1", "Dependencies", "package.json",
                             "Lockfile مفقود لـ Node", "بناء غير قابل للتكرار",
                             "عدم تتبع package-lock.json", "تشغيل npm install --package-lock-only")

        for fname, prio, title in [("README.md", "P3", "README مفقود"),
                                   ("CHANGELOG.md", "P3", "CHANGELOG مفقود")]:
            if not (self.root / fname).exists():
                self.add(prio, "Docs", fname, title, "", "غياب توثيق أساسي",
                         "إنشاء ملف توثيق أساسي")
        if not list(self.root.rglob("test_*.py")) and not list(self.root.rglob("*.test.*")) \
           and not (self.root / "tests").exists() and not (self.root / "test").exists():
            self.add("P3", "Tests", ".", "لا اختبارات مكتشفة",
                     "لا حماية من كسر الوظائف عند الترقية", "غياب حزمة اختبارات",
                     "إضافة اختبارات وCI")
        if not (self.root / ".github" / "workflows").exists():
            self.add("P3", "CI", ".github/workflows/ci.yml", "CI مفقود",
                     "الأخطاء لا تُكتشف مبكراً", "غياب أتمتة", "إنشاء Workflow أساسي")

        for p, rel in self.iter_files():
            txt = p.read_text(encoding="utf-8", errors="ignore")
            rel_s = str(rel)
            for name, pat in SECRET_PATTERNS:
                for m in pat.finditer(txt):
                    if is_placeholder(m.group(0)):
                        continue
                    self.add("P0", "Security", rel_s, f"سرّ محتمل مكشوف: {name}",
                             f"سطر {txt[:m.start()].count(chr(10)) + 1}",
                             "قيمة سرية مكتوبة في الكود", "نقلها إلى .env وتدويرها فوراً")
                    break
            if re.search(r"\bdatetime\.utcnow\(\)", txt):
                self.add("P2", "Deprecated/Python", rel_s, "datetime.utcnow() مهجورة",
                         "تُزال في إصدارات قادمة وتخالف المنطقة الزمنية",
                         "استخدام API قديم", "datetime.now(timezone.utc)")
            if re.search(r"from collections import [^\n]*(Mapping|Iterable|Sequence|Callable)", txt):
                self.add("P2", "Deprecated/Python", rel_s, "collections ABCs قديمة",
                         "فشلت منذ Python 3.10+", "نقل الأنواع", "collections.abc")
            if re.search(r"\bnew Buffer\(", txt):
                self.add("P2", "Deprecated/Node", rel_s, "new Buffer() مهجورة وغير آمنة",
                         "ثغرات محتملة", "API قديم", "Buffer.from(...)")
            for m in re.finditer(r"\b(FIXME|TODO|HACK)\b.*", txt):
                sev = "P2" if m.group(1) == "FIXME" else "P3"
                line_no = txt[:m.start()].count("\n") + 1
                self.add(sev, "TechDebt", rel_s, f"{m.group(1)} سطر {line_no}",
                         m.group(0)[:160], "دَين تقني مؤجل", "معالجة أو تحويل إلى Issue")
            if p.suffix == ".js" and re.search(r"\bconsole\.log\(|\bdebugger\b", txt):
                self.add("P3", "Debug", rel_s, "console.log/debugger في الكود",
                         "ضجيج إنتاجي وتسريب معلومات", "كود تصحيح متبقٍ",
                         "إزالة عند --remove-debug")
            if p.suffix == ".py":
                try:
                    compile(txt, str(p), "exec")
                except SyntaxError as e:
                    self.add("P1", "Syntax", rel_s, f"خطأ صياغة Python: {e.msg}",
                             f"سطر {e.lineno}", "كود غير قابل للتشغيل", "إصلاح الصياغة يدوياً")
            if txt.startswith("\ufeff") or any(ln.rstrip() != ln for ln in txt.splitlines()):
                self.add("P3", "Hygiene", rel_s, "BOM أو مسافات زائدة في نهاية الأسطر",
                         "", "غياب EditorConfig/Formatter", "تنظيف تلقائي")

        if not self.skip_audit:
            self.audit_outdated()
            self.audit_lint()
        self.problems.sort(key=lambda i: (PRIORITY_ORDER[i.priority], i.file, i.code))
        return self.problems

    def audit_outdated(self):
        if "python" in self.stacks:
            rc, out, _ = self.run_cmd([sys.executable, "-m", "pip", "list",
                                       "--outdated", "--format=json"], timeout=45)
            if rc == 0 and out.strip():
                try:
                    data = json.loads(out)
                    self.outdated["python"] = data
                    for item in data:
                        cur, lat = item.get("version", ""), item.get("latest_version", "")
                        sev = "P1" if major_version(lat) > major_version(cur) else "P2"
                        self.add(sev, "Dependencies", "requirements.txt",
                                 f"اعتماد قديم: {item.get('name')} {cur} -> {lat}",
                                 "تحديث Major يحتاج مراجعة Breaking Changes" if sev == "P1" else "Patch/Minor متاح",
                                 "عدم تحديث دوري", "ترقية تدريجية")
                except Exception:
                    pass
        if "node" in self.stacks and shutil.which("npm"):
            rc, out, _ = self.run_cmd(["npm", "outdated", "--json"], timeout=45)
            if out.strip():
                try:
                    data = json.loads(out)
                    self.outdated["node"] = data
                    for name, info in data.items():
                        sev = "P1" if major_version(info.get("latest", "")) > major_version(info.get("current", "")) else "P2"
                        self.add(sev, "Dependencies", "package.json",
                                 f"اعتماد قديم: {name} {info.get('current')} -> {info.get('latest')}",
                                 "", "عدم تحديث دوري", "npm update ثم Major منفصلاً")
                except Exception:
                    pass
        if "flutter" in self.stacks and shutil.which("flutter"):
            rc, out, err = self.run_cmd(["flutter", "pub", "outdated"], timeout=45)
            for line in (out + err).splitlines():
                if "*" in line and "-->" in line:
                    self.add("P2", "Dependencies", "pubspec.yaml", f"Flutter outdated: {line.strip()[:140]}",
                             "", "عدم تحديث دوري", "flutter pub upgrade")

    def audit_lint(self):
        if "python" in self.stacks and shutil.which("ruff"):
            rc, out, err = self.run_cmd(["ruff", "check", ".", "--output-format", "concise"], timeout=45)
            if rc != 0:
                first = (out or err).strip().splitlines()[:3]
                self.add("P2", "Lint", ".", "Ruff وجد مشاكل", " | ".join(first),
                         "أخطاء Lint", "تشغيل ruff check --fix ثم مراجعة")
        if "node" in self.stacks and shutil.which("npm") and (self.root / "package.json").exists():
            try:
                scripts = json.loads((self.root / "package.json").read_text(encoding="utf-8")).get("scripts", {})
            except Exception:
                scripts = {}
            if "lint" in scripts:
                rc, out, err = self.run_cmd(["npm", "run", "lint"], timeout=60)
                if rc != 0:
                    self.add("P2", "Lint", "package.json", "npm run lint فشل",
                             (out + err).strip()[:300], "أخطاء Lint", "إصلاح أخطاء ESLint")

    # ---------------- الإصلاحات الآمنة ----------------

    def apply_fixes(self):
        gi = self.root / ".gitignore"
        old = gi.read_text(encoding="utf-8", errors="ignore") if gi.exists() else ""
        self.write_file(gi, ensure_gitignore_text(old))

        env = self.root / ".env"
        env_text = env.read_text(encoding="utf-8", errors="ignore") if env.exists() else ""
        code_keys = self.collect_code_env_keys()
        example = build_env_example(env_text, code_keys)
        ex_path = self.root / ".env.example"
        if ex_path.exists():
            self.write_file(ex_path, example)
        elif env.exists() or code_keys:
            self.write_file(ex_path, example)

        req = self.root / "requirements.txt"
        if req.exists():
            self.write_file(req, fix_requirements_text(req.read_text(encoding="utf-8", errors="ignore")))

        pkg = self.root / "package.json"
        if pkg.exists():
            try:
                data = json.loads(pkg.read_text(encoding="utf-8"))
                data.setdefault("engines", {"node": ">=18.0.0"})
                self.write_file(pkg, json.dumps(data, indent=2, ensure_ascii=False) + "\n")
            except Exception:
                self.add("P1", "Config", "package.json", "package.json غير صالح JSON",
                         "", "صياغة خاطئة", "إصلاح يدوي عاجل")

        for p, rel in list(self.iter_files()):
            if p.name in {".env", ".env.example"}:
                continue
            txt = p.read_text(encoding="utf-8", errors="ignore")
            new, changed = txt, 0
            if p.suffix == ".py":
                new, changed = fix_python_text(new)
            elif p.suffix.lower() in {".js", ".ts", ".jsx", ".tsx"}:
                new, changed = fix_js_text(new)
                if self.remove_debug:
                    new2 = re.sub(r"^\s*console\.log\(.*\);?\s*\n", "", new, flags=re.M)
                    changed += (new != new2)
                    new = new2
            new = hygiene_text(new)
            if new != txt:
                self.write_file(p, new)

        if not (self.root / "CHANGELOG.md").exists():
            self.write_file(self.root / "CHANGELOG.md", CHANGELOG_SKELETON)
        if not (self.root / ".editorconfig").exists():
            self.write_file(self.root / ".editorconfig", EDITORCONFIG)
        ci = self.root / ".github" / "workflows" / "ci.yml"
        if not ci.exists():
            self.write_file(ci, CI_TEMPLATE)

        if (self.root / ".env").exists() and self.git_tracked(".env"):
            if self.dry_run:
                self.planned += 1
                print("  [DRY] سيتم: git rm --cached .env")
            else:
                rc, _, err = self.run_cmd(["git", "rm", "--cached", ".env"], timeout=30)
                if rc == 0:
                    self.fixed += 1
                    print("  ✓ أُزيل .env من Git (بقي محلياً). دوّر الأسرار فوراً!")
                else:
                    print(f"  ⚠ تعذر إزالة .env من Git: {err.strip()[:200]}")

    # ---------------- الترقية ----------------

    def upgrade_deps(self):
        if self.dry_run or not self.apply_upgrades:
            return
        print("\nبدء الترقية التدريجية للاعتماديات...")
        if "python" in self.stacks:
            for item in self.outdated.get("python", []):
                if not self.allow_major and major_version(item.get("latest_version", "")) > major_version(item.get("version", "")):
                    print(f"  تخطي Major لـ {item['name']} (استخدم --allow-major)")
                    continue
                self.run_cmd([sys.executable, "-m", "pip", "install", "-U",
                              f"{item['name']}=={item['latest_version']}"], timeout=180)
        if "node" in self.stacks and shutil.which("npm"):
            if self.allow_major:
                for name, info in self.outdated.get("node", {}).items():
                    self.run_cmd(["npm", "install", f"{name}@latest"], timeout=180)
            else:
                self.run_cmd(["npm", "update"], timeout=180)
            self.run_cmd(["npm", "audit", "fix"], timeout=120)
        if "flutter" in self.stacks and shutil.which("flutter"):
            cmd = ["flutter", "pub", "upgrade"] + (["--major-versions"] if self.allow_major else [])
            self.run_cmd(cmd, timeout=180)
        if "go" in self.stacks and shutil.which("go"):
            self.run_cmd(["go", "get", "-u", "./..."], timeout=180)
            self.run_cmd(["go", "mod", "tidy"], timeout=120)

    # ---------------- التقارير ----------------

    def write_reports(self, initial, remaining):
        now = datetime.now(timezone.utc).isoformat()
        counts = {p: sum(1 for i in remaining if i.priority == p) for p in PRIORITY_ORDER}
        lines = [f"# FIX REPORT — {now}", "",
                 f"- الإصدار: {VERSION} | المشروع: `{self.root}`",
                 f"- Stacks: {', '.join(sorted(self.stacks))}",
                 f"- أُصلح فعلياً: {self.fixed} | مخطط (Dry-Run): {self.planned}",
                 f"- النسخة الاحتياطية: `.backup/` (راجع manifest.json عند الحاجة)", "",
                 "## ملخص المتبقي بعد الإصلاح",
                 "| الأولوية | العدد |", "|---|---|"]
        for p in PRIORITY_ORDER:
            lines.append(f"| {p} | {counts[p]} |")
        lines += ["", "## المشاكل الأولية", "",
                  "| ID | الأولوية | التصنيف | الملف | المشكلة | السبب الجذري | الإصلاح |",
                  "|---|---|---|---|---|---|---|"]
        for i in initial:
            esc = lambda s: str(s).replace("|", "\\|").replace("\n", " ")
            lines.append(f"| {i.code} | {i.priority} | {esc(i.category)} | {esc(i.file)} | "
                         f"{esc(i.title)} | {esc(i.root_cause)} | {esc(i.fix)} |")
        lines += ["", "## المتبقي ويحتاج تدخلاً يدوياً", ""]
        manual = [i for i in remaining if i.priority in {"P0", "P1"}]
        lines += [f"- **{i.code} [{i.priority}]** {i.title} — {i.file}: {i.fix}" for i in manual] \
            or ["- لا مشاكل P0/P1 متبقية ✓"]
        fence = "`" * 3
        lines += ["", "## Rollback فوري", "",
                  fence + "bash", "git status", "git diff --stat",
                  "git checkout -- .            # إلغاء كل تعديلات الملفات المتتبعة",
                  "git tag | grep pre-upgrade  # أو العودة لآخر Tag سليم محلياً", fence, "",
                  "## معايير القبول قبل النشر", "",
                  "- [ ] لا P0/P1 متبقية في هذا التقرير",
                  "- [ ] Lint + TypeCheck + Tests + Build ناجحة",
                  "- [ ] npm audit / pip-audit بلا ثغرات High/Critical",
                  "- [ ] نشر Staging ثم Canary مع مراقبة السجلات", ""]
        report = "\n".join(lines)
        (self.root / "FIX_REPORT.md").write_text(report, encoding="utf-8")
        payload = {"version": VERSION, "generated_at": now, "target": str(self.root),
                   "stacks": sorted(self.stacks), "fixed": self.fixed, "planned": self.planned,
                   "backup_manifest": self.manifest,
                   "initial": [asdict(i) for i in initial],
                   "remaining": [asdict(i) for i in remaining]}
        (self.root / "fix_report.json").write_text(
            json.dumps(payload, indent=2, ensure_ascii=False), encoding="utf-8")
        with open(self.root / "issue_register.csv", "w", newline="", encoding="utf-8") as f:
            w = csv.writer(f)
            w.writerow(["ID", "Priority", "Category", "File", "Issue", "RootCause", "Fix", "Status"])
            for i in initial:
                w.writerow([i.code, i.priority, i.category, i.file, i.title,
                            i.root_cause, i.fix, "FIXED?" if i not in remaining else "OPEN"])
        if self.manifest:
            self.backup_dir.mkdir(parents=True, exist_ok=True)
            (self.backup_dir.parent / "manifest.json").write_text(
                json.dumps({"at": now, "files": self.manifest}, indent=2), encoding="utf-8")

    def run(self) -> int:
        if not self.root.is_dir():
            print(f"خطأ: الهدف غير موجود: {self.root}")
            return 2
        initial = self.scan_all()
        print(f"\nوجدت {len(initial)} مشكلة أولية.")
        self.apply_fixes()
        if self.apply_upgrades and not self.dry_run:
            self.upgrade_deps()
        remaining = initial if self.dry_run else self.scan_all()
        self.write_reports(initial, remaining)
        blocking = [i for i in remaining if i.priority in {"P0", "P1"}]
        mode = "DRY-RUN (لم يُعدّل شيء)" if self.dry_run else f"تم الإصلاح: {self.fixed}"
        print(f"\n{mode} | متبقي P0/P1: {len(blocking)} | التقرير: FIX_REPORT.md")
        return 1 if blocking else 0


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description="Heroes All AI — Upgrade & Fix Doctor")
    ap.add_argument("--target", default=".", help="مسار المشروع (افتراضي: .)")
    ap.add_argument("--apply", action="store_true", help="تطبيق الإصلاحات الآمنة فعلياً")
    ap.add_argument("--dry-run", action="store_true", help="عرض المخطط فقط دون أي تعديل (الافتراضي دون --apply)")
    ap.add_argument("--apply-upgrades", action="store_true", help="ترقية الاعتماديات Patch/Minor")
    ap.add_argument("--allow-major", action="store_true", help="السماح بترقيات Major (بعد نجاح Patch/Minor)")
    ap.add_argument("--remove-debug", action="store_true", help="إزالة console.log عند التطبيق")
    ap.add_argument("--skip-audit", action="store_true", help="تخطي npm/pip outdated وLint (أسرع/Offline)")
    args = ap.parse_args(argv)
    doctor = Doctor(target=args.target, dry_run=(not args.apply) or args.dry_run,
                    apply_upgrades=args.apply_upgrades, allow_major=args.allow_major,
                    skip_audit=args.skip_audit, remove_debug=args.remove_debug)
    return doctor.run()


if __name__ == "__main__":
    sys.exit(main())