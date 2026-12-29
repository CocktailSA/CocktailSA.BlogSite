package util;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.node.ArrayNode;
import com.fasterxml.jackson.databind.node.ObjectNode;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.time.Duration;

public final class AiHttpUtil {
    private static final ObjectMapper MAPPER = new ObjectMapper();

    private AiHttpUtil() {
    }

    public static String normalizeEndpoint(String endpoint) {
        if (endpoint == null) {
            return "";
        }
        String value = endpoint.trim();
        if (value.isEmpty()) {
            return value;
        }
        while (value.endsWith("/")) {
            value = value.substring(0, value.length() - 1);
        }
        if (value.endsWith("/chat/completions")) {
            return value;
        }
        if (value.endsWith("/v1")) {
            return value + "/chat/completions";
        }
        return value + "/chat/completions";
    }

    public static String chat(String endpoint, String apiKey, String model, int timeoutSeconds,
                              String systemPrompt, String userPrompt, int maxTokens, double temperature) throws Exception {
        String url = normalizeEndpoint(endpoint);
        if (url.isEmpty() || model == null || model.trim().isEmpty()) {
            throw new IllegalArgumentException("AI endpoint or model is empty");
        }
        ObjectNode requestBody = MAPPER.createObjectNode();
        requestBody.put("model", model.trim());
        requestBody.put("temperature", temperature);
        requestBody.put("max_tokens", maxTokens);
        ArrayNode chatMessages = requestBody.putArray("messages");
        ObjectNode system = chatMessages.addObject();
        system.put("role", "system");
        system.put("content", systemPrompt);
        ObjectNode user = chatMessages.addObject();
        user.put("role", "user");
        user.put("content", userPrompt);

        int timeout = Math.max(2, Math.min(timeoutSeconds, 30));
        HttpClient client = HttpClient.newBuilder()
                .connectTimeout(Duration.ofSeconds(Math.min(4, timeout)))
                .build();
        HttpRequest.Builder builder = HttpRequest.newBuilder()
                .uri(URI.create(url))
                .timeout(Duration.ofSeconds(timeout))
                .header("Content-Type", "application/json")
                .POST(HttpRequest.BodyPublishers.ofString(MAPPER.writeValueAsString(requestBody), StandardCharsets.UTF_8));
        if (apiKey != null && !apiKey.trim().isEmpty()) {
            builder.header("Authorization", "Bearer " + apiKey.trim());
        }
        HttpResponse<String> response = client.send(builder.build(), HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));
        if (response.statusCode() < 200 || response.statusCode() >= 300) {
            throw new IllegalStateException("AI endpoint returned HTTP " + response.statusCode());
        }
        JsonNode root = MAPPER.readTree(response.body());
        JsonNode choices = root.path("choices");
        if (!choices.isArray() || choices.isEmpty()) {
            throw new IllegalStateException("AI endpoint returned no choices");
        }
        return choices.get(0).path("message").path("content").asText("");
    }
}
