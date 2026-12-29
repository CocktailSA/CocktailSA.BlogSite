package service.before;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import model.before.ModerationResult;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import util.AiHttpUtil;

import java.util.Locale;
import java.util.Set;
import java.util.logging.Level;
import java.util.logging.Logger;
import java.util.regex.Pattern;

@Service
public class MessageModerationServiceImpl implements MessageModerationService {
    private static final Logger LOGGER = Logger.getLogger(MessageModerationServiceImpl.class.getName());
    private static final Set<String> CATEGORIES = Set.of("normal", "nsfw", "ad", "suspected_ad", "other");
    private static final String[] NSFW_WORDS = {
            "18+", "18禁", "十八禁", "色情", "黄色网站", "黄色视频", "黄色小说", "成人网站",
            "成人视频", "成人内容", "成人电影", "裸聊", "裸照", "裸体", "约炮", "一夜情",
            "招嫖", "嫖娼", "援交", "性服务", "特殊服务", "上门服务", "楼凤", "大保健",
            "包夜", "黄片", "毛片", "无码", "有码", "av女优", "av视频", "av网站", "看av",
            "福利姬", "啪啪", "做爱", "自慰", "情色", "sexy", "porn", "porno", "nsfw",
            "nude", "naked", "escort", "onlyfans", "草榴", "91porn", "杏吧", "淫秽",
            "裸舞", "文爱", "口交", "肛交", "性交", "潮吹"
    };
    private static final String[] AD_WORDS = {
            "加微信", "加我微信", "加vx", "加v信", "加威信", "加qq", "加qq群", "加群", "群号",
            "扫码", "扫描二维码", "二维码", "点击链接", "点击网址", "访问网址", "最新地址",
            "永久地址", "备用网址", "发布页", "刷单", "日赚", "月入过万", "躺赚", "返利",
            "返现", "网赚", "免费领取", "免费送", "低价代购", "代购", "特价", "折扣",
            "促销", "推广合作", "商务合作", "引流", "接单", "代写", "代做", "代考", "办证",
            "发票", "贷款", "提额", "博彩", "彩票", "赌博", "棋牌", "娱乐城", "在线观看",
            "观看地址", "在线播放", "app下载", "下载app", "购买粉丝", "刷量", "涨粉",
            "资源站", "吃瓜", "网红瓜", "代发", "招商", "加盟", "免费下载", "资源分享",
            "色情网站", "成人网站"
    };
    private static final String[] SUSPECT_WORDS = {
            "微信", "wechat", "vx", "wx", "qq", "扣扣", "私聊", "私信", "联系我", "加我",
            "扫码", "二维码"
    };
    private static final Pattern WECHAT_PATTERN = Pattern.compile("(?i)(加|➕|\\+)\\s*(v|vx|wx|微|薇|威)(?![a-z])");
    private static final Pattern QQ_PATTERN = Pattern.compile("(?i)(qq|扣扣|企鹅)(号|群)?[^0-9]{0,6}[1-9]\\d{4,11}");
    private static final Pattern URL_PATTERN = Pattern.compile("(?i)(https?://|www\\.|[a-z0-9][a-z0-9-]*\\.(com|cn|net|org|top|xyz|vip|cc|me|link|club|shop|site|online|info|io)(?![a-z]))");
    private static final Pattern PHONE_PATTERN = Pattern.compile("(?<!\\d)1[3-9]\\d{9}(?!\\d)");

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
    public ModerationResult review(String nickname, String content, String website) {
        String localText = (safe(nickname) + "\n" + safe(content)).toLowerCase(Locale.ROOT);
        ModerationResult nsfwGuard = localNsfw(localText);
        if (nsfwGuard != null) {
            return nsfwGuard;
        }
        if (aiEnabled()) {
            try {
                ModerationResult aiResult = analyzeWithAi(nickname, content, website);
                if (aiResult != null) {
                    if (aiResult.isAllowed()) {
                        ModerationResult adGuard = localStrongAd(localText);
                        if (adGuard != null) {
                            adGuard.setEngine("ai-guard");
                            return adGuard;
                        }
                        ModerationResult suspectGuard = localSuspected(localText);
                        if (suspectGuard != null) {
                            suspectGuard.setEngine("ai-guard");
                            return suspectGuard;
                        }
                    }
                    return aiResult;
                }
            } catch (Exception ex) {
                LOGGER.log(Level.WARNING, "AI message moderation failed, falling back to local rules", ex);
            }
        }
        return analyzeLocally(localText);
    }

    private ModerationResult analyzeWithAi(String nickname, String content, String website) throws Exception {
        String endpoint = envOrDefault("AI_ENDPOINT", aiEndpoint).trim();
        String model = envOrDefault("AI_MODEL", aiModel).trim();
        String apiKey = envOrDefault("AI_API_KEY", aiApiKey).trim();
        if (endpoint.isEmpty() || model.isEmpty()) {
            return null;
        }
        String systemPrompt = "你是个人博客公开留言板的审核员。请审查留言的昵称、内容和网站字段，判断是否包含以下不允许的内容："
                + "1. 色情、18+、性暗示或成人内容；"
                + "2. 广告、推销、引流、刷单、兼职诈骗、赌博、办证、贷款、售卖资源等；"
                + "3. 疑似广告：联系方式（微信、QQ、手机号、二维码）、外部链接、明显推广话术或引流意图。"
                + "普通问候、评论、建议、技术讨论、对文章的反馈以及非广告性质的正常个人网站应允许。"
                + "只输出一个 JSON 对象，不要 Markdown 代码块或解释，格式："
                + "{\"allowed\": true, \"category\": \"normal|nsfw|ad|suspected_ad|other\", \"reason\": \"不超过30字的中文原因\"}";
        StringBuilder userPrompt = new StringBuilder();
        userPrompt.append("昵称：").append(safe(nickname)).append("\n");
        userPrompt.append("留言内容：").append(safe(content)).append("\n");
        String site = safe(website);
        userPrompt.append("个人网站：").append(site.isEmpty() ? "无" : site);
        String text = AiHttpUtil.chat(endpoint, apiKey, model, aiTimeoutSeconds, systemPrompt, userPrompt.toString(), 160, 0.0);
        return parseAiResponse(text);
    }

    private ModerationResult parseAiResponse(String text) throws Exception {
        int start = text.indexOf('{');
        int end = text.lastIndexOf('}');
        if (start < 0 || end <= start) {
            throw new IllegalStateException("AI moderation returned no JSON object");
        }
        JsonNode node = objectMapper.readTree(text.substring(start, end + 1));
        JsonNode allowedNode = node.path("allowed");
        Boolean allowed = null;
        if (allowedNode.isBoolean()) {
            allowed = allowedNode.asBoolean();
        } else if (allowedNode.isTextual()) {
            String value = allowedNode.asText("").trim().toLowerCase(Locale.ROOT);
            if ("true".equals(value)) {
                allowed = true;
            } else if ("false".equals(value)) {
                allowed = false;
            }
        }
        if (allowed == null) {
            throw new IllegalStateException("AI moderation returned invalid allowed field");
        }
        String category = node.path("category").asText("").trim().toLowerCase(Locale.ROOT);
        if (!CATEGORIES.contains(category)) {
            category = allowed ? "normal" : "other";
        }
        if (allowed) {
            category = "normal";
        } else if ("normal".equals(category)) {
            category = "other";
        }
        String reason = node.path("reason").asText("").trim();
        if (reason.length() > 80) {
            reason = reason.substring(0, 80);
        }
        ModerationResult result = new ModerationResult();
        result.setAllowed(allowed);
        result.setCategory(category);
        result.setReason(reason);
        result.setEngine("ai");
        return result;
    }

    private ModerationResult analyzeLocally(String text) {
        ModerationResult nsfw = localNsfw(text);
        if (nsfw != null) {
            return nsfw;
        }
        ModerationResult ad = localStrongAd(text);
        if (ad != null) {
            return ad;
        }
        ModerationResult suspected = localSuspected(text);
        if (suspected != null) {
            return suspected;
        }
        return allow("local");
    }

    private ModerationResult localSuspected(String text) {
        if (containsAny(text, SUSPECT_WORDS) || URL_PATTERN.matcher(text).find()
                || PHONE_PATTERN.matcher(text).find() || QQ_PATTERN.matcher(text).find()
                || WECHAT_PATTERN.matcher(text).find()) {
            return reject("suspected_ad", "疑似广告或引流内容", "local");
        }
        return null;
    }

    private ModerationResult localNsfw(String text) {
        if (containsAny(text, NSFW_WORDS)) {
            return reject("nsfw", "包含色情、18+ 或成人相关内容", "local");
        }
        return null;
    }

    private ModerationResult localStrongAd(String text) {
        if (containsAny(text, AD_WORDS) || QQ_PATTERN.matcher(text).find() || WECHAT_PATTERN.matcher(text).find()) {
            return reject("ad", "包含广告或推广内容", "local");
        }
        return null;
    }

    private boolean containsAny(String text, String[] words) {
        for (String word : words) {
            if (text.contains(word)) {
                return true;
            }
        }
        return false;
    }

    private ModerationResult reject(String category, String reason, String engine) {
        ModerationResult result = new ModerationResult();
        result.setAllowed(false);
        result.setCategory(category);
        result.setReason(reason);
        result.setEngine(engine);
        return result;
    }

    private ModerationResult allow(String engine) {
        ModerationResult result = new ModerationResult();
        result.setAllowed(true);
        result.setCategory("normal");
        result.setReason("");
        result.setEngine(engine);
        return result;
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

    private String safe(String value) {
        return value == null ? "" : value.trim();
    }
}
