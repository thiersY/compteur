import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/counter_provider.dart';
import '../screens/widgets/counter_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CounterProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFF12100E),
      appBar: AppBar(
        title: Text(provider.selectedTag.isEmpty ? "COMPTEUR" : provider.selectedTag),
        backgroundColor: const Color(0xFF1E1E1E),
        actions: [
          if (provider.selectedTag.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.lock_outline, color: Colors.orange),
              onPressed: () => _confirmFinalize(context, provider),
            )
        ],
      ),
      drawer: _buildDrawer(context, provider),
      body: provider.selectedTag.isEmpty 
        ? const Center(child: Text("Ouvrez le menu pour créer un dossier", style: TextStyle(color: Colors.grey)))
        : Column(
            children: [
              // --- BANDEAU SOMME TOTALE ---
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 15),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1E1E),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.4), blurRadius: 10)],
                ),
                child: Column(
                  children: [
                    const Text("SOMME DES ÉLÉMENTS SÉLECTIONNÉS", 
                        style: TextStyle(color: Colors.white38, fontSize: 10, letterSpacing: 1.2)),
                    const SizedBox(height: 5),
                    Text(
                      "${provider.totalSum}",
                      style: const TextStyle(color: Colors.greenAccent, fontSize: 35, fontWeight: FontWeight.w900),
                    ),
                  ],
                ),
              ),
              
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: provider.filteredCounters.length,
                  itemBuilder: (context, index) {
                    final counter = provider.filteredCounters[index];
                    return CounterCard(
                      counter: counter,
                      index: index,
                      onEdit: () => _showEditDialog(context, counter: counter, index: index),
                    );
                  },
                ),
              ),
            ],
          ),
      floatingActionButton: provider.selectedTag.isNotEmpty
          ? FloatingActionButton(
              backgroundColor: Colors.orange,
              onPressed: () => _showEditDialog(context),
              child: const Icon(Icons.add, color: Colors.black),
            )
          : null,
    );
  }

  void _showEditDialog(BuildContext context, {dynamic counter, int? index}) {
    final nameCtrl = TextEditingController(text: counter?.name ?? "");
    final valCtrl = TextEditingController(text: (counter?.value ?? 0).toString());
    final incCtrl = TextEditingController(text: (counter?.incrementStep ?? 1).toString());
    final decCtrl = TextEditingController(text: (counter?.decrementStep ?? 1).toString());

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text("Paramètres", style: TextStyle(color: Colors.white)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _field("Désignation", nameCtrl),
              _field("Valeur actuelle", valCtrl, isNum: true),
              const SizedBox(height: 15),
              Row(
                children: [
                  Expanded(child: _field("Pas (+)", incCtrl, isNum: true)),
                  const SizedBox(width: 10),
                  Expanded(child: _field("Pas (-)", decCtrl, isNum: true)),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("ANNULER")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            onPressed: () {
              final p = Provider.of<CounterProvider>(context, listen: false);
              if (counter == null) {
                p.addCounterToActiveTag(nameCtrl.text, inc: int.tryParse(incCtrl.text) ?? 1, dec: int.tryParse(decCtrl.text) ?? 1);
              } else {
                counter.name = nameCtrl.text;
                counter.value = int.tryParse(valCtrl.text) ?? 0;
                counter.incrementStep = int.tryParse(incCtrl.text) ?? 1;
                counter.decrementStep = int.tryParse(decCtrl.text) ?? 1;
                p.notifyListeners();
              }
              Navigator.pop(ctx);
            },
            child: const Text("VALIDER", style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl, {bool isNum = false}) {
    return TextField(
      controller: ctrl,
      keyboardType: isNum ? TextInputType.number : TextInputType.text,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(labelText: label, labelStyle: const TextStyle(color: Colors.white38)),
    );
  }

  Widget _buildDrawer(BuildContext context, CounterProvider provider) {
    return Drawer(
      backgroundColor: const Color(0xFF1E1E1E),
      child: Column(
        children: [
          const DrawerHeader(child: Center(child: Text("DOSSIERS", style: TextStyle(color: Colors.white, fontSize: 20)))),
          ListTile(
            leading: const Icon(Icons.add_circle, color: Colors.greenAccent),
            title: const Text("NOUVELLE BALISE", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            onTap: () => _showNewTagDialog(context, provider),
          ),
          const Divider(color: Colors.white10),
          Expanded(
            child: ListView.builder(
              itemCount: provider.allTags.length,
              itemBuilder: (context, i) {
                final tag = provider.allTags[i];
                return ListTile(
                  leading: const Icon(Icons.folder, color: Colors.orange),
                  title: Text(tag, style: const TextStyle(color: Colors.white)),
                  selected: tag == provider.selectedTag,
                  onTap: () { provider.setTag(tag); Navigator.pop(context); },
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_forever, color: Colors.redAccent, size: 20),
                    onPressed: () => _confirmDeleteTag(context, provider, tag),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showNewTagDialog(BuildContext context, CounterProvider provider) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Nom de la balise"),
        content: TextField(controller: ctrl, decoration: const InputDecoration(hintText: "Navire / Client")),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("ANNULER")),
          ElevatedButton(onPressed: () { provider.addNewTag(ctrl.text); Navigator.pop(ctx); Navigator.pop(context); }, child: const Text("CRÉER")),
        ],
      ),
    );
  }

  void _confirmDeleteTag(BuildContext context, CounterProvider provider, String tag) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text("Supprimer ?", style: TextStyle(color: Colors.redAccent)),
        content: Text("Supprimer définitivement '$tag' ?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("NON")),
          ElevatedButton(onPressed: () { provider.deleteTag(tag); Navigator.pop(ctx); }, child: const Text("OUI")),
        ],
      ),
    );
  }

  void _confirmFinalize(BuildContext context, CounterProvider provider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Clôturer ?"),
        content: const Text("Cela verrouillera ce dossier."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("NON")),
          ElevatedButton(onPressed: () { provider.finalizeCurrentTag(); Navigator.pop(ctx); }, child: const Text("OUI")),
        ],
      ),
    );
  }
}