import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:proformas/consts/globals.dart';
import 'package:proformas/models/detallecompra.dart';
import 'package:proformas/models/proveedor.dart';


class ComprasService {

  static final ComprasService _instance = ComprasService.internal();

  ComprasService.internal();  

  factory ComprasService() => _instance ;

  Future<Map<String,dynamic>> subirImagen(String baseUrl, File imagen, String rutaBase, String folder, String codArticulo) async {

    var request = http.MultipartRequest(
      'POST',
      Uri.http(baseUrl, '/utilitiesapi/public/subir-imagen'));
    
    request.headers.addAll(Globals.headers);
    request.fields['ruta-base'] = rutaBase;
    request.fields['folder'] = folder;
    request.fields['cod-articulo'] = codArticulo;

    request.files.add(
      await http.MultipartFile.fromPath(
        'imagen',
        imagen.path,
      ),
    );

    var response = await request.send();
    final body = await response.stream.bytesToString();

    final Map<String, dynamic> data = jsonDecode(body);

    if(response.statusCode == 200){
      return data;
    }else{
      throw data;
    }
  }

  Future<Map<String,dynamic>> checkCode(String baseUrl, String codArticulo, String codProveedor) async {

    final url = Uri.http(baseUrl, '/utilitiesapi/public/check-code');

    final params = {
      "cod_articulo": codArticulo,
      "cod_proveedor": codProveedor
    };

    final resp = await http.post(
      url,
      body: jsonEncode(params),
      headers: Globals.headers
    );

    if (resp.statusCode == 200) {

      final Map<String, dynamic> map = jsonDecode(resp.body);

      return map;

    } else {
      return Future.error(resp.body);
    }     
  }

  Future<Map<String,dynamic>> getCompra(String baseUrl, String consecutivo, String identificacion) async {

    final url = Uri.http(baseUrl, '/utilitiesapi/public/compra',{
      'consecutivo': consecutivo,
      'identificacion': identificacion
    });

    final resp = await http.get(
      url,
      headers: Globals.headers
    );

    if (resp.statusCode == 200) {

      final Map<String, dynamic> map = jsonDecode(resp.body);

      return map;

    } else {
      return Future.error(resp.body);
    }     
  }

  Future<Map<String,dynamic>> guardarCompra(String baseUrl, Proveedor selectedProveedor, String consecutivo, String ptv) async {

    final url = Uri.http(baseUrl, '/utilitiesapi/public/guardar-compra');

    final Map<String,dynamic> params = {
      'proveedor' : selectedProveedor.toJson(),
      'consecutivo' : consecutivo,
      'ptv' : ptv
    };

    final resp = await http.post(
      url,
      body: jsonEncode(params),
      headers: Globals.headers
    );

    if (resp.statusCode == 200) {

      final Map<String, dynamic> map = jsonDecode(resp.body);

      return map;

    } else {
      return Future.error(resp.body);
    }     
  }

  Future<Map<String,dynamic>> guardarLinea(String baseUrl, DetalleCompra linea) async {

    final url = Uri.http(baseUrl, '/utilitiesapi/public/guardar-linea');
    final resp = await http.post(
      url,
      body: linea.toJson(),
      headers: Globals.headers
    );

    if (resp.statusCode == 200) {

      final Map<String, dynamic> map = jsonDecode(resp.body);

      return map;

    } else {
      return Future.error(resp.body);
    }     
  }
  
}