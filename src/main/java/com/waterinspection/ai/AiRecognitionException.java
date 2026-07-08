package com.waterinspection.ai;

public class AiRecognitionException extends RuntimeException {
    public AiRecognitionException(String message) {
        super(message);
    }

    public AiRecognitionException(String message, Throwable cause) {
        super(message, cause);
    }
}
