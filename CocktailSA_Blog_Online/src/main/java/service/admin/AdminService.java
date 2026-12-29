package service.admin;

import model.admin.AdminUser;
import model.before.Category;
import model.before.Post;
import model.before.Profile;
import org.springframework.ui.Model;

public interface AdminService {
    AdminUser login(String username, String password);

    void dashboard(Model model);

    void posts(Model model, String keyword, Integer categoryId, Integer status, int currentPage);

    Post getPost(int id);

    void postForm(Model model, Post post);

    String savePost(Post post);

    void deletePost(int id);

    void categories(Model model, Integer editId);

    String saveCategory(Category category);

    String deleteCategory(int id);

    void messages(Model model, int currentPage);

    String replyMessage(int id, String reply);

    String updateMessageStatus(int id, int status);

    void deleteMessage(int id);

    void profile(Model model);

    String updateProfile(Profile profile);
}
