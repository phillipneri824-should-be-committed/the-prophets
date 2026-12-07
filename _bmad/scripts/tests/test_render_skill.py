from pathlib import Path
import sys
import unittest


SCRIPTS_DIR = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(SCRIPTS_DIR))

from render_skill import RenderError, _resolve_short_config


class ResolveShortConfigTests(unittest.TestCase):
    def setUp(self) -> None:
        self.project_root = Path("C:/project")

    def test_accepts_matching_resolved_values(self) -> None:
        config = {
            "modules": {
                "bmm": {
                    "implementation_artifacts": (
                        "{project-root}/_bmad-output/implementation-artifacts"
                    )
                },
                "gds": {
                    "implementation_artifacts": (
                        "{project-root}/_bmad-output/implementation-artifacts"
                    )
                },
            }
        }

        path, value = _resolve_short_config(
            config, "implementation_artifacts", self.project_root
        )

        self.assertEqual(path, "modules.bmm.implementation_artifacts")
        self.assertEqual(
            value,
            (
                f"{self.project_root}/"
                "_bmad-output/implementation-artifacts"
            ),
        )

    def test_rejects_conflicting_resolved_values(self) -> None:
        config = {
            "modules": {
                "bmm": {"implementation_artifacts": "{project-root}/one"},
                "gds": {"implementation_artifacts": "{project-root}/two"},
            }
        }

        with self.assertRaisesRegex(
            RenderError, r"ambiguous config value `implementation_artifacts`"
        ):
            _resolve_short_config(
                config, "implementation_artifacts", self.project_root
            )


if __name__ == "__main__":
    unittest.main()
