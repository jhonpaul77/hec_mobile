// import 'package:flutter/material.dart';
// import 'package:hec_mobile/data/config_service.dart';

// class ServerPage extends StatefulWidget {
//   const ServerPage({super.key});

//   @override
//   State<ServerPage> createState() => _ServerPageState();
// }

// class _ServerPageState extends State<ServerPage> {
//   final _controller = TextEditingController();
//   final _config = ConfigService();

//   @override
//   void initState() {
//     super.initState();
//     _loadServer();
//   }

//   void _loadServer() async {
//     final url = await _config.getServerUrl();
//     if (url != null) {
//       _controller.text = url;
//     }
//   }

//   void _saveServer() async {
//     await _config.setServerUrl(_controller.text);
//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(content: Text("Server URL saved ✅")),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Server Settings")),
//       body: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//             TextField(
//               controller: _controller,
//               decoration: const InputDecoration(
//                 labelText: "Server URL",
//                 hintText: "https://demoelang.hector.my.id",
//               ),
//             ),
//             const SizedBox(height: 20),
//             ElevatedButton(
//               onPressed: _saveServer,
//               child: const Text("Save"),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
