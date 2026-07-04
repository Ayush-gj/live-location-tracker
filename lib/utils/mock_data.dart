import '../models/transport_model.dart';

class MockTransitData {
  static final List<TransportModel> data = [
    TransportModel(specialId: "B-101", type: "Bus", vehicleNumber: "UP14-AT-4512", locationString: "NH-9 (Delhi-Meerut Expressway), Indirapuram, Ghabad", lat: 28.6272, lng: 77.3724),
    TransportModel(specialId: "B-102", type: "Bus", vehicleNumber: "DL-1PC-9921", locationString: "Inner Ring Road, Lajpat Nagar, New Delhi", lat: 28.5677, lng: 77.2433),
    TransportModel(specialId: "B-103", type: "Bus", vehicleNumber: "UP14-BT-0899", locationString: "Delhi-Meerut Road (NH-34), Muradnagar, Ghaziabad", lat: 28.7667, lng: 77.5000),
    TransportModel(specialId: "B-104", type: "Bus", vehicleNumber: "DL-1PD-3401", locationString: "Mathura Road (NH-44), Ashram Chowk, New Delhi", lat: 28.5733, lng: 77.2600),
    TransportModel(specialId: "B-105", type: "Bus", vehicleNumber: "UP14-AT-7765", locationString: "Link Road, Vasundhara Sector 1, Ghaziabad", lat: 28.6622, lng: 77.3675),
    TransportModel(specialId: "B-106", type: "Bus", vehicleNumber: "DL-1PB-1122", locationString: "Outer Ring Road, Pitampura, New Delhi", lat: 28.7031, lng: 77.1326),
    TransportModel(specialId: "B-107", type: "Bus", vehicleNumber: "UP14-CT-9011", locationString: "GT Road, Sahibabad Industrial Area, Ghaziabad", lat: 28.6650, lng: 77.3486),
    TransportModel(specialId: "B-108", type: "Bus", vehicleNumber: "DL-1PC-5544", locationString: "Vikas Marg, Preet Vihar, New Delhi", lat: 28.6369, lng: 77.2965),
    TransportModel(specialId: "B-109", type: "Bus", vehicleNumber: "UP14-AT-2233", locationString: "Loni Road, DLF Ankur Vihar, Ghaziabad", lat: 28.7249, lng: 77.2753),
    TransportModel(specialId: "B-110", type: "Bus", vehicleNumber: "DL-1PD-8877", locationString: "Aurobindo Marg, Hauz Khas, New Delhi", lat: 28.5494, lng: 77.2001),
    TransportModel(specialId: "T-101", type: "Train", vehicleNumber: "12004 (Loco: WAP7-302)", locationString: "Platform 4, New Delhi Railway Station (NDLS), New Delhi", lat: 28.6429, lng: 77.2191),
    TransportModel(specialId: "T-102", type: "Train", vehicleNumber: "12582 (Loco: WAP4-221)", locationString: "Main Line Track, Ghaziabad Junction, Ghaziabad", lat: 28.6534, lng: 77.4273),
    TransportModel(specialId: "T-103", type: "Train", vehicleNumber: "12423 (Loco: WAP7-399)", locationString: "Track 2, Anand Vihar Terminal, New Delhi", lat: 28.6475, lng: 77.3150),
    TransportModel(specialId: "T-104", type: "Train", vehicleNumber: "04440 (EMU Local)", locationString: "Platform 1, Sahibabad Junction, Ghaziabad", lat: 28.6653, lng: 77.3481),
    TransportModel(specialId: "T-105", type: "Train", vehicleNumber: "12229 (Loco: WDP4-112)", locationString: "Down Line, Nizamuddin Railway Station, New Delhi", lat: 28.5888, lng: 77.2536),
  ];

  static List<String> searchHistory = [];
}