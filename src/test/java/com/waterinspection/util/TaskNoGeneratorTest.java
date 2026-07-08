package com.waterinspection.util;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertTrue;

class TaskNoGeneratorTest {
    @Test
    void generatedTaskNoShouldUseExpectedFormat() {
        String taskNo = TaskNoGenerator.generate();

        assertTrue(taskNo.matches("TASK\\d{14}\\d{3}"));
    }
}
