import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:proformas/models/detallecompra.dart';
import 'package:proformas/models/proveedor.dart';
import 'package:proformas/repositories/comprasrepository.dart';
import 'package:proformas/services/configservice.dart';
import 'package:proformas/services/comprasservice.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ComprasViewModel extends ChangeNotifier{

  final ComprasRepository _compraRepository = ComprasRepository(ComprasService(), ConfigService()); 

  TextEditingController  consecutivoController = TextEditingController();
  bool mostrarProductoEncontrado = false; 
  bool bloquearCampo = false;
  bool _disposed = false;
  Proveedor? selectedProveedor;
  final List<File> fotos = [];
  TextEditingController codigoController = TextEditingController();
  FocusNode codigoFocus = FocusNode();
  FocusNode consecutivoFocus = FocusNode();
  List<DetalleCompra> detalleCompra = [];
  int? idCompra ;

  Future<Map<String,dynamic>?> checkCode()async{
    if (selectedProveedor==null){
      throw Exception('Debe seleccionar un proveedor');
    }else if (consecutivoController.text.isEmpty){
      throw Exception('Consecutivo factura es requerido');
    }else{
      String codProveedor = selectedProveedor!.codProveedor ;
      String codArticulo  = codigoController.text;
      final resp = await _compraRepository.checkCode(codArticulo, codProveedor);
      if (resp['statusCode']==200){
        if (resp['articulo']!=null){
          if (!existeEnLista(codArticulo)){
            final lineaMap = await guardarLinea(codArticulo, resp['articulo']['descripcion']);
            if (lineaMap.isNotEmpty){
              detalleCompra.insert(0,DetalleCompra.fromMap(lineaMap));
              _safeNotifyListeners();
            }
          }
        }
      }
      return resp;
    }
  }

  bool existeEnLista(String codArticulo){
    for (int x=0; x <= detalleCompra.length-1; x++){
      if (codArticulo == detalleCompra[x].codArticulo && idCompra == detalleCompra[x].idCompra){
        return true;
      }
    }
    return false;
  }

  Future<File?> tomarFoto() async {
    final ImagePicker picker = ImagePicker();

    final XFile? foto = await picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 85,
      maxWidth: 1920,
      maxHeight: 1920,
    );

    if (foto == null) {
      return null;
    }
    return File(foto.path);
  }

  Future<void> getCompra()async{
    final response = await _compraRepository.getCompra(consecutivoController.text, selectedProveedor?.identificacion ?? '');
    if (response['statusCode']==200){
      final compra = response['compra']['compra'];
      final rdetalleCompra = response['compra']['detallecompra'];

      if (compra != null && compra.isNotEmpty) {

        idCompra = compra['id'];
        detalleCompra = rdetalleCompra.map<DetalleCompra>((e) => DetalleCompra.fromMap(e)).toList();
        _safeNotifyListeners();
      } else {
        await guardarCompra();
        detalleCompra = [];
        _safeNotifyListeners();
      }
    }
  }

  Future<void> guardarCompra()async{
    final prefs = await SharedPreferences.getInstance();
    String? ptv = prefs.getString('super');

    if (selectedProveedor!=null){
      if (ptv!=null){
        final response = await _compraRepository.guardarCompra(selectedProveedor!, consecutivoController.text, ptv);
        if (response['statusCode']==200){
          idCompra = response['compra']['id'];
        }
      }else{
        throw Exception('No se encontró un valor asignado a supermercado, ve a configuración');
      }
    }
    
  }

  Future<Map<String,dynamic>> guardarLinea(String codigo, String descripcion) async{
    final linea = DetalleCompra(codArticulo: codigo, descripcion: descripcion,idCompra: idCompra, id: -1);
    final response = await _compraRepository.guardarLinea(linea);
    if (response['statusCode']==200){
      return response['linea'];
    }
    return {};
  }

  void clearAll(){
    selectedProveedor = null;
    consecutivoController.text = '';
    fotos.clear();
    codigoController.text =  '';
    setBloquearCampo(false);
    consecutivoFocus.requestFocus();
  }

  Future<Map<String,dynamic>?> subirImagen()async{
    final parameters = await SharedPreferences.getInstance();

    File? image = await tomarFoto();

    if (image==null) return null;
    if (consecutivoController.text.isEmpty) return null;
    if (parameters.getString('ruta-facturas')?.isEmpty??true) return null;

    String? rutaBase = '${parameters.getString('ruta-facturas')}';
    String? proveedor = selectedProveedor?.razsocial ?? '';
    String codArticulo = codigoController.text;
    String ptv = parameters.getString('super') ?? '';
    String? folder = '$ptv\\$proveedor\\${consecutivoController.text}';
    

    final response = await _compraRepository.subirImagen(image, rutaBase, folder,codArticulo);

    if (response['status']==true){
      fotos.add(image);
      _safeNotifyListeners();
      cleanAndRequest();
    }

    return response;
  }

  void cleanAndRequest(){
    codigoController.text = '';
    codigoFocus.requestFocus();
  }

  Future<File> imageUrlToFile(String imageUrl) async {
    final response = await http.get(Uri.parse(imageUrl));

    if (response.statusCode != 200) {
      throw Exception('No se pudo descargar la imagen');
    }
    
    final directory = await getTemporaryDirectory();

    final file = File(
      '${directory.path}/imagen.jpg',
    );

    await file.writeAsBytes(response.bodyBytes);

    return file;
  }

  void setMostrarProductoEncontrado(bool value){
    mostrarProductoEncontrado = value;
    _safeNotifyListeners();
  }

  void setSelectedProveedor(Proveedor selected){
    selectedProveedor = selected;
    _safeNotifyListeners();
  }

  void setBloquearCampo(bool value){
    bloquearCampo = value;
    _safeNotifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void _safeNotifyListeners(){
    if (!_disposed){
      notifyListeners();
    }
  }

}