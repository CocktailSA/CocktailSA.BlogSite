package controller.before;

import model.before.Message;
import model.before.Mood;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import service.before.BlogService;
import service.before.MoodService;

import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api")
public class HomeApiController {
    @Autowired
    private BlogService blogService;

    @Autowired
    private MoodService moodService;

    @GetMapping("/home/messages")
    public Map<String, Object> homeMessages() {
        List<Message> source = blogService.orbitMessages();
        SimpleDateFormat formatter = new SimpleDateFormat("yyyy.MM.dd HH:mm");
        List<Map<String, Object>> messages = new ArrayList<>();
        for (Message message : source) {
            Map<String, Object> item = new LinkedHashMap<>();
            item.put("id", message.getId());
            item.put("nickname", message.getNickname());
            item.put("content", message.getContent());
            item.put("reply", message.getReply());
            item.put("createTime", message.getCreateTime() == null ? "" : formatter.format(message.getCreateTime()));
            messages.add(item);
        }
        Mood current = moodService.current();
        Map<String, Object> mood = new LinkedHashMap<>();
        mood.put("mood", current.getMood());
        mood.put("label", current.getLabel());
        mood.put("intensity", current.getIntensity());
        mood.put("shape", current.getShape());
        mood.put("speed", current.getSpeed());
        mood.put("lineWeight", current.getLineWeight());
        mood.put("fillMode", current.getFillMode());
        mood.put("aux", current.getAux());
        mood.put("accentCount", current.getAccentCount());
        mood.put("sourceCount", current.getSourceCount());
        mood.put("engine", current.getEngine());
        Map<String, Object> result = new LinkedHashMap<>();
        result.put("count", messages.size());
        result.put("messages", messages);
        result.put("mood", mood);
        return result;
    }
}
