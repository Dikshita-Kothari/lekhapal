// import 'package:drift/drift.dart';
//
// @DataClassName('Transport')
// class TransportModel extends DataClass implements Insertable<Transport> {
//   final int? transportId;
//   final String name;
//   final String? no; // vehicle number
//
//   const TransportModel({
//     this.transportId,
//     required this.name,
//     this.no,
//   });
//
//   @override
//   Map<String, Expression> toColumns(bool nullToAbsent) {
//     final map = <String, Expression>{};
//     if (!nullToAbsent || transportId != null) {
//       map['transport_id'] = Variable<int?>(transportId);
//     }
//     map['name'] = Variable<String>(name);
//     if (!nullToAbsent || no != null) {
//       map['no'] = Variable<String?>(no);
//     }
//     return map;
//   }
//
//   TransportModel copyWith({
//     int? transportId,
//     String? name,
//     String? no,
//   }) {
//     return TransportModel(
//       transportId: transportId ?? this.transportId,
//       name: name ?? this.name,
//       no: no ?? this.no,
//     );
//   }
//
//   @override
//   String toString() {
//     return 'TransportModel(transportId: $transportId, name: $name, no: $no)';
//   }
//
//   @override
//   bool operator ==(Object other) {
//     return identical(this, other) ||
//         (other is TransportModel &&
//             other.transportId == transportId &&
//             other.name == name &&
//             other.no == no);
//   }
//
//   @override
//   int get hashCode => Object.hash(transportId, name, no);
// }
