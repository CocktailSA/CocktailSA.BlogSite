package controller.admin;

import jakarta.servlet.http.HttpSession;
import model.admin.AdminUser;
import model.before.Category;
import model.before.Post;
import model.before.Profile;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;
import service.admin.AdminService;

@Controller
@RequestMapping("/admin")
public class AdminController {
    @Autowired
    private AdminService adminService;

    @GetMapping("/login")
    public String loginPage(HttpSession session) {
        if (session.getAttribute("admin") != null) {
            return "redirect:/admin";
        }
        return "admin/login";
    }

    @PostMapping("/login")
    public String login(@RequestParam String username, @RequestParam String password,
                        HttpSession session, RedirectAttributes redirectAttributes) {
        AdminUser admin = adminService.login(username, password);
        if (admin == null) {
            redirectAttributes.addFlashAttribute("error", "用户名或密码错误。");
            return "redirect:/admin/login";
        }
        session.setAttribute("admin", admin);
        return "redirect:/admin";
    }

    @GetMapping("/logout")
    public String logout(HttpSession session) {
        session.invalidate();
        return "redirect:/admin/login";
    }

    @GetMapping({"", "/", "/index"})
    public String dashboard(Model model) {
        adminService.dashboard(model);
        return "admin/dashboard";
    }

    @GetMapping("/posts")
    public String posts(@RequestParam(required = false) String keyword,
                        @RequestParam(required = false) Integer category,
                        @RequestParam(required = false) Integer status,
                        @RequestParam(defaultValue = "1") int currentPage,
                        Model model) {
        adminService.posts(model, keyword, category, status, currentPage);
        return "admin/posts";
    }

    @GetMapping("/post/new")
    public String newPost(Model model) {
        adminService.postForm(model, null);
        return "admin/postForm";
    }

    @GetMapping("/post/edit/{id}")
    public String editPost(@PathVariable int id, Model model, RedirectAttributes redirectAttributes) {
        Post post = adminService.getPost(id);
        if (post == null) {
            redirectAttributes.addFlashAttribute("error", "文章不存在或已被删除。");
            return "redirect:/admin/posts";
        }
        adminService.postForm(model, post);
        return "admin/postForm";
    }

    @PostMapping("/post/save")
    public String savePost(@ModelAttribute Post post, Model model, RedirectAttributes redirectAttributes) {
        String error = adminService.savePost(post);
        if (error != null) {
            model.addAttribute("error", error);
            adminService.postForm(model, post);
            return "admin/postForm";
        }
        redirectAttributes.addFlashAttribute("notice", post.getId() > 0 ? "文章已保存。" : "文章已创建。");
        return "redirect:/admin/posts";
    }

    @PostMapping("/post/delete/{id}")
    public String deletePost(@PathVariable int id, RedirectAttributes redirectAttributes) {
        adminService.deletePost(id);
        redirectAttributes.addFlashAttribute("notice", "文章已删除。");
        return "redirect:/admin/posts";
    }

    @GetMapping("/categories")
    public String categories(@RequestParam(required = false) Integer editId, Model model) {
        adminService.categories(model, editId);
        return "admin/categories";
    }

    @PostMapping("/category/save")
    public String saveCategory(@ModelAttribute Category category, Model model, RedirectAttributes redirectAttributes) {
        String error = adminService.saveCategory(category);
        if (error != null) {
            model.addAttribute("error", error);
            adminService.categories(model, null);
            model.addAttribute("editCategory", category);
            return "admin/categories";
        }
        redirectAttributes.addFlashAttribute("notice", "分类已保存。");
        return "redirect:/admin/categories";
    }

    @PostMapping("/category/delete/{id}")
    public String deleteCategory(@PathVariable int id, RedirectAttributes redirectAttributes) {
        String error = adminService.deleteCategory(id);
        if (error != null) {
            redirectAttributes.addFlashAttribute("error", error);
        } else {
            redirectAttributes.addFlashAttribute("notice", "分类已删除。");
        }
        return "redirect:/admin/categories";
    }

    @GetMapping("/messages")
    public String messages(@RequestParam(defaultValue = "1") int currentPage, Model model) {
        adminService.messages(model, currentPage);
        return "admin/messages";
    }

    @PostMapping("/message/reply")
    public String replyMessage(@RequestParam int id, @RequestParam String reply, RedirectAttributes redirectAttributes) {
        String error = adminService.replyMessage(id, reply);
        if (error != null) {
            redirectAttributes.addFlashAttribute("error", error);
        } else {
            redirectAttributes.addFlashAttribute("notice", "回复已保存。");
        }
        return "redirect:/admin/messages";
    }

    @PostMapping("/message/status")
    public String updateMessageStatus(@RequestParam int id, @RequestParam int status, RedirectAttributes redirectAttributes) {
        String error = adminService.updateMessageStatus(id, status);
        if (error != null) {
            redirectAttributes.addFlashAttribute("error", error);
        } else {
            redirectAttributes.addFlashAttribute("notice", status == 1 ? "留言已公开。" : "留言已隐藏。");
        }
        return "redirect:/admin/messages";
    }

    @PostMapping("/message/delete/{id}")
    public String deleteMessage(@PathVariable int id, RedirectAttributes redirectAttributes) {
        adminService.deleteMessage(id);
        redirectAttributes.addFlashAttribute("notice", "留言已删除。");
        return "redirect:/admin/messages";
    }

    @GetMapping("/profile")
    public String profile(Model model) {
        adminService.profile(model);
        return "admin/profile";
    }

    @PostMapping("/profile")
    public String updateProfile(@ModelAttribute Profile profile, Model model, RedirectAttributes redirectAttributes) {
        String error = adminService.updateProfile(profile);
        if (error != null) {
            model.addAttribute("error", error);
            model.addAttribute("profile", profile);
            return "admin/profile";
        }
        redirectAttributes.addFlashAttribute("notice", "资料已更新。");
        return "redirect:/admin/profile";
    }
}
