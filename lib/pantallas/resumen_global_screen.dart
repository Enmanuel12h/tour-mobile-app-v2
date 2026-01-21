import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart'; // <--- ESTO FALTABA
import 'package:intl/intl.dart';
import '../providers/inventario_provider.dart';
import '../modelos/telefono_modelo.dart';

class ResumenGlobalScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final inventario = Provider.of<InventarioProvider>(context);
    final moneda = NumberFormat.simpleCurrency(decimalDigits: 0);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // --- 1. CÁLCULOS GENERALES ---
    double totalInvertido = 0;
    double totalRecuperado = 0;
    List<Map<String, dynamic>> ultimasVentas = [];

    // --- 2. CÁLCULOS MENSUALES (HISTORIAL) ---
    Map<String, Map<String, dynamic>> historialMensual = {};

    for (var g in inventario.grupos) {
      String keyMes = "${g.fechaRecepcion.year}-${g.fechaRecepcion.month.toString().padLeft(2, '0')}";
      
      if (!historialMensual.containsKey(keyMes)) {
        historialMensual[keyMes] = {
          'ganancia': 0.0,
          'cantidad': 0,
          'fecha': g.fechaRecepcion
        };
      }

      totalInvertido += g.gastosEnvioTotal;

      for (var t in g.listaTelefonos) {
        totalInvertido += (t.precioCompra + t.gastoIndividual);
        
        if (t.vendido) {
          totalRecuperado += (t.precioVentaFinal ?? 0);
          double costo = t.precioCompra + t.gastoIndividual + g.costoEnvioPorTelefono;
          double ganancia = (t.precioVentaFinal ?? 0) - costo;

          ultimasVentas.add({'t': t, 'ganancia': ganancia});
          historialMensual[keyMes]!['ganancia'] += ganancia;
          historialMensual[keyMes]!['cantidad'] += 1;
        }
      }
    }

    double gananciaTotal = totalRecuperado - totalInvertido;
    ultimasVentas = ultimasVentas.reversed.toList();
    
    List<String> mesesOrdenados = historialMensual.keys.toList()
      ..sort((a, b) => b.compareTo(a));

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text("Finanzas Generales", style: TextStyle(fontWeight: FontWeight.bold)), 
        elevation: 0, 
        backgroundColor: Colors.transparent
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(25),
        physics: BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Ganancia Neta Real", style: TextStyle(color: Colors.grey, fontSize: 14)),
            Text(
              moneda.format(gananciaTotal), 
              style: TextStyle(
                fontSize: 48, 
                fontWeight: FontWeight.w900, 
                color: gananciaTotal >= 0 ? Colors.green : Colors.red, 
                letterSpacing: -2
              )
            ),
            SizedBox(height: 30),

            Row(
              children: [
                _MetricItem("Inversión Total", totalInvertido, Colors.orange, context),
                SizedBox(width: 20),
                _MetricItem("Ventas Totales", totalRecuperado, Colors.blue, context),
              ],
            ),
            
            SizedBox(height: 40),

            Text("HISTORIAL MENSUAL", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1, color: Colors.grey)),
            SizedBox(height: 15),

            if (mesesOrdenados.isEmpty)
              Text("Aún no hay actividad mensual.", style: TextStyle(color: Colors.grey))
            else
              ...mesesOrdenados.map((key) {
                final datos = historialMensual[key]!;
                final double gananciaMes = datos['ganancia'];
                final int cantidad = datos['cantidad'];
                final DateTime fecha = datos['fecha'];
                final nombreMes = _nombreMes(fecha.month);

                return FadeInUp(
                  duration: Duration(milliseconds: 200),
                  child: Container(
                    margin: EdgeInsets.only(bottom: 12),
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)]
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: isDark ? Colors.white10 : Colors.grey[100],
                                borderRadius: BorderRadius.circular(12)
                              ),
                              child: Icon(Icons.calendar_today, size: 20, color: isDark ? Colors.white : Colors.black),
                            ),
                            SizedBox(width: 15),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("$nombreMes ${fecha.year}", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                Text("$cantidad ventas", style: TextStyle(color: Colors.grey, fontSize: 12)),
                              ],
                            ),
                          ],
                        ),
                        Text(
                          gananciaMes >= 0 ? "+${moneda.format(gananciaMes)}" : moneda.format(gananciaMes),
                          style: TextStyle(
                            fontSize: 18, 
                            fontWeight: FontWeight.bold, 
                            color: gananciaMes >= 0 ? Colors.green : Colors.red
                          )
                        )
                      ],
                    ),
                  ),
                );
              }).toList(),

            SizedBox(height: 40),
            
            Text("ÚLTIMAS VENTAS", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1, color: Colors.grey)),
            SizedBox(height: 15),

            if (ultimasVentas.isEmpty) 
              Text("No hay ventas registradas.", style: TextStyle(color: Colors.grey))
            else 
              ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: ultimasVentas.length > 5 ? 5 : ultimasVentas.length, 
                itemBuilder: (ctx, i) {
                  final t = ultimasVentas[i]['t'] as Telefono;
                  final g = ultimasVentas[i]['ganancia'] as double;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(t.modelo, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                            Text("Venta: ${moneda.format(t.precioVentaFinal)}", style: TextStyle(color: Colors.grey, fontSize: 12)),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(g >= 0 ? "+${moneda.format(g)}" : moneda.format(g), style: TextStyle(fontWeight: FontWeight.bold, color: g >= 0 ? Colors.green : Colors.red, fontSize: 15)),
                            Text("Ganancia", style: TextStyle(color: Colors.grey, fontSize: 10)),
                          ],
                        )
                      ],
                    ),
                  );
                },
              ),
              
            SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _MetricItem(String label, double value, Color color, BuildContext context) {
    final moneda = NumberFormat.simpleCurrency(decimalDigits: 0);
    return Expanded(
      child: Container(
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(20)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(fontSize: 12, color: Colors.grey)),
            SizedBox(height: 5),
            Text(moneda.format(value), style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ),
    );
  }

  String _nombreMes(int mes) {
    const meses = ["Enero", "Febrero", "Marzo", "Abril", "Mayo", "Junio", "Julio", "Agosto", "Septiembre", "Octubre", "Noviembre", "Diciembre"];
    return meses[mes - 1];
  }
}