import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import 'package:intl/intl.dart';
import '../providers/inventario_provider.dart';
import 'detalle_grupo_screen.dart';
import 'resumen_global_screen.dart';
import 'catalogo_share_screen.dart';

class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final inventario = Provider.of<InventarioProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text("Inventario", style: TextStyle(fontWeight: FontWeight.w800, fontSize: 26, letterSpacing: -0.5)),
        centerTitle: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode, size: 22),
            onPressed: () => inventario.toggleTheme()
          ),
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: IconButton(
              icon: Icon(Icons.settings_outlined, size: 22),
              onPressed: () => _mostrarGestionModelosAvanzada(context),
            ),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 10),
            
            // ACCESO A FINANZAS (Minimalista para no competir con las tarjetas de color)
            FadeInDown(
              duration: Duration(milliseconds: 300),
              child: InkWell(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ResumenGlobalScreen())),
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 12, horizontal: 15),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.withOpacity(0.05)),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: Offset(0, 4))]
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(8),
                        decoration: BoxDecoration(color: Colors.grey.withOpacity(0.1), shape: BoxShape.circle),
                        child: Icon(Icons.analytics_outlined, color: isDark ? Colors.white : Colors.black87, size: 20),
                      ),
                      SizedBox(width: 15),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Estado Financiero", style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                          Text("Ver balance global", style: TextStyle(color: Colors.grey, fontSize: 11)),
                        ],
                      ),
                      Spacer(),
                      Icon(Icons.chevron_right, size: 18, color: Colors.grey[400])
                    ],
                  ),
                ),
              ),
            ),

            SizedBox(height: 30),
            
            // HEADER
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("MIS LOTES", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 2)),
                GestureDetector(
                  onTap: () => _mostrarDialogoNuevoGrupo(context),
                  child: Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(color: isDark ? Colors.white : Colors.black, shape: BoxShape.circle),
                    child: Icon(Icons.add, color: isDark ? Colors.black : Colors.white, size: 16),
                  ),
                )
              ],
            ),
            SizedBox(height: 15),

            Expanded(
              child: inventario.grupos.isEmpty
                ? Center(child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.credit_card_off, size: 50, color: Colors.grey[300]),
                      SizedBox(height: 15),
                      Text("Sin lotes registrados", style: TextStyle(color: Colors.grey, fontSize: 13)),
                    ],
                  ))
                : ListView.builder(
                    physics: BouncingScrollPhysics(),
                    itemCount: inventario.grupos.length,
                    itemBuilder: (ctx, i) {
                      final g = inventario.grupos[i];
                      final gradient = _getPremiumGradient(i); // Color Premium
                      final moneda = NumberFormat.simpleCurrency(decimalDigits: 0);

                      return FadeInUp(
                        duration: Duration(milliseconds: 200),
                        child: GestureDetector(
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetalleGrupoScreen(grupo: g))),
                          onLongPress: () => _confirmarBorrarGrupo(context, g.id),
                          child: Container(
                            margin: EdgeInsets.only(bottom: 15),
                            height: 100, // Altura tarjeta premium
                            decoration: BoxDecoration(
                              gradient: gradient,
                              borderRadius: BorderRadius.circular(20),
                              // Sombra de color suave (Glow effect)
                              boxShadow: [
                                BoxShadow(
                                  color: gradient.colors.last.withOpacity(0.4),
                                  blurRadius: 12,
                                  offset: Offset(0, 6),
                                )
                              ]
                            ),
                            child: Stack(
                              children: [
                                // DECORACIÓN DE FONDO (Marca de agua sutil)
                                Positioned(
                                  right: -20, bottom: -20,
                                  child: Icon(Icons.inventory_2, size: 120, color: Colors.white.withOpacity(0.05)),
                                ),
                                
                                Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      // IZQUIERDA: Nombre y Fecha
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Text(g.nombre, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18, letterSpacing: 0.5)),
                                          SizedBox(height: 6),
                                          Container(
                                            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: Colors.white.withOpacity(0.2),
                                              borderRadius: BorderRadius.circular(8)
                                            ),
                                            child: Text(
                                              DateFormat('dd MMM yyyy').format(g.fechaRecepcion).toUpperCase(),
                                              style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)
                                            ),
                                          )
                                        ],
                                      ),

                                      // DERECHA: Cantidad y Costo
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Text("${g.listaTelefonos.length}", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 24)),
                                          Text("Equipos", style: TextStyle(color: Colors.white70, fontSize: 10)),
                                        ],
                                      )
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CatalogoShareScreen())),
        backgroundColor: isDark ? Colors.white : Colors.black,
        child: Icon(Icons.ios_share, color: isDark ? Colors.black : Colors.white, size: 20),
        elevation: 10,
        tooltip: "Compartir",
      ),
    );
  }

  // --- PALETA DE COLORES "WALLET PREMIUM" ---
  // Degradados profundos y elegantes, nada chillón.
  LinearGradient _getPremiumGradient(int index) {
    switch (index % 4) {
      case 0: // Midnight Blue (Elegancia clásica)
        return LinearGradient(
          colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
          begin: Alignment.topLeft, end: Alignment.bottomRight
        );
      case 1: // Royal Purple (Lujo)
        return LinearGradient(
          colors: [Color(0xFF4A00E0), Color(0xFF8E2DE2)],
          begin: Alignment.topLeft, end: Alignment.bottomRight
        );
      case 2: // Deep Teal (Negocios modernos)
        return LinearGradient(
          colors: [Color(0xFF134E5E), Color(0xFF71B280)],
          begin: Alignment.topLeft, end: Alignment.bottomRight
        );
      case 3: // Charcoal / Black Card (Exclusividad)
        return LinearGradient(
          colors: [Color(0xFF232526), Color(0xFF414345)],
          begin: Alignment.topLeft, end: Alignment.bottomRight
        );
      default:
        return LinearGradient(colors: [Colors.blue, Colors.blueAccent]);
    }
  }

  // --- MÉTODOS AUXILIARES ---
  void _mostrarGestionModelosAvanzada(BuildContext context) {
    showDialog(context: context, builder: (ctx) {
        String categoriaSel = "iPhone";
        return StatefulBuilder(builder: (context, setStateDialog) {
            final provider = Provider.of<InventarioProvider>(context); 
            final modelos = provider.obtenerModelos(categoriaSel);
            final versiones = modelos.isNotEmpty ? provider.obtenerVersiones(categoriaSel, modelos.first) : <String>[];
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Text("Modelos"),
              content: Container(width: double.maxFinite, height: 400, child: Column(children: [
                    DropdownButton<String>(value: categoriaSel, isExpanded: true, items: provider.datosMaestros.keys.map((k) => DropdownMenuItem(value: k, child: Text(k))).toList(), onChanged: (val) => setStateDialog(() => categoriaSel = val!)),
                    Expanded(child: DefaultTabController(length: 2, child: Column(children: [
                            TabBar(labelColor: Colors.black, indicatorColor: Colors.black, unselectedLabelColor: Colors.grey, tabs: [Tab(text: "Modelos"), Tab(text: "Versiones")]),
                            Expanded(child: TabBarView(children: [
                                  _ListaEditable(items: modelos, onAdd: () => _mostrarInputAgregar(context, "Modelo", (val) => provider.agregarModeloGlobal(categoriaSel, val)), onDelete: (val) => provider.eliminarModeloGlobal(categoriaSel, val)),
                                  _ListaEditable(items: versiones, onAdd: () => _mostrarInputAgregar(context, "Versión Global", (val) => provider.agregarVersionGlobal(categoriaSel, val)), onDelete: (val) => provider.eliminarVersionGlobal(categoriaSel, val)),
                                ]))
                          ]))),
                  ])),
              actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: Text("LISTO", style: TextStyle(color: Colors.black)))],
            );
          });
      });
  }

  void _mostrarInputAgregar(BuildContext context, String tipo, Function(String) onSave) {
    final txtCtrl = TextEditingController();
    showDialog(context: context, builder: (ctx) => AlertDialog(title: Text("Agregar $tipo"), content: TextField(controller: txtCtrl, autofocus: true), actions: [ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.black), onPressed: () { if (txtCtrl.text.isNotEmpty) { onSave(txtCtrl.text); Navigator.pop(ctx); }}, child: Text("GUARDAR", style: TextStyle(color: Colors.white)))]));
  }

  void _confirmarBorrarGrupo(BuildContext context, String grupoId) {
    showDialog(context: context, builder: (ctx) => AlertDialog(title: Text("Eliminar Lote"), content: Text("Esta acción es irreversible."), actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: Text("CANCELAR", style: TextStyle(color: Colors.grey))), TextButton(child: Text("ELIMINAR", style: TextStyle(color: Colors.red)), onPressed: () { Provider.of<InventarioProvider>(context, listen: false).eliminarGrupo(grupoId); Navigator.pop(ctx); })]));
  }

  void _mostrarDialogoNuevoGrupo(BuildContext context) {
    final nombreCtrl = TextEditingController();
    final envioCtrl = TextEditingController();
    DateTime fechaSeleccionada = DateTime.now();
    showDialog(context: context, builder: (ctx) => StatefulBuilder(builder: (context, setState) {
          return AlertDialog(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)), title: Text("Nuevo Lote"), content: Column(mainAxisSize: MainAxisSize.min, children: [TextField(controller: nombreCtrl, decoration: InputDecoration(labelText: "Nombre", filled: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none))), SizedBox(height: 10), TextField(controller: envioCtrl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: "Costo Envío \$", filled: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none))), SizedBox(height: 15), Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text("Fecha: ${DateFormat('dd/MM').format(fechaSeleccionada)}"), TextButton(child: Text("CAMBIAR"), onPressed: () async { final picked = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime(2020), lastDate: DateTime(2030)); if(picked != null) setState(() => fechaSeleccionada = picked); })])]), actions: [ElevatedButton(onPressed: () { if (nombreCtrl.text.isNotEmpty) { Provider.of<InventarioProvider>(context, listen: false).crearGrupo(nombreCtrl.text, double.tryParse(envioCtrl.text) ?? 0.0, fechaSeleccionada); Navigator.pop(ctx); }}, style: ElevatedButton.styleFrom(backgroundColor: Colors.black, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))), child: Text("CREAR"))]);
        }));
  }
}

class _ListaEditable extends StatelessWidget {
  final List<String> items; final VoidCallback onAdd; final Function(String) onDelete;
  const _ListaEditable({required this.items, required this.onAdd, required this.onDelete});
  @override
  Widget build(BuildContext context) {
    return Column(children: [SizedBox(height: 10), ElevatedButton.icon(onPressed: onAdd, icon: Icon(Icons.add, size: 16), label: Text("Añadir"), style: ElevatedButton.styleFrom(backgroundColor: Colors.black, foregroundColor: Colors.white, shape: StadiumBorder())), Expanded(child: ListView.separated(itemCount: items.length, separatorBuilder: (_,__) => Divider(height: 1), itemBuilder: (ctx, i) { return ListTile(title: Text(items[i]), trailing: IconButton(icon: Icon(Icons.remove_circle_outline, color: Colors.red[200]), onPressed: () => onDelete(items[i]))); }))]);
  }
}