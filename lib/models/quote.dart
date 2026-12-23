/// Satu kutipan motivasi beserta penulisnya.
class Quote {
  const Quote({required this.text, required this.author});

  final String text;
  final String author;

  /// Membuat object dari JSON yang dikirim server.
  factory Quote.fromJson(Map<String, dynamic> json) =>
      Quote(text: json['quote'] as String, author: json['author'] as String);

  /// Mengubah object menjadi JSON untuk dikirim atau disimpan.
  Map<String, dynamic> toJson() => {'quote': text, 'author': author};
}
