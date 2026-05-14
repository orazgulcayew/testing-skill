import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class AlertsPage extends StatelessWidget {
  const AlertsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('alarm.alertsPage.title'.tr()),
      ),
      body: Center(
        child: Text('alarm.alertsPage.body'.tr()),
      ),
    );
  }
}
