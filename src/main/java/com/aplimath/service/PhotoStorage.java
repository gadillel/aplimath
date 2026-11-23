package com.aplimath.service;

import org.springframework.core.io.Resource;
import org.springframework.core.io.support.PathMatchingResourcePatternResolver;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import javax.imageio.ImageIO;
import java.awt.Graphics2D;
import java.awt.RenderingHints;
import java.awt.image.BufferedImage;
import java.io.File;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;

@Service
public class PhotoStorage {

    private static final Path PHOTO_DIR = Path.of("data", "photo").toAbsolutePath();

    public List<String> mascottes() {
        List<String> names = new ArrayList<>();
        try {
            Resource[] resources = new PathMatchingResourcePatternResolver()
                    .getResources("classpath*:static/image/mascote/*.{png,jpg,jpeg,gif,webp}");
            for (Resource r : resources) {
                String name = r.getFilename();
                if (name != null) {
                    names.add(name);
                }
            }
            names.sort(Comparator.naturalOrder());
        } catch (IOException ignored) {
        }
        return names;
    }

    public String savePhoto(MultipartFile fichier, String baseName) {
        try {
            BufferedImage original = ImageIO.read(fichier.getInputStream());
            if (original == null) {
                return null;
            }
            BufferedImage resized = new BufferedImage(480, 640, BufferedImage.TYPE_INT_RGB);
            Graphics2D g = resized.createGraphics();
            g.setRenderingHint(RenderingHints.KEY_INTERPOLATION, RenderingHints.VALUE_INTERPOLATION_BILINEAR);
            double scale = Math.max(480.0 / original.getWidth(), 640.0 / original.getHeight());
            int w = (int) Math.round(original.getWidth() * scale);
            int h = (int) Math.round(original.getHeight() * scale);
            int x = (480 - w) / 2;
            int y = (640 - h) / 2;
            g.drawImage(original, x, y, w, h, null);
            g.dispose();

            String ext = "png";
            String contentType = fichier.getContentType();
            if ("image/jpeg".equals(contentType) || "image/jpg".equals(contentType)) {
                ext = "jpg";
            }
            String safe = baseName.replaceAll("[^a-zA-Z0-9_-]", "_");
            String fileName = safe + "_" + System.currentTimeMillis() + "." + ext;

            Files.createDirectories(PHOTO_DIR);
            File out = PHOTO_DIR.resolve(fileName).toFile();
            ImageIO.write(resized, ext, out);
            return "/image/photo/" + fileName;
        } catch (IOException e) {
            return null;
        }
    }
}
