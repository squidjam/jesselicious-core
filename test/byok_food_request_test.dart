import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/services/byok_ai_types.dart';
import 'package:jesselicious/services/byok_food_request.dart';

void main() {
  const builder = ByokFoodRequestBuilder();

  test('keeps entered food source text visible in the exact request and labels its categories', () {
    const source = 'https://foods.example/product?id=4';
    final request = builder.build(
      requestId: 'food-test',
      legacyPrompt: 'Existing food prompt',
      foodSourceText: source,
      dataCategorySummary: 'Food name, label or URL',
    );

    expect(request.workflowId, AiWorkflowId.foodFromLabel);
    expect(request.userText, contains(source));
    expect(request.userText, contains('Jesselicious has not fetched any URL'));
    expect(request.systemText, contains('Do not open or fetch URLs'));
    expect(request.dataCategories, ['Food name, label or URL']);
    expect(request.validationError, isNull);
  });

  test('attaches only the supplied normalized image and leaves removal as an empty attachment list', () {
    final attachment = ByokAttachment(
      name: 'food-source.jpg',
      mimeType: 'image/jpeg',
      bytes: [0xff, 0xd8, 0xff, 0xd9],
    );
    final withImage = builder.build(
      requestId: 'food-image',
      legacyPrompt: 'Existing food prompt',
      foodSourceText: '',
      dataCategorySummary: 'Food label image',
      attachment: attachment,
    );
    final withoutImage = builder.build(
      requestId: 'food-no-image',
      legacyPrompt: 'Existing food prompt',
      foodSourceText: '',
      dataCategorySummary: 'Food label',
    );

    expect(withImage.attachments, hasLength(1));
    expect(withImage.attachments.single.bytes, attachment.bytes);
    expect(withoutImage.attachments, isEmpty);
  });
}
