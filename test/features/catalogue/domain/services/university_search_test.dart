import 'package:apply_uni_app/features/catalogue/domain/entities/university.dart';
import 'package:apply_uni_app/features/catalogue/domain/services/university_search.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const universities = [
    University(id: 1, name: 'جامعة APU'),
    University(id: 2, name: 'City University'),
    University(id: 3, name: 'جامعه الإسراء'),
    University(id: 4, name: 'مستشفى الهدى'),
  ];

  List<int> ids(List<University> list) => [for (final u in list) u.id];

  test('a Latin query matches inside a mixed-script name', () {
    final result = UniversitySearch.split(universities, 'apu');
    expect(ids(result.matches), [1]);
    expect(ids(result.others), [2, 3, 4]);
  });

  test('the query is trimmed and case is ignored', () {
    expect(ids(UniversitySearch.split(universities, '  APU ').matches), [1]);
  });

  test('taa marbuta and haa fold together', () {
    expect(ids(UniversitySearch.split(universities, 'جامعه').matches), [1, 3]);
    expect(ids(UniversitySearch.split(universities, 'جامعة').matches), [1, 3]);
  });

  test('alef forms and alef maqsura fold', () {
    expect(ids(UniversitySearch.split(universities, 'الاسراء').matches), [3]);
    expect(ids(UniversitySearch.split(universities, 'مستشفي').matches), [4]);
  });

  test('no match puts every university in others, in order', () {
    final result = UniversitySearch.split(universities, 'oxford');
    expect(result.matches, isEmpty);
    expect(ids(result.others), [1, 2, 3, 4]);
  });

  test('an empty query matches everything', () {
    final result = UniversitySearch.split(universities, '   ');
    expect(ids(result.matches), [1, 2, 3, 4]);
    expect(result.others, isEmpty);
  });
}
