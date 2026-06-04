import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/firebase_bootstrap.dart';

class FirebaseStatusBanner extends StatelessWidget {
  const FirebaseStatusBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final firebase = context.watch<FirebaseBootstrapResult>();
    final color = firebase.initialized ? const Color(0xFF0F766E) : const Color(0xFFB45309);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.withAlpha(24),
        border: Border.all(color: color.withAlpha(80)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(firebase.initialized ? Icons.cloud_done : Icons.cloud_off, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              firebase.message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
