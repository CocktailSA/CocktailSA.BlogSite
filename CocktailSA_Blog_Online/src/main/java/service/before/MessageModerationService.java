package service.before;

import model.before.ModerationResult;

public interface MessageModerationService {
    ModerationResult review(String nickname, String content, String website);
}
