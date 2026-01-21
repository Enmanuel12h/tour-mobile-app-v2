import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import '../providers/inventario_provider.dart';
import '../modelos/telefono_modelo.dart';

class CatalogoShareScreen extends StatefulWidget {
  @override
  _CatalogoShareScreenState createState() => _CatalogoShareScreenState();
}

class _CatalogoShareScreenState extends State<CatalogoShareScreen> {
  Set<String> seleccionados = {};
  List<Telefono> disponibles = [];
  List<Telefono> filtrados = [];
  String filtroModelo = "Todos";
  
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (disponibles.isEmpty) {
      final inventario = Provider.of<InventarioProvider>(context);
      List<Telefono> temp = [];
      for (var g in inventario.grupos) {
        temp.addAll(g.listaTelefonos.where((t) => !t.vendido));
      }
      temp.sort((a, b) => a.modelo.compareTo(b.modelo));
      disponibles = temp;
      filtrados = temp;
      seleccionados = temp.map((t) => t.id).toSet();
    }
  }

  void _filtrar() {
    setState(() {
      filtrados = disponibles.where((t) => filtroModelo == "Todos" ? true : t.modelo.contains(filtroModelo)).toList();
      seleccionados = filtrados.map((t) => t.id).toSet();
    });
  }

  @override
  Widget build(BuildContext context) {
    final moneda = NumberFormat.simpleCurrency(decimalDigits: 0);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text("Crear Catálogo", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          TextButton(onPressed: () => setState(() => seleccionados = filtrados.map((t) => t.id).toSet()), child: Text("Todos")),
          TextButton(onPressed: () => setState(() => seleccionados.clear()), child: Text("Ninguno")),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            height: 60,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: ["Todos", "16", "15", "14", "13", "Pro", "Max"].map((f) => Padding(
                padding: const EdgeInsets.only(right: 10),
                child: ChoiceChip(
                  label: Text(f),
                  selected: filtroModelo == f,
                  selectedColor: isDark ? Colors.white : Colors.black,
                  backgroundColor: Theme.of(context).cardColor,
                  labelStyle: TextStyle(color: filtroModelo == f ? (isDark ? Colors.black : Colors.white) : Colors.grey),
                  onSelected: (v) { setState(() => filtroModelo = f); _filtrar(); },
                ),
              )).toList(),
            ),
          ),
          
          Expanded(
            child: ListView.builder(
              physics: BouncingScrollPhysics(),
              itemCount: filtrados.length,
              itemBuilder: (ctx, i) {
                final t = filtrados[i];
                final isSel = seleccionados.contains(t.id);
                return GestureDetector(
                  onTap: () => setState(() => isSel ? seleccionados.remove(t.id) : seleccionados.add(t.id)),
                  child: Container(
                    margin: EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                    padding: EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: isSel ? Colors.indigo.withOpacity(0.1) : Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: isSel ? Colors.indigo : Colors.transparent)
                    ),
                    child: Row(
                      children: [
                        Icon(isSel ? Icons.check_circle : Icons.circle_outlined, color: isSel ? Colors.indigo : Colors.grey),
                        SizedBox(width: 15),
                        Expanded(child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(t.modelo, style: TextStyle(fontWeight: FontWeight.bold)),
                            Text("${t.almacenamiento} • Bat: ${t.porcentajeBateria}%", style: TextStyle(color: Colors.grey, fontSize: 12)),
                          ],
                        )),
                        Text(moneda.format(t.precioVentaEstimado), style: TextStyle(fontWeight: FontWeight.bold))
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: SizedBox(
              width: double.infinity, height: 60,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  elevation: 5
                ),
                icon: Icon(Icons.share, color: Colors.white),
                label: Text("COMPARTIR EN WHATSAPP (${seleccionados.length})", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                onPressed: seleccionados.isEmpty ? null : () {
                  StringBuffer sb = StringBuffer();
                  sb.writeln("🔥 *EQUIPOS DISPONIBLES* 🔥\n");
                  for(var t in filtrados) {
                    if(seleccionados.contains(t.id)) {
                      sb.writeln("📱 *${t.modelo}* ${t.almacenamiento}");
                      sb.writeln("   🔋 Bat: ${t.porcentajeBateria}%");
                      sb.writeln("   💰 ${moneda.format(t.precioVentaEstimado)}");
                      sb.writeln("----------------");
                    }
                  }
                  Share.share(sb.toString());
                },
              ),
            ),
          )
        ],
      ),
    );
  }
}