import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ConfigComprasViewModel extends ChangeNotifier{

  TextEditingController routeController = TextEditingController();
  TextEditingController superController = TextEditingController();

  Future<void> init() async{
    await loadParameters();
  }

  Future<void> loadParameters() async{
    final parameters = await SharedPreferences.getInstance();
    routeController.text = parameters.getString('ruta-facturas') ?? '';

    routeController.text = parameters.getString('ruta-facturas') ?? '\\\\10.147.18.3\\Compartida\\PARAINGRESAR';
    superController.text = parameters.getString('super') ?? '';
  }

  Future<bool?> saveParameters() async{
    final parameters = await SharedPreferences.getInstance();
    parameters.setString('ruta-facturas', routeController.text);
    parameters.setString('super', superController.text);
    return true;
  }

}