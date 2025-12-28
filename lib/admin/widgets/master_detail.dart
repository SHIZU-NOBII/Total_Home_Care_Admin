import 'package:flutter/material.dart';
class MasterDetail extends StatelessWidget {
  final Widget master;
  final Widget detail;
  const MasterDetail({super.key, required this.master, required this.detail});
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(width: 360, child: master),
        const VerticalDivider(width: 1),
        Expanded(child: detail),
      ],
    );
  }
}
