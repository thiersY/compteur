import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '/models/counter.dart';
import '/providers/counter_provider.dart';

class CounterCard extends StatelessWidget {
  final Counter counter;
  final int index;
  final VoidCallback onEdit;

  const CounterCard({
    super.key,
    required this.counter,
    required this.index,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CounterProvider>(context);
    final bool locked = counter.isLocked;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: counter.isSelected ? Colors.orange : (locked ? Colors.blueAccent.withOpacity(0.3) : Colors.white10),
          width: 2,
        ),
      ),
      child: Column(
        children: [
          // EN-TÊTE : CHECKBOX + NOM
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            child: Row(
              children: [
                Checkbox(
                  value: counter.isSelected,
                  activeColor: Colors.orange,
                  onChanged: (_) => provider.toggleSelection(index),
                ),
                Expanded(
                  child: InkWell(
                    onTap: onEdit,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(counter.name.toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        Text(locked ? "CLÔTURÉ" : "ACTIF", style: TextStyle(color: locked ? Colors.blueAccent : Colors.greenAccent, fontSize: 9)),
                      ],
                    ),
                  ),
                ),
                if (locked) const Icon(Icons.lock, color: Colors.blueAccent, size: 16),
              ],
            ),
          ),

          // CHIFFRE
          Container(
            height: 90,
            width: double.infinity,
            color: const Color(0xFF121212),
            alignment: Alignment.center,
            child: Text("${counter.value}", style: const TextStyle(color: Colors.white, fontSize: 50, fontWeight: FontWeight.bold)),
          ),

          // BOUTONS
          if (!locked)
            Row(
              children: [
                Expanded(child: _btn(Icons.remove, () => provider.decrement(index), true)),
                const SizedBox(width: 1),
                Expanded(child: _btn(Icons.add, () => provider.increment(index), false)),
              ],
            )
          else
            InkWell(
              onTap: () {
                counter.isLocked = false;
                provider.notifyListeners();
              },
              child: Container(
                height: 60,
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Color(0xFF252525),
                  borderRadius: BorderRadius.only(bottomLeft: Radius.circular(20), bottomRight: Radius.circular(20)),
                ),
                child: const Center(child: Text("DÉVERROUILLER", style: TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold))),
              ),
            ),
        ],
      ),
    );
  }

  Widget _btn(IconData icon, VoidCallback onTap, bool isLeft) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 60,
        decoration: BoxDecoration(
          color: Colors.orange,
          borderRadius: BorderRadius.only(
            bottomLeft: isLeft ? const Radius.circular(20) : Radius.zero,
            bottomRight: !isLeft ? const Radius.circular(20) : Radius.zero,
          ),
        ),
        child: Icon(icon, size: 35, color: Colors.black),
      ),
    );
  }
}