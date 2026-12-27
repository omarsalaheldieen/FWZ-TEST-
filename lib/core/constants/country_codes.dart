import 'package:fwz/core/services/logger/log.dart';

/// ISO 3166-1 alpha-2 code ↔ country name. Keys match
/// assets/data/cities.json exactly.
abstract final class CountryCodes {
  // A–F
  static const _af = {
    'Afghanistan': 'AF',
    'Albania': 'AL',
    'Algeria': 'DZ',
    'Andorra': 'AD',
    'Angola': 'AO',
    'Antigua and Barbuda': 'AG',
    'Argentina': 'AR',
    'Armenia': 'AM',
    'Australia': 'AU',
    'Austria': 'AT',
    'Azerbaijan': 'AZ',
    'Bahamas': 'BS',
    'Bahrain': 'BH',
    'Bangladesh': 'BD',
    'Barbados': 'BB',
    'Belarus': 'BY',
    'Belgium': 'BE',
    'Belize': 'BZ',
    'Benin': 'BJ',
    'Bhutan': 'BT',
    'Bolivia': 'BO',
    'Bosnia and Herzegovina': 'BA',
    'Botswana': 'BW',
    'Brazil': 'BR',
    'Brunei': 'BN',
    'Bulgaria': 'BG',
    'Burkina Faso': 'BF',
    'Burundi': 'BI',
    'Cabo Verde': 'CV',
    'Cambodia': 'KH',
    'Cameroon': 'CM',
    'Canada': 'CA',
    'Central African Republic': 'CF',
    'Chad': 'TD',
    'Chile': 'CL',
    'China': 'CN',
    'Colombia': 'CO',
    'Comoros': 'KM',
    'Congo': 'CG',
    'Costa Rica': 'CR',
    'Croatia': 'HR',
    'Cuba': 'CU',
    'Cyprus': 'CY',
    'Czech Republic': 'CZ',
    'Czechia': 'CZ',
    'Democratic Republic of the Congo': 'CD',
    'Denmark': 'DK',
    'Djibouti': 'DJ',
    'Dominica': 'DM',
    'Dominican Republic': 'DO',
    'Ecuador': 'EC',
    'Egypt': 'EG',
    'El Salvador': 'SV',
    'Equatorial Guinea': 'GQ',
    'Eritrea': 'ER',
    'Estonia': 'EE',
    'Eswatini': 'SZ',
    'Ethiopia': 'ET',
    'Fiji': 'FJ',
    'Finland': 'FI',
    'France': 'FR',
  };

  // G–L
  static const _gl = {
    'Gabon': 'GA',
    'Gambia': 'GM',
    'Georgia': 'GE',
    'Germany': 'DE',
    'Ghana': 'GH',
    'Greece': 'GR',
    'Grenada': 'GD',
    'Guatemala': 'GT',
    'Guinea': 'GN',
    'Guinea-Bissau': 'GW',
    'Guyana': 'GY',
    'Haiti': 'HT',
    'Honduras': 'HN',
    'Hungary': 'HU',
    'Iceland': 'IS',
    'India': 'IN',
    'Indonesia': 'ID',
    'Iran': 'IR',
    'Iraq': 'IQ',
    'Ireland': 'IE',
    'Israel': 'IL',
    'Italy': 'IT',
    'Jamaica': 'JM',
    'Japan': 'JP',
    'Jordan': 'JO',
    'Kazakhstan': 'KZ',
    'Kenya': 'KE',
    'Kiribati': 'KI',
    'Kuwait': 'KW',
    'Kyrgyzstan': 'KG',
    'Laos': 'LA',
    'Latvia': 'LV',
    'Lebanon': 'LB',
    'Lesotho': 'LS',
    'Liberia': 'LR',
    'Libya': 'LY',
    'Liechtenstein': 'LI',
    'Lithuania': 'LT',
    'Luxembourg': 'LU',
  };

  // M–R
  static const _mr = {
    'Madagascar': 'MG',
    'Malawi': 'MW',
    'Malaysia': 'MY',
    'Maldives': 'MV',
    'Mali': 'ML',
    'Malta': 'MT',
    'Marshall Islands': 'MH',
    'Mauritania': 'MR',
    'Mauritius': 'MU',
    'Mexico': 'MX',
    'Micronesia': 'FM',
    'Moldova': 'MD',
    'Monaco': 'MC',
    'Mongolia': 'MN',
    'Montenegro': 'ME',
    'Morocco': 'MA',
    'Mozambique': 'MZ',
    'Myanmar': 'MM',
    'Namibia': 'NA',
    'Nauru': 'NR',
    'Nepal': 'NP',
    'Netherlands': 'NL',
    'New Zealand': 'NZ',
    'Nicaragua': 'NI',
    'Niger': 'NE',
    'Nigeria': 'NG',
    'North Korea': 'KP',
    'North Macedonia': 'MK',
    'Norway': 'NO',
    'Oman': 'OM',
    'Pakistan': 'PK',
    'Palau': 'PW',
    'Palestine': 'PS',
    'Panama': 'PA',
    'Papua New Guinea': 'PG',
    'Paraguay': 'PY',
    'Peru': 'PE',
    'Philippines': 'PH',
    'Poland': 'PL',
    'Portugal': 'PT',
    'Qatar': 'QA',
    'Romania': 'RO',
    'Russia': 'RU',
    'Rwanda': 'RW',
  };

  // S–Z
  static const _sz = {
    'Saint Kitts and Nevis': 'KN',
    'Saint Lucia': 'LC',
    'Saint Vincent and the Grenadines': 'VC',
    'Samoa': 'WS',
    'San Marino': 'SM',
    'Sao Tome and Principe': 'ST',
    'Saudi Arabia': 'SA',
    'Senegal': 'SN',
    'Serbia': 'RS',
    'Seychelles': 'SC',
    'Sierra Leone': 'SL',
    'Singapore': 'SG',
    'Slovakia': 'SK',
    'Slovenia': 'SI',
    'Solomon Islands': 'SB',
    'Somalia': 'SO',
    'South Africa': 'ZA',
    'South Korea': 'KR',
    'South Sudan': 'SS',
    'Spain': 'ES',
    'Sri Lanka': 'LK',
    'Sudan': 'SD',
    'Suriname': 'SR',
    'Sweden': 'SE',
    'Switzerland': 'CH',
    'Syria': 'SY',
    'Taiwan': 'TW',
    'Tajikistan': 'TJ',
    'Tanzania': 'TZ',
    'Thailand': 'TH',
    'Timor-Leste': 'TL',
    'Togo': 'TG',
    'Tonga': 'TO',
    'Trinidad and Tobago': 'TT',
    'Tunisia': 'TN',
    'Turkey': 'TR',
    'Turkmenistan': 'TM',
    'Tuvalu': 'TV',
    'Uganda': 'UG',
    'Ukraine': 'UA',
    'United Arab Emirates': 'AE',
    'United Kingdom': 'GB',
    'United States': 'US',
    'Uruguay': 'UY',
    'Uzbekistan': 'UZ',
    'Vanuatu': 'VU',
    'Vatican City': 'VA',
    'Venezuela': 'VE',
    'Vietnam': 'VN',
    'Yemen': 'YE',
    'Zambia': 'ZM',
    'Zimbabwe': 'ZW',
  };

  // Territories and alternate names, verbatim from cities.json (exact match).
  static const _territories = {
    'Aland Islands': 'AX',
    'American Samoa': 'AS',
    'Anguilla': 'AI',
    'Antarctica': 'AQ',
    'Antigua And Barbuda': 'AG', // casing alias of _af's 'Antigua and Barbuda'
    'Aruba': 'AW',
    'Bahamas The': 'BS', // alias of _af's 'Bahamas'
    'Bermuda': 'BM',
    'Bonaire, Sint Eustatius and Saba': 'BQ',
    'Bouvet Island': 'BV',
    'British Indian Ocean Territory': 'IO',
    'Cape Verde': 'CV', // alias of _af's 'Cabo Verde'
    'Cayman Islands': 'KY',
    'Christmas Island': 'CX',
    'Cocos (Keeling) Islands': 'CC',
    'Congo The Democratic Republic Of The':
        'CD', // alias of _af's 'Democratic Republic of the Congo'
    'Cook Islands': 'CK',
    "Cote D'Ivoire (Ivory Coast)": 'CI',
    'Croatia (Hrvatska)': 'HR', // alias of _af's 'Croatia'
    'Curaçao': 'CW',
    'East Timor': 'TL', // alias of _sz's 'Timor-Leste'
    'Falkland Islands': 'FK',
    'Faroe Islands': 'FO',
    'Fiji Islands': 'FJ', // alias of _af's 'Fiji'
    'French Guiana': 'GF',
    'French Polynesia': 'PF',
    'French Southern Territories': 'TF',
    'Gambia The': 'GM', // alias of _gl's 'Gambia'
    'Gibraltar': 'GI',
    'Greenland': 'GL',
    'Guadeloupe': 'GP',
    'Guam': 'GU',
    'Guernsey and Alderney': 'GG',
    'Heard Island and McDonald Islands': 'HM',
    'Hong Kong S.A.R.': 'HK',
    'Jersey': 'JE',
    'Korea North': 'KP', // alias of _mr's 'North Korea'
    'Korea South': 'KR', // alias of _sz's 'South Korea'
    // 'XK' is unofficial (Kosovo has no ISO code); backend must accept it.
    'Kosovo': 'XK',
    'Macau S.A.R.': 'MO',
    'Macedonia': 'MK', // alias of _mr's 'North Macedonia' (pre-2019 name)
    'Man (Isle of)': 'IM',
    'Martinique': 'MQ',
    'Mayotte': 'YT',
    'Montserrat': 'MS',
    'Netherlands The': 'NL', // alias of _mr's 'Netherlands'
    'New Caledonia': 'NC',
    'Niue': 'NU',
    'Norfolk Island': 'NF',
    'Northern Mariana Islands': 'MP',
    'Palestinian Territory Occupied': 'PS', // alias of _mr's 'Palestine'
    'Papua new Guinea': 'PG', // casing alias of _mr's 'Papua New Guinea'
    'Pitcairn Island': 'PN',
    'Puerto Rico': 'PR',
    'Reunion': 'RE',
    'Saint Helena': 'SH',
    'Saint Kitts And Nevis': 'KN', // casing alias of _sz's entry
    'Saint Pierre and Miquelon': 'PM',
    'Saint Vincent And The Grenadines': 'VC', // casing alias of _sz's entry
    'Saint-Barthelemy': 'BL',
    'Saint-Martin (French part)': 'MF',
    'Sint Maarten (Dutch part)': 'SX',
    'South Georgia': 'GS',
    'Svalbard And Jan Mayen Islands': 'SJ',
    'Swaziland': 'SZ', // alias of _af's 'Eswatini' (pre-2018 name)
    'Tokelau': 'TK',
    'Trinidad And Tobago': 'TT', // casing alias of _sz's entry
    'Turks And Caicos Islands': 'TC',
    'United States Minor Outlying Islands': 'UM',
    'Vatican City State (Holy See)': 'VA', // alias of _sz's 'Vatican City'
    'Virgin Islands (British)': 'VG',
    'Virgin Islands (US)': 'VI',
    'Wallis And Futuna Islands': 'WF',
    'Western Sahara': 'EH',
  };

  // Name → code
  static const Map<String, String> nameToCode = {
    ..._af,
    ..._gl,
    ..._mr,
    ..._sz,
    ..._territories,
  };

  // Code → name (built lazily once)
  static Map<String, String>? _codeToNameCache;
  static Map<String, String> get codeToName {
    if (_codeToNameCache != null) return _codeToNameCache!;
    final reverse = <String, String>{};
    for (final e in nameToCode.entries) {
      // First occurrence wins, so aliases never replace the primary name.
      reverse.putIfAbsent(e.value, () => e.key);
    }
    _codeToNameCache = Map.unmodifiable(reverse);
    return _codeToNameCache!;
  }

  /// Converts a stored Alpha-2 code to a display name.
  /// Returns the code itself if no match found (graceful fallback).
  static String toDisplayName(String? code) {
    if (code == null || code.isEmpty) return '';
    return codeToName[code.toUpperCase()] ?? code;
  }

  /// Converts a display name to an Alpha-2 code. Unmapped names are returned
  /// as is (with a warning); the backend will reject them.
  static String toCode(String? name) {
    if (name == null || name.isEmpty) return '';
    final code = nameToCode[name];
    if (code == null) {
      log.warning(
        '[CountryCodes] No ISO Alpha-2 mapping for "$name" — sending raw '
        'name to API, backend will likely reject it as VALIDATION_FAILED',
      );
      return name;
    }
    return code;
  }
}
