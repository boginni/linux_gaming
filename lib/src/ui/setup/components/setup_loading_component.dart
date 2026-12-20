import 'package:flutter/material.dart';

class SetupLoadingComponent extends StatelessWidget {
  const SetupLoadingComponent({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(),
    );
  }
}
