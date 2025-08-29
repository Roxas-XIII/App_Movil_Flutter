// personajes_page.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models.dart';
import 'detalles_page.dart';

class PersonajesPage extends StatefulWidget {
  const PersonajesPage({super.key});

  @override
  State<PersonajesPage> createState() => _PersonajesPageState();
}

class _PersonajesPageState extends State<PersonajesPage> {
  List<Personaje> personajes = [];
  bool loading = true;
  final Map<int, Personaje> cachePersonajes = {};

  @override
  void initState() {
    super.initState();
    _loadCachedPersonajes();
    _fetchPersonajes();
  }

  Future<void> _loadCachedPersonajes() async {
    final prefs = await SharedPreferences.getInstance();
    for (var key in prefs.getKeys().where((k) => k.startsWith('personaje_'))) {
      final data = jsonDecode(prefs.getString(key)!);
      final personaje = Personaje.fromJson(data);
      cachePersonajes[personaje.id] = personaje;
    }
  }

  Future<void> _fetchPersonajes() async {
    try {
      final response = await http.get(Uri.parse('https://rickandmortyapi.com/api/character'));
      if (response.statusCode == 200) {
        final List results = jsonDecode(response.body)['results'] ?? [];
        setState(() {
          personajes = results.map((e) => Personaje.fromJson(e)).toList();
          loading = false;
        });
      } else {
        setState(() => loading = false);
        debugPrint('Error al cargar personajes: ${response.statusCode}');
      }
    } catch (e) {
      setState(() => loading = false);
      debugPrint('Excepción al cargar personajes: $e');
    }
  }

  Future<Personaje> _fetchDetalles(int id) async {
    if (cachePersonajes.containsKey(id)) return cachePersonajes[id]!;

    final prefs = await SharedPreferences.getInstance();
    final key = 'personaje_$id';

    if (prefs.containsKey(key)) {
      final personaje = Personaje.fromJson(jsonDecode(prefs.getString(key)!));
      cachePersonajes[id] = personaje;
      return personaje;
    }

    final response = await http.get(Uri.parse('https://rickandmortyapi.com/api/character/$id'));
    if (response.statusCode == 200) {
      final personaje = Personaje.fromJson(jsonDecode(response.body));
      cachePersonajes[id] = personaje;
      prefs.setString(key, jsonEncode(personaje.toJson()));
      return personaje;
    } else {
      throw Exception('Error al cargar el personaje');
    }
  }

  Widget _buildPersonajeCard(Personaje personaje) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      elevation: 6,
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: () async {
          if (cachePersonajes.containsKey(personaje.id)) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text("El personaje '${personaje.name}' ya fue consultado"),
                duration: const Duration(seconds: 2),
              ),
            );
            return;
          }

          try {
            final detalles = await _fetchDetalles(personaje.id);
            if (!mounted) return;
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => DetallesPage(personaje: detalles)),
            );
          } catch (e) {
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("Error al cargar detalles: $e")),
            );
          }
        },
        child: Row(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(15),
                bottomLeft: Radius.circular(15),
              ),
              child: CachedNetworkImage(
                imageUrl: personaje.image,
                width: 120,
                height: 120,
                fit: BoxFit.cover,
                placeholder: (_, __) => const Center(child: CircularProgressIndicator()),
                errorWidget: (_, __, ___) => const Icon(Icons.error, size: 50),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      personaje.name,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue[900],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.pets, size: 16, color: Colors.grey[600]),
                        const SizedBox(width: 5),
                        Text(personaje.species, style: TextStyle(color: Colors.grey[700])),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.tv, size: 16, color: Colors.grey[600]),
                        const SizedBox(width: 5),
                        Text("Episodios: ${personaje.episodeCount}",
                            style: TextStyle(color: Colors.grey[700])),
                      ],
                    ),
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: personajes.length,
      itemBuilder: (_, i) => _buildPersonajeCard(personajes[i]),
    );
  }
}
