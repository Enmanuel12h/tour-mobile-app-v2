import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:animate_do/animate_do.dart';
import '../modelos/telefono_modelo.dart';
import '../providers/inventario_provider.dart';
import '../utils/pdf_generator.dart';

class DetalleTelefonoScreen extends StatelessWidget {
  final String grupoId;
  final GrupoVenta grupo;
  final Telefono telefono;

  const DetalleTelefonoScreen({
    super.key, 
    required this.grupoId, 
    required this.grupo, 
    required this.telefono
  });

  @override
  Widget build(BuildContext context) {
    final inventario = Provider.of<InventarioProvider>(context); 
    
    // Sincronización de datos
    final t = inventario.grupos
        .firstWhere((g) => g.id == grupoId)
        .listaTelefonos
        .firstWhere((tel) => tel.id == telefono.id, orElse: () => telefono);
        
    final moneda = NumberFormat.simpleCurrency(decimalDigits: 0);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // --- CÁLCULOS CLAVE ---
    final costoEnvio = grupo.costoEnvioPorTelefono;
    final costoTotal = t.precioCompra + t.gastoIndividual + costoEnvio;
    final gananciaProyectada = t.precioVentaEstimado - costoTotal;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: CircleAvatar(
            backgroundColor: Colors.black45,
            child: BackButton(color: Colors.white),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 15),
            child: CircleAvatar(
              backgroundColor: Colors.indigoAccent,
              child: IconButton(
                icon: Icon(Icons.ios_share, color: Colors.white, size: 20),
                onPressed: () => _compartirFormatoVenta(t),
                tooltip: "Copiar Texto Venta",
              ),
            ),
          )
        ],
      ),
      body: SingleChildScrollView(
        physics: BouncingScrollPhysics(),
        child: Column(
          children: [
            // 1. IMAGEN DE FONDO
            Stack(
              alignment: Alignment.bottomLeft,
              children: [
                Container(
                  height: 400,
                  width: double.infinity,
                  color: isDark ? Colors.grey[900] : Colors.grey[200],
                  child: t.fotoPath != null 
                      ? Image.file(File(t.fotoPath!), fit: BoxFit.cover) 
                      : Center(child: Icon(Icons.phone_iphone, size: 120, color: Colors.grey[400])),
                ),
                Container(
                  height: 400,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Theme.of(context).scaffoldBackgroundColor],
                      stops: [0.5, 1.0]
                    )
                  ),
                ),
                
                // TITULO Y ESTADO
                Padding(
                  padding: const EdgeInsets.all(25.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: t.vendido ? Colors.green : Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)]
                        ),
                        child: Text(
                          t.vendido ? "VENDIDO" : "DISPONIBLE",
                          style: TextStyle(
                            color: t.vendido ? Colors.white : Colors.black, 
                            fontWeight: FontWeight.w900, 
                            fontSize: 10,
                            letterSpacing: 1.2
                          ),
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(t.modelo, style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, height: 1.1)),
                      Text(t.almacenamiento, style: TextStyle(fontSize: 20, color: Colors.grey, fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
              ],
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  
                  // 2. PRECIO HERO + COSTO REAL (MODIFICADO)
                  if(!t.vendido)
                    FadeInUp(
                      duration: Duration(milliseconds: 300),
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: [Colors.indigoAccent, Colors.blueAccent]),
                          borderRadius: BorderRadius.circular(25),
                          boxShadow: [BoxShadow(color: Colors.blueAccent.withOpacity(0.4), blurRadius: 15, offset: Offset(0, 8))]
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("PRECIO DE VENTA", style: TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                                Row(
                                  children: [
                                    Text(moneda.format(t.precioVentaEstimado), style: TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: Colors.white)),
                                    SizedBox(width: 5),
                                    GestureDetector(
                                      onTap: () => _editarPrecio(context, t, grupoId),
                                      child: Icon(Icons.edit, size: 18, color: Colors.white54),
                                    )
                                  ],
                                ),
                                // --- AQUÍ ESTÁ EL CAMBIO: COSTO REAL ---
                                Container(
                                  margin: EdgeInsets.only(top: 5), // Corregido: EdgeInsets.only
                                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.black26,
                                    borderRadius: BorderRadius.circular(5)
                                  ),
                                  child: Text(
                                    "Costo Real: ${moneda.format(costoTotal)}", 
                                    style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500)
                                  ),
                                )
                              ],
                            ),
                            // Indicador de Batería CON ICONO
                            _CircularBattery(t.porcentajeBateria, isDark: true), 
                          ],
                        ),
                      ),
                    ),

                  SizedBox(height: 30),

                  // 3. DATOS TÉCNICOS
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _DatoFicha(Icons.sd_storage_outlined, "Espacio", t.almacenamiento),
                      _DatoFicha(Icons.battery_charging_full, "Batería", "${t.porcentajeBateria}%"),
                      _DatoFicha(Icons.check_circle_outline, "Estado", "Impecable"),
                    ],
                  ),

                  SizedBox(height: 30),
                  Divider(color: Colors.grey.withOpacity(0.1)),
                  SizedBox(height: 10),

                  // 4. COSTOS DETALLADOS (EXPANDIBLE)
                  Theme(
                    data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      tilePadding: EdgeInsets.zero,
                      childrenPadding: EdgeInsets.only(bottom: 20),
                      leading: Icon(Icons.account_balance_wallet_outlined, color: Colors.grey),
                      title: Text("Desglose Financiero", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.grey)),
                      trailing: Icon(Icons.keyboard_arrow_down, color: Colors.grey, size: 20),
                      children: [
                        _FilaCosto("Costo Equipo", moneda.format(t.precioCompra)),
                        _FilaCosto("Envío Lote", moneda.format(costoEnvio)),
                        InkWell(
                          onTap: () => _editarGasto(context, t, grupoId),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text("Reparaciones / Extras", style: TextStyle(color: Colors.orange)),
                                Row(children: [
                                  Text(moneda.format(t.gastoIndividual), style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
                                  SizedBox(width: 5),
                                  Icon(Icons.edit, size: 12, color: Colors.orange)
                                ]),
                              ],
                            ),
                          ),
                        ),
                        Divider(color: Colors.grey.withOpacity(0.2)),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("GANANCIA PROYECTADA", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.green)),
                            Text(moneda.format(gananciaProyectada), style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                          ],
                        )
                      ],
                    ),
                  ),

                  SizedBox(height: 20),

                  // 5. BOTÓN PRINCIPAL
                  if(!t.vendido)
                    FadeInUp(
                      delay: Duration(milliseconds: 100),
                      child: SizedBox(
                        width: double.infinity,
                        height: 60,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isDark ? Colors.white : Colors.black,
                            foregroundColor: isDark ? Colors.black : Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))
                          ),
                          onPressed: () => _dialogoVenta(context, t, grupoId),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text("Marcar como Vendido", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                              SizedBox(width: 10),
                              Icon(Icons.arrow_forward_rounded)
                            ],
                          ),
                        ),
                      ),
                    )
                  else
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: Icon(Icons.picture_as_pdf_outlined),
                            label: Text("Ver Recibo"),
                            onPressed: () => PdfGenerator.verRecibo(t),
                            style: OutlinedButton.styleFrom(padding: EdgeInsets.symmetric(vertical: 18), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                          ),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: Icon(Icons.share_outlined),
                            label: Text("Enviar"),
                            onPressed: () => PdfGenerator.enviarRecibo(t),
                            style: OutlinedButton.styleFrom(padding: EdgeInsets.symmetric(vertical: 18), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                          ),
                        ),
                      ],
                    ),
                    
                  SizedBox(height: 50),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- WIDGETS DISEÑO ---
  
  Widget _CircularBattery(int porcentaje, {bool isDark = false}) {
    Color color = porcentaje > 85 ? Colors.greenAccent : (porcentaje > 79 ? Colors.orangeAccent : Colors.redAccent);
    return Container(
      width: 55, height: 55,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: porcentaje / 100,
            backgroundColor: Colors.white24,
            color: color,
            strokeWidth: 4,
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.battery_full, size: 12, color: Colors.white70), // ICONO DE BATERÍA AGREGADO
              Text("$porcentaje%", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10, color: Colors.white)),
            ],
          )
        ],
      ),
    );
  }

  Widget _DatoFicha(IconData icon, String label, String value) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(10),
          decoration: BoxDecoration(color: Colors.grey.withOpacity(0.1), shape: BoxShape.circle),
          child: Icon(icon, size: 20, color: Colors.grey),
        ),
        SizedBox(height: 5),
        Text(label, style: TextStyle(fontSize: 10, color: Colors.grey)),
        Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
      ],
    );
  }

  Widget _FilaCosto(String label, String val) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey)),
          Text(val, style: TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  // --- COMPARTIR ---
  void _compartirFormatoVenta(Telefono t) {
    String precio = t.precioVentaEstimado > 0 
      ? NumberFormat.simpleCurrency(decimalDigits: 0).format(t.precioVentaEstimado) 
      : "Consultar";

    final String texto = """
📱 ${t.modelo} – ${t.almacenamiento}

✅ Liberado de fábrica
✅ Batería original al ${t.porcentajeBateria}%
✅ Sin piezas cambiadas
✅ Nunca reparado
✅ Sin detalles
✅ Impecable
✅ Listo para cualquier prueba

📌 Solo vendo
💰 Precio: $precio
""";
    
    Share.share(texto);
  }

  // --- DIÁLOGOS ---
  void _editarGasto(BuildContext context, Telefono t, String grupoId) {
    final ctrl = TextEditingController(text: t.gastoIndividual.toStringAsFixed(0));
    showDialog(context: context, builder: (ctx) => AlertDialog(title: Text("Costos Extra"), content: TextField(controller: ctrl, keyboardType: TextInputType.number, autofocus: true, decoration: InputDecoration(prefixText: "\$ ")), actions: [ElevatedButton(onPressed: (){ Provider.of<InventarioProvider>(context, listen: false).actualizarGastoIndividual(grupoId, t.id, double.tryParse(ctrl.text)??0); Navigator.pop(ctx);}, child: Text("Guardar"))]));
  }

  void _editarPrecio(BuildContext context, Telefono t, String grupoId) {
    final ctrl = TextEditingController(text: t.precioVentaEstimado.toStringAsFixed(0));
    showDialog(context: context, builder: (ctx) => AlertDialog(title: Text("Precio Venta"), content: TextField(controller: ctrl, keyboardType: TextInputType.number, autofocus: true, decoration: InputDecoration(prefixText: "\$ ")), actions: [ElevatedButton(onPressed: (){ Provider.of<InventarioProvider>(context, listen: false).actualizarPrecioSugerido(grupoId, t.id, double.tryParse(ctrl.text)??0); Navigator.pop(ctx);}, child: Text("Guardar"))]));
  }

  void _dialogoVenta(BuildContext context, Telefono t, String grupoId) {
    final ctrl = TextEditingController(text: t.precioVentaEstimado.toStringAsFixed(0));
    showDialog(context: context, builder: (ctx) => AlertDialog(title: Text("Cerrar Venta"), content: TextField(controller: ctrl, keyboardType: TextInputType.number, autofocus: true, decoration: InputDecoration(prefixText: "\$ ", labelText: "Monto Final Real")), actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: Text("Cancelar", style: TextStyle(color: Colors.red))), ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.black, foregroundColor: Colors.white), onPressed: () { Provider.of<InventarioProvider>(context, listen: false).venderTelefono(grupoId, t.id, double.tryParse(ctrl.text)??0); Navigator.pop(ctx); }, child: Text("CONFIRMAR"))]));
  }
}