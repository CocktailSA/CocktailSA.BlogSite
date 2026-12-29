package dao.before;

import model.before.Category;
import model.before.Message;
import model.before.Mood;
import model.before.Post;
import model.before.Profile;
import org.apache.ibatis.annotations.Param;

import java.util.List;
import java.util.Map;

public interface BlogMapper {
    Profile selectProfile();

    List<Category> selectCategories();

    List<Post> selectPosts(@Param("keyword") String keyword, @Param("categoryId") Integer categoryId,
                           @Param("offset") int offset, @Param("limit") int limit);

    int countPosts(@Param("keyword") String keyword, @Param("categoryId") Integer categoryId);

    List<Post> selectFeatured(@Param("limit") int limit);

    List<Post> selectLatest(@Param("limit") int limit);

    Post selectPostById(@Param("id") int id);

    int incrementViews(@Param("id") int id);

    Post selectPrevPost(@Param("id") int id);

    Post selectNextPost(@Param("id") int id);

    List<Post> selectRelated(@Param("categoryId") int categoryId, @Param("excludeId") int excludeId,
                             @Param("limit") int limit);

    Map<String, Object> selectStats();

    List<Message> selectMessages(@Param("offset") int offset, @Param("limit") int limit);

    int countMessages();

    List<Message> selectRecentMessages(@Param("limit") int limit);

    List<Message> selectOrbitMessages();

    int insertMessage(Message message);

    Mood selectMood();

    int upsertMood(Mood mood);

    List<Message> selectMoodMessages(@Param("limit") int limit);
}
