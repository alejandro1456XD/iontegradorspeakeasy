// Texto en el idioma que se estudia. Los archivos nuevos usan la clave "t";
// los del japonés conservan "ja".
String targetText(Map<String, dynamic> json) {
  return (json['t'] ?? json['ja']) as String;
}
