package com.waterinspection.ai;

import com.waterinspection.ai.dto.AiVisionResult;

import java.nio.file.Path;

public interface AiClient {
    AiVisionResult recognize(Path imagePath);
}
