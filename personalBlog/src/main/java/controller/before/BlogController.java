package controller.before;

import model.before.Message;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;
import service.before.BlogService;

@Controller
public class BlogController {
    @Autowired
    private BlogService blogService;

    @GetMapping({"/", "/index"})
    public String home(Model model) {
        blogService.home(model);
        return "before/index";
    }

    @GetMapping("/posts")
    public String posts(@RequestParam(required = false) String keyword,
                        @RequestParam(required = false) Integer category,
                        @RequestParam(defaultValue = "1") int currentPage,
                        Model model) {
        blogService.posts(model, keyword, category, currentPage);
        return "before/posts";
    }

    @GetMapping("/post/{id}")
    public String post(@PathVariable int id, Model model) {
        if (!blogService.postDetail(model, id)) {
            return "redirect:/posts";
        }
        return "before/post";
    }

    @GetMapping("/guestbook")
    public String guestbook(@RequestParam(defaultValue = "1") int currentPage, Model model) {
        blogService.guestbook(model, currentPage);
        return "before/guestbook";
    }

    @PostMapping("/guestbook/add")
    public String addMessage(@ModelAttribute Message message, RedirectAttributes redirectAttributes) {
        String error = blogService.addMessage(message);
        if (error != null) {
            redirectAttributes.addFlashAttribute("error", error);
            redirectAttributes.addFlashAttribute("form", message);
        } else {
            redirectAttributes.addFlashAttribute("notice", "留言已发布，感谢你的留言。");
        }
        return "redirect:/guestbook";
    }

    @GetMapping("/about")
    public String about(Model model) {
        blogService.about(model);
        return "before/about";
    }
}
