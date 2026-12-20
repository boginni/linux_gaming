import 'package:flutter/material.dart';

class RunnersLoadingComponent extends StatelessWidget {
  const RunnersLoadingComponent({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(),
    );
  }
}
