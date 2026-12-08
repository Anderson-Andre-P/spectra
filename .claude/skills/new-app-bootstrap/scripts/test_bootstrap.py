"""Tests for bootstrap.py on a minimal template tree.

Run: python3 -m unittest discover .claude/skills/new-app-bootstrap/scripts
"""
import contextlib
import io
import json
import os
import shutil
import subprocess
import tempfile
import unittest

import bootstrap

TEMPLATE = {
    ".claude/skill-config/new-app-bootstrap.json": json.dumps({
        "template": {
            "package": "flutter_app_template",
            "appId": "com.example.app_template",
            "displayName": "App Template",
            "developmentTeam": "TEAM123",
            "remote": "owner/flutter_app_template",
        },
        "examplesPaths": ["lib/features/examples"],
    }),
    "pubspec.yaml": "name: flutter_app_template\ndev_dependencies:\n  flutter_launcher_icons: ^0.14.4\n",
    "android/app/build.gradle.kts": (
        'namespace = "com.example.app_template"\n'
        'applicationId = "com.example.app_template"\n'
        'signingConfig = signingConfigs.getByName("debug")\n'
    ),
    "android/app/src/main/AndroidManifest.xml": '<application android:label="App Template">\n',
    "android/app/src/main/kotlin/com/example/app_template/MainActivity.kt": (
        "package com.example.app_template\n\nclass MainActivity : FlutterActivity()\n"
    ),
    "ios/Runner.xcodeproj/project.pbxproj": (
        "DEVELOPMENT_TEAM = TEAM123;\n"
        "PRODUCT_BUNDLE_IDENTIFIER = com.example.app_template;\n"
        "PRODUCT_BUNDLE_IDENTIFIER = com.example.app_template.RunnerTests;\n"
    ),
    "ios/Runner/Info.plist": (
        "<key>CFBundleDisplayName</key>\n\t<string>App Template</string>\n"
        "<key>CFBundleName</key>\n\t<string>flutter_app_template</string>\n"
    ),
    "lib/app/app.dart": "class App {\n  static const title = 'App Template';\n}\n",
    "lib/features/examples/x.dart": "// demo\n",
    "test/app_test.dart": (
        "import 'package:flutter_app_template/app/app.dart';\n"
        "final m = (appName: 'App Template', packageName: 'com.example.app_template');\n"
    ),
}


class BootstrapTest(unittest.TestCase):
    def setUp(self):
        self.root = tempfile.mkdtemp()
        for rel, text in TEMPLATE.items():
            path = os.path.join(self.root, rel)
            os.makedirs(os.path.dirname(path), exist_ok=True)
            with open(path, "w", encoding="utf-8") as f:
                f.write(text)

    def tearDown(self):
        shutil.rmtree(self.root)

    def run_main(self, *argv):
        out, err = io.StringIO(), io.StringIO()
        with contextlib.redirect_stdout(out), contextlib.redirect_stderr(err):
            code = bootstrap.main(["--root", self.root, *argv])
        return code, out.getvalue(), err.getvalue()

    def read(self, rel):
        with open(os.path.join(self.root, rel), encoding="utf-8") as f:
            return f.read()

    def rename(self, *extra):
        return self.run_main("rename", "--name", "Agenda Pet", "--app-id", "com.acme.agendapet", *extra)

    def test_dry_run_writes_nothing(self):
        code, out, _ = self.rename()
        self.assertEqual(code, 0)
        self.assertIn("Nothing written", out)
        self.assertIn("name: flutter_app_template", self.read("pubspec.yaml"))

    def test_apply_renames_every_identifier(self):
        code, _, err = self.rename("--apply")
        self.assertEqual(code, 0, err)
        self.assertIn("name: agenda_pet", self.read("pubspec.yaml"))
        self.assertEqual(self.read("android/app/build.gradle.kts").count("com.acme.agendapet"), 2)
        self.assertIn('android:label="Agenda Pet"', self.read("android/app/src/main/AndroidManifest.xml"))
        kt = "android/app/src/main/kotlin/com/acme/agendapet/MainActivity.kt"
        self.assertTrue(self.read(kt).startswith("package com.acme.agendapet\n"))
        self.assertFalse(os.path.exists(os.path.join(self.root, "android/app/src/main/kotlin/com/example")))
        pbx = self.read("ios/Runner.xcodeproj/project.pbxproj")
        self.assertIn("= com.acme.agendapet;", pbx)
        self.assertIn("= com.acme.agendapet.RunnerTests;", pbx)
        plist = self.read("ios/Runner/Info.plist")
        self.assertIn("<string>Agenda Pet</string>", plist)
        self.assertIn("<string>agenda_pet</string>", plist)
        self.assertIn("title = 'Agenda Pet'", self.read("lib/app/app.dart"))
        test = self.read("test/app_test.dart")
        self.assertIn("package:agenda_pet/app/app.dart", test)
        self.assertIn("appName: 'Agenda Pet'", test)
        self.assertIn("packageName: 'com.acme.agendapet'", test)

    def test_check_passes_after_rename(self):
        self.assertEqual(self.run_main("check")[0], 1)
        self.rename("--apply")
        code, out, _ = self.run_main("check")
        self.assertEqual(code, 0, out)
        self.assertIn("DEVELOPMENT_TEAM", out)
        self.assertIn("debug key", out)
        self.assertIn("launcher icon", out)
        self.assertIn("lib/features/examples still present", out)

    def test_second_rename_reports_and_writes_nothing(self):
        self.rename("--apply")
        before = self.read("pubspec.yaml")
        code, _, err = self.rename("--apply")
        self.assertEqual(code, 1)
        self.assertIn("already renamed", err)
        self.assertEqual(before, self.read("pubspec.yaml"))

    def set_origin(self, url):
        subprocess.run(["git", "init", "-q"], cwd=self.root, check=True)
        subprocess.run(["git", "remote", "add", "origin", url], cwd=self.root, check=True)

    def test_refuses_to_rename_the_template_repository(self):
        self.set_origin("https://github.com/owner/flutter_app_template.git")
        code, _, err = self.rename("--apply")
        self.assertEqual(code, 3)
        self.assertIn("template's own repository", err)
        self.assertIn("name: flutter_app_template", self.read("pubspec.yaml"))
        self.assertEqual(self.rename()[0], 0)  # dry run still allowed
        code, out, _ = self.run_main("check")
        self.assertEqual(code, 1)
        self.assertIn("BLOCKER", out)

    def test_new_repository_with_similar_name_is_not_the_template(self):
        self.set_origin("git@github.com:owner/flutter_app_template_fork.git")
        code, _, err = self.rename("--apply")
        self.assertEqual(code, 0, err)

    def test_rejects_invalid_input(self):
        code, _, err = self.run_main("rename", "--name", "It's", "--app-id", "com.my-co.app", "--apply")
        self.assertEqual(code, 2)
        self.assertIn("--app-id", err)
        self.assertIn("--name", err)

    def test_explicit_package_and_short_bundle_name(self):
        self.run_main("rename", "--name", "X", "--app-id", "com.acme.x",
                      "--package", "a_very_long_package_name", "--apply")
        self.assertIn("<string>a_very_long_pac</string>", self.read("ios/Runner/Info.plist"))


if __name__ == "__main__":
    unittest.main()
