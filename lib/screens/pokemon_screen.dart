import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../widgets/custom_image_network.dart';
import '../models/pokemon_card.dart';

class PokemonScreen extends StatefulWidget {
  final PokemonCard pokemon;

  const PokemonScreen({super.key, required this.pokemon});

  @override
  State<PokemonScreen> createState() => _PokemonScreenState();
}

class _PokemonScreenState extends State<PokemonScreen> {
  Map<String, dynamic>? _detailedData;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchCardDetails();
  }

  Future<void> _fetchCardDetails() async {
    try {
      final response = await http.get(
        Uri.parse('https://api.tcgdex.net/v2/en/cards/${widget.pokemon.id}'),
      );

      if (response.statusCode == 200) {
        setState(() {
          _detailedData = json.decode(response.body);
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = 'Gagal memuat detail kartu';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Terjadi kesalahan jaringan: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.pokemon.name),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(child: Text(_error!));
    }

    if (_detailedData == null) {
      return const Center(child: Text('Data tidak ditemukan.'));
    }

    final illustrator = _detailedData!['illustrator'] as String?;
    final rarity = _detailedData!['rarity'] as String?;
    final set = _detailedData!['set'] as Map<String, dynamic>?;
    final setName = set?['name'] as String?;
    final weaknesses = _detailedData!['weaknesses'] as List<dynamic>?;
    
    String weaknessInfo = 'None';
    if (weaknesses != null && weaknesses.isNotEmpty) {
      weaknessInfo = '${weaknesses[0]['type']} ${weaknesses[0]['value']}';
    }

    final resistances = _detailedData!['resistances'] as List<dynamic>?;
    String resistanceInfo = 'None';
    if (resistances != null && resistances.isNotEmpty) {
      resistanceInfo = '${resistances[0]['type']} ${resistances[0]['value']}';
    }

    final flavorText = _detailedData!['flavorText'] as String?;
    final highResImage = '${_detailedData!['image']}/high.webp';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CustomImageNetwork(
            imageUrl: highResImage,
            height: 450.0,
          ),
          const SizedBox(height: 24),
          Text(
            widget.pokemon.name,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
            textAlign: TextAlign.center,
          ),
          Text(
            '#${widget.pokemon.localId} - $rarity' ?? 'Unknown Rarity',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.white70,
                ),
            textAlign: TextAlign.center,
          ),
          const Divider(height: 32, thickness: 1, color: Colors.white24),
          _buildInfoRow('Set', setName ?? '-'),
          _buildInfoRow('Illustrator', illustrator ?? '-'),
          _buildInfoRow('Weakness', weaknessInfo),
          _buildInfoRow('Resistance', resistanceInfo),
          if (flavorText != null) ...[
            const SizedBox(height: 24),
            Text(
              flavorText,
              style: const TextStyle(
                fontStyle: FontStyle.italic,
                color: Colors.white70,
                fontSize: 15,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '$label:',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Colors.white70,
            ),
          ),
          Flexible(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 16,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}