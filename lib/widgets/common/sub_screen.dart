import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SubScreen extends StatelessWidget {
  final String title;
  final List<Widget> children;
  final Widget? bottom;

  const SubScreen(
    this.title, {
    super.key,
    required this.children,
    this.bottom,
  });

  @override
  Widget build(BuildContext context) {
    final content = SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: BackButton(onPressed: () {
          context.pop();
        }),
        title: Text(title),
        centerTitle: false,
      ),
      body: SafeArea(
        child: Center(
          child: SizedBox(
            width: 640,
            height: double.infinity,
            child: content,
          ),
        ),
      ),
      bottomNavigationBar: bottom == null
          ? null
          : SafeArea(
              child: Center(
                heightFactor: 1,
                child: Container(
                  width: 640,
                  padding: const EdgeInsets.all(16),
                  child: bottom,
                ),
              ),
            ),
    );
  }
}
