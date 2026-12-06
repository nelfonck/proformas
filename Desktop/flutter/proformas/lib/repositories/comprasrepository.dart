import 'dart:io';

import 'package:proformas/models/detallecompra.dart';
import 'package:proformas/models/proveedor.dart';
import 'package:proformas/services/comprasservice.dart';
import 'package:proformas/services/configservice.dart';

class ComprasRepository{
  final ComprasService _service ;
  final ConfigService _configService ;

  ComprasRepository(this._service, this._configService) ;

  Future<Map<String, dynamic>> subirImagen(File imagen, String rutaBase, String folder, String codArticulo) async {
    return _service.subirImagen( _configService.getBaseUrl(), imagen, rutaBase, folder,codArticulo);
  }

  Future<Map<String, dynamic>> checkCode(String codArticulo, String codProveedor) async {
    return _service.checkCode( _configService.getBaseUrl(), codArticulo, codProveedor);
  }

  Future<Map<String, dynamic>> getCompra(String consecutivo, String identificacion) async {
    return _service.getCompra( _configService.getBaseUrl(), consecutivo, identificacion);
  }

  Future<Map<String, dynamic>> guardarCompra(Proveedor selectedProveedor, String consecutivo, String ptv) async {
    return _service.guardarCompra( _configService.getBaseUrl(),selectedProveedor,consecutivo,ptv);
  }

  Future<Map<String, dynamic>> guardarLinea(DetalleCompra linea) async {
    return _service.guardarLinea( _configService.getBaseUrl(), linea);
  }


}