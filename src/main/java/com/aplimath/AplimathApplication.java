package com.aplimath;

import com.aplimath.config.DatabaseBackup;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
public class AplimathApplication {

    public static void main(String[] args) {
        DatabaseBackup.backupAtStartup();
        SpringApplication.run(AplimathApplication.class, args);
    }
}
