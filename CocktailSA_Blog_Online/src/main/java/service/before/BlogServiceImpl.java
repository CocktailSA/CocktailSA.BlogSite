package service.before;

import dao.before.BlogMapper;
import model.before.Category;
import model.before.Message;
import model.before.ModerationResult;
import model.before.PageResult;
import model.before.Post;
import model.before.Profile;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.ui.Model;
import util.MarkdownUtil;

import java.util.List;
import java.util.Map;
import java.util.logging.Level;
import java.util.logging.Logger;

@Service
public class BlogServiceImpl implements BlogService {
    private static final Logger LOGGER = Logger.getLogger(BlogServiceImpl.class.getName());
    private static final int POST_PAGE_SIZE = 6;
    private static final int MESSAGE_PAGE_SIZE = 6;

    @Autowired
    private BlogMapper blogMapper;

    @Autowired
    private MoodService moodService;

    @Autowired
    private MessageModerationService messageModerationService;

    private List<Category> common(Model model) {
        Profile profile = blogMapper.selectProfile();
        List<Category> categories = blogMapper.selectCategories();
        Map<String, Object> stats = blogMapper.selectStats();
        model.addAttribute("profile", profile);
        model.addAttribute("categories", categories);
        model.addAttribute("stats", stats);
        return categories;
    }

    private void decorate(List<Post> posts) {
        if (posts == null) {
            return;
        }
        for (Post post : posts) {
            post.setReadingTime(MarkdownUtil.readingTime(post.getContent()));
        }
    }

    private String trim(String value) {
        return value == null ? "" : value.trim();
    }

    @Override
    public void home(Model model) {
        common(model);
        List<Post> featured = blogMapper.selectFeatured(3);
        if (featured.isEmpty()) {
            featured = blogMapper.selectLatest(3);
        }
        List<Post> latest = blogMapper.selectLatest(6);
        List<Message> recentMessages = blogMapper.selectRecentMessages(3);
        List<Message> orbitMessages = blogMapper.selectOrbitMessages();
        decorate(featured);
        decorate(latest);
        model.addAttribute("featured", featured);
        model.addAttribute("latest", latest);
        model.addAttribute("recentMessages", recentMessages);
        model.addAttribute("orbitMessages", orbitMessages);
        model.addAttribute("mood", moodService.current());
    }

    @Override
    public void posts(Model model, String keyword, Integer categoryId, int currentPage) {
        List<Category> categories = common(model);
        String key = trim(keyword);
        if (key.isEmpty()) {
            key = null;
        }
        if (categoryId != null && categoryId <= 0) {
            categoryId = null;
        }
        int totalCount = blogMapper.countPosts(key, categoryId);
        int totalPage = Math.max(1, (int) Math.ceil(totalCount * 1.0 / POST_PAGE_SIZE));
        int page = Math.max(1, Math.min(currentPage, totalPage));
        int offset = (page - 1) * POST_PAGE_SIZE;
        List<Post> posts = blogMapper.selectPosts(key, categoryId, offset, POST_PAGE_SIZE);
        decorate(posts);
        PageResult<Post> pageResult = new PageResult<>(posts, page, POST_PAGE_SIZE, totalCount);
        Category activeCategory = null;
        if (categoryId != null) {
            for (Category category : categories) {
                if (category.getId() == categoryId) {
                    activeCategory = category;
                    break;
                }
            }
        }
        model.addAttribute("page", pageResult);
        model.addAttribute("posts", posts);
        model.addAttribute("keyword", key);
        model.addAttribute("categoryId", categoryId);
        model.addAttribute("activeCategory", activeCategory);
        model.addAttribute("recentPosts", blogMapper.selectLatest(4));
    }

    @Override
    public boolean postDetail(Model model, int id) {
        Post post = blogMapper.selectPostById(id);
        if (post == null) {
            return false;
        }
        blogMapper.incrementViews(id);
        post.setViews(post.getViews() + 1);
        post.setContentHtml(MarkdownUtil.toHtml(post.getContent()));
        post.setReadingTime(MarkdownUtil.readingTime(post.getContent()));
        common(model);
        List<Post> related = blogMapper.selectRelated(post.getCategoryId(), id, 3);
        decorate(related);
        model.addAttribute("post", post);
        model.addAttribute("prevPost", blogMapper.selectPrevPost(id));
        model.addAttribute("nextPost", blogMapper.selectNextPost(id));
        model.addAttribute("related", related);
        return true;
    }

    @Override
    public List<Message> orbitMessages() {
        return blogMapper.selectOrbitMessages();
    }

    @Override
    public void guestbook(Model model, int currentPage) {
        common(model);
        int totalCount = blogMapper.countMessages();
        int totalPage = Math.max(1, (int) Math.ceil(totalCount * 1.0 / MESSAGE_PAGE_SIZE));
        int page = Math.max(1, Math.min(currentPage, totalPage));
        int offset = (page - 1) * MESSAGE_PAGE_SIZE;
        List<Message> messages = blogMapper.selectMessages(offset, MESSAGE_PAGE_SIZE);
        PageResult<Message> pageResult = new PageResult<>(messages, page, MESSAGE_PAGE_SIZE, totalCount);
        model.addAttribute("page", pageResult);
        model.addAttribute("messages", messages);
    }

    @Override
    public String addMessage(Message message) {
        if (message == null) {
            return "留言内容不能为空。";
        }
        String nickname = trim(message.getNickname());
        String email = trim(message.getEmail());
        String website = trim(message.getWebsite());
        String content = trim(message.getContent());
        if (nickname.isEmpty()) {
            return "请填写昵称。";
        }
        if (nickname.length() > 30) {
            return "昵称不能超过 30 个字符。";
        }
        if (content.isEmpty()) {
            return "请填写留言内容。";
        }
        if (content.length() > 500) {
            return "留言内容不能超过 500 个字符。";
        }
        if (!email.isEmpty() && !email.matches("^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$")) {
            return "邮箱格式不正确。";
        }
        if (email.length() > 80) {
            return "邮箱不能超过 80 个字符。";
        }
        if (website.length() > 120) {
            return "个人网站不能超过 120 个字符。";
        }
        ModerationResult moderation = messageModerationService.review(nickname, content, website);
        if (moderation != null && !moderation.isAllowed()) {
            return rejectionMessage(moderation);
        }
        message.setNickname(nickname);
        message.setEmail(email.isEmpty() ? null : email);
        message.setWebsite(website.isEmpty() ? null : website);
        message.setContent(content);
        message.setStatus(1);
        int inserted = blogMapper.insertMessage(message);
        if (inserted <= 0) {
            return "留言发布失败，请稍后再试。";
        }
        try {
            moodService.refresh();
        } catch (RuntimeException ex) {
            LOGGER.log(Level.WARNING, "Mood refresh after message failed", ex);
        }
        return null;
    }

    private String rejectionMessage(ModerationResult moderation) {
        String category = moderation.getCategory();
        if ("nsfw".equals(category)) {
            return "留言未通过审核：含有色情、18+ 或成人相关内容，无法发布。";
        }
        if ("ad".equals(category)) {
            return "留言未通过审核：含有广告或推广内容，无法发布。";
        }
        if ("suspected_ad".equals(category)) {
            return "留言未通过审核：疑似广告或引流内容，无法发布。";
        }
        String reason = trim(moderation.getReason());
        if (!reason.isEmpty()) {
            return "留言未通过审核：" + reason;
        }
        return "留言未通过审核：内容不符合留言规范。";
    }

    @Override
    public void about(Model model) {
        common(model);
    }
}
