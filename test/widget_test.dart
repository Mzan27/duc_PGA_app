import 'package:duc_edu_app/models/item.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Item toCreateMap includes name and ownerId', () {
    final now = DateTime.now();
    final item = Item(
      id: 'test-id',
      name: 'Sample Item',
      ownerId: 'user-123',
      createdAt: now,
      updatedAt: now,
    );

    final map = item.toCreateMap();
    expect(map['name'], 'Sample Item');
    expect(map['ownerId'], 'user-123');
    expect(map.containsKey('createdAt'), isTrue);
    expect(map.containsKey('updatedAt'), isTrue);
  });
}
