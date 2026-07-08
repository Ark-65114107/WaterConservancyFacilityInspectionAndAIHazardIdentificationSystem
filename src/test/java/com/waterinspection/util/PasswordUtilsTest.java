package com.waterinspection.util;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

class PasswordUtilsTest {
    @Test
    void sha256ShouldMatchSeededAdminPassword() {
        String hash = PasswordUtils.sha256("admin123");

        assertEquals("240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9", hash);
        assertTrue(PasswordUtils.matches("admin123", hash));
    }
}
