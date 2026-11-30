import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/common/widgets/status_message.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../activities/domain/activity.dart';
import '../../../activities/presentation/pages/activity_form_page.dart';
import '../../domain/backlog_item.dart';
import '../../domain/backlog_repository.dart';
import '../widgets/backlog_item_card.dart';
import 'backlog_form_page.dart';

class BacklogPage extends StatefulWidget {
  const BacklogPage({super.key});

  static Route<void> route() {
    return MaterialPageRoute<void>(builder: (_) => const BacklogPage());
  }

  @override
  State<BacklogPage> createState() => _BacklogPageState();
}

class _BacklogPageState extends State<BacklogPage> {
  late Future<List<BacklogItem>> _itemsFuture;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _itemsFuture = context.read<BacklogRepository>().fetchItems();
  }

  Future<void> _openForm() async {
    final created = await Navigator.of(context)
        .push<bool>(BacklogFormPage.route());
    if (created != true || !mounted) {
      return;
    }

    setState(() {
      _itemsFuture = context.read<BacklogRepository>().fetchItems();
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Obrigado! Item adicionado ao backlog.'),
          backgroundColor: Colors.green.shade700,
        ),
      );
  }

  Future<void> _promoteToActivity(BacklogItem item) async {
    final activity = await Navigator.of(context)
        .push<Activity?>(ActivityFormPage.route(backlogItem: item));
    if (activity == null || !mounted) {
      return;
    }

    setState(() {
      _itemsFuture = context.read<BacklogRepository>().fetchItems();
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('"${activity.name}" virou atividade do projeto.'),
        ),
      );
  }

  void _reload() {
    setState(() {
      _itemsFuture = context.read<BacklogRepository>().fetchItems();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Backlog do projeto')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openForm,
        icon: const Icon(Icons.add),
        label: const Text('Novo item'),
      ),
      body: FutureBuilder<List<BacklogItem>>(
        future: _itemsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: StatusMessage(
                  icon: Icons.cloud_off_outlined,
                  message: 'Não foi possível carregar o backlog.',
                  actionLabel: 'Tentar novamente',
                  onAction: _reload,
                ),
              ),
            );
          }

          final items = snapshot.data ?? const <BacklogItem>[];
          if (items.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.md),
                child: StatusMessage(
                  icon: Icons.inbox_outlined,
                  message: 'Ainda não há itens no backlog.',
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              _reload();
              await _itemsFuture;
            },
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                96,
              ),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                return BacklogItemCard(
                  item: items[index],
                  onConvert: () => _promoteToActivity(items[index]),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
