// import 'package:drift/drift.dart';
//
// @DataClassName('Client')
// class ClientModel extends DataClass implements Insertable<Client> {
//   final int? clientId;
//   final String name;
//   final String? mobileNo;
//   final String? email;
//   final String? address;
//   final String? gstNo;
//   final String? state;
//
//   const ClientModel({
//     this.clientId,
//     required this.name,
//     this.mobileNo,
//     this.email,
//     this.address,
//     this.gstNo,
//     this.state,
//   });
//
//   @override
//   Map<String, Expression> toColumns(bool nullToAbsent) {
//     final map = <String, Expression>{};
//     if (!nullToAbsent || clientId != null) {
//       map['client_id'] = Variable<int?>(clientId);
//     }
//     map['name'] = Variable<String>(name);
//     if (!nullToAbsent || mobileNo != null) {
//       map['mobile_no'] = Variable<String?>(mobileNo);
//     }
//     if (!nullToAbsent || email != null) {
//       map['email'] = Variable<String?>(email);
//     }
//     if (!nullToAbsent || address != null) {
//       map['address'] = Variable<String?>(address);
//     }
//     if (!nullToAbsent || gstNo != null) {
//       map['gst_no'] = Variable<String?>(gstNo);
//     }
//     if (!nullToAbsent || state != null) {
//       map['state'] = Variable<String?>(state);
//     }
//     return map;
//   }
//
//   ClientModel copyWith({
//     int? clientId,
//     String? name,
//     String? mobileNo,
//     String? email,
//     String? address,
//     String? gstNo,
//     String? state,
//   }) {
//     return ClientModel(
//       clientId: clientId ?? this.clientId,
//       name: name ?? this.name,
//       mobileNo: mobileNo ?? this.mobileNo,
//       email: email ?? this.email,
//       address: address ?? this.address,
//       gstNo: gstNo ?? this.gstNo,
//       state: state ?? this.state,
//     );
//   }
//
//   @override
//   String toString() {
//     return 'ClientModel(clientId: $clientId, name: $name, mobileNo: $mobileNo, email: $email, address: $address, gstNo: $gstNo, state: $state)';
//   }
//
//   @override
//   bool operator ==(Object other) {
//     return identical(this, other) ||
//         (other is ClientModel &&
//             other.clientId == clientId &&
//             other.name == name &&
//             other.mobileNo == mobileNo &&
//             other.email == email &&
//             other.address == address &&
//             other.gstNo == gstNo &&
//             other.state == state);
//   }
//
//   @override
//   int get hashCode => Object.hash(
//         clientId,
//         name,
//         mobileNo,
//         email,
//         address,
//         gstNo,
//         state,
//       );
// }
