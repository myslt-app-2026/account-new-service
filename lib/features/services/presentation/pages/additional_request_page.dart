import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/mock/mock_data.dart';
import '../../data/service_request_repository.dart';
class AdditionalRequestPage extends ConsumerStatefulWidget {
 const AdditionalRequestPage({super.key, required this.title});
 final String title;
 @override
 ConsumerState<AdditionalRequestPage> createState() => _AdditionalRequestPageState();
}
class _AdditionalRequestPageState extends ConsumerState<AdditionalRequestPage> {
 final form = GlobalKey<FormState>();
 final details = TextEditingController();
 String? serviceId;
 bool confirmed = false, busy = false;
 @override
 void dispose() { details.dispose(); super.dispose(); }
 Future<void> submit() async {
 if (!form.currentState!.validate() || !confirmed) return;
 setState(() => busy = true);
 try {
 final reference = await ref.read(serviceRequestRepositoryProvider).submit(requestType: widget.title, serviceId: serviceId!, details: {'reason': details.text.trim()});
 if (!mounted) return;
 await showDialog<void>(context: context, builder: (ctx) => AlertDialog(title: const Text('Demo request recorded'), content: Text('Local reference: $reference. Nothing was sent to SLT.'), actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK'))]));
 if (mounted) Navigator.of(context).pop();
 } catch (_) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Demo request failed. Try again.'))); }
 finally { if (mounted) setState(() => busy = false); }
 }
 @override
 Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text(widget.title)), body: SafeArea(child: Form(key: form, child: ListView(padding: const EdgeInsets.all(20), children: [
 const Text('Select your connection', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), const SizedBox(height: 12),
 DropdownButtonFormField<String>(value: serviceId, isExpanded: true, decoration: const InputDecoration(border: OutlineInputBorder()), items: MockData.connections.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(), onChanged: busy ? null : (v) => setState(() => serviceId = v), validator: (v) => v == null ? 'Select a connection' : null), const SizedBox(height: 20),
 TextFormField(controller: details, maxLines: 5, decoration: InputDecoration(labelText: widget.title == 'Refund Request' ? 'Refund reason and amount' : 'Request details / reason', border: const OutlineInputBorder()), validator: (v) => (v ?? '').trim().isEmpty ? 'Enter details' : null),
 CheckboxListTile(value: confirmed, onChanged: busy ? null : (v) => setState(() => confirmed = v ?? false), title: const Text('I confirm this is a demo request')),
 FilledButton(onPressed: busy || !confirmed ? null : submit, child: Text(busy ? 'Processing...' : 'Submit demo request')),
 ]))));
}
