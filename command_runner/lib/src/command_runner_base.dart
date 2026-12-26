import 'dart:io';
import 'dart:collection';
import 'arguments.dart';
import 'package:http/http.dart' as http;

class CommandRunner {
    final Map<String, Command> _commands = <String, Command>{};

    UnmodifiableSetView<Command> get commands =>
        UnmodifiableSetView<Command>(<Command>{..._commands.values});

    Future<void> run(List<String> input) async {
        final ArgResults results = parse(input);
        if (results.command != null) {
            Object? output = await results.command!.run(results);
            print(output.toString());
        }
    }

    void addCommand(Command command) {
        _commands[command.name] = command;
        command.runner = this;
    }

    ArgResults parse(List<String> input) {
        var results = ArgResults();
        results.command = _commands[input.first];
        return results;
    }

    String get usage {
        final exeFile = Platform.script.path.split('/').last;
        return 'Usage: dart bin/$exeFile <command> [commandArg?] [...options?]';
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

