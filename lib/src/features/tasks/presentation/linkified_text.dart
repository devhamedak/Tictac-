import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/theme.dart';

/// Plain text in which http(s) URLs are rendered as tappable links.
class LinkifiedText extends ConsumerWidget {
  const LinkifiedText({super.key, required this.text});

  final String text;

  static final _urlPattern = RegExp(r'https?://\S+');

  /// Punctuation that almost always belongs to the surrounding sentence,
  /// not the URL itself (e.g. the period in "See https://example.com.").
  static const _trailingPunctuation = {'.', ',', ';', ':', '!', '?'};

  /// Trims trailing sentence punctuation from a matched URL. A trailing
  /// ')' is only removed when the URL has more closing than opening
  /// parentheses, so URLs like `https://host/wiki/X_(topic)` stay intact.
  static String trimUrl(String url) {
    while (url.isNotEmpty) {
      final last = url[url.length - 1];
      final isParen =
          last == ')' &&
          ')'.allMatches(url).length > '('.allMatches(url).length;
      if (!_trailingPunctuation.contains(last) && !isParen) break;
      url = url.substring(0, url.length - 1);
    }
    return url;
  }

  Future<void> _launch(BuildContext context, WidgetRef ref, Uri uri) async {
    final launched = await ref
        .read(urlLauncherProvider)
        .launch(uri)
        .catchError((_) => false);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Couldn’t open that link.')));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final baseStyle = Theme.of(context).textTheme.bodyLarge;
    final linkStyle = baseStyle?.copyWith(
      color: TictacColors.orangeDeep,
      decoration: TextDecoration.underline,
    );

    final spans = <InlineSpan>[];
    var start = 0;
    for (final match in _urlPattern.allMatches(text)) {
      if (match.start > start) {
        spans.add(TextSpan(text: text.substring(start, match.start)));
      }
      final url = trimUrl(match.group(0)!);
      final uri = Uri.parse(url);
      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.baseline,
          baseline: TextBaseline.alphabetic,
          child: Semantics(
            container: true,
            link: true,
            linkUrl: uri,
            label: url,
            onTap: () => _launch(context, ref, uri),
            child: ExcludeSemantics(
              child: GestureDetector(
                onTap: () => _launch(context, ref, uri),
                child: Text(url, style: linkStyle),
              ),
            ),
          ),
        ),
      );
      // Trailing sentence punctuation resumes as plain text.
      start = match.start + url.length;
    }
    if (start < text.length) {
      spans.add(TextSpan(text: text.substring(start)));
    }

    return Text.rich(TextSpan(style: baseStyle, children: spans));
  }
}
