package dao.admin;

import model.admin.AdminUser;
import model.before.Category;
import model.before.Message;
import model.before.Post;
import model.before.Profile;
import org.apache.ibatis.annotations.Param;

import java.util.List;
import java.util.Map;

public interface AdminMapper {
    AdminUser login(AdminUser adminUser);

    Map<String, Object> selectDashboardStats();

    List<Post> selectAdminPosts(@Param("keyword") String keyword, @Param("categoryId") Integer categoryId,
                                @Param("status") Integer status, @Param("offset") int offset, @Param("limit") int limit);

    int countAdminPosts(@Param("keyword") String keyword, @Param("categoryId") Integer categoryId,
                        @Param("status") Integer status);

    Post selectPostById(@Param("id") int id);

    int insertPost(Post post);

    int updatePost(Post post);

    int deletePost(@Param("id") int id);

    List<Post> selectRecentPosts(@Param("limit") int limit);

    List<Category> selectCategories();

    Category selectCategoryById(@Param("id") int id);

    int countPostsByCategory(@Param("categoryId") int categoryId);

    int insertCategory(Category category);

    int updateCategory(Category category);

    int deleteCategory(@Param("id") int id);

    List<Message> selectAdminMessages(@Param("offset") int offset, @Param("limit") int limit);

    int countAdminMessages();

    Message selectMessageById(@Param("id") int id);

    int replyMessage(@Param("id") int id, @Param("reply") String reply);

    int updateMessageStatus(@Param("id") int id, @Param("status") int status);

    int deleteMessage(@Param("id") int id);

    List<Message> selectRecentMessages(@Param("limit") int limit);

    Profile selectProfile();

    int updateProfile(Profile profile);
}
