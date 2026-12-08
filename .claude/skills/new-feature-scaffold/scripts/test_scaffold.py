"""Tests for scaffold.py on a minimal project tree.

The generated Dart is checked for compiling and passing its tests by running
the script on a copy of the real project (see SKILL.md); these tests cover
naming, wiring, refusals and the dry run.

Run: python3 -m unittest discover .claude/skills/new-feature-scaffold/scripts
"""
import contextlib
import io
import os
import shutil
import tempfile
import unittest
from unittest import mock

import scaffold

DI_TEXT = """import '../../features/auth/auth_feature.dart';
import '../../features/zoo/zoo_feature.dart';

Future<void> setupDependencies() async {
  registerAuthFeature(sl);
  registerZooFeature(sl);

  sl.registerLazySingleton(() => SessionBloc(sl()));
}
"""

ROUTES_TEXT = """abstract final class AppRoutes {
  static const home = '/inicio';
  static const settings = '/configuracoes';

  /// Reachable without a session.
  static const public = {signIn, signUp};
}
"""

PET_ARGS = ["--feature", "pets", "--entity", "Pet", "--title", "Meus pets",
            "--path", "/inicio/pets", "--field", "name:String", "--field", "species:String"]


class ScaffoldTest(unittest.TestCase):
    def setUp(self):
        self.root = tempfile.mkdtemp()
        for rel, text in {"pubspec.yaml": "name: my_app\n", scaffold.DI: DI_TEXT,
                          scaffold.ROUTES: ROUTES_TEXT}.items():
            path = os.path.join(self.root, rel)
            os.makedirs(os.path.dirname(path), exist_ok=True)
            with open(path, "w", encoding="utf-8") as f:
                f.write(text)
        # No dart in unit tests: formatting is exercised on the real project.
        patcher = mock.patch.object(scaffold.subprocess, "run")
        self.addCleanup(patcher.stop)
        patcher.start()

    def tearDown(self):
        shutil.rmtree(self.root)

    def run_main(self, *argv):
        out, err = io.StringIO(), io.StringIO()
        with contextlib.redirect_stdout(out), contextlib.redirect_stderr(err):
            code = scaffold.main(["--root", self.root, *argv])
        return code, out.getvalue(), err.getvalue()

    def read(self, rel):
        with open(os.path.join(self.root, rel), encoding="utf-8") as f:
            return f.read()

    def exists(self, rel):
        return os.path.exists(os.path.join(self.root, rel))

    def test_dry_run_writes_nothing(self):
        code, out, _ = self.run_main(*PET_ARGS)
        self.assertEqual(code, 0)
        self.assertIn("create lib/features/pets/domain/entities/pet.dart", out)
        self.assertFalse(self.exists("lib/features/pets"))
        self.assertEqual(self.read(scaffold.DI), DI_TEXT)

    def test_apply_creates_every_layer_and_mirrored_tests(self):
        code, _, err = self.run_main(*PET_ARGS, "--apply")
        self.assertEqual(code, 0, err)
        for rel in [
            "lib/features/pets/domain/entities/pet.dart",
            "lib/features/pets/domain/repositories/pet_repository.dart",
            "lib/features/pets/domain/usecases/get_pets.dart",
            "lib/features/pets/data/pet_model.dart",
            "lib/features/pets/data/fake_pet_repository.dart",
            "lib/features/pets/application/pet_list_bloc.dart",
            "lib/features/pets/presentation/pets_strings.dart",
            "lib/features/pets/presentation/pages/pet_list_page.dart",
            "lib/features/pets/pets_feature.dart",
            "test/features/pets/domain/get_pets_test.dart",
            "test/features/pets/data/pet_model_test.dart",
            "test/features/pets/application/pet_list_bloc_test.dart",
            "test/features/pets/presentation/pet_list_page_test.dart",
        ]:
            self.assertTrue(self.exists(rel), rel)
        self.assertIn("package:my_app/features/pets/", self.read("test/features/pets/domain/get_pets_test.dart"))
        self.assertIn("static const title = 'Meus pets';", self.read("lib/features/pets/presentation/pets_strings.dart"))

    def test_wires_di_in_sorted_import_order_after_the_last_feature(self):
        self.run_main(*PET_ARGS, "--apply")
        di = self.read(scaffold.DI)
        self.assertLess(di.index("auth_feature"), di.index("pets_feature"))
        self.assertLess(di.index("pets_feature"), di.index("zoo_feature"))
        self.assertIn("  registerZooFeature(sl);\n  registerPetsFeature(sl);\n", di)

    def test_adds_the_route_path_before_public(self):
        _, out, _ = self.run_main(*PET_ARGS, "--apply")
        routes = self.read(scaffold.ROUTES)
        self.assertLess(routes.index("static const pets = '/inicio/pets';"), routes.index("Reachable"))
        self.assertIn("path: 'pets',", out)  # nested under home: relative segment
        self.assertIn("inside the `routes:` of the home GoRoute", out)

    def test_top_level_path_uses_the_constant(self):
        args = ["--feature", "pet_care", "--entity", "Appointment", "--title", "Consultas",
                "--path", "/consultas", "--field", "title:String", "--apply"]
        _, out, _ = self.run_main(*args)
        self.assertIn("static const petCare = '/consultas';", self.read(scaffold.ROUTES))
        self.assertIn("path: AppRoutes.petCare,", out)
        self.assertIn("top-level", out)
        self.assertTrue(self.exists("lib/features/pet_care/domain/usecases/get_appointments.dart"))

    def test_const_only_when_no_datetime(self):
        self.run_main(*PET_ARGS, "--apply")
        self.assertIn("static const _items", self.read("lib/features/pets/data/fake_pet_repository.dart"))
        shutil.rmtree(os.path.join(self.root, "lib/features/pets"))
        with open(os.path.join(self.root, scaffold.DI), "w", encoding="utf-8") as f:
            f.write(DI_TEXT)
        with open(os.path.join(self.root, scaffold.ROUTES), "w", encoding="utf-8") as f:
            f.write(ROUTES_TEXT)
        self.run_main(*PET_ARGS, "--field", "born:DateTime", "--apply")
        self.assertIn("static final _items", self.read("lib/features/pets/data/fake_pet_repository.dart"))
        model = self.read("lib/features/pets/data/pet_model.dart")
        self.assertIn("DateTime.parse(json['born'] as String)", model)
        self.assertIn("entity.born.toIso8601String()", model)

    def test_refuses_an_existing_feature_and_writes_nothing(self):
        os.makedirs(os.path.join(self.root, "lib/features/pets"))
        code, _, err = self.run_main(*PET_ARGS, "--apply")
        self.assertEqual(code, 1)
        self.assertIn("already exists", err)
        self.assertEqual(self.read(scaffold.DI), DI_TEXT)

    def test_refuses_a_used_path(self):
        args = list(PET_ARGS)
        args[args.index("/inicio/pets")] = "/configuracoes"
        code, _, err = self.run_main(*args, "--apply")
        self.assertEqual(code, 1)
        self.assertIn("already used", err)

    def test_rejects_invalid_input(self):
        code, _, err = self.run_main("--feature", "Pets", "--entity", "pet", "--title", " ",
                                     "--path", "pets", "--field", "id:String", "--field", "age:double")
        self.assertEqual(code, 2)
        for flag in ("--feature", "--entity", "--title", "--path", "reserved", "age:double"):
            self.assertIn(flag, err)

    def test_needs_a_string_field_for_the_title(self):
        code, _, err = self.run_main("--feature", "pets", "--entity", "Pet", "--title", "x",
                                     "--path", "/x", "--field", "age:int")
        self.assertEqual(code, 2)
        self.assertIn("String field", err)


if __name__ == "__main__":
    unittest.main()
