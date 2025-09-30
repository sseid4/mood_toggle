import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Theme data structure
class AppTheme {
  final String name;
  final Color happyColor;
  final Color sadColor;
  final Color excitedColor;
  final Color backgroundColor;
  final Color textColor;
  final Color cardColor;

  AppTheme({
    required this.name,
    required this.happyColor,
    required this.sadColor,
    required this.excitedColor,
    required this.backgroundColor,
    required this.textColor,
    required this.cardColor,
  });
}

// Theme Model - Manages app themes
class ThemeModel with ChangeNotifier {
  int _currentThemeIndex = 0;

  final List<AppTheme> _themes = [
    // Default theme
    AppTheme(
      name: 'Default',
      happyColor: Colors.yellow,
      sadColor: Colors.blueGrey,
      excitedColor: Color.fromARGB(255, 234, 183, 205),
      backgroundColor: Colors.white,
      textColor: Colors.black,
      cardColor: Colors.white,
    ),
    // Dark theme
    AppTheme(
      name: 'Dark',
      happyColor: Colors.amber.shade600,
      sadColor: Colors.blue.shade800,
      excitedColor: Colors.purple.shade400,
      backgroundColor: Colors.grey.shade900,
      textColor: Colors.white,
      cardColor: Colors.grey.shade800,
    ),
    // Pastel theme
    AppTheme(
      name: 'Pastel',
      happyColor: Colors.yellow.shade100,
      sadColor: Colors.blue.shade100,
      excitedColor: Colors.pink.shade100,
      backgroundColor: Colors.grey.shade50,
      textColor: Colors.grey.shade800,
      cardColor: Colors.white,
    ),
  ];

  List<AppTheme> get themes => _themes;
  AppTheme get currentTheme => _themes[_currentThemeIndex];
  int get currentThemeIndex => _currentThemeIndex;

  void setTheme(int index) {
    if (index >= 0 && index < _themes.length) {
      _currentThemeIndex = index;
      notifyListeners();
    }
  }
}

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => MoodModel()),
        ChangeNotifierProvider(create: (context) => ThemeModel()),
      ],
      child: MyApp(),
    ),
  );
}

// Mood Model - The "Brain" of our app
class MoodModel with ChangeNotifier {
  String _currentMood = '😊';
  String _currentMoodName = 'Happy'; // Add mood name tracking
  Map<String, int> _moodCounts = {'Happy': 0, 'Sad': 0, 'Excited': 0};
  List<String> _moodHistory = []; // Add history list

  Map<String, int> get moodCounts => _moodCounts;
  List<String> get moodHistory => _moodHistory; // Add history getter

  String get currentMood => _currentMood;
  String get currentMoodName => _currentMoodName;

  void setHappy() {
    _currentMood = '😊';
    _currentMoodName = 'Happy';
    _moodCounts['Happy'] = _moodCounts['Happy']! + 1;
    _addToHistory('Happy'); // Add to history
    notifyListeners();
  }

  void setSad() {
    _currentMood = '😢';
    _currentMoodName = 'Sad';
    _moodCounts['Sad'] = _moodCounts['Sad']! + 1;
    _addToHistory('Sad'); // Add to history
    notifyListeners();
  }

  void setExcited() {
    _currentMood = '🎉';
    _currentMoodName = 'Excited';
    _moodCounts['Excited'] = _moodCounts['Excited']! + 1;
    _addToHistory('Excited'); // Add to history
    notifyListeners();
  }

  // Random Mood Generator - Challenge 4
  void setRandomMood() {
    final random = Random();
    int randomIndex = random.nextInt(3); // Generate 0, 1, or 2

    switch (randomIndex) {
      case 0:
        setHappy();
        break;
      case 1:
        setSad();
        break;
      case 2:
        setExcited();
        break;
    }

    // Optional: Add special handling for random mood in history
    // You could modify _addToHistory to mark it as "Random" if desired
  }

  // Helper method to manage history (keep only last 3 items)
  void _addToHistory(String mood) {
    _moodHistory.insert(0, mood); // Add to beginning (most recent first)
    if (_moodHistory.length > 3) {
      _moodHistory.removeAt(3); // Remove oldest if more than 3
    }
  }

  // Get current background color based on mood and theme
  Color getCurrentBackgroundColor(AppTheme theme) {
    switch (_currentMoodName) {
      case 'Happy':
        return theme.happyColor;
      case 'Sad':
        return theme.sadColor;
      case 'Excited':
        return theme.excitedColor;
      default:
        return theme.backgroundColor;
    }
  }
}

// Main App Widget
class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mood Toggle Challenge',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: HomePage(),
    );
  }
}

// Home Page
class HomePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer2<MoodModel, ThemeModel>(
      builder: (context, moodModel, themeModel, child) {
        final theme = themeModel.currentTheme;
        return Scaffold(
          backgroundColor: moodModel.getCurrentBackgroundColor(theme),
          appBar: AppBar(
            title: Text(
              'Mood Toggle Challenge',
              style: TextStyle(color: theme.textColor),
            ),
            backgroundColor: theme.cardColor,
            actions: [
              IconButton(
                icon: Icon(Icons.palette, color: theme.textColor),
                onPressed: () => _showThemeSelector(context),
              ),
            ],
          ),
          body: SingleChildScrollView(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'How are you feeling?',
                    style: TextStyle(fontSize: 24, color: theme.textColor),
                  ),
                  SizedBox(height: 30),
                  MoodDisplay(),
                  SizedBox(height: 50),
                  MoodButtons(),
                  SizedBox(height: 20),
                  RandomMoodButton(),
                  SizedBox(height: 30),
                  MoodCounter(),
                  SizedBox(height: 20),
                  MoodHistory(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showThemeSelector(BuildContext context) {
    final themeModel = Provider.of<ThemeModel>(context, listen: false);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Choose Theme'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: themeModel.themes.asMap().entries.map((entry) {
              int index = entry.key;
              AppTheme theme = entry.value;
              return ListTile(
                title: Text(theme.name),
                leading: CircleAvatar(
                  backgroundColor: theme.happyColor,
                  child: Icon(Icons.palette, color: theme.textColor),
                ),
                trailing: themeModel.currentThemeIndex == index
                    ? Icon(Icons.check, color: Colors.green)
                    : null,
                onTap: () {
                  themeModel.setTheme(index);
                  Navigator.of(context).pop();
                },
              );
            }).toList(),
          ),
        );
      },
    );
  }
}

// Widget that displays mood counters
class MoodCounter extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer2<MoodModel, ThemeModel>(
      builder: (context, moodModel, themeModel, child) {
        final theme = themeModel.currentTheme;
        return Container(
          padding: EdgeInsets.all(16),
          margin: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.cardColor.withOpacity(0.8),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Column(
            children: [
              Text(
                'Mood Counter',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: theme.textColor,
                ),
              ),
              SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildCounterItem(
                    'Happy',
                    moodModel.moodCounts['Happy']!,
                    theme,
                  ),
                  _buildCounterItem('Sad', moodModel.moodCounts['Sad']!, theme),
                  _buildCounterItem(
                    'Excited',
                    moodModel.moodCounts['Excited']!,
                    theme,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCounterItem(String mood, int count, AppTheme theme) {
    return Column(
      children: [
        Text(
          mood,
          style: TextStyle(fontWeight: FontWeight.w500, color: theme.textColor),
        ),
        SizedBox(height: 4),
        Text(
          count.toString(),
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: _getMoodColor(mood, theme),
          ),
        ),
      ],
    );
  }

  Color _getMoodColor(String mood, AppTheme theme) {
    switch (mood) {
      case 'Happy':
        return theme.happyColor;
      case 'Sad':
        return theme.sadColor;
      case 'Excited':
        return theme.excitedColor;
      default:
        return theme.textColor;
    }
  }
}

// Widget that displays mood history
class MoodHistory extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer2<MoodModel, ThemeModel>(
      builder: (context, moodModel, themeModel, child) {
        final theme = themeModel.currentTheme;
        return Container(
          padding: EdgeInsets.all(16),
          margin: EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: theme.cardColor.withOpacity(0.8),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Column(
            children: [
              Text(
                'Mood History',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: theme.textColor,
                ),
              ),
              SizedBox(height: 12),
              _buildHistoryContent(moodModel.moodHistory, theme),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHistoryContent(List<String> history, AppTheme theme) {
    if (history.isEmpty) {
      return Text(
        'No history yet',
        style: TextStyle(
          color: theme.textColor.withOpacity(0.6),
          fontStyle: FontStyle.italic,
        ),
      );
    }

    return Column(
      children: history.asMap().entries.map((entry) {
        int index = entry.key;
        String mood = entry.value;
        return Padding(
          padding: EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: _getMoodColor(mood, theme),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12),
              Text(
                mood,
                style: TextStyle(fontSize: 16, color: theme.textColor),
              ),
              Spacer(),
              Text(_getMoodEmoji(mood), style: TextStyle(fontSize: 20)),
            ],
          ),
        );
      }).toList(),
    );
  }

  Color _getMoodColor(String mood, AppTheme theme) {
    switch (mood) {
      case 'Happy':
        return theme.happyColor;
      case 'Sad':
        return theme.sadColor;
      case 'Excited':
        return theme.excitedColor;
      default:
        return Colors.grey;
    }
  }

  String _getMoodEmoji(String mood) {
    switch (mood) {
      case 'Happy':
        return '😊';
      case 'Sad':
        return '😢';
      case 'Excited':
        return '🎉';
      default:
        return '😐';
    }
  }
}

// Widget that displays the current mood
class MoodDisplay extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<MoodModel>(
      builder: (context, moodModel, child) {
        String imagePath;
        switch (moodModel.currentMood) {
          case '😊':
            imagePath = 'assets/images/Happy.png';
            break;
          case '😢':
            imagePath = 'assets/images/Sad.png';
            break;
          case '🎉':
            imagePath = 'assets/images/excited.png';
            break;
          default:
            imagePath = 'assets/images/Neutral.png';
        }

        return Image.asset(
          imagePath,
          width: 150,
          height: 150,
          errorBuilder: (context, error, stackTrace) {
            // Fallback to emoji if image not found
            return Text(moodModel.currentMood, style: TextStyle(fontSize: 100));
          },
        );
      },
    );
  }
}

// Widget with buttons to change the mood
class MoodButtons extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeModel>(
      builder: (context, themeModel, child) {
        final theme = themeModel.currentTheme;
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Flexible(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.cardColor,
                  foregroundColor: theme.textColor,
                ),
                onPressed: () {
                  Provider.of<MoodModel>(context, listen: false).setHappy();
                },
                child: Text('Happy ☺️'),
              ),
            ),
            SizedBox(width: 8),
            Flexible(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.cardColor,
                  foregroundColor: theme.textColor,
                ),
                onPressed: () {
                  Provider.of<MoodModel>(context, listen: false).setSad();
                },
                child: Text('Sad 😔'),
              ),
            ),
            SizedBox(width: 8),
            Flexible(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.cardColor,
                  foregroundColor: theme.textColor,
                ),
                onPressed: () {
                  Provider.of<MoodModel>(context, listen: false).setExcited();
                },
                child: Text('Excited 🥳'),
              ),
            ),
          ],
        );
      },
    );
  }
}

// Random Mood Button - Challenge 4
class RandomMoodButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeModel>(
      builder: (context, themeModel, child) {
        return Container(
          margin: EdgeInsets.symmetric(horizontal: 32),
          child: ElevatedButton(
            style:
                ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple.shade600,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                  elevation: 8,
                  shadowColor: Colors.purple.withOpacity(0.5),
                ).copyWith(
                  backgroundColor: WidgetStateProperty.resolveWith<Color>((
                    Set<WidgetState> states,
                  ) {
                    if (states.contains(WidgetState.pressed)) {
                      return Colors.purple.shade400;
                    }
                    return Colors.purple.shade600;
                  }),
                ),
            onPressed: () {
              Provider.of<MoodModel>(context, listen: false).setRandomMood();
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.shuffle, color: Colors.white, size: 24),
                SizedBox(width: 8),
                Text(
                  'Random Mood 🤪',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
