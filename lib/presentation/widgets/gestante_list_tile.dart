import 'package:flutter/material.dart';
import 'package:gestcrm/core/utils/date_utils.dart';
import 'package:gestcrm/domain/entities/gestante_entity.dart';
import 'package:gestcrm/presentation/widgets/status_chip.dart';

class GestanteListTile extends StatelessWidget {
  final Gestante gestante;
  final VoidCallback onTap;
  final VoidCallback onWhatsApp;

  const GestanteListTile({
    super.key,
    required this.gestante,
    required this.onTap,
    required this.onWhatsApp,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          child: Text(
            gestante.nome.isNotEmpty ? gestante.nome[0].toUpperCase() : '?',
            style: TextStyle(color: Theme.of(context).colorScheme.onPrimaryContainer),
          ),
        ),
        title: Text(
          gestante.nome,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (gestante.cidade != null) Text(gestante.cidade!),
            if (gestante.dpp != null)
              Text(
                'DPP: ${AppDateUtils.format(gestante.dpp)}',
                style: const TextStyle(fontSize: 12),
              ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            StatusChip(status: gestante.status),
            IconButton(
              icon: const Icon(Icons.chat, color: Colors.green),
              onPressed: onWhatsApp,
            ),
          ],
        ),
      ),
    );
  }
}
