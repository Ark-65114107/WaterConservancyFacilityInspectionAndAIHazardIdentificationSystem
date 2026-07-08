package com.waterinspection.util;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.concurrent.atomic.AtomicInteger;

public final class TaskNoGenerator {
    private static final DateTimeFormatter FORMATTER = DateTimeFormatter.ofPattern("yyyyMMddHHmmss");
    private static final AtomicInteger SEQUENCE = new AtomicInteger(0);

    private TaskNoGenerator() {
    }

    public static String generate() {
        int sequence = SEQUENCE.updateAndGet(value -> value >= 999 ? 1 : value + 1);
        return "TASK" + FORMATTER.format(LocalDateTime.now()) + String.format("%03d", sequence);
    }
}
