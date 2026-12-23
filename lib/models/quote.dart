/// Kutipan motivasi dari DummyJSON.
class Quote {
  const Quote({required this.text, required this.author});

  final String text;
  final String author;

  factory Quote.fromJson(Map<String, dynamic> json) =>
      Quote(text: json['quote'] as String, author: json['author'] as String);

  Map<String, dynamic> toJson() => {'quote': text, 'author': author};
}
