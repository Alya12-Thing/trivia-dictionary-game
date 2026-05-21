import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:async';

void main() {
  runApp(const FlipMemorizationGame());
}

class FlipMemorizationGame extends StatelessWidget {
  const FlipMemorizationGame({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(primarySwatch: Colors.blue),
      debugShowCheckedModeBanner: false,
      home: const SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Navigate to ModeSelectionPage after 3 seconds
    Timer(const Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const ModeSelectionPage()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SizedBox.expand(
        child: Image.asset(
          'assets/images/splash_bg.png',
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}

// Mode Selection Page
class ModeSelectionPage extends StatelessWidget {
  const ModeSelectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/images/mode_selection_bg3.jpg"),
            fit: BoxFit.cover,
          ),
        ),
        child: Row(
          children: [
            // Left side: Dictionary Mode
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  SizedBox(
                    width: 200,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepOrangeAccent,
                        shadowColor: Colors.amber,
                        elevation: 8,
                      ),
                      child: const Text(
                        "ENTER",
                        style: TextStyle(
                          fontSize: 15,
                          fontFamily: "FantasyFont",
                          color: Colors.amber,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const QuizPage(mode: "dictionary"),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 300),
                ],
              ),
            ),

            // Right side: Trivia Mode
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  SizedBox(
                    width: 200,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueAccent,
                        shadowColor: Colors.blue,
                        elevation: 8,
                      ),
                      child: const Text(
                        "ENTER",
                        style: TextStyle(
                          fontSize: 15,
                          fontFamily: "FantasyFont",
                          color: Colors.amberAccent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const QuizPage(mode: "trivia"),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 300),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Quiz Page
class QuizPage extends StatefulWidget {
  final String mode;
  const QuizPage({super.key, required this.mode});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  String clue = "";
  List<String> options = [];
  String correctAnswer = "";
  String feedback = "";

  @override
  void initState() {
    super.initState();
    fetchQuestion();
  }

  Future<void> fetchQuestion() async {
    if (widget.mode == "dictionary") {
      try {
        final randomWordResponse = await http.get(
          Uri.parse("https://random-word-api.herokuapp.com/word?number=4"),
        );

        if (randomWordResponse.statusCode == 200) {
          final words = List<String>.from(jsonDecode(randomWordResponse.body));
          final correctWord = words.first;

          final dictResponse = await http.get(
            Uri.parse(
                "https://api.dictionaryapi.dev/api/v2/entries/en/$correctWord"),
          );

          if (dictResponse.statusCode == 200) {
            final data = jsonDecode(dictResponse.body);
            final definition =
                data[0]["meanings"][0]["definitions"][0]["definition"];

            setState(() {
              clue = definition;
              correctAnswer = correctWord;
              options = words..shuffle();
              feedback = "";
            });
          } else {
            fetchQuestion();
          }
        }
      } catch (e) {
        setState(() {
          clue = "Error fetching dictionary question.";
          options = [];
        });
      }
    } else if (widget.mode == "trivia") {
      final response = await http.get(
        Uri.parse("https://opentdb.com/api.php?amount=1&type=multiple"),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final result = data["results"][0];
        final question = result["question"];
        final correct = result["correct_answer"];
        final incorrect = List<String>.from(result["incorrect_answers"]);

        setState(() {
          clue = question;
          correctAnswer = correct;
          options = [correct, ...incorrect]..shuffle();
          feedback = "";
        });
      }
    }
  }

  void checkAnswer(String choice) {
    setState(() {
      feedback = (choice == correctAnswer) ? "✅ Correct!" : "❌ Wrong!";
    });
  }

  @override
  Widget build(BuildContext context) {
    // Background image based on mode
    String backgroundImage = widget.mode == "dictionary"
        ? "assets/images/dictionary_bg.png"
        : "assets/images/trivia_bg.png";

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(backgroundImage),
            fit: BoxFit.cover,
          ),
        ),
        child: clue.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : Center(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Clue box
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.6),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          "Clue: $clue",
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 18,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),

                      // Centered options
                      Column(
                        children: options
                            .map((opt) => Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 8.0),
                                  child: SizedBox(
                                    width: 250,
                                    child: ElevatedButton(
                                      onPressed: () => checkAnswer(opt),
                                      child: Text(opt,
                                          textAlign: TextAlign.center),
                                    ),
                                  ),
                                ))
                            .toList(),
                      ),

                      const SizedBox(height: 20),

                      // Feedback + Next Question
                      Column(
                        children: [
                          Text(
                            feedback,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.yellow,
                            ),
                          ),
                          const SizedBox(height: 50),
                          ElevatedButton(
                            onPressed: fetchQuestion,
                            child: const Text("Next Question"),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
