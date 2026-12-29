package service.before;

import model.before.Mood;

public interface MoodService {
    Mood current();

    Mood refresh();
}
