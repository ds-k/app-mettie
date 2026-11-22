import 'package:flutter_test/flutter_test.dart';
import 'package:mettie/data/models/post.dart';

void main() {
  test('태그는 띄어쓰기·쉼표로 나누고 #·중복을 빼고 5개까지', () {
    expect(parseTags('#당뇨 고양이, 인슐린  당뇨'), ['당뇨', '고양이', '인슐린']);
    expect(parseTags('a b c d e f g'), ['a', 'b', 'c', 'd', 'e']);
    expect(parseTags('   '), isEmpty);
    expect(parseTags('가' * 25).single.length, 20);
  });
}
