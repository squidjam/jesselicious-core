import 'package:flutter_test/flutter_test.dart';
import 'package:jesselicious/l10n/l10n.dart';

void main() {
  test('provider-specific BYOK copy preserves locale and names the selected provider', () {
    setAppLanguage('de');
    final germanCopy = byokProviderText(t.byokPreviewDisclosure, 'OpenAI');
    expect(germanCopy, contains('OpenAI'));
    expect(germanCopy, isNot(contains('Gemini')));
    final anthropicCopy = byokProviderText(t.byokPreviewDisclosure, 'Anthropic');
    expect(anthropicCopy, contains('Anthropic'));
    expect(anthropicCopy, isNot(contains('Gemini')));

    setAppLanguage('en');
    expect(byokProviderText(t.byokPreviewDisclosure, 'OpenAI'), contains('selected provider'));
    expect(byokProviderText(t.byokPreviewDisclosure, 'Anthropic'), contains('selected provider'));
    expect(byokProviderText(t.byokPreviewDisclosure, 'Gemini'), contains('selected provider'));
  });
}
