import 'package:aprop/features/activities/data/activity_json_mapper.dart';
import 'package:aprop/features/activities/data/catalan_municipality_labels.dart';
import 'package:aprop/features/activities/models/activity_category_labels.dart';
import 'package:flutter_test/flutter_test.dart';

import 'backend_event_fixture.dart';

void main() {
  group('Catalan municipality and comarca slug normalization (#356)', () {
    test('restores Catalan accents on Gencat municipality slugs', () {
      const cases = <String, String>{
        'agenda:ubicacions/lleida/urgell/tarrega': 'Tàrrega',
        'agenda:ubicacions/girona/alt-emporda/cadaques': 'Cadaqués',
        'agenda:ubicacions/barcelona/maresme/mataro': 'Mataró',
        'agenda:ubicacions/barcelona/valles-occidental/sant-cugat-del-valles':
            'Sant Cugat del Vallès',
        'agenda:ubicacions/barcelona/valles-occidental/rubi': 'Rubí',
        'agenda:ubicacions/barcelona/baix-llobregat/cornella-de-llobregat':
            'Cornellà de Llobregat',
        'agenda:ubicacions/barcelona/barcelones/l-hospitalet-de-llobregat':
            'L’Hospitalet de Llobregat',
        'agenda:ubicacions/barcelona/barcelones/sant-adria-de-besos':
            'Sant Adrià de Besòs',
        'agenda:ubicacions/barcelona/garraf/vilanova-i-la-geltru':
            'Vilanova i la Geltrú',
        'agenda:ubicacions/barcelona/alt-penedes/vilafranca-del-penedes':
            'Vilafranca del Penedès',
        'agenda:ubicacions/barcelona/alt-penedes/sant-sadurni-d-anoia':
            'Sant Sadurní d’Anoia',
        'agenda:ubicacions/barcelona/valles-occidental/palau-solita-i-plegamans':
            'Palau-solità i Plegamans',
        'agenda:ubicacions/barcelona/valles-occidental/santa-perpetua-de-mogoda':
            'Santa Perpètua de Mogoda',
        'agenda:ubicacions/barcelona/bergueda/puig-reig': 'Puig-reig',
        'agenda:ubicacions/barcelona/bergueda/baga': 'Bagà',
        'agenda:ubicacions/barcelona/moianes/moia': 'Moià',
        'agenda:ubicacions/barcelona/moianes/castelltercol': 'Castellterçol',
        'agenda:ubicacions/barcelona/bages/sant-fruitos-de-bages':
            'Sant Fruitós de Bages',
        'agenda:ubicacions/barcelona/bages/suria': 'Súria',
        'agenda:ubicacions/girona/baix-emporda/la-bisbal-d-emporda':
            'La Bisbal d’Empordà',
        'agenda:ubicacions/girona/baix-emporda/sant-feliu-de-guixols':
            'Sant Feliu de Guíxols',
        'agenda:ubicacions/girona/baix-emporda/palamos': 'Palamós',
        'agenda:ubicacions/girona/baix-emporda/torroella-de-montgri':
            'Torroella de Montgrí',
        'agenda:ubicacions/girona/baix-emporda/castell-platja-d-aro':
            'Castell-Platja d’Aro',
        'agenda:ubicacions/girona/alt-emporda/l-escala': 'L’Escala',
        'agenda:ubicacions/girona/alt-emporda/castello-d-empuries':
            'Castelló d’Empúries',
        'agenda:ubicacions/girona/alt-emporda/llanca': 'Llançà',
        'agenda:ubicacions/girona/garrotxa/besalu': 'Besalú',
        'agenda:ubicacions/girona/cerdanya/puigcerda': 'Puigcerdà',
        'agenda:ubicacions/girona/selva/arbucies': 'Arbúcies',
        'agenda:ubicacions/girona/girones/cassa-de-la-selva':
            'Cassà de la Selva',
        'agenda:ubicacions/lleida/alt-urgell/la-seu-d-urgell':
            'La Seu d’Urgell',
        'agenda:ubicacions/lleida/vall-d-aran/vielha-e-mijaran':
            'Vielha e Mijaran',
        'agenda:ubicacions/lleida/segria/alcarras': 'Alcarràs',
        'agenda:ubicacions/tarragona/tarragones/vila-seca': 'Vila-seca',
        'agenda:ubicacions/tarragona/tarragones/roda-de-bera': 'Roda de Berà',
        'agenda:ubicacions/tarragona/baix-penedes/l-arboc': 'L’Arboç',
        'agenda:ubicacions/tarragona/conca-de-barbera/l-espluga-de-francoli':
            'L’Espluga de Francolí',
        'agenda:ubicacions/tarragona/baix-ebre/l-ametlla-de-mar':
            'L’Ametlla de Mar',
        'agenda:ubicacions/tarragona/ribera-d-ebre/mora-d-ebre': 'Móra d’Ebre',
        'agenda:ubicacions/tarragona/ribera-d-ebre/asco': 'Ascó',
        'agenda:ubicacions/tarragona/montsia/la-rapita': 'La Ràpita',
        'agenda:ubicacions/tarragona/montsia/sant-carles-de-la-rapita':
            'La Ràpita',
      };

      for (final MapEntry(key: raw, value: expected) in cases.entries) {
        expect(formatActivityMunicipality(raw), expected, reason: raw);
        final mapped = activityFromJson({
          ...backendEvent(1),
          'municipality': raw,
        });
        expect(mapped.municipality, expected, reason: raw);
      }
    });

    test('restores Catalan accents on comarca-level Gencat slugs', () {
      const comarques = <String, String>{
        'agenda:ubicacions/tarragona/tarragones': 'Tarragonès',
        'agenda:ubicacions/barcelona/barcelones': 'Barcelonès',
        'agenda:ubicacions/barcelona/valles-occidental': 'Vallès Occidental',
        'agenda:ubicacions/barcelona/valles-oriental': 'Vallès Oriental',
        'agenda:ubicacions/barcelona/alt-penedes': 'Alt Penedès',
        'agenda:ubicacions/barcelona/baix-penedes': 'Baix Penedès',
        'agenda:ubicacions/barcelona/bergueda': 'Berguedà',
        'agenda:ubicacions/barcelona/moianes': 'Moianès',
        'agenda:ubicacions/girona/alt-emporda': 'Alt Empordà',
        'agenda:ubicacions/girona/baix-emporda': 'Baix Empordà',
        'agenda:ubicacions/girona/girones': 'Gironès',
        'agenda:ubicacions/girona/pla-de-l-estany': 'Pla de l’Estany',
        'agenda:ubicacions/girona/ripolles': 'Ripollès',
        'agenda:ubicacions/lleida/pallars-jussa': 'Pallars Jussà',
        'agenda:ubicacions/lleida/pallars-sobira': 'Pallars Sobirà',
        'agenda:ubicacions/lleida/alta-ribagorca': 'Alta Ribagorça',
        'agenda:ubicacions/lleida/segria': 'Segrià',
        'agenda:ubicacions/lleida/solsones': 'Solsonès',
        'agenda:ubicacions/lleida/pla-d-urgell': 'Pla d’Urgell',
        'agenda:ubicacions/tarragona/conca-de-barbera': 'Conca de Barberà',
        'agenda:ubicacions/tarragona/ribera-d-ebre': 'Ribera d’Ebre',
        'agenda:ubicacions/tarragona/montsia': 'Montsià',
      };

      for (final MapEntry(key: raw, value: expected) in comarques.entries) {
        expect(formatActivityMunicipality(raw), expected, reason: raw);
      }
    });

    test('normalizes plain unaccented municipality names as well', () {
      expect(formatActivityMunicipality('Tarrega'), 'Tàrrega');
      expect(formatActivityMunicipality('tarrega'), 'Tàrrega');
      expect(formatActivityMunicipality('Tàrrega'), 'Tàrrega');
      expect(formatActivityMunicipality('Cadaques'), 'Cadaqués');
      expect(formatActivityMunicipality('Mataro'), 'Mataró');
      expect(formatActivityMunicipality('Tarragones'), 'Tarragonès');
      expect(
        formatActivityMunicipality('Sant Cugat del Valles'),
        'Sant Cugat del Vallès',
      );
      expect(
        formatActivityMunicipality("L'Hospitalet de Llobregat"),
        'L’Hospitalet de Llobregat',
      );
      // Renamed officially to La Ràpita in 2023; old name still normalizes.
      expect(
        formatActivityMunicipality('Sant Carles de la Ràpita'),
        'La Ràpita',
      );
      // Unknown plain user input is preserved untouched.
      expect(formatActivityMunicipality('Poble inventat'), 'Poble inventat');
      // Unknown multi-word slug still restores known accented toponym words.
      expect(
        formatActivityMunicipality(
          'agenda:ubicacions/girona/alt-emporda/sant-vicenc-de-prova',
        ),
        'Sant Vicenç de Prova',
      );
    });

    test('never falls back to venue place when municipality is missing', () {
      for (final missingMunicipality in [
        null,
        '',
        '   ',
        'agenda:ubicacions/',
      ]) {
        final activity = activityFromJson({
          ...backendEvent(99),
          'municipality': missingMunicipality,
          'place': 'Casa Botines Gaudí',
          'address': 'Plaza de San Marcelo, 5',
        });
        expect(
          activity.municipality,
          isEmpty,
          reason: 'municipality=$missingMunicipality',
        );
        expect(
          activity.directions,
          'Casa Botines Gaudí · Plaza de San Marcelo, 5',
        );
      }

      final museumEvent = activityFromJson({
        ...backendEvent(100),
        'municipality': null,
        'place': 'Museu d’Art Modern',
        'address': '',
      });
      expect(museumEvent.municipality, isEmpty);
      expect(museumEvent.directions, 'Museu d’Art Modern');
    });

    test('never renders unaccented Astronomic for astronomy categories', () {
      for (final raw in [
        'talaia:ambits/astronomic',
        'agenda:categories/astronomic',
        'Astronomic',
        'astronomic',
        'Astronòmic',
        'Astronomica',
      ]) {
        expect(
          localizeActivityCategory(raw, languageCode: 'ca'),
          'Astronomia',
          reason: raw,
        );
        expect(
          localizeActivityCategory(raw, languageCode: 'es'),
          'Astronomía',
          reason: raw,
        );
        expect(
          localizeActivityCategory(raw, languageCode: 'en'),
          'Astronomy',
          reason: raw,
        );
      }

      final event = activityFromJson({
        ...backendEvent(101),
        'categories': ['talaia:ambits/astronomic'],
      });
      expect(event.category, 'Astronomia');
      expect(event.categories, ['Astronomia']);
    });
  });
}
