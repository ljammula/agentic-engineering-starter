import json
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "scripts"))

import export_hub  # noqa: E402

AGENT = {"name": "claude-code", "version": "2.1.0", "model": "m"}


def run(reward, rework=0, seconds=60, tokens=(1000, 100), error=None):
    return {"reward": reward, "rework": rework, "agent_seconds": seconds, "input_tokens": tokens[0],
            "output_tokens": tokens[1], "cache_tokens": 0, "error": error}


def result_set(tasks, agent=AGENT):
    return {"agent": agent, "tasks": {t: {"summary": {"runs": len(rs), "passed": sum(r["reward"] >= 1 for r in rs),
                                                      "errors": 0}, "runs": rs} for t, rs in tasks.items()}}


class ExportHubTest(unittest.TestCase):
    def setUp(self):
        self.tmp = Path(tempfile.mkdtemp())
        self.results = self.tmp / "results"
        (self.results / "baseline").mkdir(parents=True)
        (self.results / "repo-context").mkdir()

    def write(self, rel, doc):
        (self.results / rel).write_text(json.dumps(doc))

    def test_rounds_and_ranges(self):
        self.write("baseline/l.json", result_set({"a": [run(1), run(0, rework=2)], "b": [run(0), run(0), run(1)]}))
        self.write("repo-context/l.json", result_set({"a": [run(1), run(1)], "b": [run(1), run(0)]}))
        self.assertEqual(export_hub.export(self.tmp / "out", "abc", self.results), 1)
        bundle = json.loads((self.tmp / "out" / "bundle.json").read_text())
        p = bundle["practices"][0]
        self.assertEqual((p["id"], p["label"], p["task_count"]), ("repo-context", "l", 2))
        self.assertEqual(p["without"]["rounds"], 2)  # task a ran twice: round 3 of b is dropped
        self.assertEqual(p["without"]["passed"], [1, 0])
        self.assertEqual(p["without"]["rework"], [0, 2])
        self.assertEqual(p["with"]["passed"], [2, 1])
        self.assertEqual(p["without"]["false_done"], [1, 2])
        # b ran 3 times without and twice with: both arms are counted over their first 2 runs.
        self.assertEqual(p["tasks"]["b"], {"without": 0, "with": 1, "runs": 2})
        manifest = json.loads((self.tmp / "out" / "manifest.json").read_text())
        self.assertEqual((manifest["commit"], manifest["practices"]), ("abc", 1))

    def test_concepts_filter(self):
        (self.results / "before-done").mkdir()
        self.write("baseline/l.json", result_set({"a": [run(0)]}))
        self.write("repo-context/l.json", result_set({"a": [run(1)]}))
        self.write("before-done/l.json", result_set({"a": [run(1)]}))
        self.assertEqual(export_hub.export(self.tmp / "out", "abc", self.results, concepts={"before-done"}), 1)
        bundle = json.loads((self.tmp / "out" / "bundle.json").read_text())
        self.assertEqual([p["id"] for p in bundle["practices"]], ["before-done"])
        self.assertEqual(export_hub.export(self.tmp / "out", "abc", self.results), 2)

    def test_refuses_mismatched_arms(self):
        self.write("baseline/l.json", result_set({"a": [run(1)]}))
        self.write("repo-context/l.json", result_set({"a": [run(1)]}, agent={**AGENT, "model": "other"}))
        with self.assertRaises(SystemExit):
            export_hub.export(self.tmp / "out", "abc", self.results)

    def test_with_arm_needs_baseline(self):
        self.write("repo-context/other.json", result_set({"a": [run(1)]}))
        with self.assertRaises(SystemExit):
            export_hub.export(self.tmp / "out", "abc", self.results)


if __name__ == "__main__":
    unittest.main()
