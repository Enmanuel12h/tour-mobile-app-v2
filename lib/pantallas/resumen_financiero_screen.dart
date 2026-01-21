import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/inventario_provider.dart';
import '../modelos/telefono_modelo.dart';

class ResumenFinancieroScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final inventario = Provider.of<InventarioProvider>(context);
    final moneda = NumberFormat.simpleCurrency();

    // 1. CÁLCULOS GLOBALES
    double inversionTotal = 0;
    double gananciaTotal = 0;
    double valorInventarioActual = 0;
    
    // Lista para el historial
    List<Map<String, dynamic>> historialVentas = [];

    for (var grupo in inventario.grupos) {
      inversionTotal += grupo.inversionTotal;
      gananciaTotal += grupo.gananciaNeta;
      
      for (var tel in grupo.listaTelefonos) {
        if (!tel.vendido) {
          // Sumar al valor de inventario actual (Costo + Gasto Individual + Envío prorrateado)
          valorInventarioActual += (tel.precioCompra + tel.gastoIndividual + grupo.costoEnvioPorTelefono);
        } else {
          // Agregar al historial de ventas
          historialVentas.add({
            'tel': tel,
            'grupo': grupo.nombre,
            'ganancia': (tel.precioVentaFinal ?? 0) - (tel.precioCompra + tel.gastoIndividual + grupo.costoEnvioPorTelefono)
          });
        }
      }
    }

    // Ordenar historial (más reciente arriba - usaremos fechaIngreso como referencia si no hay fechaVenta exacta)
    historialVentas = _invertirLista(historialVentas);

    return Scaffold(
      appBar: AppBar(
        title: Text("Finanzas e Historial", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("RESUMEN GLOBAL", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.indigo)),
            SizedBox(height: 10),
            
            // TARJETAS DE RESUMEN
            Row(
              children: [
                Expanded(child: _CardResumen("Ganancia Neta", moneda.format(gananciaTotal), Colors.green, Icons.monetization_on)),
                SizedBox(width: 10),
                Expanded(child: _CardResumen("Inversión Total", moneda.format(inversionTotal), Colors.orange, Icons.trending_up)),
              ],
            ),
            SizedBox(height: 10),
            _CardResumen("Valor Inventario Actual (Stock)", moneda.format(valorInventarioActual), Colors.blueGrey, Icons.inventory),

            SizedBox(height: 30),
            Text("HISTORIAL DE VENTAS", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.indigo)),
            SizedBox(height: 10),

            // LISTA DE HISTORIAL
            historialVentas.isEmpty 
              ? Center(child: Padding(padding: EdgeInsets.all(20), child: Text("Aún no hay ventas registradas")))
              : ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: historialVentas.length,
                  itemBuilder: (ctx, i) {
                    final item = historialVentas[i];
                    final Telefono t = item['tel'];
                    final double ganancia = item['ganancia'];
                    
                    return Card(
                      margin: EdgeInsets.only(bottom: 10),
                      elevation: 2,
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.green[100],
                          child: Icon(Icons.check, color: Colors.green),
                        ),
                        title: Text("${t.marca} ${t.modelo}"),
                        subtitle: Text("Lote: ${item['grupo']} | Vendido a: ${moneda.format(t.precioVentaFinal)}"),
                        trailing: Text(
                          "+ ${moneda.format(ganancia)}",
                          style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                      ),
                    );
                  },
                )
          ],
        ),
      ),
    );
  }

  List<T> _invertirLista<T>(List<T> lista) {
    return lista.reversed.toList();
  }

  Widget _CardResumen(String titulo, String valor, Color color, IconData icon) {
    return Container(
      padding: EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.2), blurRadius: 5, offset: Offset(0, 3))]
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 30),
          SizedBox(height: 10),
          Text(titulo, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
          Text(valor, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 20)),
        ],
      ),
    );
  }
}