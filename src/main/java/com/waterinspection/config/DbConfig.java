package com.waterinspection.config;

import java.io.IOException;
import java.io.InputStream;
import java.util.Properties;

public final class DbConfig {
    private static final String CONFIG_FILE = "db.properties";
    private static final Properties PROPERTIES = loadProperties();

    private DbConfig() {
    }

    public static String getDriver() {
        return require("db.driver");
    }

    public static String getUrl() {
        return envOrProperty("DB_URL", "db.url");
    }

    public static String getUsername() {
        return envOrProperty("DB_USERNAME", "db.username");
    }

    public static String getPassword() {
        return envOrProperty("DB_PASSWORD", "db.password");
    }

    private static String envOrProperty(String envName, String propertyName) {
        String value = System.getenv(envName);
        if (value != null && !value.isBlank()) {
            return value;
        }
        return require(propertyName);
    }

    private static String require(String key) {
        String value = PROPERTIES.getProperty(key);
        if (value == null || value.isBlank()) {
            throw new IllegalStateException("Missing database property: " + key);
        }
        return value.trim();
    }

    private static Properties loadProperties() {
        Properties properties = new Properties();
        try (InputStream inputStream = DbConfig.class.getClassLoader().getResourceAsStream(CONFIG_FILE)) {
            if (inputStream == null) {
                throw new IllegalStateException("Cannot find " + CONFIG_FILE);
            }
            properties.load(inputStream);
            return properties;
        } catch (IOException e) {
            throw new IllegalStateException("Failed to load " + CONFIG_FILE, e);
        }
    }
}
