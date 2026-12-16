class Parser {
  final String url;
  final String name;
  final int calories;
  final double protein;
  final double fats;
  final double carbs;

  Parser({
    required this.url,
    required this.name,
    required this.calories,
    required this.protein,
    required this.fats,
    required this.carbs,
  });


// Split the string from the QR code to extract the MAC address
static Parser? parseDetails(String qrContent) {
  try {
    final List<String> parts = qrContent.split(';');
    if(parts.length!=6 || !parts[0].contains('shorturl.at/')){
      return null;
    }
    return Parser(
      url:parts[0].trim(),
      name:parts[1].trim(),
      calories:int.parse(parts[2].trim()),
      protein:double.parse(parts[3].trim()),
      fats:double.parse(parts[4].trim()),
      carbs:double.parse(parts[5].trim()),
    );
  } catch (e) {
    return null;
  }
}
}