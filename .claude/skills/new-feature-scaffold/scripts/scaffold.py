#!/usr/bin/env python3
"""Generate a feature-first Clean Architecture list feature and wire it in.

Usage (from the project root):
  python3 scaffold.py --feature pets --entity Pet --title "Meus pets" \
      --path /inicio/pets --field name:String --field species:String [--apply]

Without --apply it only prints what it would create and change. With
--apply it writes the files, registers the feature in DI, adds the path to
AppRoutes, runs `dart format` on what it wrote and prints the GoRoute to add.
Field types: String, int, bool, DateTime (an `id: String` is always added).
Standard library only; it never runs git or flutter.
"""
import argparse
import os
import re
import subprocess
import sys

SNAKE_RE = re.compile(r"^[a-z][a-z0-9]*(_[a-z0-9]+)*$")
PASCAL_RE = re.compile(r"^[A-Z][A-Za-z0-9]*$")
FIELD_RE = re.compile(r"^([a-z][A-Za-z0-9]*):(String|int|bool|DateTime)$")
PATH_RE = re.compile(r"^(/[a-z0-9]+(-[a-z0-9]+)*)+$")
RESERVED = {"id", "props", "hashCode", "runtimeType", "stringify", "copyWith"}

DI = "lib/core/di/injection_container.dart"
ROUTES = "lib/app/navigation/app_routes.dart"
ROUTES_ANCHOR = "  /// Reachable without a session."


def snake(pascal):
    return re.sub(r"(?<!^)(?=[A-Z])", "_", pascal).lower()


def pascal(snake_name):
    return "".join(p.capitalize() for p in snake_name.split("_"))


def camel(snake_name):
    p = pascal(snake_name)
    return p[0].lower() + p[1:]


def read(root, rel):
    with open(os.path.join(root, rel), encoding="utf-8") as f:
        return f.read()


def package_name(root):
    m = re.search(r"^name:\s*(\S+)", read(root, "pubspec.yaml"), re.M)
    if not m:
        sys.exit("pubspec.yaml: name not found")
    return m.group(1)


class Spec:
    def __init__(self, a, pkg):
        self.pkg = pkg
        self.f = a.feature  # pets
        self.F = pascal(a.feature)  # Pets
        self.fc = camel(a.feature)  # pets (route constant)
        self.E = a.entity  # Pet
        self.e = snake(a.entity)  # pet
        self.P = a.plural or f"{a.entity}s"  # Pets
        self.p = snake(self.P)  # pets
        self.title = a.title
        self.path = a.path
        self.fields = [tuple(FIELD_RE.match(x).groups()) for x in a.field]
        strings = [n for n, t in self.fields if t == "String"]
        self.title_field = strings[0]
        self.subtitle_field = strings[1] if len(strings) > 1 else None
        self.const = all(t != "DateTime" for _, t in self.fields)
        self.k = "const " if self.const else ""

    def sample_value(self, name, typ, i):
        return {
            "String": f"'{name[0].upper()}{name[1:]} {i}'",
            "int": str(i),
            "bool": "true" if i % 2 else "false",
            "DateTime": f"DateTime(2026, 1, {i})",
        }[typ]

    def json_value(self, name, typ, i):
        if typ == "DateTime":
            return f"'2026-01-{i:02d}T00:00:00.000'"
        return self.sample_value(name, typ, i)

    def sample(self, i, prefix=True):
        args = "".join(f"{n}: {self.sample_value(n, t, i)}, " for n, t in self.fields)
        return f"{self.k if prefix else ''}{self.E}(id: '{i}', {args})"


def sub(text, s):
    for key, val in (("__pkg__", s.pkg), ("__feature__", s.f), ("__Feature__", s.F),
                     ("__Entity__", s.E), ("__entity__", s.e), ("__Plural__", s.P),
                     ("__plural__", s.p), ("__k__", s.k), ("__titleField__", s.title_field)):
        text = text.replace(key, val)
    return text


# ---------------------------------------------------------------- templates

def t_entity(s):
    ctor = "".join(f"    required this.{n},\n" for n, _ in s.fields)
    fields = "".join(f"  final {t} {n};\n" for n, t in s.fields)
    props = ", ".join(["id"] + [n for n, _ in s.fields])
    return sub(f"""import 'package:equatable/equatable.dart';

/// One __entity__ of the __feature__ feature.
final class __Entity__ extends Equatable {{
  const __Entity__({{
    required this.id,
{ctor}  }});

  final String id;
{fields}
  @override
  List<Object?> get props => [{props}];
}}
""", s)


def t_repository(s):
    return sub("""import '../entities/__entity__.dart';

/// Source of the __plural__. Implementations throw `AppException`s.
abstract interface class __Entity__Repository {
  Future<List<__Entity__>> list();
}
""", s)


def t_usecase(s):
    return sub("""import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/__entity__.dart';
import '../repositories/__entity___repository.dart';

class Get__Plural__ implements UseCase<List<__Entity__>, NoParams> {
  const Get__Plural__(this._repository);

  final __Entity__Repository _repository;

  @override
  Future<Result<List<__Entity__>>> call(NoParams params) async {
    try {
      return Success(await _repository.list());
    } catch (e) {
      return ResultFailure(mapExceptionToFailure(e));
    }
  }
}
""", s)


def t_model(s):
    def to(n, t):
        return f"    '{n}': entity.{n}{'.toIso8601String()' if t == 'DateTime' else ''},\n"

    def frm(n, t):
        if t == "DateTime":
            return f"    {n}: DateTime.parse(json['{n}'] as String),\n"
        return f"    {n}: json['{n}'] as {t},\n"

    to_json = "".join(to(n, t) for n, t in s.fields)
    from_json = "".join(frm(n, t) for n, t in s.fields)
    return sub(f"""import '../domain/entities/__entity__.dart';

/// JSON mapping of [__Entity__] (hand-written, no code generation).
abstract final class __Entity__Model {{
  static Map<String, dynamic> toJson(__Entity__ entity) => {{
    'id': entity.id,
{to_json}  }};

  static __Entity__ fromJson(Map<String, dynamic> json) => __Entity__(
    id: json['id'] as String,
{from_json}  );
}}
""", s)


def t_fake_repository(s):
    decl = "static const" if s.const else "static final"
    items = "".join(f"    {s.sample(i, prefix=False)},\n" for i in (1, 2, 3))
    return sub(f"""import '../domain/entities/__entity__.dart';
import '../domain/repositories/__entity___repository.dart';

/// In-memory __plural__ — no backend yet. For a real one, implement
/// [__Entity__Repository] with `ApiClient` and register it in
/// `register__Feature__Feature` instead of this class.
class Fake__Entity__Repository implements __Entity__Repository {{
  const Fake__Entity__Repository();

  {decl} _items = <__Entity__>[
{items}  ];

  @override
  Future<List<__Entity__>> list() async => _items;
}}
""", s)


T_VIEW_STATUS = """/// Lifecycle of a screen that loads or submits something.
enum ViewStatus { initial, loading, ready, failure }
"""


def t_bloc(s):
    return sub("""import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/result.dart';
import '../../../core/usecase/usecase.dart';
import '../domain/entities/__entity__.dart';
import '../domain/usecases/get___plural__.dart';
import 'view_status.dart';

sealed class __Entity__ListEvent extends Equatable {
  const __Entity__ListEvent();

  @override
  List<Object?> get props => const [];
}

/// Loads the list; also the retry after a failure.
final class __Entity__ListStarted extends __Entity__ListEvent {
  const __Entity__ListStarted();
}

final class __Entity__ListState extends Equatable {
  const __Entity__ListState({
    this.status = ViewStatus.initial,
    this.items = const [],
    this.errorMessage,
  });

  final ViewStatus status;
  final List<__Entity__> items;
  final String? errorMessage;

  __Entity__ListState copyWith({
    ViewStatus? status,
    List<__Entity__>? items,
    String? Function()? errorMessage,
  }) => __Entity__ListState(
    status: status ?? this.status,
    items: items ?? this.items,
    errorMessage: errorMessage == null ? this.errorMessage : errorMessage(),
  );

  @override
  List<Object?> get props => [status, items, errorMessage];
}

class __Entity__ListBloc extends Bloc<__Entity__ListEvent, __Entity__ListState> {
  __Entity__ListBloc(this._get__Plural__) : super(const __Entity__ListState()) {
    on<__Entity__ListStarted>(_onStarted);
  }

  final Get__Plural__ _get__Plural__;

  Future<void> _onStarted(
    __Entity__ListStarted event,
    Emitter<__Entity__ListState> emit,
  ) async {
    emit(state.copyWith(status: ViewStatus.loading, errorMessage: () => null));
    final result = await _get__Plural__(const NoParams());
    emit(switch (result) {
      Success(:final value) => state.copyWith(
        status: ViewStatus.ready,
        items: value,
      ),
      ResultFailure(:final failure) => state.copyWith(
        status: ViewStatus.failure,
        errorMessage: () => failure.message,
      ),
    });
  }
}
""", s)


def t_strings(s):
    title = s.title.replace("\\", "\\\\").replace("'", "\\'")
    return sub(f"""/// User-facing copy of the __feature__ feature (pt-BR).
abstract final class __Feature__Strings {{
  static const title = '{title}';
  static const emptyTitle = 'Nada por aqui ainda';
  static const emptyMessage = 'Quando houver itens, eles aparecem aqui.';
  static const loadErrorTitle = 'Não foi possível carregar';
  static const retry = 'Tentar novamente';
}}
""", s)


def t_page(s):
    subtitle = f"\n        subtitle: item.{s.subtitle_field}," if s.subtitle_field else ""
    return sub(f"""import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/app_list_tile.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../application/__entity___list_bloc.dart';
import '../../application/view_status.dart';
import '../../domain/entities/__entity__.dart';
import '../__feature___strings.dart';

/// The __plural__: loading, error with retry, empty state and the list.
class __Entity__ListPage extends StatelessWidget {{
  const __Entity__ListPage({{super.key}});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const AppTopBar(title: __Feature__Strings.title, showBack: true),
    body: BlocBuilder<__Entity__ListBloc, __Entity__ListState>(
      builder: (context, state) => switch (state.status) {{
        ViewStatus.initial || ViewStatus.loading => const AppLoadingView(),
        ViewStatus.failure => AppErrorView(
          title: __Feature__Strings.loadErrorTitle,
          message: state.errorMessage ?? '',
          retryLabel: __Feature__Strings.retry,
          onRetry: () => context.read<__Entity__ListBloc>().add(
            const __Entity__ListStarted(),
          ),
        ),
        ViewStatus.ready => _List(items: state.items),
      }},
    ),
  );
}}

class _List extends StatelessWidget {{
  const _List({{required this.items}});

  final List<__Entity__> items;

  @override
  Widget build(BuildContext context) {{
    if (items.isEmpty) {{
      return const AppEmptyView(
        icon: Icons.inbox_outlined,
        title: __Feature__Strings.emptyTitle,
        message: __Feature__Strings.emptyMessage,
      );
    }}
    return ListView.builder(
      itemCount: items.length,
      itemBuilder: (context, i) {{
        final item = items[i];
        return AppListTile(
        key: ValueKey(item.id),
        title: item.__titleField__,{subtitle}
      );
      }},
    );
  }}
}}
""", s)


def t_feature(s):
    return sub("""import 'package:get_it/get_it.dart';

import 'application/__entity___list_bloc.dart';
import 'data/fake___entity___repository.dart';
import 'domain/repositories/__entity___repository.dart';
import 'domain/usecases/get___plural__.dart';

/// Registers the __feature__ feature. The repository is fake until there is
/// a backend.
void register__Feature__Feature(GetIt sl) {
  sl
    ..registerLazySingleton<__Entity__Repository>(Fake__Entity__Repository.new)
    ..registerLazySingleton(() => Get__Plural__(sl()))
    ..registerFactory(() => __Entity__ListBloc(sl()));
}
""", s)


def item_decl(s):
    return f"{'const' if s.const else 'final'} _item = {s.sample(1, prefix=False)};"


def t_test_usecase(s):
    return sub(f"""import 'package:__pkg__/core/error/app_exception.dart';
import 'package:__pkg__/core/error/failure.dart';
import 'package:__pkg__/core/error/result.dart';
import 'package:__pkg__/core/usecase/usecase.dart';
import 'package:__pkg__/features/__feature__/domain/entities/__entity__.dart';
import 'package:__pkg__/features/__feature__/domain/repositories/__entity___repository.dart';
import 'package:__pkg__/features/__feature__/domain/usecases/get___plural__.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepo extends Mock implements __Entity__Repository {{}}

{item_decl(s)}

void main() {{
  late _MockRepo repo;
  setUp(() => repo = _MockRepo());

  test('returns the repository list', () async {{
    when(repo.list).thenAnswer((_) async => [_item]);
    expect(await Get__Plural__(repo)(const NoParams()), __k__Success([_item]));
  }});

  test('a repository error becomes a failure, never a throw', () async {{
    when(repo.list).thenThrow(const NetworkException('offline'));
    expect(
      await Get__Plural__(repo)(const NoParams()),
      const ResultFailure<List<__Entity__>>(NetworkFailure()),
    );
  }});
}}
""", s)


def t_test_model(s):
    json = "".join(f"      '{n}': {s.json_value(n, t, 1)},\n" for n, t in s.fields)
    return sub(f"""import 'package:__pkg__/features/__feature__/data/__entity___model.dart';
import 'package:__pkg__/features/__feature__/domain/entities/__entity__.dart';
import 'package:flutter_test/flutter_test.dart';

{item_decl(s)}

void main() {{
  test('fromJson reads every field', () {{
    final json = <String, dynamic>{{
      'id': '1',
{json}    }};
    expect(__Entity__Model.fromJson(json), _item);
  }});

  test('toJson and fromJson round-trip', () {{
    expect(__Entity__Model.fromJson(__Entity__Model.toJson(_item)), _item);
  }});
}}
""", s)


def t_test_fake(s):
    return sub("""import 'package:__pkg__/features/__feature__/data/fake___entity___repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('lists the fake __plural__ with unique ids', () async {
    final items = await const Fake__Entity__Repository().list();
    expect(items, isNotEmpty);
    expect(items.map((e) => e.id).toSet(), hasLength(items.length));
  });
}
""", s)


def t_test_bloc(s):
    ready = f"{s.k}__Entity__ListState(status: ViewStatus.ready, items: [_item])"
    return sub(f"""import 'package:bloc_test/bloc_test.dart';
import 'package:__pkg__/core/error/failure.dart';
import 'package:__pkg__/core/error/result.dart';
import 'package:__pkg__/core/usecase/usecase.dart';
import 'package:__pkg__/features/__feature__/application/__entity___list_bloc.dart';
import 'package:__pkg__/features/__feature__/application/view_status.dart';
import 'package:__pkg__/features/__feature__/domain/entities/__entity__.dart';
import 'package:__pkg__/features/__feature__/domain/usecases/get___plural__.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockGet extends Mock implements Get__Plural__ {{}}

{item_decl(s)}

void main() {{
  late _MockGet get;

  setUpAll(() => registerFallbackValue(const NoParams()));
  setUp(() => get = _MockGet());

  blocTest<__Entity__ListBloc, __Entity__ListState>(
    'start loads the items',
    setUp: () => when(() => get(any())).thenAnswer((_) async => __k__Success([_item])),
    build: () => __Entity__ListBloc(get),
    act: (b) => b.add(const __Entity__ListStarted()),
    expect: () => [
      const __Entity__ListState(status: ViewStatus.loading),
      {ready},
    ],
  );

  blocTest<__Entity__ListBloc, __Entity__ListState>(
    'a failure keeps its message',
    setUp: () => when(() => get(any()))
        .thenAnswer((_) async => const ResultFailure(NetworkFailure())),
    build: () => __Entity__ListBloc(get),
    act: (b) => b.add(const __Entity__ListStarted()),
    skip: 1,
    expect: () => [
      __Entity__ListState(
        status: ViewStatus.failure,
        errorMessage: const NetworkFailure().message,
      ),
    ],
  );
}}
""", s)


def t_test_page(s):
    ready = f"{s.k}__Entity__ListState(status: ViewStatus.ready, items: [_item])"
    return sub(f"""import 'package:bloc_test/bloc_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:__pkg__/core/theme/app_theme.dart';
import 'package:__pkg__/features/__feature__/application/__entity___list_bloc.dart';
import 'package:__pkg__/features/__feature__/application/view_status.dart';
import 'package:__pkg__/features/__feature__/domain/entities/__entity__.dart';
import 'package:__pkg__/features/__feature__/presentation/__feature___strings.dart';
import 'package:__pkg__/features/__feature__/presentation/pages/__entity___list_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/pump_app.dart';

class _MockBloc extends MockBloc<__Entity__ListEvent, __Entity__ListState>
    implements __Entity__ListBloc {{}}

{item_decl(s)}

Future<void> _pump(WidgetTester tester, __Entity__ListBloc bloc, bool dark) =>
    tester.pumpWidget(
      MaterialApp(
        theme: dark ? AppTheme.dark() : AppTheme.light(),
        home: BlocProvider<__Entity__ListBloc>.value(
          value: bloc,
          child: const __Entity__ListPage(),
        ),
      ),
    );

void main() {{
  late _MockBloc bloc;
  setUp(() => bloc = _MockBloc());

  testBothThemes('shows a spinner while loading', (tester, dark) async {{
    when(() => bloc.state).thenReturn(
      const __Entity__ListState(status: ViewStatus.loading),
    );
    await _pump(tester, bloc, dark);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  }});

  testBothThemes('lists the items', (tester, dark) async {{
    when(() => bloc.state).thenReturn({ready});
    await _pump(tester, bloc, dark);
    expect(find.text(__Feature__Strings.title), findsOneWidget);
    expect(find.byKey(ValueKey(_item.id)), findsOneWidget);
    expect(find.text(_item.__titleField__), findsOneWidget);
  }});

  testBothThemes('shows the empty state', (tester, dark) async {{
    when(() => bloc.state).thenReturn(
      const __Entity__ListState(status: ViewStatus.ready),
    );
    await _pump(tester, bloc, dark);
    expect(find.text(__Feature__Strings.emptyTitle), findsOneWidget);
  }});

  testBothThemes('a failure offers a retry that reloads', (tester, dark) async {{
    when(() => bloc.state).thenReturn(
      const __Entity__ListState(
        status: ViewStatus.failure,
        errorMessage: 'offline',
      ),
    );
    await _pump(tester, bloc, dark);
    expect(find.text(__Feature__Strings.loadErrorTitle), findsOneWidget);
    await tester.tap(find.text(__Feature__Strings.retry));
    verify(() => bloc.add(const __Entity__ListStarted())).called(1);
  }});
}}
""", s)


# ---------------------------------------------------------------- planning

def files(s):
    lib = f"lib/features/{s.f}"
    test = f"test/features/{s.f}"
    return {
        f"{lib}/domain/entities/{s.e}.dart": t_entity(s),
        f"{lib}/domain/repositories/{s.e}_repository.dart": t_repository(s),
        f"{lib}/domain/usecases/get_{s.p}.dart": t_usecase(s),
        f"{lib}/data/{s.e}_model.dart": t_model(s),
        f"{lib}/data/fake_{s.e}_repository.dart": t_fake_repository(s),
        f"{lib}/application/view_status.dart": T_VIEW_STATUS,
        f"{lib}/application/{s.e}_list_bloc.dart": t_bloc(s),
        f"{lib}/presentation/{s.f}_strings.dart": t_strings(s),
        f"{lib}/presentation/pages/{s.e}_list_page.dart": t_page(s),
        f"{lib}/{s.f}_feature.dart": t_feature(s),
        f"{test}/domain/get_{s.p}_test.dart": t_test_usecase(s),
        f"{test}/data/{s.e}_model_test.dart": t_test_model(s),
        f"{test}/data/fake_{s.e}_repository_test.dart": t_test_fake(s),
        f"{test}/application/{s.e}_list_bloc_test.dart": t_test_bloc(s),
        f"{test}/presentation/{s.e}_list_page_test.dart": t_test_page(s),
    }


def wire_di(root, s):
    text = read(root, DI)
    imp = f"import '../../features/{s.f}/{s.f}_feature.dart';\n"
    call = f"  register{s.F}Feature(sl);\n"
    if imp in text or call in text:
        return None, f"{DI}: {s.f} is already registered"
    imports = list(re.finditer(r"^import '\.\./\.\./features/.*;\n", text, re.M))
    calls = list(re.finditer(r"^  register\w+Feature\(sl\);\n", text, re.M))
    if not imports or not calls:
        return None, f"{DI}: no feature import or register…Feature(sl) call to anchor on"
    # Insert the import in sorted position among the feature imports.
    pos = imports[-1].end()
    for m in imports:
        if m.group(0) > imp:
            pos = m.start()
            break
    text = text[:pos] + imp + text[pos:]
    last_call = list(re.finditer(r"^  register\w+Feature\(sl\);\n", text, re.M))[-1]
    text = text[:last_call.end()] + call + text[last_call.end():]
    return text, None


def wire_routes(root, s):
    text = read(root, ROUTES)
    if re.search(rf"static const {s.fc} = ", text):
        return None, f"{ROUTES}: AppRoutes.{s.fc} already exists"
    if re.search(rf"= '{re.escape(s.path)}';", text):
        return None, f"{ROUTES}: path {s.path} is already used"
    if ROUTES_ANCHOR not in text:
        return None, f"{ROUTES}: anchor '{ROUTES_ANCHOR.strip()}' not found"
    line = f"  static const {s.fc} = '{s.path}';\n\n"
    return text.replace(ROUTES_ANCHOR, line + ROUTES_ANCHOR, 1), None


def route_snippet(root, s):
    home = re.search(r"static const home = '([^']+)';", read(root, ROUTES))
    home_path = home.group(1) if home else None
    nested = home_path and s.path.startswith(home_path + "/")
    path = s.path[len(home_path) + 1:] if nested else f"AppRoutes.{s.fc}"
    path_expr = f"'{path}'" if nested else path
    where = ("inside the `routes:` of the home GoRoute (below the shell: the bottom bar stays); "
             "if that is `routes: _exampleRoutes`, make it `routes: [GoRoute(...), ..._exampleRoutes]` "
             "and never add to `_exampleRoutes`, which is deleted with the examples"
             if nested else "in the top-level `routes:` of AppRouter.create (outside the shell: no bottom bar)")
    return f"""Add to lib/app/navigation/app_router.dart, {where}:

import '../../features/{s.f}/application/{s.e}_list_bloc.dart';
import '../../features/{s.f}/presentation/pages/{s.e}_list_page.dart';

GoRoute(
  path: {path_expr},
  builder: (context, state) => BlocProvider(
    create: (_) => sl<{s.E}ListBloc>()..add(const {s.E}ListStarted()),
    child: const {s.E}ListPage(),
  ),
),

Then open it with `context.push(AppRoutes.{s.fc})` from a callback passed into the page that links to it."""


def validate(a):
    errors = []
    if not SNAKE_RE.match(a.feature):
        errors.append("--feature must be snake_case (e.g. pets, pet_care)")
    if not PASCAL_RE.match(a.entity):
        errors.append("--entity must be PascalCase (e.g. Pet)")
    if a.plural and not PASCAL_RE.match(a.plural):
        errors.append("--plural must be PascalCase (e.g. People)")
    if not a.title.strip():
        errors.append("--title must not be empty")
    if not PATH_RE.match(a.path):
        errors.append("--path must be like /inicio/pets (lowercase, digits, hyphens)")
    if not a.field:
        errors.append("give at least one --field name:String")
    names = []
    for x in a.field:
        m = FIELD_RE.match(x)
        if not m:
            errors.append(f"--field {x!r}: use name:Type with Type in String, int, bool, DateTime")
            continue
        if m.group(1) in RESERVED:
            errors.append(f"--field {x!r}: '{m.group(1)}' is reserved")
        names.append(m.group(1))
    if len(names) != len(set(names)):
        errors.append("--field names must be unique")
    if a.field and all(FIELD_RE.match(x) for x in a.field) and \
            not any(FIELD_RE.match(x).group(2) == "String" for x in a.field):
        errors.append("give at least one String field (the list shows it as the title)")
    return errors


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--root", default=".")
    ap.add_argument("--feature", required=True, help="snake_case folder name, e.g. pets")
    ap.add_argument("--entity", required=True, help="PascalCase entity, e.g. Pet")
    ap.add_argument("--plural", help="PascalCase plural for the usecase (default: <Entity>s)")
    ap.add_argument("--title", required=True, help="pt-BR screen title, e.g. 'Meus pets'")
    ap.add_argument("--path", required=True, help="route path, e.g. /inicio/pets")
    ap.add_argument("--field", action="append", default=[], help="name:Type (repeatable)")
    ap.add_argument("--apply", action="store_true", help="write (default: dry run)")
    a = ap.parse_args(argv)
    root = os.path.abspath(a.root)

    errors = validate(a)
    if errors:
        print("\n".join(errors), file=sys.stderr)
        return 2
    s = Spec(a, package_name(root))

    problems = []
    if os.path.exists(os.path.join(root, "lib", "features", s.f)):
        problems.append(f"lib/features/{s.f} already exists")
    di_text, err = wire_di(root, s)
    problems += [err] if err else []
    routes_text, err = wire_routes(root, s)
    problems += [err] if err else []

    out = files(s)
    print(f"{'Applying' if a.apply else 'Dry run'}: feature={s.f} entity={s.E} usecase=Get{s.P} path={s.path}")
    for rel in out:
        print(f"  create {rel}")
    print(f"  edit   {DI}: import + register{s.F}Feature(sl)")
    print(f"  edit   {ROUTES}: AppRoutes.{s.fc} = '{s.path}'")
    if problems:
        print("Problems (nothing written):", file=sys.stderr)
        for p in problems:
            print(f"  {p}", file=sys.stderr)
        return 1
    if not a.apply:
        print("Nothing written. Re-run with --apply.")
        return 0

    for rel, text in out.items():
        path = os.path.join(root, rel)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "w", encoding="utf-8") as f:
            f.write(text)
    for rel, text in ((DI, di_text), (ROUTES, routes_text)):
        with open(os.path.join(root, rel), "w", encoding="utf-8") as f:
            f.write(text)
    try:
        subprocess.run(["dart", "format", *out.keys(), DI, ROUTES], cwd=root,
                       check=True, capture_output=True, text=True)
    except (OSError, subprocess.CalledProcessError) as e:
        print(f"dart format failed ({e}); run it on the files above.", file=sys.stderr)
    print()
    print(route_snippet(root, s))
    return 0


if __name__ == "__main__":
    sys.exit(main())
