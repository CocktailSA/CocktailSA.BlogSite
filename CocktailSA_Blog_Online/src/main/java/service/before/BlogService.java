package service.before;

import model.before.Message;
import org.springframework.ui.Model;

import java.util.List;

public interface BlogService {
    void home(Model model);

    void posts(Model model, String keyword, Integer categoryId, int currentPage);

    boolean postDetail(Model model, int id);

    List<Message> orbitMessages();

    void guestbook(Model model, int currentPage);

    String addMessage(Message message);

    void about(Model model);
}
