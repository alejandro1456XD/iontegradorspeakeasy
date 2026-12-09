// Quita las alternativas ("yon / shi") para que el audio lea solo una.
String speakable(String ja) => ja.split(' / ').first;