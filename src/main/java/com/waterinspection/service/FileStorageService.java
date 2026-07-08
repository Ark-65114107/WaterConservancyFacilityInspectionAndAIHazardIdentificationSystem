package com.waterinspection.service;

import javax.servlet.ServletContext;
import javax.servlet.http.Part;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardCopyOption;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.Locale;
import java.util.Set;
import java.util.UUID;

public class FileStorageService {
    private static final long MAX_FILE_SIZE = 10L * 1024L * 1024L;
    private static final Set<String> ALLOWED_EXTENSIONS = Set.of("jpg", "jpeg", "png", "webp");
    private static final DateTimeFormatter DATE_FORMATTER = DateTimeFormatter.BASIC_ISO_DATE;

    public String saveInspectionPhoto(ServletContext servletContext, Part part) {
        return savePhoto(servletContext, part, "inspection", true, "巡检照片");
    }

    public String saveWorkOrderPhoto(ServletContext servletContext, Part part) {
        return savePhoto(servletContext, part, "work-order", false, "整改照片");
    }

    private String savePhoto(ServletContext servletContext, Part part, String category, boolean required, String label) {
        if (part == null || part.getSize() == 0) {
            if (!required) {
                return null;
            }
            throw new IllegalArgumentException(label + "不能为空");
        }
        if (part.getSize() > MAX_FILE_SIZE) {
            throw new IllegalArgumentException(label + "不能超过 10MB");
        }
        String extension = extension(part);
        if (!ALLOWED_EXTENSIONS.contains(extension)) {
            throw new IllegalArgumentException("仅支持 jpg、jpeg、png、webp 格式图片");
        }
        String dateDir = DATE_FORMATTER.format(LocalDate.now());
        String fileName = UUID.randomUUID().toString().replace("-", "") + "." + extension;
        Path uploadRoot = uploadRoot(servletContext);
        Path targetDir = uploadRoot.resolve(category).resolve(dateDir);
        try {
            Files.createDirectories(targetDir);
            try (InputStream inputStream = part.getInputStream()) {
                Files.copy(inputStream, targetDir.resolve(fileName), StandardCopyOption.REPLACE_EXISTING);
            }
            return "/uploads/" + category + "/" + dateDir + "/" + fileName;
        } catch (IOException e) {
            throw new IllegalStateException(label + "保存失败", e);
        }
    }

    private Path uploadRoot(ServletContext servletContext) {
        String configured = System.getenv("UPLOAD_DIR");
        if (configured != null && !configured.isBlank()) {
            return Path.of(configured);
        }
        String realPath = servletContext.getRealPath("/uploads");
        if (realPath != null) {
            return Path.of(realPath);
        }
        return Path.of(System.getProperty("java.io.tmpdir"), "water-inspection-uploads");
    }

    private String extension(Part part) {
        String submittedFileName = part.getSubmittedFileName();
        if (submittedFileName == null || !submittedFileName.contains(".")) {
            throw new IllegalArgumentException("图片文件名缺少扩展名");
        }
        return submittedFileName.substring(submittedFileName.lastIndexOf('.') + 1).toLowerCase(Locale.ROOT);
    }
}
