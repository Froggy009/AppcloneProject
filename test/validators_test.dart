import 'package:flutter_test/flutter_test.dart';
import 'package:green_pay/utils/validators.dart';

void main() {
  test('phone numbers must start with 09 and have 9-11 digits', () {
    expect(Validators.isValidPhone('09712345678'), isTrue);
    expect(Validators.isValidPhone('0712345678'), isFalse);
    expect(Validators.isValidPhone('0971234'), isFalse);
  });

  test('NRC format', () {
    expect(Validators.isValidNrc('12/MAHAYA(N)123456'), isTrue);
    expect(Validators.isValidNrc('12-MAHAYA-123456'), isFalse);
  });

  test('PIN must be exactly 6 digits', () {
    expect(Validators.isValidPin('123456'), isTrue);
    expect(Validators.isValidPin('12345'), isFalse);
    expect(Validators.isValidPin('12a456'), isFalse);
  });
}
