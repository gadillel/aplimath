# AGENTS.md

Aplimath is a French-language Spring Boot monolith (Java 21) for maths drills. Pages are server-rendered FreeMarker (`.ftlh`) with Alpine.js. There is no npm/frontend build, Maven wrapper, CI, linter, or formatter; Maven compile/test is the only verification.

## Commands

The VM has no network access, so the build does not use Maven. All runtime dependencies (Spring Boot 3.5.4, H2, ...) are vendored in `lib/`, and the scripts use JDK 21 at `/usr/lib/jvm/temurin-21-jdk` (override with `APLIMATH_JAVA_HOME`). The default `java` on PATH is 11 and cannot run the app.

- `./build.sh` — compiles `src/main/java` with `javac --release 21 -parameters -cp "lib/*"` into `target/classes` and copies resources there. It deletes only `target/classes/com`, so uploaded avatars survive. `-parameters` is required: Spring resolves unnamed `@RequestParam`/`@PathVariable` from parameter names.
- `./start.sh` — frees port 8080, runs `build.sh`, then `java -cp "target/classes:lib/*" com.aplimath.AplimathApplication`.
- `./run.sh` — same, but compiles only if `target/classes` is missing (used by the desktop launcher).
- `./package-usb.sh [dest] [--avec-donnees]` — builds a self-contained Fedora install folder `dest/aplimath/` (default `dist/`) for a USB stick: `aplimath.tar.gz` (classes, `lib/`, a jlink'd Java 21 runtime, launcher), `installer.sh`, `LISEZMOI.txt`, and optionally `donnees.tar.gz` (current `data/`). Sources are in `deploiement/`. On the target, `bash installer.sh` installs to `~/.local/share/aplimath` with a menu entry, without root or network; updates replace `app/`/`jre/` and never touch `data/`.
- `./kill.sh [port]` — stops the listener on that port (default `8080`).
- `pom.xml` is kept but `mvn` fails offline (parent POM 3.5.4 is not in `~/.m2`). Tests (`AplimathApplicationTests.contextLoads`) need `spring-boot-starter-test`, which is not vendored, so they cannot run offline. Verify changes by running `./start.sh` and requesting pages with `curl` (log in by POSTing `login`/`pass` to `/login` with a cookie jar).
- Stop a running app before opening the H2 database from another process: the file-backed database may be locked.
- When adding a dependency, put its jar (and transitive jars) in `lib/`, and keep `pom.xml` in sync.

## Runtime and persistence

- App: `http://localhost:8080`; H2 console: `/h2-console` (JDBC `jdbc:h2:file:./data/aplimath`, user `sa`, blank password).
- `data/`, `target/`, and `dist/` (USB package output) are gitignored. The H2 database persists users, scores, and the exercise catalog across restarts.
- Schema comes from `spring.jpa.hibernate.ddl-auto=update`; there is no migration tool. Entity changes do not clean existing data. Deleting `data/` resets everything, after which `DataSeeder` recreates topics, exercises, and the `admin` user.
- Tests boot the full Spring context against the same `./data/aplimath` database, so `CommandLineRunner` seeding runs during `mvn test` and tests can modify local data.
- Uploaded avatars are resized to 480x640 and written by `PhotoStorage` to `data/photo` (relative to the working directory), so all user state (H2 database + avatars) lives in `data/`. Mascots are read from the classpath (`static/image/mascote`).

## Auth

- Auth is custom session-based MVC, not full Spring Security. `spring-security-crypto` only supplies the BCrypt `PasswordEncoder`.
- `LoginInterceptor` protects `/**` except `/login`, `/register`, `/css/**`, `/js/**`, `/logo/**`, `/image/**`, and `/h2-console/**`. `/api/topics` is therefore session-protected too, but it is a full REST CRUD controller with no role checks: any logged-in user can POST or DELETE topics.
- Session keys are `userLogin`, `userPrenom`, and `userLogo`. Login POST parameters are `login` and `pass`.
- The seeded account is `admin` / `admin`. "Admin" is a literal login-string check (`"admin".equals(login)`), not a role. `/bd` exposes all tables to any logged-in user.

## Exercise data model

This is the least obvious part of the app. `Exercice` encodes the catalog in strings:

- `menue` (misspelled in code and DB; do not rename casually) — `Algèbre`, `Géométrie`, or `Heure`.
- `niveau1` — the exercise type: `addition`, `soustraction`, `multiplication`, `division`, `forme`, or `lire`.
- `niveau2` — the literal `"niveau N"` label.
- `niveau3` — the variant: `libre`, `marathon`, or `chrono Ns`.
- `duree` — seconds: `0` for libre, `20` for marathon, `N` for chrono.

A unique constraint covers `(menue, niveau1, niveau2, niveau3)`. Renaming a variant must use the temporary-unique-value pattern from `DataSeeder`/`WebController.saveChrono` (`"chrono TMP"+id` save, then final rename save), or the update can collide. Accented literals such as `Algèbre` and `Géométrie` are keys; preserve them exactly.

Levels are 1–3 for arithmetic and shapes, 1–4 for time-reading (`lire`). Shape level 3 is a UI placeholder; level 2 (advanced shapes) is implemented via `WebController`'s `FORME_N2_*` arrays. Division level 1 is exact (multiplication tables in reverse, no remainder asked); levels 2–3 ask for both quotient and remainder.

`DataSeeder` bulk-seeds only when a table is empty; the remaining logic is ad-hoc migration/renaming for existing databases. Catalog edits may not reach an existing `data/` database, so verify against a fresh database or reset it.

Scores are saved only when the exact `(menue, niveau1, niveau2, niveau3)` row exists; the Alpine result POST builds the variant from `mode`/`seconde`, so a `seconde` value with no matching `chrono Ns` row also drops silently. Adding a new mode/variant without seeding its `Exercice` row has the same effect. Also, `Score.login` is a denormalized string, not a foreign key; changing a user's login does not update old scores.

## Routes and frontend

- Menu pages: `/algebre`, `/geometrie`, `/heure`, `/physique` (placeholder cards only, no `Exercice` rows yet); operation pages: `/algebre/{addition,soustraction,multiplication,division}`, `/geometrie/forme`, `/heure/lire` (accept `?niveau=`).
- Exercise pages: `/{section}/{type}/exercice?niveau=&mode=libre|chrono|marathon&seconde=`.
- Alpine.js posts results with `fetch` to `/{section}/{type}/result` using query parameters (`niveau`, `mode`, `seconde`, `correct`), not a JSON body.
- Admin-only controls: algebra chrono-duration editing at `/algebre/{addition,soustraction,multiplication,division}/chrono/{id}` is gated by `"admin".equals(login)` in `WebController.saveChrono`; the multiplication debug form (`a`/`b`) is gated only in the `multiplication.ftlh` template — the `multiplicationExercice` controller accepts `a`/`b` from any logged-in user. The division debug form is also checked server-side in `divisionExercice`.
- Templates import the navigation macro from `layout.ftlh`. Bootstrap and Alpine are vendored under `src/main/resources/static`; no package manager is involved. Keep user-facing text in French and use FreeMarker `.ftlh` syntax/autoescaping.
