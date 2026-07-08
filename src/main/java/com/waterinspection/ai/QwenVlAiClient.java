package com.waterinspection.ai;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.node.ArrayNode;
import com.fasterxml.jackson.databind.node.ObjectNode;
import com.waterinspection.ai.dto.AiVisionResult;
import com.waterinspection.config.AiConfig;

import java.io.IOException;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.file.Files;
import java.nio.file.Path;
import java.time.Duration;
import java.util.Base64;

public class QwenVlAiClient implements AiClient {
    private static final ObjectMapper OBJECT_MAPPER = new ObjectMapper();

    @Override
    public AiVisionResult recognize(Path imagePath) {
        try {
            String body = buildRequestBody(imagePath);
            HttpRequest request = HttpRequest.newBuilder()
                    .uri(URI.create(AiConfig.getApiUrl()))
                    .timeout(Duration.ofSeconds(AiConfig.getTimeoutSeconds()))
                    .header("Authorization", "Bearer " + AiConfig.getApiKey())
                    .header("Content-Type", "application/json")
                    .POST(HttpRequest.BodyPublishers.ofString(body))
                    .build();
            HttpClient client = HttpClient.newBuilder()
                    .connectTimeout(Duration.ofSeconds(AiConfig.getTimeoutSeconds()))
                    .build();
            HttpResponse<String> response = client.send(request, HttpResponse.BodyHandlers.ofString());
            if (response.statusCode() < 200 || response.statusCode() >= 300) {
                throw new AiRecognitionException("AI API 调用失败，HTTP " + response.statusCode() + ": " + response.body());
            }
            return parseResponse(response.body());
        } catch (IOException e) {
            throw new AiRecognitionException("读取图片或调用 AI API 失败", e);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            throw new AiRecognitionException("AI API 调用被中断", e);
        }
    }

    private String buildRequestBody(Path imagePath) throws IOException {
        ObjectNode root = OBJECT_MAPPER.createObjectNode();
        root.put("model", AiConfig.getModel());
        root.put("temperature", 0.1);

        ArrayNode messages = root.putArray("messages");
        ObjectNode system = messages.addObject();
        system.put("role", "system");
        system.put("content", AiPrompts.SYSTEM_PROMPT);

        ObjectNode user = messages.addObject();
        user.put("role", "user");
        ArrayNode content = user.putArray("content");
        ObjectNode text = content.addObject();
        text.put("type", "text");
        text.put("text", AiPrompts.USER_PROMPT);
        ObjectNode image = content.addObject();
        image.put("type", "image_url");
        ObjectNode imageUrl = image.putObject("image_url");
        imageUrl.put("url", dataUrl(imagePath));

        ObjectNode responseFormat = root.putObject("response_format");
        responseFormat.put("type", "json_object");
        return OBJECT_MAPPER.writeValueAsString(root);
    }

    private String dataUrl(Path imagePath) throws IOException {
        String contentType = Files.probeContentType(imagePath);
        if (contentType == null || !contentType.startsWith("image/")) {
            contentType = "image/jpeg";
        }
        String base64 = Base64.getEncoder().encodeToString(Files.readAllBytes(imagePath));
        return "data:" + contentType + ";base64," + base64;
    }

    private AiVisionResult parseResponse(String responseBody) throws IOException {
        JsonNode root = OBJECT_MAPPER.readTree(responseBody);
        JsonNode content = root.path("choices").path(0).path("message").path("content");
        if (content.isMissingNode() || content.asText().isBlank()) {
            throw new AiRecognitionException("AI API 返回内容为空");
        }
        String json = stripJsonFence(content.asText());
        return OBJECT_MAPPER.readValue(json, AiVisionResult.class);
    }

    private String stripJsonFence(String content) {
        String trimmed = content.trim();
        if (trimmed.startsWith("```")) {
            int firstLineEnd = trimmed.indexOf('\n');
            int lastFence = trimmed.lastIndexOf("```");
            if (firstLineEnd >= 0 && lastFence > firstLineEnd) {
                return trimmed.substring(firstLineEnd + 1, lastFence).trim();
            }
        }
        return trimmed;
    }
}
