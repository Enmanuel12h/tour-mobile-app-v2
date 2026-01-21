import 'package:uuid/uuid.dart';

class Telefono {
  final String id;
  String marca;
  String modelo;
  String almacenamiento;
  String color; // <--- NUEVO CAMPO
  int porcentajeBateria;
  double precioCompra;
  double gastoIndividual;
  double precioVentaEstimado;
  double? precioVentaFinal;
  String? fotoPath;
  DateTime fechaIngreso;
  bool vendido;

  Telefono({
    String? id,
    required this.marca,
    required this.modelo,
    this.almacenamiento = "",
    this.color = "", // <--- Inicializar
    required this.porcentajeBateria,
    required this.precioCompra,
    required this.precioVentaEstimado,
    this.gastoIndividual = 0.0,
    this.fotoPath,
    this.vendido = false,
    this.precioVentaFinal,
    DateTime? fechaIngreso,
  }) : id = id ?? const Uuid().v4(), 
       fechaIngreso = fechaIngreso ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'marca': marca,
      'modelo': modelo,
      'almacenamiento': almacenamiento,
      'color': color, // <--- Guardar
      'porcentajeBateria': porcentajeBateria,
      'precioCompra': precioCompra,
      'gastoIndividual': gastoIndividual,
      'precioVentaEstimado': precioVentaEstimado,
      'precioVentaFinal': precioVentaFinal,
      'fotoPath': fotoPath,
      'fechaIngreso': fechaIngreso.toIso8601String(),
      'vendido': vendido,
    };
  }

  factory Telefono.fromMap(Map<String, dynamic> map) {
    return Telefono(
      id: map['id'],
      marca: map['marca'],
      modelo: map['modelo'],
      almacenamiento: map['almacenamiento'] ?? '',
      color: map['color'] ?? 'N/A', // <--- Cargar
      porcentajeBateria: map['porcentajeBateria'],
      precioCompra: map['precioCompra'],
      gastoIndividual: map['gastoIndividual'] ?? 0.0,
      precioVentaEstimado: map['precioVentaEstimado'],
      precioVentaFinal: map['precioVentaFinal'],
      fotoPath: map['fotoPath'],
      vendido: map['vendido'] ?? false,
      fechaIngreso: DateTime.parse(map['fechaIngreso']),
    );
  }
}

// (La clase GrupoVenta se queda igual, no hace falta pegarla de nuevo si ya la tienes bien)
class GrupoVenta {
  final String id;
  String nombre;
  List<Telefono> listaTelefonos;
  double gastosEnvioTotal; 
  DateTime fechaRecepcion; 

  GrupoVenta({
    String? id, 
    required this.nombre, 
    this.gastosEnvioTotal = 0.0,
    required this.fechaRecepcion,
    List<Telefono>? listaTelefonos
  }) : id = id ?? const Uuid().v4(),
       listaTelefonos = listaTelefonos ?? [];

  double get costoEnvioPorTelefono {
    if (listaTelefonos.isEmpty) return 0;
    return gastosEnvioTotal / listaTelefonos.length;
  }

  double costoTotalUnitario(Telefono t) {
    return t.precioCompra + t.gastoIndividual + costoEnvioPorTelefono;
  }

  double get inversionTotal => listaTelefonos.fold(0.0, (sum, t) => sum + costoTotalUnitario(t));
  double get ventasTotales => listaTelefonos.where((t) => t.vendido).fold(0.0, (sum, t) => sum + (t.precioVentaFinal ?? 0));
  double get gananciaNeta => ventasTotales - inversionTotal;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'gastosEnvioTotal': gastosEnvioTotal,
      'fechaRecepcion': fechaRecepcion.toIso8601String(),
      'listaTelefonos': listaTelefonos.map((t) => t.toMap()).toList(),
    };
  }

  factory GrupoVenta.fromMap(Map<String, dynamic> map) {
    return GrupoVenta(
      id: map['id'],
      nombre: map['nombre'],
      gastosEnvioTotal: map['gastosEnvioTotal'] ?? 0.0,
      fechaRecepcion: DateTime.parse(map['fechaRecepcion'] ?? DateTime.now().toIso8601String()),
      listaTelefonos: List<Telefono>.from((map['listaTelefonos'] as List).map((x) => Telefono.fromMap(x))),
    );
  }
}