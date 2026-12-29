package service.before;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.node.ArrayNode;
import com.fasterxml.jackson.databind.node.ObjectNode;
import dao.before.BlogMapper;
import model.before.Message;
import model.before.Mood;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.sql.Timestamp;
import java.time.Duration;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.logging.Level;
import java.util.logging.Logger;

@Service
public class MoodServiceImpl implements MoodService {
    private static final Logger LOGGER = Logger.getLogger(MoodServiceImpl.class.getName());
    private static final int SAMPLE_LIMIT = 10;
    private static final Set<String> SHAPES = Set.of("cube", "icosahedron", "octahedron", "dodecahedron", "tetrahedron");
    private static final Set<String> FILL_MODES = Set.of("plain", "gray", "checker", "wire", "ink");
    private static final Set<String> AUX_ITEMS = Set.of("ring", "orbit", "ticks", "satellites", "base", "dots");
    private static final Map<String, String> MOOD_LABELS = new LinkedHashMap<>();
    private static final String[] THINKING_WORDS = {
            "请问", "怎么", "如何", "为什么", "什么时候", "学习", "思考", "卡住", "问题",
            "疑惑", "纠结", "报错", "求助", "不懂", "想问", "教程", "代码", "bug", "spring",
            "怎么办", "吗？", "吗?"
    };
    private static final String[] LIVELY_WORDS = {
            "哈哈", "好耶", "太棒", "厉害", "酷", "期待", "更新", "加油", "支持", "赞",
            "开心", "快乐", "棒", "牛", "喜欢", "wow", "cool", "nice", "great", "awesome",
            "好看", "漂亮"
    };
    private static final String[] WARM_WORDS = {
            "谢谢", "感谢", "祝福", "祝", "辛苦", "温暖", "欢迎", "问候", "喜欢", "爱",
            "舒服", "友好", "幸会", "hello", "你好", "嗨"
    };
    private static final String[] QUIET_WORDS = {
            "累", "难过", "失落", "焦虑", "迷茫", "孤独", "失败", "糟糕", "唉", "失眠",
            "压力", "烦", "难受", "崩溃", "疲惫", "伤心", "低落", "emo", "sad", "tired"
    };

    static {
        MOOD_LABELS.put("calm", "平静");
        MOOD_LABELS.put("thinking", "思考中");
        MOOD_LABELS.put("lively", "活跃");
        MOOD_LABELS.put("warm", "温暖");
        MOOD_LABELS.put("quiet", "安静");
    }

    @Autowired
    private BlogMapper blogMapper;

    @Value("${ai.enabled:false}")
    private boolean aiEnabled;

    @Value("${ai.endpoint:https://api.openai.com/v1/chat/completions}")
    private String aiEndpoint;

    @Value("${ai.api-key:}")
    private String aiApiKey;

    @Value("${ai.model:gpt-4o-mini}")
    private String aiModel;

    @Value("${ai.timeout-seconds:8}")
    private int aiTimeoutSeconds;

    private final ObjectMapper objectMapper = new ObjectMapper();

    @Override
    public Mood current() {
        Mood stored = blogMapper.selectMood();
        int count = blogMapper.countMessages();
        if (count == 0) {
            return defaultMood("calm");
        }
        if (stored == null || stored.getSourceCount() == 0) {
            try {
                return refresh();
            } catch (RuntimeException ex) {
                LOGGER.log(Level.WARNING, "Mood refresh failed", ex);
                return fallbackStored(stored);
            }
        }
        return stored;
    }

    @Override
    public Mood refresh() {
        List<Message> messages = blogMapper.selectMoodMessages(SAMPLE_LIMIT);
        if (messages == null || messages.isEmpty()) {
            Mood mood = defaultMood("calm");
            mood.setEngine("default");
            blogMapper.upsertMood(mood);
            return mood;
        }
        Mood mood = null;
        if (aiEnabled()) {
            try {
                mood = analyzeWithAi(messages);
            } catch (Exception ex) {
                LOGGER.log(Level.WARNING, "AI mood analysis failed, falling back to local analyzer", ex);
            }
        }
        if (mood == null) {
            mood = analyzeLocally(messages);
        }
        mood.setSourceCount(messages.size());
        blogMapper.upsertMood(mood);
        return mood;
    }

    private Mood fallbackStored(Mood stored) {
        if (stored == null) {
            return defaultMood("calm");
        }
        String key = MOOD_LABELS.containsKey(stored.getMood()) ? stored.getMood() : "calm";
        if (!SHAPES.contains(stored.getShape())) {
            stored.setShape(defaultMood(key).getShape());
        }
        if (!FILL_MODES.contains(stored.getFillMode())) {
            stored.setFillMode(defaultMood(key).getFillMode());
        }
        stored.setLabel(labelFor(key));
        return stored;
    }

    private Mood defaultMood(String key) {
        String moodKey = MOOD_LABELS.containsKey(key) ? key : "calm";
        Mood mood = new Mood();
        mood.setId(1);
        mood.setMood(moodKey);
        mood.setLabel(labelFor(moodKey));
        mood.setIntensity(0.35);
        mood.setShape("cube");
        mood.setSpeed(24);
        mood.setLineWeight(1.8);
        mood.setFillMode("plain");
        mood.setAux("ring");
        mood.setAccentCount(1);
        mood.setSourceCount(0);
        mood.setEngine("default");
        mood.setUpdateTime(new Timestamp(System.currentTimeMillis()));
        if ("thinking".equals(moodKey)) {
            mood.setIntensity(0.62);
            mood.setShape("icosahedron");
            mood.setSpeed(18);
            mood.setLineWeight(2.2);
            mood.setFillMode("checker");
            mood.setAux("orbit,ticks");
            mood.setAccentCount(3);
        } else if ("lively".equals(moodKey)) {
            mood.setIntensity(0.78);
            mood.setShape("octahedron");
            mood.setSpeed(9);
            mood.setLineWeight(2.6);
            mood.setFillMode("checker");
            mood.setAux("ring,satellites");
            mood.setAccentCount(2);
        } else if ("warm".equals(moodKey)) {
            mood.setIntensity(0.58);
            mood.setShape("dodecahedron");
            mood.setSpeed(22);
            mood.setLineWeight(2.0);
            mood.setFillMode("plain");
            mood.setAux("ring,ticks");
            mood.setAccentCount(2);
        } else if ("quiet".equals(moodKey)) {
            mood.setIntensity(0.28);
            mood.setShape("tetrahedron");
            mood.setSpeed(40);
            mood.setLineWeight(1.4);
            mood.setFillMode("ink");
            mood.setAux("base,dots");
            mood.setAccentCount(2);
        }
        return mood;
    }

    private String labelFor(String key) {
        return MOOD_LABELS.getOrDefault(key, "平静");
    }

    private Mood analyzeLocally(List<Message> messages) {
        double thinking = 0;
        double lively = 0;
        double warm = 0;
        double quiet = 0;
        for (Message message : messages) {
            String raw = message.getContent() == null ? "" : message.getContent();
            String text = raw.toLowerCase(Locale.ROOT);
            thinking += countWords(text, THINKING_WORDS);
            lively += countWords(text, LIVELY_WORDS);
            warm += countWords(text, WARM_WORDS);
            quiet += countWords(text, QUIET_WORDS);
            thinking += (countChar(text, '?') + countChar(text, '？')) * 0.25;
            lively += (countChar(text, '!') + countChar(text, '！')) * 0.15;
        }
        String bestKey = "calm";
        double bestScore = 0;
        double[] scores = {quiet, thinking, lively, warm};
        String[] keys = {"quiet", "thinking", "lively", "warm"};
        for (int i = 0; i < keys.length; i++) {
            if (scores[i] > bestScore + 0.0001) {
                bestScore = scores[i];
                bestKey = keys[i];
            }
        }
        Mood mood = defaultMood(bestKey);
        if (bestScore > 0) {
            mood.setIntensity(clamp(0.34 + bestScore * 0.12, 0.34, 0.92));
        }
        mood.setEngine("local");
        mood.setSourceCount(messages.size());
        return mood;
    }

    private int countWords(String text, String[] words) {
        int count = 0;
        for (String word : words) {
            int index = text.indexOf(word);
            while (index >= 0) {
                count++;
                index = text.indexOf(word, index + word.length());
            }
        }
        return count;
    }

    private int countChar(String text, char target) {
        int count = 0;
        for (int i = 0; i < text.length(); i++) {
            if (text.charAt(i) == target) {
                count++;
            }
        }
        return count;
    }

    private Mood analyzeWithAi(List<Message> messages) throws Exception {
        String endpoint = envOrDefault("AI_ENDPOINT", aiEndpoint).trim();
        String model = envOrDefault("AI_MODEL", aiModel).trim();
        String apiKey = envOrDefault("AI_API_KEY", aiApiKey).trim();
        if (endpoint.isEmpty() || model.isEmpty()) {
            return null;
        }
        ObjectNode requestBody = objectMapper.createObjectNode();
        requestBody.put("model", model);
        requestBody.put("temperature", 0.2);
        requestBody.put("max_tokens", 300);
        ArrayNode chatMessages = requestBody.putArray("messages");
        ObjectNode system = chatMessages.addObject();
        system.put("role", "system");
        system.put("content", "你是个人博客的情绪氛围分析器。根据公开留言，只输出一个 JSON 对象，不要 Markdown 代码块或解释。"
                + "mood 只能是 calm、thinking、lively、warm、quiet 之一。"
                + "字段：mood；intensity（0.2 到 0.95）；shape（cube、icosahedron、octahedron、dodecahedron、tetrahedron 之一）；"
                + "speed（6 到 45）；lineWeight（1.2 到 3.2）；fillMode（plain、gray、checker、wire、ink 之一）；"
                + "aux（数组，可选 ring、orbit、ticks、satellites、base、dots）；accentCount（0 到 6）。"
                + "以中性、克制为原则，不诊断个人心理状态；没有明显情绪时选择 calm。");
        ObjectNode user = chatMessages.addObject();
        user.put("role", "user");
        StringBuilder content = new StringBuilder("请分析以下公开留言的整体氛围：\n");
        for (Message message : messages) {
            String nickname = message.getNickname() == null ? "访客" : message.getNickname();
            String text = message.getContent() == null ? "" : message.getContent();
            if (text.length() > 200) {
                text = text.substring(0, 200);
            }
            content.append("- ").append(nickname).append("：").append(text).append('\n');
        }
        user.put("content", content.toString());

        int timeout = Math.max(2, Math.min(aiTimeoutSeconds, 30));
        HttpClient client = HttpClient.newBuilder()
                .connectTimeout(Duration.ofSeconds(Math.min(4, timeout)))
                .build();
        HttpRequest.Builder builder = HttpRequest.newBuilder()
                .uri(URI.create(endpoint))
                .timeout(Duration.ofSeconds(timeout))
                .header("Content-Type", "application/json")
                .POST(HttpRequest.BodyPublishers.ofString(objectMapper.writeValueAsString(requestBody), StandardCharsets.UTF_8));
        if (!apiKey.isEmpty()) {
            builder.header("Authorization", "Bearer " + apiKey);
        }
        HttpResponse<String> response = client.send(builder.build(), HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));
        if (response.statusCode() < 200 || response.statusCode() >= 300) {
            throw new IllegalStateException("AI endpoint returned HTTP " + response.statusCode());
        }
        JsonNode root = objectMapper.readTree(response.body());
        JsonNode choices = root.path("choices");
        if (!choices.isArray() || choices.isEmpty()) {
            throw new IllegalStateException("AI endpoint returned no choices");
        }
        String text = choices.get(0).path("message").path("content").asText("");
        int start = text.indexOf('{');
        int end = text.lastIndexOf('}');
        if (start < 0 || end <= start) {
            throw new IllegalStateException("AI endpoint returned no JSON object");
        }
        JsonNode result = objectMapper.readTree(text.substring(start, end + 1));
        String moodKey = result.path("mood").asText("").trim().toLowerCase(Locale.ROOT);
        if (!MOOD_LABELS.containsKey(moodKey)) {
            throw new IllegalStateException("AI endpoint returned unknown mood");
        }
        Mood mood = defaultMood(moodKey);
        mood.setIntensity(clamp(result.path("intensity").asDouble(mood.getIntensity()), 0.2, 0.95));
        String shape = result.path("shape").asText("").trim().toLowerCase(Locale.ROOT);
        if (SHAPES.contains(shape)) {
            mood.setShape(shape);
        }
        if (result.has("speed") && result.path("speed").isNumber()) {
            mood.setSpeed((int) Math.round(clamp(result.path("speed").asDouble(mood.getSpeed()), 6, 45)));
        }
        if (result.has("lineWeight") && result.path("lineWeight").isNumber()) {
            mood.setLineWeight(clamp(result.path("lineWeight").asDouble(mood.getLineWeight()), 1.2, 3.2));
        }
        String fillMode = result.path("fillMode").asText("").trim().toLowerCase(Locale.ROOT);
        if (FILL_MODES.contains(fillMode)) {
            mood.setFillMode(fillMode);
        }
        List<String> auxItems = parseAux(result.path("aux"));
        if (!auxItems.isEmpty()) {
            mood.setAux(String.join(",", auxItems));
        }
        if (result.has("accentCount") && result.path("accentCount").isNumber()) {
            mood.setAccentCount((int) Math.round(clamp(result.path("accentCount").asDouble(mood.getAccentCount()), 0, 6)));
        }
        mood.setEngine("ai");
        return mood;
    }

    private List<String> parseAux(JsonNode node) {
        List<String> result = new ArrayList<>();
        if (node == null || node.isMissingNode() || node.isNull()) {
            return result;
        }
        if (node.isArray()) {
            for (JsonNode item : node) {
                addAux(result, item.asText(""));
            }
        } else if (node.isTextual()) {
            for (String item : node.asText("").split(",")) {
                addAux(result, item);
            }
        }
        if (result.size() > 4) {
            return new ArrayList<>(result.subList(0, 4));
        }
        return result;
    }

    private void addAux(List<String> result, String raw) {
        String item = raw == null ? "" : raw.trim().toLowerCase(Locale.ROOT);
        if (AUX_ITEMS.contains(item) && !result.contains(item)) {
            result.add(item);
        }
    }

    private boolean aiEnabled() {
        String value = System.getenv("AI_ENABLED");
        if (value != null && !value.trim().isEmpty()) {
            return "true".equalsIgnoreCase(value.trim());
        }
        return aiEnabled;
    }

    private String envOrDefault(String name, String fallback) {
        String value = System.getenv(name);
        if (value != null && !value.trim().isEmpty()) {
            return value;
        }
        return fallback == null ? "" : fallback;
    }

    private double clamp(double value, double min, double max) {
        return Math.max(min, Math.min(max, value));
    }
}
