import 'package:dio/dio.dart';
import '../utils/logger.dart';

class WaifuApiService {
  final Dio _dio = Dio();
  final String baseUrl;

  WaifuApiService({this.baseUrl = 'https://api.waifu.pics/sfw/waifu'});

  Future<String> getRandomImageUrl() async {
    try {
      Logger.debug('Fetching random image from: $baseUrl');

      final response = await _dio.get(
        baseUrl,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'User-Agent': 'AnimeTelegramBot/1.0',
          },
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final imageUrl = data['url'] as String;

        Logger.debug('Successfully fetched image URL: $imageUrl');
        return imageUrl;
      } else {
        throw Exception('API returned status code: ${response.statusCode}');
      }
    } on DioException catch (e) {
      if (e.response != null) {
        throw Exception(
          'API error: ${e.response!.statusCode} - ${e.response!.statusMessage}',
        );
      } else {
        throw Exception('Network error: ${e.message}');
      }
    } catch (e) {
      throw Exception('Failed to fetch image: $e');
    }
  }

  Future<String> getRandomImageByType(String type) async {
    try {
      final url = 'https://api.waifu.pics/sfw/$type';
      Logger.debug('Fetching $type image from: $url');

      final response = await _dio.get(url);

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        return data['url'] as String;
      } else {
        throw Exception('API returned status code: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to fetch $type image: $e');
    }
  }

  Future<List<String>> getMultipleImages(int count) async {
    try {
      final List<String> urls = [];

      for (int i = 0; i < count; i++) {
        final url = await getRandomImageUrl();
        urls.add(url);
        await Future.delayed(const Duration(milliseconds: 100));
      }

      return urls;
    } catch (e) {
      throw Exception('Failed to fetch multiple images: $e');
    }
  }
}
