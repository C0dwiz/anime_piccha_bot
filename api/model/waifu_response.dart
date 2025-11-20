class WaifuResponse {
  final String url;
  final String? message;
  final bool? isNsfw;

  WaifuResponse({required this.url, this.message, this.isNsfw});

  factory WaifuResponse.fromJson(Map<String, dynamic> json) {
    return WaifuResponse(url: json['url']);
  }

  Map<String, dynamic> toJson() {
    return {'url': url};
  }
}
