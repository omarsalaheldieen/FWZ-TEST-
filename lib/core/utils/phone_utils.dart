import 'package:phone_numbers_parser/phone_numbers_parser.dart';

/// Phone numbers checked and formatted the way the backend expects them:
/// a valid number for its country (libphonenumber metadata), sent in
/// E.164 form with the country code, e.g. `+201114221488`.
class PhoneUtils {
  PhoneUtils._();

  /// Default country of the phone fields.
  static const defaultIsoCode = 'EG';

  static final _separators = RegExp(r'[\s\-().]');

  /// E.164 form of [input] typed with the [isoCode] country selected
  /// (e.g. `EG`), or null when it isn't a valid number.
  ///
  /// The national trunk prefix is handled per country, so `01114221488`
  /// and `1114221488` under `EG` both give `+201114221488`. A number
  /// pasted with its own `+` country code keeps that country.
  static String? toE164(String? input, String isoCode) {
    final phone = _parse(input, isoCode);
    if (phone == null || !phone.isValid()) return null;
    return phone.international;
  }

  static bool isValid(String? input, String isoCode) =>
      toE164(input, isoCode) != null;

  static PhoneNumber? _parse(String? input, String isoCode) {
    final value = input?.replaceAll(_separators, '') ?? '';
    if (value.isEmpty) return null;

    final iso = IsoCode.values.asNameMap()[isoCode.toUpperCase()];
    if (iso == null) return null;

    try {
      return PhoneNumber.parse(value, callerCountry: iso);
    } on PhoneNumberException {
      return null;
    }
  }
}
