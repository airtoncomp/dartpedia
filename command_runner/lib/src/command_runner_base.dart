import 'dart:async';
import 'dart:io';
import 'dart:collection';
import 'arguments.dart';
import 'exceptions.dart';
//import 'package:http/http.dart' as http;

class CommandRunner {
    CommandRunner({this.onOutput, this.onError});

    FutureOr<void> Function(String)? onOutput;
    FutureOr<void> Function(Object)? onError;

    final Map<String, Command> _commands = <String, Command>{};

    UnmodifiableSetView<Command> get commands =>
        UnmodifiableSetView<Command>(<Command>{..._commands.values});

    Future<void> run(List<String> input) async {
        try {
            final ArgResults results = parse(input);
            if (results.command != null) {
                Object? output = await results.command!.run(results);
                if (onOutput != null) {
                    await onOutput!(output.toString());
                } else {
                    print(output.toString());
                }
            }
        } on Exception catch (exception) {
            if (onError != null) {
                onError!(exception);
            } else {
                rethrow;
            }
        }
    }

    void addCommand(Command command) {
        _commands[command.name] = command;
        command.runner = this;
    }

    ArgResults parse(List<String> input) {
        ArgResults results = ArgResults();
        if (input.isEmpty) return results;

        if (_commands.containsKey(input.first)) {
            results.command = _commands[input.first];
            input = input.sublist(1);
        } else {
            throw ArgumentException(
                'The first word of input must be a command.',
                null,
                input.first,
            );
        }

        Map<Option, Object?> inputOptions = {};
        int i = 0;

        while (i < input.length) {
            if (input[i].startsWith('-')) {
                var base = _removeDash(input[i]);
                var option = results.command!.options.firstWhere(
                    (option) => option.name == base || option.abbr == base,
                    orElse: () {
                        throw ArgumentException(
                            'Unknown option ${input[i]}',
                            results.command!.name,
                            input[i],
                        );
                    },
                );

                if (option.type == OptionType.flag) {
                    inputOptions[option] = true;
                    i++;
                    continue;
                }

                if (option.type == OptionType.option) {
                    if (i + 1 >= input.length) {
                        throw ArgumentException(
                            'Option ${option.name} requires an argument',
                            results.command!.name,
                            option.name,
                        );
                    }
                    if (input[i + 1].startsWith('-')) {
                        throw ArgumentException(
                            'Option ${option.name} requires an argument, but got another option ${input[i + 1]}',
                            results.command!.name,
                            option.name,
                        );
                    }
                    var arg = input[i + 1];
                    inputOptions[option] = arg;
                    i++;
                } 
            } else {
                if (results.commandArg != null && results.commandArg!.isNotEmpty) {
                    throw ArgumentException(
                        'Commands can only have up to one argument.',
                        results.command!.name,
                        input[i],
                    );
                }
                results.commandArg = input[i];
            }
            i++;
        }
        results.options = inputOptions;

        return results;
    }

    String _removeDash(String input) {
        if (input.startsWith('-')) {
            return input.substring(2);
        }
        if (input.startsWith('-')) {
            return input.substring(1);
        }
        return input;
    }

    String get usage {
        final exeFile = Platform.script.path.split('/').last;
        return 'Usage: dart bin/$exeFile <command> [commandArg?] [...options?]';
    }
}
/*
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
*/
