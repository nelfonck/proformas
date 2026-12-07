import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ConfigComprasViewModel extends ChangeNotifier{

  TextEditingController superController = TextEditingController();

  Future<void> init() async{
    await loadParameters();
  }

  Future<void> loadParameters() async{
    final parameters = await SharedPreferences.getInstance();
    superController.text = parameters.getString('super') ?? '';
  }

  Future<bool?> saveParameters() async{
    final parameters = await SharedPreferences.getInstance();
    parameters.setString('super', superController.text);
    return true;
  }

}