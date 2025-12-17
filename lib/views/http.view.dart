import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:switch_theme_app/models/characters_model.dart';

class MyWidget extends StatefulWidget {
  const MyWidget({super.key});

  @override
  State<MyWidget> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<MyWidget> {
  Future<CharacterModel> fetchData() async {
    var url = Uri.https('thesimpsonsapi.com', 'api/characters/5');
    var response = await http.get(url);
    return characterModelFromJson(response.body);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Simpsons Character")),
      body: Center(
        child: FutureBuilder<CharacterModel>(
          future: fetchData(),
          builder: (BuildContext context, AsyncSnapshot<CharacterModel> snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const CircularProgressIndicator();
            } else if (snapshot.hasError) {
              return Text('Error: ${snapshot.error}');
            } else if (snapshot.hasData) {
              return Column(
                children: [
                  Image.network(
                    "https://cdn.thesimpsonsapi.com/500${snapshot.data?.portraitPath}",
                  ),
                  Text('Nombre: ${snapshot.data!.name}'),
                ],
              );
            } else {
              return const Text('No data available');
            }
          },
        ),
      ),
    );
  }
}

class HttpAttemptView extends StatefulWidget {
  const HttpAttemptView({super.key});

  @override
  State<HttpAttemptView> createState() => _HttpAttemptViewState();
}

class _HttpAttemptViewState extends State<HttpAttemptView> {


  List<String> urls = [
    'https://thesimpsonsapi.com/api/characters',
    'https://thesimpsonsapi.com/api/characters?page=1',
    'https://thesimpsonsapi.com/api/characters?page=2',
  ];

  int index = 0;

  String nombre = '';
  String imagen = '';

  void obtenerDatos() async {
    var response = await http.get(Uri.parse(urls[index]));

    if (response.statusCode == 200) {
      var data = json.decode(response.body);

      setState(() {
        nombre = data['name'];   
        imagen = data['image']; 
      });
    }
  }


  void cambiarApi() {
    index = index + 1; 
    obtenerDatos();
  }

  @override
  void initState() {
    super.initState();
    obtenerDatos(); 
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Simpsons')),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(nombre),
          imagen.isNotEmpty ? Image.network(imagen) : Container(),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: cambiarApi,
            child: const Text('Cambiar entre personajes'),
          )
        ],
      ),
    );
  }
}
