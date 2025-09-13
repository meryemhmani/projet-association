import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../services/LessonService.dart';

class SubscriptionListPage extends StatefulWidget {
  const SubscriptionListPage({super.key});

  @override
  State<SubscriptionListPage> createState() => _SubscriptionListPageState();
}

class _SubscriptionListPageState extends State<SubscriptionListPage> {
  final SubscriptionService _subscriptionService =
  SubscriptionService(const FlutterSecureStorage());

  List<Subscription> subscriptions = [];
  bool isLoading = true;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadSubscriptions();
  }

  Future<void> _loadSubscriptions() async {
    try {
      final list = await _subscriptionService.getAllSubscriptions();
      setState(() {
        subscriptions = list;
      });
    } catch (e) {
      setState(() {
        errorMessage = 'Erreur: $e';
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Widget buildSubscriptionCard(Subscription subscription) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: ListTile(
        title: Text("Abonnement ID: ${subscription.id}"),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Niveau: ${subscription.level}"),
            Text("Date début: ${subscription.startDate}"),
            Text("Date fin: ${subscription.endDate}"),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Liste des Abonnements"),
        backgroundColor: Colors.blue[700],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage.isNotEmpty
          ? Center(child: Text(errorMessage))
          : subscriptions.isEmpty
          ? const Center(child: Text("Aucun abonnement trouvé"))
          : ListView.builder(
        itemCount: subscriptions.length,
        itemBuilder: (context, index) {
          return buildSubscriptionCard(subscriptions[index]);
        },
      ),
    );
  }
}
