import 'package:flutter/material.dart';

class ClipData {
  final String id;
  final String title;
  final double duration; // seconds
  final double startTrim;
  final double endTrim;
  final Color baseColor;

  ClipData({
    required this.id,
    required this.title,
    required this.duration,
    required this.startTrim,
    required this.endTrim,
    required this.baseColor,
  });
}

class EditorProvider extends ChangeNotifier {
  List<ClipData> _clips = [];
  double _currentTime = 0.0;
  bool _isPlaying = false;

  List<ClipData> get clips => _clips;
  double get currentTime => _currentTime;
  bool get isPlaying => _isPlaying;

  double get totalDuration {
    return _clips.fold(0, (sum, clip) => sum + (clip.endTrim - clip.startTrim));
  }

  void addMockClips() {
    if (_clips.isEmpty) {
      _clips = [
        ClipData(id: '1', title: 'A_roll.mp4', duration: 15, startTrim: 0, endTrim: 10, baseColor: const Color(0xFF7C3AED)),
        ClipData(id: '2', title: 'B_roll.mp4', duration: 12, startTrim: 0, endTrim: 8, baseColor: const Color(0xFF3B82F6)),
      ];
      notifyListeners();
    }
  }

  void setCurrentTime(double time) {
    _currentTime = time;
    if (_currentTime > totalDuration) _currentTime = totalDuration;
    if (_currentTime < 0) _currentTime = 0;
    notifyListeners();
  }

  void setPlaying(bool playing) {
    _isPlaying = playing;
    notifyListeners();
  }

  void updatePlayheadProgress(double deltaMs) {
    if (_isPlaying) {
      _currentTime += (deltaMs / 1000);
      if (_currentTime >= totalDuration) {
        _currentTime = totalDuration;
        _isPlaying = false;
      }
      notifyListeners();
    }
  }

  void clear() {
    _clips.clear();
    _currentTime = 0;
    _isPlaying = false;
    notifyListeners();
  }
}
