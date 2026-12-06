// To parse this JSON data, do
//
//     final bodega = bodegaFromMap(jsonString);

import 'dart:convert';

class DetalleCompra {
    int? id;
    String codArticulo;
    String descripcion;
    int? idCompra;

    DetalleCompra({
        this.id,
        required this.codArticulo,
        required this.descripcion,
        this.idCompra,
    });

    DetalleCompra copyWith({
        int? id,
        required String codArticulo,
        required String descripcion,
        int? idCompra,
    }) => 
        DetalleCompra(
            id: id ?? this.id,
            codArticulo: this.codArticulo,
            descripcion: this.descripcion,
            idCompra: this.idCompra
        );

    factory DetalleCompra.fromJson(String str) => DetalleCompra.fromMap(json.decode(str));

    String toJson() => json.encode(toMap());

    factory DetalleCompra.fromMap(Map<String, dynamic> json) => DetalleCompra(
        id: json["id"],
        codArticulo: json["cod_articulo"],
        descripcion: json["descripcion"],
        idCompra: json["id_compra"],
    );

    Map<String, dynamic> toMap() => {
        "id": id,
        "cod_articulo": codArticulo,
        "descripcion": descripcion,
        "id_compra": idCompra,
    };
}
