import 'package:captain_link/models/coach_edit.dart';
import 'package:captain_link/models/exercise.dart';
import 'package:flutter_test/flutter_test.dart';

/// Exercise videos and the picture fallback (decided Dec 14).
void main() {
  test('YouTube ids from every common link shape', () {
    expect(youtubeId('https://www.youtube.com/watch?v=abc123'), 'abc123');
    expect(youtubeId('https://youtu.be/abc123?t=4'), 'abc123');
    expect(youtubeId('https://m.youtube.com/shorts/abc123'), 'abc123');
    expect(youtubeId('https://youtube.com/embed/abc123'), 'abc123');
    expect(youtubeId('https://vimeo.com/123'), isNull);
    expect(youtubeId(null), isNull);
  });

  test('picture order: my photo, then the GIF, then the thumbnail', () {
    const e = Exercise(id: 'x1', name: 'Squat');
    final withVideo = e.withEdit(
      const CoachEdit(exerciseId: 'x1', youtube: 'https://youtu.be/v1'),
    );
    expect(withVideo.imageUrls, [
      Exercise.gifFor('x1'),
      'https://img.youtube.com/vi/v1/hqdefault.jpg',
    ]);
    // A custom exercise has no GIF: the thumbnail is its picture.
    const mine = Exercise(id: 'c1', name: 'Band pull', custom: true);
    expect(
      mine
          .withEdit(
            const CoachEdit(exerciseId: 'c1', youtube: 'https://youtu.be/v2'),
          )
          .imageUrl,
      'https://img.youtube.com/vi/v2/hqdefault.jpg',
    );
  });

  test('a library exercise can be renamed and described by the coach', () {
    const e = Exercise(id: 'x1', name: 'Barbell Squat');
    final mine = e.withEdit(
      const CoachEdit(exerciseId: 'x1', name: 'سكوات', note: 'Slow down'),
    );
    expect(mine.name, 'سكوات');
    expect(mine.note, 'Slow down');
    expect(const CoachEdit(exerciseId: 'x1', note: '  ').isEmpty, isTrue);
  });
}
