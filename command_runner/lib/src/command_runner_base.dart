import 'dart:io';
import 'package:http/http.dart' as http;

class CommandRunner {
    Future<void> run(List<String> input) async {
        print('CommandRunner received arguments: $input');
    }
}

void printUsage() {
    print("The following commands are valid: 'help', 'version', 'wikipedia <ARTICLE-TITLE>'");
}

Future<String> getWikipediaArticle(String articleTitle) async {
    final url = Uri.https(
        'en.wikipedia.org',
        '/api/rest_v1/page/summary/$articleTitle',
    );

    final response = await http.get(
        url,
        headers: {'User-Agent': 'Dartpedia/0.1 (test1234@gmail.com)'},
    );

    if (response.statusCode == 200) {
        return response.body;
    }

    return 'Error: Failed to fetch article "$articleTitle". Status code: ${response.statusCode}';
}

void searchWikipedia(List<String>? arguments) async {
    final String articleTitle;

    if (arguments == null || arguments.isEmpty) {
        print('Please provide a article title.');
        final inputFromStdin = stdin.readLineSync();
        if (inputFromStdin == null || inputFromStdin.isEmpty) {
            print('No article title provided. Exiting.');
            return;
        }
        articleTitle = inputFromStdin;
    } else {
        articleTitle = arguments.join(' ');
    }

    print('Looking up articles about "$articleTitle". Please wait.');
    
    var articleContent = await getWikipediaArticle(articleTitle);
    print(articleContent);
}

