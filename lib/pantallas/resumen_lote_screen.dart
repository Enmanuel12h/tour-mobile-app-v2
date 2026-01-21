// ARCHIVO: lib/pantallas/resumen_lote_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:animate_do/animate_do.dart';
import '../modelos/telefono_modelo.dart';

class ResumenLoteScreen extends StatelessWidget {
  final GrupoVenta grupo;
  const ResumenLoteScreen({super.key, required this.grupo});

  @override
  Widget build(BuildContext context) {
    final moneda = NumberFormat.simpleCurrency(decimalDigits: 0);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // --- 1. CÁLCULOS GENERALES ---
    double inversionEquipos = 0;
    double inversionReparaciones = 0;
    double ventasTotales = 0;
    int vendidosCount = 0;
    
    // Calculamos el costo de envío por unidad para ser exactos en el historial
    double costoEnvioUnitario = grupo.listaTelefonos.isNotEmpty 
        ? grupo.gastosEnvioTotal / grupo.listaTelefonos.length 
        : 0;

    // Lista solo de vendidos para el historial
    List<Telefono> listaVendidos = [];

    for(var t in grupo.listaTelefonos) {
      inversionEquipos += t.precioCompra;
      inversionReparaciones += t.gastoIndividual;
      if(t.vendido) {
        ventasTotales += (t.precioVentaFinal ?? 0);
        vendidosCount++;
        listaVendidos.add(t);
      }
    }

    final double costoEnvioTotal = grupo.gastosEnvioTotal;
    final double inversionTotal = inversionEquipos + inversionReparaciones + costoEnvioTotal;
    final double balance = ventasTotales - inversionTotal;
    
    double porcentajeRecuperado = inversionTotal == 0 ? 0 : (ventasTotales / inversionTotal);
    if (porcentajeRecuperado > 1.0) porcentajeRecuperado = 1.0;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(grupo.nombre.toUpperCase(), style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: BackButton(color: isDark ? Colors.white : Colors.black),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(25, 10, 25, 50),
        physics: BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            
            // --- 2. TARJETA HERO BALANCE ---
            FadeInDown(
              duration: Duration(milliseconds: 400),
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(vertical: 35, horizontal: 20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: balance >= 0 
                      ? [Color(0xFF00b09b), Color(0xFF96c93d)] // Verde
                      : [Color(0xFFee0979), Color(0xFFff6a00)], // Rojo
                    begin: Alignment.topLeft, end: Alignment.bottomRight
                  ),
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: (balance >= 0 ? Colors.green : Colors.red).withOpacity(0.4),
                      blurRadius: 25,
                      offset: Offset(0, 10)
                    )
                  ]
                ),
                child: Column(
                  children: [
                    Text("BALANCE NETO (GANANCIA)", style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 3)),
                    SizedBox(height: 10),
                    Text(moneda.format(balance), style: TextStyle(color: Colors.white, fontSize: 48, fontWeight: FontWeight.w900, letterSpacing: -2)),
                    SizedBox(height: 15),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 15, vertical: 6),
                      decoration: BoxDecoration(color: Colors.black12, borderRadius: BorderRadius.circular(20)),
                      child: Text(balance >= 0 ? "PROFIT" : "RECUPERANDO...", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1)),
                    )
                  ],
                ),
              ),
            ),

            SizedBox(height: 40),

            // --- 3. BARRA ROI ---
            FadeInUp(
              delay: Duration(milliseconds: 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Retorno de Inversión", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 13)),
                      Text("${(porcentajeRecuperado * 100).toStringAsFixed(0)}%", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                    ],
                  ),
                  SizedBox(height: 12),
                  Stack(
                    children: [
                      Container(height: 12, width: double.infinity, decoration: BoxDecoration(color: Colors.grey.withOpacity(0.1), borderRadius: BorderRadius.circular(10))),
                      AnimatedContainer(
                        duration: Duration(seconds: 1),
                        height: 12,
                        width: MediaQuery.of(context).size.width * 0.8 * porcentajeRecuperado,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: [Colors.blueAccent, Colors.purpleAccent]),
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [BoxShadow(color: Colors.blueAccent.withOpacity(0.3), blurRadius: 10)]
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            SizedBox(height: 40),

            // --- 4. RESUMEN GLOBAL ---
            Text("TOTALES DEL LOTE", style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 1.5)),
            SizedBox(height: 15),

            FadeInUp(
              delay: Duration(milliseconds: 200),
              child: Container(
                padding: EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20, offset: Offset(0, 5))],
                  border: Border.all(color: Colors.grey.withOpacity(0.05))
                ),
                child: Column(
                  children: [
                    _DetailRow(Icons.arrow_upward_rounded, "Total Recaudado", moneda.format(ventasTotales), Colors.green, isBold: true),
                    Padding(padding: EdgeInsets.symmetric(vertical: 15), child: Divider(color: Colors.grey.withOpacity(0.1))),
                    _DetailRow(Icons.account_balance_wallet_outlined, "Inversión Total", "- ${moneda.format(inversionTotal)}", Colors.redAccent),
                  ],
                ),
              ),
            ),

            SizedBox(height: 40),

            // --- 5. HISTORIAL DETALLADO DE VENTAS ---
            if (listaVendidos.isNotEmpty) ...[
              Text("HISTORIAL DE VENTAS", style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 1.5)),
              SizedBox(height: 15),
              
              ...listaVendidos.map((t) {
                // Cálculos individuales por teléfono
                double costoRealEsteTel = t.precioCompra + t.gastoIndividual + costoEnvioUnitario;
                double ventaEsteTel = t.precioVentaFinal ?? 0;
                double gananciaEsteTel = ventaEsteTel - costoRealEsteTel;

                return FadeInUp(
                  delay: Duration(milliseconds: 300),
                  child: Container(
                    margin: EdgeInsets.only(bottom: 15),
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: Offset(0, 4))],
                      border: Border.all(color: gananciaEsteTel >= 0 ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1))
                    ),
                    child: Column(
                      children: [
                        // Encabezado Tarjeta
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(t.modelo, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            ),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: gananciaEsteTel >= 0 ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10)
                              ),
                              child: Text(
                                gananciaEsteTel >= 0 ? "+${moneda.format(gananciaEsteTel)}" : moneda.format(gananciaEsteTel),
                                style: TextStyle(fontWeight: FontWeight.w900, color: gananciaEsteTel >= 0 ? Colors.green : Colors.red)
                              ),
                            )
                          ],
                        ),
                        SizedBox(height: 15),
                        Divider(height: 1, color: Colors.grey.withOpacity(0.1)),
                        SizedBox(height: 15),
                        
                        // Datos Numéricos
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _MiniDato("Costo Real", moneda.format(costoRealEsteTel), Colors.grey),
                            Icon(Icons.arrow_forward, size: 12, color: Colors.grey),
                            _MiniDato("Venta Final", moneda.format(ventaEsteTel), isDark ? Colors.white : Colors.black),
                          ],
                        )
                      ],
                    ),
                  ),
                );
              }).toList(),
            ] else ...[
               Center(
                 child: Text("Aún no hay ventas registradas en este lote.", style: TextStyle(color: Colors.grey)),
               ) 
            ],

            SizedBox(height: 30),

            // --- 6. RESUMEN DE INVENTARIO (Aquí estaba el error) ---
            FadeInUp(
              delay: Duration(milliseconds: 300),
              child: Row(
                children: [
                  _StatCard("Total", "${grupo.listaTelefonos.length}", Colors.blue, context),
                  SizedBox(width: 15),
                  _StatCard("Vendidos", "$vendidosCount", Colors.green, context),
                  SizedBox(width: 15),
                  _StatCard("Stock", "${grupo.listaTelefonos.length - vendidosCount}", Colors.orange, context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- WIDGETS AUXILIARES ---
  
  Widget _DetailRow(IconData icon, String label, String value, Color color, {bool isBold = false}) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, size: 16, color: color),
        ),
        SizedBox(width: 15),
        Text(label, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.w500, fontSize: 14)),
        Spacer(),
        Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: color)),
      ],
    );
  }

  Widget _MiniDato(String label, String value, Color colorValue) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 10, color: Colors.grey)),
        SizedBox(height: 2),
        Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: colorValue)),
      ],
    );
  }

  // Se añade el context aquí para poder usar Theme.of(context)
  Widget _StatCard(String label, String value, Color color, BuildContext context) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor, 
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.2)),
          boxShadow: [BoxShadow(color: color.withOpacity(0.05), blurRadius: 10)]
        ),
        child: Column(
          children: [
            Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: color)),
            SizedBox(height: 5),
            Text(label.toUpperCase(), style: TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold, letterSpacing: 1)),
          ],
        ),
      ),
    );
  }
}