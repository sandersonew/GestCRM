import 'package:flutter/material.dart';
import 'package:gestcrm/domain/entities/gestante_entity.dart';

class PriorityBadge extends StatelessWidget {
  final Prioridade prioridade;

  const PriorityBadge({super.key, required this.prioridade});

  @override
  Widget build(BuildContext context) {
    IconData icon;
    switch (prioridade) {
      case Prioridade.alta:
        icon = Icons.arrow_upward;
        break;
      case Prioridade.media:
        icon = Icons.horizontal_rule;
        break;
      case Prioridade.baixa:
        icon = Icons.arrow_downward;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: prioridade.cor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: prioridade.cor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: prioridade.cor),
          const SizedBox(width: 4),
          Text(
            prioridade.label,
            style: TextStyle(
              color: prioridade.cor,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
