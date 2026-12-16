"""Enum validation at the Evidence to Finding consolidation entry point."""
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

SCRIPT = Path(__file__).resolve().parents[1] / "consolidate_evidence.py"


class ConsolidateEvidenceEnums(unittest.TestCase):
    def setUp(self):
        self.scratch = tempfile.TemporaryDirectory(prefix="reverse-skill-consolidate-")
        self.addCleanup(self.scratch.cleanup)
        self.root = Path(self.scratch.name)
        evidence = self.root / "evidence"
        evidence.mkdir()
        (evidence / "E-001.md").write_text(
            "# E-001\n- severity: info\n- status: observed\n\n---\n\nbody\n",
            encoding="utf-8",
        )

    def run_case(self, extra):
        command = [
            sys.executable, str(SCRIPT),
            "--case-root", str(self.root),
            "--evidence-ids", "E-001",
            "--finding-id", "F-001",
            "--title", "demo",
            "--description", "demo",
        ]
        command.extend(extra)
        return subprocess.run(command, capture_output=True, text=True, encoding="utf-8")

    def assert_rejected(self, flag, value, field):
        result = self.run_case([flag, value])
        self.assertNotEqual(result.returncode, 0, result.stdout)
        self.assertIn("invalid " + field, result.stderr)
        self.assertIn("allowed:", result.stderr)
        report = self.root / "report" / "report.md"
        self.assertFalse(report.exists(), "invalid enum must not write a finding")

    def test_invalid_severity_is_rejected(self):
        self.assert_rejected("--severity", "bogus", "severity")

    def test_invalid_status_is_rejected(self):
        self.assert_rejected("--status", "whatever", "status")

    def test_invalid_confidence_is_rejected(self):
        self.assert_rejected("--confidence", "highish", "confidence")

    def test_valid_enums_are_accepted(self):
        result = self.run_case([
            "--severity", "high", "--status", "validated", "--confidence", "medium",
        ])
        self.assertEqual(result.returncode, 0, result.stderr)
        body = (self.root / "report" / "report.md").read_text(encoding="utf-8-sig")
        self.assertIn("- severity: high", body)
        self.assertIn("- status: validated", body)
        self.assertIn("- confidence: medium", body)


if __name__ == "__main__":
    unittest.main()
