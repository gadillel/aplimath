package com.aplimath.config;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardCopyOption;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

/**
 * Sauvegarde de la base H2 au démarrage, avant que Spring ne l'ouvre :
 * data/aplimath.mv.db est copiée dans data/old/aplimath.mv.db (écrasée à chaque démarrage).
 * <p>
 * La copie n'est faite que si la base se relit entièrement : une base corrompue
 * n'écrase jamais la dernière bonne sauvegarde.
 * <p>
 * Pour restaurer : arrêter l'application, puis copier data/old/aplimath.mv.db dans data/.
 */
public final class DatabaseBackup {

    private static final Path DATA = Path.of("data");
    private static final Path DB = DATA.resolve("aplimath.mv.db");
    private static final Path OLD_DIR = DATA.resolve("old");
    private static final Path OLD_DB = OLD_DIR.resolve("aplimath.mv.db");
    private static final String URL = "jdbc:h2:file:./data/aplimath;IFEXISTS=TRUE";

    private DatabaseBackup() {
    }

    public static void backupAtStartup() {
        if (!Files.exists(DB)) {
            return;
        }
        try {
            checkReadable();
        } catch (SQLException e) {
            if (isLocked(e)) {
                log("base déjà ouverte par une autre instance, sauvegarde ignorée.");
            } else {
                warn("la base " + DB.toAbsolutePath() + " est illisible (" + e.getMessage() + ").\n"
                        + "  La sauvegarde " + OLD_DB.toAbsolutePath() + " n'a PAS été écrasée.\n"
                        + "  Pour la restaurer : arrêter l'application puis copier ce fichier dans "
                        + DATA.toAbsolutePath() + ".");
            }
            return;
        }
        try {
            Files.createDirectories(OLD_DIR);
            Path tmp = OLD_DIR.resolve("aplimath.mv.db.tmp");
            Files.copy(DB, tmp, StandardCopyOption.REPLACE_EXISTING);
            Files.move(tmp, OLD_DB, StandardCopyOption.REPLACE_EXISTING, StandardCopyOption.ATOMIC_MOVE);
            log("base sauvegardée dans " + OLD_DB.toAbsolutePath());
        } catch (IOException e) {
            warn("échec de la copie de sauvegarde : " + e.getMessage());
        }
    }

    /** Ouvre la base et relit toutes les lignes de toutes les tables. */
    private static void checkReadable() throws SQLException {
        try (Connection c = DriverManager.getConnection(URL, "sa", "");
             Statement st = c.createStatement()) {
            List<String> tables = new ArrayList<>();
            try (ResultSet rs = st.executeQuery(
                    "SELECT TABLE_NAME FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_SCHEMA = 'PUBLIC'")) {
                while (rs.next()) {
                    tables.add(rs.getString(1));
                }
            }
            for (String table : tables) {
                try (ResultSet rs = st.executeQuery("SELECT * FROM \"" + table.replace("\"", "\"\"") + "\"")) {
                    int columns = rs.getMetaData().getColumnCount();
                    while (rs.next()) {
                        for (int i = 1; i <= columns; i++) {
                            rs.getObject(i);
                        }
                    }
                }
            }
        }
    }

    private static boolean isLocked(SQLException e) {
        // 90020 : DATABASE_ALREADY_OPEN_1 (fichier verrouillé par un autre processus)
        return e.getErrorCode() == 90020;
    }

    private static void log(String message) {
        System.out.println("[Sauvegarde] " + message);
    }

    private static void warn(String message) {
        System.err.println("[Sauvegarde] ATTENTION : " + message);
    }
}
