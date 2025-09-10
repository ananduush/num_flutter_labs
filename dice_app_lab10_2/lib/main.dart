import 'dart:math';
import 'package:flutter/material.dart';

// Use time-based seed for better randomness across app sessions
final randomizer = Random(DateTime.now().millisecondsSinceEpoch);

void main() {
  runApp(
    const MaterialApp(
      home: Scaffold(
        body: BodyContainer(),
      ),
    ),
  );
}

class BodyContainer extends StatelessWidget {
  const BodyContainer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color.fromARGB(255, 5, 109, 60), Color.fromARGB(255, 176, 204, 202)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Center(
        child: ShooOrhilt(),
      ),
    );
  }
}

class StyledText extends StatelessWidget {
  final String text;
  const StyledText(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 28,
        color: Color.fromARGB(200, 255, 255, 255),
        fontWeight: FontWeight.bold,
      ),
    );
  }
}

class ShooOrhilt extends StatefulWidget {
  const ShooOrhilt({super.key});

  @override
  State<ShooOrhilt> createState() {
    return _ShooOrhiltState();
  }
}

class _ShooOrhiltState extends State<ShooOrhilt> {
  var currentDiceRoll = 2;
  int player1Guess = 0;
  int player2Guess = 0;
  bool hasGuessed = false;

  void setPlayer1Guess(int guess) {
    setState(() {
      player1Guess = guess;
      checkIfBothGuessed();
    });
  }

  void setPlayer2Guess(int guess) {
    setState(() {
      player2Guess = guess;
      checkIfBothGuessed();
    });
  }

  void checkIfBothGuessed() {
    if (player1Guess > 0 && player2Guess > 0) {
      hasGuessed = true;
    }
  }

  void rollDice() {
    setState(() {
      currentDiceRoll = randomizer.nextInt(6) + 1;
    });
    
    // Check winners and show SnackBar
    String message = '';
    if (player1Guess == currentDiceRoll && player2Guess == currentDiceRoll) {
      message = 'Both players win! 🎉';
    } else if (player1Guess == currentDiceRoll) {
      message = 'Player 1 wins! 🎉';
    } else if (player2Guess == currentDiceRoll) {
      message = 'Player 2 wins! 🎉';
    } else {
      message = 'No one wins this round! 😔';
    }
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 3),
      ),
    );
    
    // Reset game
    setState(() {
      player1Guess = 0;
      player2Guess = 0;
      hasGuessed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Player 2 buttons (rotated 180 degrees)
        Transform.rotate(
          angle: 3.141592, // 180 degrees
          child: Column(
            children: [
              const StyledText('Player 2'),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(6, (i) => 
                  ElevatedButton(
                    onPressed: hasGuessed ? null : () => setPlayer2Guess(i + 1),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: player2Guess == i + 1 ? Colors.orange : null,
                    ),
                    child: Text('${i + 1}'),
                  )
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
        
        const SizedBox(height: 20),
        
        // Dice image
        Image.asset(
          'lib/images/dice-$currentDiceRoll.png',
          width: 200,
        ),
        
        const SizedBox(height: 20),
        
        // Roll button
        TextButton(
          onPressed: hasGuessed ? rollDice : null,
          style: TextButton.styleFrom(
            foregroundColor: Colors.white,
            textStyle: const TextStyle(fontSize: 24),
            backgroundColor: hasGuessed ? Colors.green : Colors.grey,
          ),
          child: Text(hasGuessed ? 'Шоог орхих' : 'Хоёулаа тааварлаарай'),
        ),
        
        const SizedBox(height: 30),
        
        // Player 1 buttons
        Column(
          children: [
            const StyledText('Player 1'),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(6, (i) => 
                ElevatedButton(
                  onPressed: hasGuessed ? null : () => setPlayer1Guess(i + 1),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: player1Guess == i + 1 ? Colors.blue : null,
                  ),
                  child: Text('${i + 1}'),
                )
              ),
            ),
          ],
        ),
      ],
    );
  }
}
