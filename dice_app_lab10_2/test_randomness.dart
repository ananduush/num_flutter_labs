import 'dart:math';

void main() {
  // Test current implementation
  print('=== Testing Current Random Implementation ===');
  final currentRandomizer = Random();
  testRandomness('Current Random()', currentRandomizer);
  
  print('\n=== Testing Improved Random Implementation ===');
  // Test with better seeding using current time
  final improvedRandomizer = Random(DateTime.now().millisecondsSinceEpoch);
  testRandomness('Time-seeded Random()', improvedRandomizer);
  
  print('\n=== Testing Secure Random Implementation ===');
  // Test with secure random
  final secureRandomizer = Random.secure();
  testRandomness('Random.secure()', secureRandomizer);
}

void testRandomness(String testName, Random randomizer) {
  const int totalRolls = 10000;
  Map<int, int> distribution = {1: 0, 2: 0, 3: 0, 4: 0, 5: 0, 6: 0};
  
  // Perform many dice rolls
  for (int i = 0; i < totalRolls; i++) {
    int roll = randomizer.nextInt(6) + 1;
    distribution[roll] = distribution[roll]! + 1;
  }
  
  print('\n$testName Results ($totalRolls rolls):');
  double expectedPercentage = 100.0 / 6; // ~16.67%
  
  for (int face = 1; face <= 6; face++) {
    int count = distribution[face]!;
    double percentage = (count / totalRolls) * 100;
    double deviation = (percentage - expectedPercentage).abs();
    
    print('Face $face: $count times (${percentage.toStringAsFixed(2)}%) '
          'Deviation: ${deviation.toStringAsFixed(2)}%');
  }
  
  // Calculate chi-square test for randomness
  double chiSquare = 0.0;
  double expected = totalRolls / 6.0;
  for (int face = 1; face <= 6; face++) {
    double observed = distribution[face]!.toDouble();
    chiSquare += pow((observed - expected), 2) / expected;
  }
  
  print('Chi-square value: ${chiSquare.toStringAsFixed(4)}');
  print('(Good randomness: chi-square should be close to 5.0 for 6-sided die)');
  
  // Check for suspicious patterns
  bool hasPattern = false;
  for (int face = 1; face <= 6; face++) {
    double percentage = (distribution[face]! / totalRolls) * 100;
    if ((percentage - expectedPercentage).abs() > 3.0) {
      hasPattern = true;
      break;
    }
  }
  
  if (hasPattern) {
    print('⚠️  WARNING: Potential pattern detected - large deviations from expected distribution');
  } else {
    print('✅ Distribution looks reasonably random');
  }
}