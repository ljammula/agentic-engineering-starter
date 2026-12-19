import json
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "scripts"))
import diff_size  # noqa: E402

PATCH = """diff --git a/api/x.go b/api/x.go
--- a/api/x.go
+++ b/api/x.go
@@ -1,2 +1,2 @@
 same
-old
+new
diff --git a/api/x_test.go b/api/x_test.go
new file mode 100644
--- /dev/null
+++ b/api/x_test.go
@@ -0,0 +1,2 @@
+a
+++counter
"""


class DiffSizeTest(unittest.TestCase):
    def test_counts_hunk_lines_not_headers(self):
        self.assertEqual(diff_size.patch_size(PATCH), {"files": 2, "lines": 4, "test_lines": 2})

    def test_run_without_patch_is_not_scored_as_empty(self):
        with tempfile.TemporaryDirectory() as tmp:
            trial = Path(tmp) / "t__1"
            trial.mkdir()
            (trial / "result.json").write_text(json.dumps({"task_name": "t"}), encoding="utf-8")
            with self.assertRaises(SystemExit):
                diff_size.arm([tmp])


if __name__ == "__main__":
    unittest.main()
