// ARCHIVO: lib/pantallas/detalle_grupo_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:animate_do/animate_do.dart';
import '../modelos/telefono_modelo.dart';
import '../providers/inventario_provider.dart';
import 'detalle_telefono_screen.dart';
import 'resumen_lote_screen.dart';

class DetalleGrupoScreen extends StatelessWidget {
  final GrupoVenta grupo;
  const DetalleGrupoScreen({super.key, required this.grupo});

  @override
  Widget build(BuildContext context) {
    final inventario = Provider.of<InventarioProvider>(context);
    // Sincronizar datos para que se actualice al volver
    final grupoActual = inventario.grupos.firstWhere((g) => g.id == grupo.id, orElse: () => grupo);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final disponibles = grupoActual.listaTelefonos.where((t) => !t.vendido).toList();
    final vendidos = grupoActual.listaTelefonos.where((t) => t.vendido).toList();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(grupoActual.nombre, style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.5)),
        elevation: 0,
        backgroundColor: Colors.transparent,
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.analytics_outlined),
            tooltip: "Ver Finanzas",
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ResumenLoteScreen(grupo: grupoActual))),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        physics: BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            
            // BOTÓN DE ACCESO AL RESUMEN
            FadeInDown(
              duration: Duration(milliseconds: 400),
              child: ElevatedButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ResumenLoteScreen(grupo: grupoActual))),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).cardColor,
                  foregroundColor: isDark ? Colors.white : Colors.black,
                  elevation: 0,
                  padding: EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                    side: BorderSide(color: Colors.grey.withOpacity(0.2))
                  )
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.pie_chart_outline, color: Colors.blueAccent),
                    SizedBox(width: 10),
                    Text("Ver Balance Financiero", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    SizedBox(width: 5),
                    Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey)
                  ],
                ),
              ),
            ),

            SizedBox(height: 30),
            
            // LISTAS
            if (disponibles.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.only(left: 5, bottom: 10),
                child: Text("DISPONIBLES", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Colors.blueAccent, letterSpacing: 1.5)),
              ),
              ...disponibles.map((tel) => _PhoneCard(tel: tel, grupo: grupoActual, esVendido: false)),
              SizedBox(height: 20),
            ],

            if (vendidos.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.only(left: 5, bottom: 10),
                child: Text("HISTORIAL", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 1.5)),
              ),
              ...vendidos.map((tel) => _PhoneCard(tel: tel, grupo: grupoActual, esVendido: true)),
            ],

            if (disponibles.isEmpty && vendidos.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 60),
                child: Center(
                  child: Column(
                    children: [
                      Icon(Icons.dashboard_customize_outlined, size: 50, color: Colors.grey.withOpacity(0.2)),
                      SizedBox(height: 10),
                      Text("Lote vacío", style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                ),
              ),
            
            SizedBox(height: 100),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: isDark ? Colors.white : Colors.black,
        foregroundColor: isDark ? Colors.black : Colors.white,
        elevation: 10,
        icon: Icon(Icons.add),
        label: Text("NUEVO EQUIPO", style: TextStyle(fontWeight: FontWeight.bold)),
        onPressed: () => _formularioAgregar(context, grupoActual),
      ),
    );
  }

  // --- FORMULARIO CON FOTO AZUL ---
  void _formularioAgregar(BuildContext context, GrupoVenta grupo) {
    final bateriaCtrl = TextEditingController();
    final compraCtrl = TextEditingController();
    final ventaCtrl = TextEditingController();
    String? imagePath;
    final picker = ImagePicker();

    String categoriaSeleccionada = "iPhone";
    String? familiaSeleccionada; 
    String? varianteSeleccionada;
    String? capacidadSeleccionada;

    final List<String> capacidades = ["64 GB", "128 GB", "256 GB", "512 GB", "1 TB", "2 TB"];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setStateModal) {
          final provider = Provider.of<InventarioProvider>(context, listen: false);
          final isDark = Theme.of(context).brightness == Brightness.dark;
          
          final bgForm = isDark ? Color(0xFF1E1E1E) : Colors.white;
          final inputFill = isDark ? Colors.black26 : Color(0xFFF5F5F7);

          List<String> modelos = provider.obtenerModelos(categoriaSeleccionada);
          List<String> versiones = familiaSeleccionada != null ? provider.obtenerVersiones(categoriaSeleccionada, familiaSeleccionada!) : [];
          bool usaMemoria = categoriaSeleccionada != "AirPods" && categoriaSeleccionada != "Watch";

          void calcGanancia(int extra) {
            double c = double.tryParse(compraCtrl.text) ?? 0;
            if (c > 0) {
              setStateModal(() => ventaCtrl.text = (c + extra).toStringAsFixed(0));
              HapticFeedback.selectionClick();
            }
          }

          // Función para elegir foto
          Future<void> _pickImage() async {
            HapticFeedback.lightImpact();
            final ImageSource? source = await showModalBottomSheet<ImageSource>(
              context: context,
              backgroundColor: bgForm,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
              builder: (BuildContext context) {
                return SafeArea(
                  child: Wrap(
                    children: <Widget>[
                      ListTile(
                        leading: Icon(Icons.camera_alt, color: Colors.blueAccent),
                        title: Text('Tomar Foto', style: TextStyle(fontWeight: FontWeight.bold)),
                        onTap: () => Navigator.of(context).pop(ImageSource.camera),
                      ),
                      ListTile(
                        leading: Icon(Icons.photo_library, color: Colors.purpleAccent),
                        title: Text('Elegir de Galería', style: TextStyle(fontWeight: FontWeight.bold)),
                        onTap: () => Navigator.of(context).pop(ImageSource.gallery),
                      ),
                    ],
                  ),
                );
              }
            );

            if (source != null) {
              final XFile? photo = await picker.pickImage(source: source, imageQuality: 30);
              if (photo != null) {
                HapticFeedback.mediumImpact();
                setStateModal(() => imagePath = photo.path);
              }
            }
          }

          return Container(
            height: MediaQuery.of(context).size.height * 0.92,
            decoration: BoxDecoration(
              color: bgForm,
              borderRadius: BorderRadius.vertical(top: Radius.circular(30))
            ),
            padding: EdgeInsets.fromLTRB(25, 20, 25, MediaQuery.of(ctx).viewInsets.bottom + 20),
            child: ListView(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Nuevo Ingreso", style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                    IconButton(onPressed: () => Navigator.pop(ctx), icon: Icon(Icons.close, color: Colors.grey))
                  ],
                ),
                SizedBox(height: 20),
                
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: provider.datosMaestros.keys.map((k) {
                      bool sel = k == categoriaSeleccionada;
                      return Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: ChoiceChip(
                          label: Text(k),
                          selected: sel,
                          selectedColor: isDark ? Colors.white : Colors.black,
                          labelStyle: TextStyle(color: sel ? (isDark ? Colors.black : Colors.white) : Colors.grey, fontWeight: FontWeight.bold),
                          backgroundColor: inputFill,
                          shape: StadiumBorder(side: BorderSide.none),
                          onSelected: (v) => setStateModal(() { categoriaSeleccionada = k; familiaSeleccionada = null; varianteSeleccionada = null; }),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                SizedBox(height: 25),

                _ModernSelect("Modelo", familiaSeleccionada, modelos, (v) => setStateModal(() { familiaSeleccionada = v; varianteSeleccionada = null; }), inputFill, Icons.phone_iphone),
                SizedBox(height: 15),
                Row(children: [
                  Expanded(flex: 3, child: _ModernSelect("Versión", varianteSeleccionada, versiones, (v) => setStateModal(() => varianteSeleccionada = v), inputFill, Icons.phonelink_setup)),
                  SizedBox(width: 15),
                  Expanded(flex: 2, child: usaMemoria ? _ModernSelect("GB", capacidadSeleccionada, capacidades, (v) => setStateModal(() => capacidadSeleccionada = v), inputFill, Icons.sd_storage) : SizedBox()),
                ]),
                
                SizedBox(height: 25),
                
                Row(children: [
                  Expanded(child: _ModernInput(bateriaCtrl, "Batería", "%", inputFill, Icons.battery_std)),
                  SizedBox(width: 15),
                  Expanded(child: _ModernInput(compraCtrl, "Compra", "\$", inputFill, Icons.arrow_downward, colorIcon: Colors.redAccent)),
                ]),
                SizedBox(height: 15),
                 _ModernInput(ventaCtrl, "Precio Venta", "\$", inputFill, Icons.sell_outlined, colorIcon: Colors.green),
                
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Row(
                    children: [
                      _ProfitChip(80, () => calcGanancia(80)),
                      SizedBox(width: 8),
                      _ProfitChip(100, () => calcGanancia(100)),
                      SizedBox(width: 8),
                      _ProfitChip(125, () => calcGanancia(125)),
                    ],
                  ),
                ),

                SizedBox(height: 25),
                
                // SECCIÓN FOTO AZUL VIBRANTE
                GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    height: 120,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.blueAccent, 
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: Colors.blueAccent.withOpacity(0.4), blurRadius: 10, offset: Offset(0, 5))],
                      image: imagePath != null ? DecorationImage(image: FileImage(File(imagePath!)), fit: BoxFit.cover) : null
                    ),
                    child: imagePath == null 
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_a_photo_outlined, color: Colors.white, size: 40),
                            SizedBox(height: 8),
                            Text("AGREGAR FOTO", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 1))
                          ],
                        )
                      : null,
                  ),
                ),

                SizedBox(height: 30),
                
                SizedBox(
                  width: double.infinity, height: 60,
                  child: ElevatedButton(
                    onPressed: () {
                      if (familiaSeleccionada == null) return;
                      
                      HapticFeedback.heavyImpact();

                      String mod = "$familiaSeleccionada ${varianteSeleccionada ?? ''}".trim();
                      final t = Telefono(
                        marca: "Apple", modelo: mod, almacenamiento: usaMemoria ? (capacidadSeleccionada ?? "") : "",
                        porcentajeBateria: int.tryParse(bateriaCtrl.text) ?? 100,
                        precioCompra: double.tryParse(compraCtrl.text) ?? 0,
                        precioVentaEstimado: double.tryParse(ventaCtrl.text) ?? 0,
                        fotoPath: imagePath,
                      );
                      Provider.of<InventarioProvider>(context, listen: false).agregarTelefono(grupo.id, t);
                      Navigator.pop(ctx);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isDark ? Colors.white : Colors.black,
                      foregroundColor: isDark ? Colors.black : Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      elevation: 0
                    ),
                    child: Text("GUARDAR", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
                SizedBox(height: 20),
              ],
            ),
          );
        }
      ),
    );
  }
}

class _PhoneCard extends StatelessWidget {
  final Telefono tel; final GrupoVenta grupo; final bool esVendido;
  const _PhoneCard({required this.tel, required this.grupo, required this.esVendido});
  @override
  Widget build(BuildContext context) {
    final moneda = NumberFormat.simpleCurrency(decimalDigits: 0);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    final textColor = esVendido ? Colors.grey : (isDark ? Colors.white : Colors.black87);
    final double opacity = esVendido ? 0.6 : 1.0;

    return FadeInUp(
      duration: Duration(milliseconds: 200),
      child: GestureDetector(
        onTap: () {
            HapticFeedback.lightImpact(); 
            Navigator.push(context, MaterialPageRoute(builder: (_) => DetalleTelefonoScreen(grupoId: grupo.id, grupo: grupo, telefono: tel)));
        },
        onLongPress: () {
          HapticFeedback.mediumImpact(); 
          if (esVendido) {
            _mostrarOpcionesVendido(context);
          } else {
            _confirmarEliminar(context);
          }
        },
        child: Opacity(
          opacity: opacity,
          child: Container(
            margin: EdgeInsets.only(bottom: 12),
            height: 90,
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: Offset(0, 4))]
            ),
            child: Row(
              children: [
                Container(
                  width: 70, height: double.infinity,
                  margin: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white10 : Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                    image: tel.fotoPath != null 
                      ? DecorationImage(
                          image: FileImage(File(tel.fotoPath!)), 
                          fit: BoxFit.cover,
                          colorFilter: esVendido ? ColorFilter.mode(Colors.grey, BlendMode.saturation) : null
                        ) 
                      : null
                  ),
                  child: tel.fotoPath == null ? Icon(Icons.phone_iphone, color: Colors.grey[400], size: 30) : null,
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 5),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(tel.modelo, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: textColor), maxLines: 1, overflow: TextOverflow.ellipsis),
                        SizedBox(height: 4),
                        Row(
                          children: [
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(color: Colors.grey.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                              child: Text(tel.almacenamiento, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
                            ),
                            SizedBox(width: 8),
                            if(!esVendido) ...[
                              Icon(Icons.battery_std, size: 12, color: _batColor(tel.porcentajeBateria)),
                              SizedBox(width: 2),
                              Text("${tel.porcentajeBateria}%", style: TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.bold)),
                            ] else 
                              Text("VENDIDO", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
                          ],
                        )
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        esVendido ? "VENDIDO" : moneda.format(tel.precioVentaEstimado),
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                          color: esVendido ? Colors.grey : (isDark ? Colors.white : Colors.black)
                        )
                      ),
                      if(esVendido)
                        Text(moneda.format(tel.precioVentaFinal), style: TextStyle(fontSize: 11, color: Colors.grey, decoration: TextDecoration.lineThrough))
                    ],
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _confirmarEliminar(BuildContext context) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: Text("¿Borrar equipo?"),
      content: Text("Esta acción no se puede deshacer."),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text("Cancelar")),
        TextButton(
          onPressed: () {
            Provider.of<InventarioProvider>(context, listen: false).eliminarTelefono(grupo.id, tel.id);
            Navigator.pop(ctx);
          },
          child: Text("ELIMINAR", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold))
        )
      ],
    ));
  }

  void _mostrarOpcionesVendido(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Gestionar Venta", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            SizedBox(height: 20),
            ListTile(
              leading: Container(padding: EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.blueAccent.withOpacity(0.1), shape: BoxShape.circle), child: Icon(Icons.undo, color: Colors.blueAccent)),
              title: Text("Regresar a Stock", style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text("Marcar como no vendido"),
              onTap: () {
                Provider.of<InventarioProvider>(context, listen: false).deshacerVenta(grupo.id, tel.id);
                Navigator.pop(ctx);
              },
            ),
            ListTile(
              leading: Container(padding: EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.red.withOpacity(0.1), shape: BoxShape.circle), child: Icon(Icons.delete_outline, color: Colors.red)),
              title: Text("Eliminar Registro", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
              subtitle: Text("Borrar del historial"),
              onTap: () {
                Navigator.pop(ctx);
                _confirmarEliminar(context);
              },
            ),
            SizedBox(height: 20),
          ],
        ),
      )
    );
  }

  Color _batColor(int p) => p > 85 ? Colors.green : (p > 79 ? Colors.orange : Colors.red);
}

class _ModernSelect extends StatelessWidget {
  final String label; final String? value; final List<String> items; final Function(String?) onChanged; final Color fill; final IconData icon;
  const _ModernSelect(this.label, this.value, this.items, this.onChanged, this.fill, this.icon);
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(15)),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey, size: 20),
          SizedBox(width: 10),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: value,
                hint: Text(label, style: TextStyle(color: Colors.grey)),
                isExpanded: true,
                items: items.map((e) => DropdownMenuItem(value: e, child: Text(e, style: TextStyle(fontWeight: FontWeight.bold)))).toList(),
                onChanged: (v) {
                    HapticFeedback.selectionClick();
                    onChanged(v);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModernInput extends StatelessWidget {
  final TextEditingController ctrl; final String label; final String prefix; final Color fill; final IconData icon; final Color? colorIcon;
  const _ModernInput(this.ctrl, this.label, this.prefix, this.fill, this.icon, {this.colorIcon});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(15)),
      child: TextField(
        controller: ctrl,
        keyboardType: TextInputType.number,
        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        decoration: InputDecoration(
          border: InputBorder.none,
          labelText: label,
          prefixText: prefix + " ",
          icon: Icon(icon, color: colorIcon ?? Colors.grey),
          labelStyle: TextStyle(color: Colors.grey, fontSize: 12)
        ),
      ),
    );
  }
}

class _ProfitChip extends StatelessWidget {
  final int amount; final VoidCallback onTap;
  const _ProfitChip(this.amount, this.onTap);
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(color: Colors.green.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
        child: Text("+\$$amount", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 12)),
      ),
    );
  }
}