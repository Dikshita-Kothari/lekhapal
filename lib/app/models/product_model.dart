// import 'package:drift/drift.dart';
//
// @DataClassName('Product')
// class ProductModel extends DataClass implements Insertable<Product> {
//   final int? productId;
//   final String name;
//   final double rate;
//   final String? description;
//   final String? hsnCode;
//   final String? unit;
//   final double taxPercent;
//
//   const ProductModel({
//     this.productId,
//     required this.name,
//     required this.rate,
//     this.description,
//     this.hsnCode,
//     this.unit,
//     this.taxPercent = 0.0,
//   });
//
//   @override
//   Map<String, Expression> toColumns(bool nullToAbsent) {
//     final map = <String, Expression>{};
//     if (!nullToAbsent || productId != null) {
//       map['product_id'] = Variable<int?>(productId);
//     }
//     map['name'] = Variable<String>(name);
//     map['rate'] = Variable<double>(rate);
//     if (!nullToAbsent || description != null) {
//       map['description'] = Variable<String?>(description);
//     }
//     if (!nullToAbsent || hsnCode != null) {
//       map['hsn_code'] = Variable<String?>(hsnCode);
//     }
//     if (!nullToAbsent || unit != null) {
//       map['unit'] = Variable<String?>(unit);
//     }
//     map['tax_percent'] = Variable<double>(taxPercent);
//     return map;
//   }
//
//   ProductModel copyWith({
//     int? productId,
//     String? name,
//     double? rate,
//     String? description,
//     String? hsnCode,
//     String? unit,
//     double? taxPercent,
//   }) {
//     return ProductModel(
//       productId: productId ?? this.productId,
//       name: name ?? this.name,
//       rate: rate ?? this.rate,
//       description: description ?? this.description,
//       hsnCode: hsnCode ?? this.hsnCode,
//       unit: unit ?? this.unit,
//       taxPercent: taxPercent ?? this.taxPercent,
//     );
//   }
//
//   @override
//   String toString() {
//     return 'ProductModel(productId: $productId, name: $name, rate: $rate, description: $description, hsnCode: $hsnCode, unit: $unit, taxPercent: $taxPercent)';
//   }
//
//   @override
//   bool operator ==(Object other) {
//     return identical(this, other) ||
//         (other is ProductModel &&
//             other.productId == productId &&
//             other.name == name &&
//             other.rate == rate &&
//             other.description == description &&
//             other.hsnCode == hsnCode &&
//             other.unit == unit &&
//             other.taxPercent == taxPercent);
//   }
//
//   @override
//   int get hashCode => Object.hash(
//         productId,
//         name,
//         rate,
//         description,
//         hsnCode,
//         unit,
//         taxPercent,
//       );
// }
