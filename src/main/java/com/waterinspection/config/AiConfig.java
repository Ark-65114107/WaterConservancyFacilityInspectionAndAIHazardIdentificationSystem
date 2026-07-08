package com.waterinspection.config;

public final class AiConfig {
    private static final String DEFAULT_API_URL = "https://dashscope.aliyuncs.com/compatible-mode/v1/chat/completions";
    private static final String DEFAULT_MODEL = "qwen3-vl-flash";
    private static final int DEFAULT_TIMEOUT_SECONDS = 60;

    private AiConfig() {
    }

    public static String getApiKey() {
        return requireEnv("AI_API_KEY");
    }

    public static String getApiUrl() {
        return envOrDefault("AI_API_URL", DEFAULT_API_URL);
    }

    public static String getModel() {
        return envOrDefault("AI_MODEL", DEFAULT_MODEL);
    }

    public static int getTimeoutSeconds() {
        String value = System.getenv("AI_TIMEOUT_SECONDS");
        if (value == null || value.isBlank()) {
            return DEFAULT_TIMEOUT_SECONDS;
        }
        try {
            return Integer.parseInt(value);
        } catch (NumberFormatException e) {
            return DEFAULT_TIMEOUT_SECONDS;
        }
    }

    private static String envOrDefault(String name, String defaultValue) {
        String value = System.getenv(name);
        return value == null || value.isBlank() ? defaultValue : value.trim();
    }

    private static String requireEnv(String name) {
        String value = System.getenv(name);
        if (value == null || value.isBlank()) {
            throw new IllegalStateException(name + " environment variable is required");
        }
        return value.trim();
    }
}
