/// Every currency in use, one per line, by name:
///
/// code | name | symbol | decimals | litre | country codes | country names
///
/// Codes, names and countries are ISO 4217's. A dot after the decimals means
/// thousands are written 12.500. Decimals are the ones prices are written
/// with, which for rupiah and the like is none. Litre is a rough price of
/// petrol, see `Currency.litre`. Countries may have other names after them, to
/// be found by.
const currencyTable = r"""
AFN|Afghan afghani|AFN|2|81|AF|Afghanistan
ALL|Albanian lek|L|2|100|AL|Albania
DZD|Algerian dinar|DA|2|50|DZ|Algeria
AOA|Angolan kwanza|Kz|2|1100|AO|Angola
ARS|Argentine peso|$|2|2000|AR|Argentina
AMD|Armenian dram|֏|2|430|AM|Armenia
AWG|Aruban florin|Afl.|2|2.1|AW|Aruba
AUD|Australian dollar|A$|2|1.8|AU CC CX HM KI NF NR TV|Australia, Cocos (Keeling) Islands, Christmas Island, Heard & McDonald Islands, Kiribati, Norfolk Island, Nauru, Tuvalu
AZN|Azerbaijani manat|₼|2|2|AZ|Azerbaijan
BSD|Bahamian dollar|$|2|1.2|BS|Bahamas
BHD|Bahraini dinar|BHD|3|0.45|BH|Bahrain
BDT|Bangladeshi taka|৳|2|120|BD|Bangladesh
BBD|Barbadian dollar|$|2|2.4|BB|Barbados
BYN|Belarusian ruble|Br|2|3.6|BY|Belarus
BZD|Belize dollar|$|2|2.4|BZ|Belize
BMD|Bermudan dollar|$|2|1.2|BM|Bermuda
BTN|Bhutanese ngultrum|Nu.|2|110|BT|Bhutan
BOB|Bolivian boliviano|Bs|2|14|BO|Bolivia
BAM|Bosnian convertible mark|KM|2|2.2|BA|Bosnia & Herzegovina
BWP|Botswana pula|P|2|18|BW|Botswana
BRL|Brazilian real|R$|2|6.8|BR|Brazil
GBP|British pound|£|2|1.4|GB GG GS IM JE|United Kingdom, Britain, England, Scotland, Wales, Guernsey, South Georgia & South Sandwich Islands, Isle of Man, Jersey
BND|Brunei dollar|B$|2|0.5|BN|Brunei
BIF|Burundian franc|FBu|0|3600|BI|Burundi
KHR|Cambodian riel|៛|0|4500|KH|Cambodia
CAD|Canadian dollar|C$|2|1.5|CA|Canada
CVE|Cape Verdean escudo|Esc|2|120|CV|Cape Verde, Cabo Verde
XCG|Caribbean guilder|XCG|2|2.1|CW SX|Curaçao, Sint Maarten
KYD|Cayman Islands dollar|$|2|1|KY|Cayman Islands
XAF|Central African CFA franc|FCFA|0|740|CF CG CM GA GQ TD|Central African Republic, Congo, Brazzaville, Cameroon, Gabon, Equatorial Guinea, Chad
XPF|CFP franc|F|2|130|NC PF WF|New Caledonia, French Polynesia, Wallis & Futuna
CLP|Chilean peso|$|0.|1200|CL|Chile
CNY|Chinese yuan|¥|2|7.5|CN|China
COP|Colombian peso|$|0.|4200|CO|Colombia
KMF|Comorian franc|CF|0|550|KM|Comoros
CDF|Congolese franc|FC|2|2800|CD|DR Congo, Kinshasa
CRC|Costa Rican colón|₡|2|530|CR|Costa Rica
CUP|Cuban peso|$|2|130|CU|Cuba
CZK|Czech koruna|Kč|2|27|CZ|Czechia, Czech Republic
DKK|Danish krone|kr|2|8.4|DK FO GL|Denmark, Faroe Islands, Greenland
DJF|Djiboutian franc|Fdj|0|210|DJ|Djibouti
DOP|Dominican peso|RD$|2|73|DO|Dominican Republic
XCD|East Caribbean dollar|EC$|2|3.2|AG AI DM GD KN LC MS VC|Antigua & Barbuda, Anguilla, Dominica, Grenada, St. Kitts & Nevis, St. Lucia, Montserrat, St. Vincent & Grenadines
EGP|Egyptian pound|E£|2|65|EG|Egypt
ERN|Eritrean nakfa|Nfk|2|18|ER|Eritrea
ETB|Ethiopian birr|Br|2|190|ET|Ethiopia
EUR|Euro|€|2|1.7|AD AT AX BE BG BL CY DE EE ES FI FR GF GP GR HR IE IT LT LU LV MC ME MF MQ MT NL PM PT RE SI SK SM TF VA YT XK|Andorra, Austria, Åland Islands, Belgium, Bulgaria, St. Barthélemy, Cyprus, Germany, Estonia, Spain, Finland, France, French Guiana, Guadeloupe, Greece, Croatia, Ireland, Italy, Lithuania, Luxembourg, Latvia, Monaco, Montenegro, St. Martin, Martinique, Malta, Netherlands, Holland, St. Pierre & Miquelon, Portugal, Réunion, Slovenia, Slovakia, San Marino, French Southern Territories, Vatican City, Mayotte, Kosovo
FKP|Falkland Islands pound|£|2|0.94|FK|Falkland Islands
FJD|Fijian dollar|$|2|2.8|FJ|Fiji
GMD|Gambian dalasi|D|2|90|GM|Gambia
GEL|Georgian lari|₾|2|3.1|GE|Georgia
GHS|Ghanaian cedi|GH₵|2|14|GH|Ghana
GIP|Gibraltar pound|£|2|0.94|GI|Gibraltar
GTQ|Guatemalan quetzal|Q|2|9.2|GT|Guatemala
GNF|Guinean franc|FG|0|11000|GN|Guinea
GYD|Guyanese dollar|$|2|250|GY|Guyana
HTG|Haitian gourde|G|2|160|HT|Haiti
HNL|Honduran lempira|L|2|32|HN|Honduras
HKD|Hong Kong dollar|HK$|2|25|HK|Hong Kong
HUF|Hungarian forint|Ft|2|410|HU|Hungary
ISK|Icelandic króna|kr|2|150|IS|Iceland
INR|Indian rupee|₹|2|100|IN|India
IDR|Indonesian rupiah|Rp|0.|10000|ID|Indonesia
IRR|Iranian rial|IRR|0|40000|IR|Iran
IQD|Iraqi dinar|IQD|0|1800|IQ|Iraq
ILS|Israeli new shekel|₪|2|4|IL PS|Israel, Palestine
JMD|Jamaican dollar|J$|2|190|JM|Jamaica
JPY|Japanese yen|¥|0|170|JP|Japan
JOD|Jordanian dinar|JOD|3|0.85|JO|Jordan
KZT|Kazakhstani tenge|₸|2|550|KZ|Kazakhstan
KES|Kenyan shilling|KSh|2|160|KE|Kenya
KWD|Kuwaiti dinar|KWD|3|0.37|KW|Kuwait
KGS|Kyrgyzstani som|KGS|2|100|KG|Kyrgyzstan
LAK|Lao kip|₭|0|25000|LA|Laos
LBP|Lebanese pound|LL|0|110000|LB|Lebanon
LSL|Lesotho loti|L|2|21|LS|Lesotho
LRD|Liberian dollar|$|2|190|LR|Liberia
LYD|Libyan dinar|LYD|3|0.5|LY|Libya
MOP|Macanese pataca|MOP$|2|9.7|MO|Macao, Macau
MKD|Macedonian denar|den|2|69|MK|North Macedonia
MGA|Malagasy ariary|Ar|0|5500|MG|Madagascar
MWK|Malawian kwacha|MK|2|2100|MW|Malawi
MYR|Malaysian ringgit|RM|2|2|MY|Malaysia
MVR|Maldivian rufiyaa|Rf|2|19|MV|Maldives
MRU|Mauritanian ouguiya|UM|2|49|MR|Mauritania
MUR|Mauritian rupee|Rs|2|57|MU|Mauritius
MXN|Mexican peso|$|2|24|MX|Mexico
MDL|Moldovan leu|L|2|22|MD|Moldova
MNT|Mongolian tugrik|₮|2|4300|MN|Mongolia
MAD|Moroccan dirham|DH|2|12|EH MA|Western Sahara, Morocco
MZN|Mozambican metical|MT|2|77|MZ|Mozambique
MMK|Myanmar kyat|K|0|3000|MM|Myanmar, Burma
NAD|Namibian dollar|N$|2|21|NA|Namibia
NPR|Nepalese rupee|Rs|2|170|NP|Nepal
NZD|New Zealand dollar|NZ$|2|2.6|CK NU NZ PN TK|Cook Islands, Niue, New Zealand, Pitcairn Islands, Tokelau
NIO|Nicaraguan córdoba|C$|2|44|NI|Nicaragua
NGN|Nigerian naira|₦|2|1700|NG|Nigeria
KPW|North Korean won|KPW|0|1000|KP|North Korea
NOK|Norwegian krone|kr|2|12|BV NO SJ|Bouvet Island, Norway, Svalbard & Jan Mayen
OMR|Omani rial|OMR|3|0.46|OM|Oman
PKR|Pakistani rupee|Rs|2|260|PK|Pakistan
PAB|Panamanian balboa|B/.|2|1.2|PA|Panama
PGK|Papua New Guinean kina|K|2|5.4|PG|Papua New Guinea
PYG|Paraguayan guarani|₲|0.|7500|PY|Paraguay
PEN|Peruvian sol|S/|2|4.2|PE|Peru
PHP|Philippine peso|₱|2|60|PH|Philippines
PLN|Polish zloty|zł|2|5|PL|Poland
QAR|Qatari riyal|QAR|2|4.4|QA|Qatar
RON|Romanian leu|lei|2|6|RO|Romania
RUB|Russian ruble|₽|2|99|RU|Russia
RWF|Rwandan franc|RF|0|1800|RW|Rwanda
SVC|Salvadoran colón|₡|2|10|SV|El Salvador
WST|Samoan tala|WS$|2|3.4|WS|Samoa
STN|São Tomé & Príncipe dobra|Db|2|28|ST|São Tomé & Príncipe
SAR|Saudi riyal|SAR|2|2.2|SA|Saudi Arabia
RSD|Serbian dinar|din|2|130|RS|Serbia
SCR|Seychellois rupee|SR|2|17|SC|Seychelles
SLE|Sierra Leonean leone|Le|2|28|SL|Sierra Leone
SGD|Singapore dollar|S$|2|2.8|SG|Singapore
SBD|Solomon Islands dollar|$|2|9.9|SB|Solomon Islands
SOS|Somali shilling|Sh|0|690|SO|Somalia
ZAR|South African rand|R|2|21|ZA|South Africa
KRW|South Korean won|₩|0|1650|KR|South Korea
SSP|South Sudanese pound|SSP|2|7400|SS|South Sudan
LKR|Sri Lankan rupee|Rs|2|300|LK|Sri Lanka
SHP|St. Helena pound|£|2|0.94|SH|St. Helena
SDG|Sudanese pound|SDG|2|650|SD|Sudan
SRD|Surinamese dollar|$|2|45|SR|Suriname
SZL|Swazi lilangeni|E|2|21|SZ|Eswatini, Swaziland
SEK|Swedish krona|kr|2|13|SE|Sweden
CHF|Swiss franc|CHF|2|1.7|CH LI|Switzerland, Liechtenstein
SYP|Syrian pound|SYP|2|150|SY|Syria
TWD|Taiwan dollar|NT$|2|28|TW|Taiwan
TJS|Tajikistani somoni|TJS|2|11|TJ|Tajikistan
TZS|Tanzanian shilling|TSh|0|3400|TZ|Tanzania
THB|Thai baht|฿|2|35|TH|Thailand
TOP|Tongan pa'anga|T$|2|2.9|TO|Tonga
TTD|Trinidad & Tobago dollar|TT$|2|8.1|TT|Trinidad & Tobago
TND|Tunisian dinar|DT|3|3.7|TN|Tunisia
TRY|Turkish lira|₺|2|62|TR|Turkey, Türkiye
TMT|Turkmenistani manat|TMT|2|4.2|TM|Turkmenistan
AED|UAE dirham|AED|2|2.7|AE|United Arab Emirates, Dubai, Abu Dhabi
UGX|Ugandan shilling|USh|0|5100|UG|Uganda
UAH|Ukrainian hryvnia|₴|2|54|UA|Ukraine
UYU|Uruguayan peso|$U|2|50|UY|Uruguay
USD|US dollar|$|2|0.9|AS BQ EC FM GU IO MH MP PR PW TC TL UM US VG VI|American Samoa, Caribbean Netherlands, Ecuador, Micronesia, Guam, British Indian Ocean Territory, Marshall Islands, Northern Mariana Islands, Puerto Rico, Palau, Turks & Caicos Islands, Timor-Leste, East Timor, U.S. Outlying Islands, United States, America, USA, British Virgin Islands, U.S. Virgin Islands
UZS|Uzbekistani som|so'm|0|14000|UZ|Uzbekistan
VUV|Vanuatu vatu|VT|0|150|VU|Vanuatu
VES|Venezuelan bolívar|Bs|2|900|VE|Venezuela
VND|Vietnamese dong|₫|0.|20000|VN|Vietnam
XOF|West African CFA franc|CFA|0|740|BF BJ CI GW ML NE SN TG|Burkina Faso, Benin, Ivory Coast, Côte d'Ivoire, Guinea-Bissau, Mali, Niger, Senegal, Togo
YER|Yemeni rial|YER|0|280|YE|Yemen
ZMW|Zambian kwacha|K|2|27|ZM|Zambia
ZWG|Zimbabwe gold|ZWG|2|32|ZW|Zimbabwe
""";
