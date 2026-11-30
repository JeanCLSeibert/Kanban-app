import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanban/features/backlog/domain/backlog_item.dart';
import 'package:kanban/features/backlog/domain/backlog_item_status.dart';
import 'package:kanban/features/backlog/domain/backlog_repository.dart';
import 'package:kanban/features/backlog/domain/new_backlog_item.dart';
import 'package:kanban/features/backlog/presentation/pages/backlog_page.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('empty description is rejected before repository insert', (
    tester,
  ) async {
    final repository = _TestBacklogRepository();
    await tester.pumpWidget(_app(repository));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Novo item'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cadastrar item'));
    await tester.pumpAndSettle();

    expect(find.text('Informe entre 10 e 1000 caracteres.'), findsOneWidget);
    expect(repository.insertedCount, 0);
  });

  testWidgets('successful submission refreshes the backlog list', (
    tester,
  ) async {
    final repository = _TestBacklogRepository();
    await tester.pumpWidget(_app(repository));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Novo item'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField),
      'Adicionar relatórios ao projeto.',
    );
    await tester.tap(find.text('Cadastrar item'));
    await tester.pumpAndSettle();

    expect(find.text('Adicionar relatórios ao projeto.'), findsOneWidget);
    expect(find.text('Obrigado! Item adicionado ao backlog.'), findsOneWidget);
  });

  testWidgets('failed submission preserves the form input', (tester) async {
    final repository = _TestBacklogRepository(failInsert: true);
    await tester.pumpWidget(_app(repository));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Novo item'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField),
      'Adicionar relatórios ao projeto.',
    );
    await tester.tap(find.text('Cadastrar item'));
    await tester.pumpAndSettle();

    expect(find.text('Novo item do backlog'), findsOneWidget);
    expect(
      tester.widget<TextFormField>(find.byType(TextFormField)).controller!.text,
      'Adicionar relatórios ao projeto.',
    );
    expect(
      find.text(
        'Não foi possível cadastrar. Verifique a conexão e tente novamente.',
      ),
      findsOneWidget,
    );
  });
}

Widget _app(BacklogRepository repository) {
  return Provider<BacklogRepository>.value(
    value: repository,
    child: const MaterialApp(home: BacklogPage()),
  );
}

class _TestBacklogRepository implements BacklogRepository {
  _TestBacklogRepository({this.failInsert = false});

  final bool failInsert;
  final List<BacklogItem> _items = [];

  int get insertedCount => _items.length;

  @override
  Future<List<BacklogItem>> fetchItems() async => List.of(_items);

  @override
  Future<BacklogItem> insert(NewBacklogItem item) async {
    if (failInsert) {
      throw const BacklogRepositoryException('Insert failed.');
    }

    final created = BacklogItem(
      id: 'test-${_items.length + 1}',
      description: item.description,
      priority: item.priority,
      status: BacklogItemStatus.backlog,
      createdAt: DateTime.utc(2026),
    );
    _items.add(created);
    return created;
  }
}
