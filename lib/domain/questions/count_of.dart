/// "1 ten", "3 tens": [n] of a noun given in the plural ending in s.
String countOf(int n, String plural) =>
    '$n ${n == 1 ? plural.substring(0, plural.length - 1) : plural}';
