import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../modelos/telefono_modelo.dart';

class InventarioProvider with ChangeNotifier {
  List<GrupoVenta> _grupos = [];
  List<GrupoVenta> get grupos => _grupos;

  bool _isDark = true;
  bool get isDark => _isDark;

  // --- BASE DE DATOS MAESTRA ---
  Map<String, Map<String, List<String>>> datosMaestros = {
    "iPhone": {
      "iPhone 18": ["Normal", "Plus", "Pro", "Pro Max", "Ultra"],
      "iPhone 17": ["Normal", "Plus", "Pro", "Pro Max", "Slim"],
      "iPhone 16": ["Normal", "Plus", "Pro", "Pro Max"],
      "iPhone 15": ["Normal", "Plus", "Pro", "Pro Max"],
      "iPhone 14": ["Normal", "Plus", "Pro", "Pro Max"],
      "iPhone 13": ["Normal", "Mini", "Pro", "Pro Max"],
      "iPhone 12": ["Normal", "Mini", "Pro", "Pro Max"],
      "iPhone 11": ["Normal", "Pro", "Pro Max"],
      "iPhone XS": ["Normal", "Max"],
      "iPhone XR": ["Normal"],
      "iPhone X": ["Normal"],
      "iPhone SE": ["2da Gen", "3ra Gen"],
    },
    "iPad": {
      "iPad Pro": ["11\" (M4)", "13\" (M4)", "11\" (M2)", "12.9\" (M2)"],
      "iPad Air": ["11\" (M2)", "13\" (M2)", "10.9\" (5ta Gen)"],
      "iPad": ["10ma Gen", "9na Gen"],
      "iPad Mini": ["6ta Gen", "A17 Pro"]
    },
    "Mac": {
      "MacBook Air": ["13\" M3", "15\" M3", "13\" M2", "13\" M1"],
      "MacBook Pro": ["14\" M3", "16\" M3", "14\" M3 Pro/Max", "16\" M3 Pro/Max"],
      "iMac": ["24\" M3", "24\" M1"],
      "Mac Mini": ["M2", "M2 Pro"]
    },
    "Watch": {
      "Ultra": ["Ultra 2", "Ultra 1"],
      "Series 10": ["42mm", "46mm"],
      "Series 9": ["41mm", "45mm"],
      "Series 8": ["41mm", "45mm"],
      "SE": ["40mm", "44mm"]
    },
    "AirPods": {
      "AirPods Pro": ["2da Gen (USB-C)", "2da Gen (Lightning)", "1ra Gen"],
      "AirPods": ["4 (ANC)", "4 (Normal)", "3ra Gen", "2da Gen"],
      "AirPods Max": ["USB-C", "Lightning"]
    }
  };

  InventarioProvider() {
    cargarDatos();
  }

  void toggleTheme() {
    _isDark = !_isDark;
    guardarTema();
    notifyListeners();
  }

  Future<void> guardarTema() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_dark_mode', _isDark);
  }

  // --- MÉTODOS DE GESTIÓN ---
  void agregarModeloGlobal(String categoria, String nuevoModelo) {
    if (datosMaestros.containsKey(categoria)) {
      if (!datosMaestros[categoria]!.containsKey(nuevoModelo)) {
        datosMaestros[categoria]![nuevoModelo] = [];
        notifyListeners();
      }
    }
  }

  void eliminarModeloGlobal(String categoria, String modelo) {
    if (datosMaestros.containsKey(categoria)) {
      datosMaestros[categoria]!.remove(modelo);
      notifyListeners();
    }
  }

  void agregarVersionGlobal(String categoria, String version) {
    if (datosMaestros.containsKey(categoria)) {
      datosMaestros[categoria]!.forEach((key, lista) {
        if (!lista.contains(version)) lista.add(version);
      });
      notifyListeners();
    }
  }

  void eliminarVersionGlobal(String categoria, String version) {
    if (datosMaestros.containsKey(categoria)) {
      datosMaestros[categoria]!.forEach((key, lista) {
        lista.remove(version);
      });
      notifyListeners();
    }
  }

  List<String> obtenerModelos(String categoria) {
    if (datosMaestros.containsKey(categoria)) {
      return datosMaestros[categoria]!.keys.toList();
    }
    return [];
  }

  List<String> obtenerVersiones(String categoria, String modelo) {
    if (datosMaestros.containsKey(categoria) && datosMaestros[categoria]!.containsKey(modelo)) {
      return datosMaestros[categoria]![modelo]!;
    }
    return [];
  }

  // --- PERSISTENCIA ---
  Future<void> cargarDatos() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey('is_dark_mode')) {
      _isDark = prefs.getBool('is_dark_mode') ?? true;
    }
    final String? datosGuardados = prefs.getString('inventario_data');
    if (datosGuardados != null) {
      final List<dynamic> datosDecodificados = json.decode(datosGuardados);
      _grupos = datosDecodificados.map((item) => GrupoVenta.fromMap(item)).toList();
    }
    notifyListeners();
  }

  Future<void> guardarDatos() async {
    final prefs = await SharedPreferences.getInstance();
    final String datosCodificados = json.encode(_grupos.map((g) => g.toMap()).toList());
    await prefs.setString('inventario_data', datosCodificados);
  }

  void crearGrupo(String nombre, double gastosEnvio, DateTime fecha) {
    _grupos.add(GrupoVenta(nombre: nombre, gastosEnvioTotal: gastosEnvio, fechaRecepcion: fecha));
    guardarDatos();
    notifyListeners();
  }

  void eliminarGrupo(String grupoId) {
    _grupos.removeWhere((g) => g.id == grupoId);
    guardarDatos();
    notifyListeners();
  }

  void agregarTelefono(String grupoId, Telefono telefono) {
    final index = _grupos.indexWhere((g) => g.id == grupoId);
    if (index != -1) {
      _grupos[index].listaTelefonos.add(telefono);
      guardarDatos();
      notifyListeners();
    }
  }

  void eliminarTelefono(String grupoId, String telefonoId) {
    final index = _grupos.indexWhere((g) => g.id == grupoId);
    if (index != -1) {
      _grupos[index].listaTelefonos.removeWhere((t) => t.id == telefonoId);
      guardarDatos();
      notifyListeners();
    }
  }

  void venderTelefono(String grupoId, String telefonoId, double precioFinal) {
    final gIndex = _grupos.indexWhere((g) => g.id == grupoId);
    if (gIndex != -1) {
      final tIndex = _grupos[gIndex].listaTelefonos.indexWhere((t) => t.id == telefonoId);
      if (tIndex != -1) {
        _grupos[gIndex].listaTelefonos[tIndex].vendido = true;
        _grupos[gIndex].listaTelefonos[tIndex].precioVentaFinal = precioFinal;
        guardarDatos(); 
        notifyListeners();
      }
    }
  }

  // --- NUEVO: DESHACER VENTA ---
  void deshacerVenta(String grupoId, String telefonoId) {
    final gIndex = _grupos.indexWhere((g) => g.id == grupoId);
    if (gIndex != -1) {
      final tIndex = _grupos[gIndex].listaTelefonos.indexWhere((t) => t.id == telefonoId);
      if (tIndex != -1) {
        _grupos[gIndex].listaTelefonos[tIndex].vendido = false;
        _grupos[gIndex].listaTelefonos[tIndex].precioVentaFinal = null;
        guardarDatos(); 
        notifyListeners();
      }
    }
  }

  void actualizarGastoIndividual(String grupoId, String telefonoId, double nuevoGasto) {
     final gIndex = _grupos.indexWhere((g) => g.id == grupoId);
    if (gIndex != -1) {
      final tIndex = _grupos[gIndex].listaTelefonos.indexWhere((t) => t.id == telefonoId);
      if (tIndex != -1) {
        _grupos[gIndex].listaTelefonos[tIndex].gastoIndividual = nuevoGasto;
        guardarDatos();
        notifyListeners();
      }
    }
  }

  void actualizarPrecioSugerido(String grupoId, String telefonoId, double nuevoPrecio) {
    final gIndex = _grupos.indexWhere((g) => g.id == grupoId);
    if (gIndex != -1) {
      final tIndex = _grupos[gIndex].listaTelefonos.indexWhere((t) => t.id == telefonoId);
      if (tIndex != -1) {
        _grupos[gIndex].listaTelefonos[tIndex].precioVentaEstimado = nuevoPrecio;
        guardarDatos();
        notifyListeners();
      }
    }
  }
}