package service.admin;

import dao.admin.AdminMapper;
import model.admin.AdminUser;
import model.before.Category;
import model.before.Message;
import model.before.PageResult;
import model.before.Post;
import model.before.Profile;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.ui.Model;
import service.before.MoodService;
import util.MD5Util;
import util.MarkdownUtil;

import java.util.ArrayList;
import java.util.List;

@Service
public class AdminServiceImpl implements AdminService {
    private static final int POST_PAGE_SIZE = 8;
    private static final int MESSAGE_PAGE_SIZE = 6;

    @Autowired
    private AdminMapper adminMapper;

    @Autowired
    private MoodService moodService;

    private String trim(String value) {
        return value == null ? "" : value.trim();
    }

    private void decorate(List<Post> posts) {
        if (posts == null) {
            return;
        }
        for (Post post : posts) {
            post.setReadingTime(MarkdownUtil.readingTime(post.getContent()));
        }
    }

    private String normalizeTags(String tags) {
        if (tags == null) {
            return "";
        }
        String value = tags.replace("，", ",").replace(" ", ",");
        String[] parts = value.split(",");
        List<String> result = new ArrayList<>();
        for (String part : parts) {
            String tag = part.trim();
            if (!tag.isEmpty() && !result.contains(tag)) {
                result.add(tag);
            }
        }
        return String.join(",", result);
    }

    @Override
    public AdminUser login(String username, String password) {
        String name = trim(username);
        if (name.isEmpty() || password == null || password.isEmpty()) {
            return null;
        }
        AdminUser probe = new AdminUser();
        probe.setUsername(name);
        probe.setPassword(MD5Util.MD5(password));
        return adminMapper.login(probe);
    }

    @Override
    public void dashboard(Model model) {
        model.addAttribute("stats", adminMapper.selectDashboardStats());
        model.addAttribute("recentPosts", adminMapper.selectRecentPosts(5));
        model.addAttribute("recentMessages", adminMapper.selectRecentMessages(5));
    }

    @Override
    public void posts(Model model, String keyword, Integer categoryId, Integer status, int currentPage) {
        String key = trim(keyword);
        if (key.isEmpty()) {
            key = null;
        }
        if (categoryId != null && categoryId <= 0) {
            categoryId = null;
        }
        int totalCount = adminMapper.countAdminPosts(key, categoryId, status);
        int totalPage = Math.max(1, (int) Math.ceil(totalCount * 1.0 / POST_PAGE_SIZE));
        int page = Math.max(1, Math.min(currentPage, totalPage));
        int offset = (page - 1) * POST_PAGE_SIZE;
        List<Post> posts = adminMapper.selectAdminPosts(key, categoryId, status, offset, POST_PAGE_SIZE);
        decorate(posts);
        model.addAttribute("page", new PageResult<>(posts, page, POST_PAGE_SIZE, totalCount));
        model.addAttribute("posts", posts);
        model.addAttribute("categories", adminMapper.selectCategories());
        model.addAttribute("keyword", key);
        model.addAttribute("categoryId", categoryId);
        model.addAttribute("status", status);
    }

    @Override
    public Post getPost(int id) {
        return adminMapper.selectPostById(id);
    }

    @Override
    public void postForm(Model model, Post post) {
        model.addAttribute("categories", adminMapper.selectCategories());
        if (post == null) {
            post = new Post();
            post.setStatus(1);
            post.setFeatured(0);
        }
        if (post.getContent() == null) {
            post.setContent("");
        }
        model.addAttribute("post", post);
    }

    @Override
    public String savePost(Post post) {
        if (post == null) {
            return "文章内容不能为空。";
        }
        String title = trim(post.getTitle());
        String content = trim(post.getContent());
        if (title.isEmpty() || title.length() > 150) {
            return "标题不能为空，且不能超过 150 个字符。";
        }
        if (content.isEmpty()) {
            return "正文不能为空。";
        }
        if (post.getCategoryId() <= 0 || adminMapper.selectCategoryById(post.getCategoryId()) == null) {
            return "请选择有效的分类。";
        }
        String summary = trim(post.getSummary());
        if (summary.isEmpty()) {
            summary = MarkdownUtil.summary(content);
        }
        if (summary.length() > 300) {
            summary = summary.substring(0, 300);
        }
        String tags = normalizeTags(post.getTags());
        if (tags.length() > 120) {
            tags = tags.substring(0, 120);
        }
        post.setTitle(title);
        post.setSummary(summary);
        post.setContent(content);
        post.setTags(tags);
        post.setStatus(post.getStatus() == 0 ? 0 : 1);
        post.setFeatured(post.getFeatured() == 1 ? 1 : 0);
        if (post.getId() == 0) {
            return adminMapper.insertPost(post) > 0 ? null : "文章保存失败。";
        }
        return adminMapper.updatePost(post) > 0 ? null : "文章更新失败。";
    }

    @Override
    public void deletePost(int id) {
        adminMapper.deletePost(id);
    }

    @Override
    public void categories(Model model, Integer editId) {
        model.addAttribute("categories", adminMapper.selectCategories());
        if (editId != null && editId > 0) {
            model.addAttribute("editCategory", adminMapper.selectCategoryById(editId));
        }
    }

    @Override
    public String saveCategory(Category category) {
        if (category == null) {
            return "分类信息不能为空。";
        }
        String name = trim(category.getName());
        String slug = trim(category.getSlug()).toLowerCase();
        String description = trim(category.getDescription());
        if (name.isEmpty() || name.length() > 50) {
            return "分类名称不能为空，且不能超过 50 个字符。";
        }
        if (slug.isEmpty() || slug.length() > 50 || !slug.matches("^[a-z0-9-]+$")) {
            return "别名只能包含小写字母、数字和连字符，且不能超过 50 个字符。";
        }
        if (description.length() > 200) {
            return "分类描述不能超过 200 个字符。";
        }
        for (Category item : adminMapper.selectCategories()) {
            if (item.getSlug().equals(slug) && item.getId() != category.getId()) {
                return "该分类别名已存在。";
            }
        }
        category.setName(name);
        category.setSlug(slug);
        category.setDescription(description);
        if (category.getId() == 0) {
            return adminMapper.insertCategory(category) > 0 ? null : "分类保存失败。";
        }
        return adminMapper.updateCategory(category) > 0 ? null : "分类更新失败。";
    }

    @Override
    public String deleteCategory(int id) {
        if (adminMapper.countPostsByCategory(id) > 0) {
            return "该分类下仍有文章，无法删除。";
        }
        return adminMapper.deleteCategory(id) > 0 ? null : "分类删除失败。";
    }

    @Override
    public void messages(Model model, int currentPage) {
        int totalCount = adminMapper.countAdminMessages();
        int totalPage = Math.max(1, (int) Math.ceil(totalCount * 1.0 / MESSAGE_PAGE_SIZE));
        int page = Math.max(1, Math.min(currentPage, totalPage));
        int offset = (page - 1) * MESSAGE_PAGE_SIZE;
        List<Message> messages = adminMapper.selectAdminMessages(offset, MESSAGE_PAGE_SIZE);
        model.addAttribute("page", new PageResult<>(messages, page, MESSAGE_PAGE_SIZE, totalCount));
        model.addAttribute("messages", messages);
    }

    @Override
    public String replyMessage(int id, String reply) {
        String value = trim(reply);
        if (value.isEmpty()) {
            return "回复内容不能为空。";
        }
        if (value.length() > 1000) {
            return "回复内容不能超过 1000 个字符。";
        }
        return adminMapper.replyMessage(id, value) > 0 ? null : "回复失败。";
    }

    @Override
    public String updateMessageStatus(int id, int status) {
        int value = status == 0 ? 0 : 1;
        if (adminMapper.updateMessageStatus(id, value) <= 0) {
            return "状态更新失败。";
        }
        refreshMoodQuietly();
        return null;
    }

    @Override
    public void deleteMessage(int id) {
        adminMapper.deleteMessage(id);
        refreshMoodQuietly();
    }

    private void refreshMoodQuietly() {
        try {
            moodService.refresh();
        } catch (RuntimeException ignored) {
        }
    }

    @Override
    public void profile(Model model) {
        model.addAttribute("profile", adminMapper.selectProfile());
    }

    @Override
    public String updateProfile(Profile profile) {
        if (profile == null) {
            return "资料不能为空。";
        }
        String siteName = trim(profile.getSiteName());
        String ownerName = trim(profile.getOwnerName());
        String tagline = trim(profile.getTagline());
        String bio = trim(profile.getBio());
        if (siteName.isEmpty() || siteName.length() > 50) {
            return "站点名称不能为空，且不能超过 50 个字符。";
        }
        if (ownerName.isEmpty() || ownerName.length() > 50) {
            return "博主名称不能为空，且不能超过 50 个字符。";
        }
        if (tagline.isEmpty() || tagline.length() > 150) {
            return "标语不能为空，且不能超过 150 个字符。";
        }
        if (bio.isEmpty() || bio.length() > 500) {
            return "简介不能为空，且不能超过 500 个字符。";
        }
        profile.setId(1);
        profile.setSiteName(siteName);
        profile.setOwnerName(ownerName);
        profile.setTagline(tagline);
        profile.setBio(bio);
        profile.setEmail(trim(profile.getEmail()));
        profile.setGithub(trim(profile.getGithub()));
        profile.setLocation(trim(profile.getLocation()));
        return adminMapper.updateProfile(profile) > 0 ? null : "资料保存失败。";
    }
}
