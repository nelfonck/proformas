import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:proformas/models/compania.dart';
import 'package:proformas/models/proveedor.dart';
import 'package:proformas/services/notificationservice.dart';
import 'package:proformas/viewmodels/comprasviewmodel.dart';
import 'package:proformas/views/buscarproveedorview.dart';
import 'package:proformas/views/configcomprasview.dart';
import 'package:proformas/widgets/menudrawer.dart';
import 'package:proformas/widgets/modelready.dart';
import 'package:provider/provider.dart';

class ComprasView extends StatefulWidget {
  const ComprasView({super.key,required this.compania});

  final Compania compania;

  @override
  State<ComprasView> createState() => _ResultadoScannerViewState();
}

class _ResultadoScannerViewState extends State<ComprasView> {
  GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ComprasViewModel(),
      child: ModelReady<ComprasViewModel>(
        onModelReady: (ComprasViewModel model) async{

        },
        child: Consumer<ComprasViewModel>(
          builder: ((context, model, child) {
            return Scaffold(
              key: scaffoldKey,
              appBar: AppBar(
                title: Text('Escanear compra'),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.settings),
                    onPressed: ()  {

                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ConfigComprasView()
                        )
                      );
                    
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.clear_all),
                    onPressed: () async{
                      bool confirmado = await Dlg.confirm(context, 'Desea para proceder con una nueva compra?');
                      if (confirmado){
                        model.clearAll();
                      }
                    },
                  ),
                ],
              ),
              body:Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      style: TextButton.styleFrom(
                        side: const BorderSide(
                          color: Colors.grey,
                          width: 1,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text( model.selectedProveedor?.razsocial ?? 'CLICK AQUI PARA BUSCAR PROVEDOR'),
                      ),
                      onPressed: () async{ 
                        Proveedor? selected = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BuscarProveedorView()
                          )
                        );
                        if (selected!=null){
                          model.setSelectedProveedor(selected);
                        }
                      },
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TextField(
                    onSubmitted: (value) async{
                      model.setBloquearCampo(true);
                      model.codigoFocus.requestFocus();
                      try {
                        await model.getCompra();
                      } catch (e) {
                        if (context.mounted){
                          Dlg.showError(context, e.toString());
                        }
                      }
                      
                    },
                    readOnly: model.bloquearCampo,
                    focusNode: model.consecutivoFocus,
                    keyboardType: TextInputType.number,
                    controller: model.consecutivoController,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(),
                      label: Text('Consecutivo factura'),
                      hint: Text('Ultimos 5 digitos del consecutivo'),
                      prefixIcon: IconButton(
                        onPressed: (){

                            model.setBloquearCampo(!model.bloquearCampo);
                  
                        }, 
                        icon: Icon( model.bloquearCampo ? Icons.lock : Icons.lock_open,)
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: model.detalleCompra.length,
                    itemBuilder: (context, index){
                      final detalle = model.detalleCompra[index];
                      return Card(
                        elevation: 0,
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Row(
                            children: [
                            Expanded(
                              flex: 1,
                              child: Text(
                                  detalle.codArticulo,
                                ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              flex: 3,
                                child: Text(
                                  detalle.descripcion,
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                            )
                            ],
                          ),
                        ),
                      );
                    }
                  )
                ),
                Divider(),
                //fotos
                Expanded(
                  child: model.fotos.isEmpty
                  ? const Center(
                      child: Text('No hay fotos tomadas'),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.all(8),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                      ),
                      itemCount: model.fotos.length,
                      itemBuilder: (context, index) {
                        return Stack(
                          fit: StackFit.expand,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.file(
                                model.fotos[index],
                                fit: BoxFit.cover,
                              ),
                            ),
          
                          ],
                        );
                      },
                    ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: TextField(
                    onSubmitted: (value) async{
                      await checkCodeMethod(model, context);
                    },
                    controller: model.codigoController,
                    focusNode: model.codigoFocus,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(),
                      hint: const Text('Código de barras'),
                      suffixIcon: IconButton(
                        onPressed: ()async{
                          await checkCodeMethod(model, context);
                        }, 
                        icon: Icon(Icons.send)
                      )
                    ),
                  ),
                )
                ],
              ),
              drawer:   MenuDrawer(compania: widget.compania,),
            );
            
          })
        )
      ),
    );
    
    
  }

  Future<void> checkCodeMethod(ComprasViewModel model, BuildContext context) async {
    try {
      if (model.codigoController.text.isEmpty) return;
      final resp = await model.checkCode();
      if (resp!=null){
        if (resp['statusCode']==200){
          if (resp['tomar-foto']==true){
            await model.subirImagen();
          }else if (resp['tomar-foto']==false){
            if (context.mounted){
              model.cleanAndRequest();
            }
          }
        }
      }
    } catch (e) {
      if (e is String) {
        final data = jsonDecode(e);
    
        if (data['statusCode'] == 404) {
          if (context.mounted) {
            model.subirImagen();
          }
          return;
        }
      }
      if (context.mounted){
        
        Dlg.showError(
          context,
          e.toString().replaceFirst('Exception: ', ''),
        );
        
      }
    }
  }
}