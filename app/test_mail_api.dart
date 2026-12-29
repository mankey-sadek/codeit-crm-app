// Test script to check if backend API returns different data for different folders
// Run: dart run test_mail_api.dart

import 'dart:convert';
import 'dart:io';

void main() async {
  print('🧪 Testing Mail API Endpoints...\n');

  // Replace with your actual API base URL
  final baseUrl = 'http://your-api-url'; // ← غيّر هذا لرابط الـ API الحقيقي
  
  final folders = ['inbox', 'sent', 'draft', 'trash'];
  
  for (final folder in folders) {
    print('📂 Testing: mail/$folder');
    try {
      final client = HttpClient();
      final request = await client.getUrl(Uri.parse('$baseUrl/mail/$folder?page=1'));
      
      // Add authentication headers if needed
      // request.headers.set('Authorization', 'Bearer YOUR_TOKEN');
      
      final response = await request.close();
      final responseBody = await response.transform(utf8.decoder).join();
      final data = jsonDecode(responseBody);
      
      print('   Status: ${response.statusCode}');
      print('   Items count: ${data['data']?.length ?? 0}');
      print('   First item: ${data['data']?.isNotEmpty == true ? data['data'][0]['subject'] : 'No items'}');
      print('');
      
      client.close();
    } catch (e) {
      print('   ❌ Error: $e\n');
    }
  }
  
  print('\n✅ Test completed!');
  print('\nExpected result:');
  print('  - Each folder should return DIFFERENT data');
  print('  - If all folders return the same data → Backend problem!');
}
