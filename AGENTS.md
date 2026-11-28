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
- At startup, before Spring opens the database, `config/DatabaseBackup` (called from `AplimathApplication.main`) reads every row of every table and, only if that succeeds, copies `data/aplimath.mv.db` to `data/old/aplimath.mv.db`, overwriting the previous copy. A corrupt database therefore never overwrites the last good backup. To restore, stop the app and copy `data/old/aplimath.mv.db` back into `data/`. `kill.sh` waits up to 20 s for a graceful stop before `kill -9`, because killing H2 mid-write corrupted the database once.
- Uploaded avatars are resized to 480x640 and written by `PhotoStorage` to `data/photo` (relative to the working directory), so all user state (H2 database + avatars) lives in `data/`. Mascots are read from the classpath (`static/image/mascote`).

## Auth

- Auth is custom session-based MVC, not full Spring Security. `spring-security-crypto` only supplies the BCrypt `PasswordEncoder`.
- `LoginInterceptor` protects `/**` except `/login`, `/register`, `/css/**`, `/js/**`, `/audio/**`, `/logo/**`, `/image/**`, and `/h2-console/**`. `/api/topics` is therefore session-protected too, but it is a full REST CRUD controller with no role checks: any logged-in user can POST or DELETE topics.
- Session keys are `userLogin`, `userPrenom`, and `userLogo`. Login POST parameters are `login` and `pass`.
- The seeded account is `admin` / `admin`. "Admin" is a literal login-string check (`"admin".equals(login)`), not a role. `/bd` exposes all tables to any logged-in user.

## Exercise data model

This is the least obvious part of the app. `Exercice` encodes the catalog in strings:

- `menue` (misspelled in code and DB; do not rename casually) — `Algèbre`, `Géométrie`, `Heure`, or `Physique`.
- `niveau1` — the exercise type: `addition`, `soustraction`, `multiplication`, `division`, `fraction`, `forme`, `lire`, or `mesure` (unit conversions: lengths, masses, capacities).
- `niveau2` — the literal `"niveau N"` label.
- `niveau3` — the variant: `libre`, `marathon`, or `chrono Ns`.
- `duree` — seconds: `0` for libre, `20` for marathon, `N` for chrono.

A unique constraint covers `(menue, niveau1, niveau2, niveau3)`. Renaming a variant must use the temporary-unique-value pattern from `DataSeeder`/`WebController.saveChrono` (`"chrono TMP"+id` save, then final rename save), or the update can collide. Accented literals such as `Algèbre` and `Géométrie` are keys; preserve them exactly.

Levels are 1–3 for arithmetic and shapes, 1–4 for time-reading (`lire`). Shape level 3 is a UI placeholder; level 2 (advanced shapes) is implemented via `WebController`'s `FORME_N2_*` arrays. Conversions (`mesure`): level 1 is common big→small conversions (5 L → mL), level 2 any unit pair with integer results in both directions, level 3 decimals; answers are compared numerically and accept a decimal comma. Admin chrono editing is algebra-only. Division level 1 is exact (multiplication tables in reverse, no remainder asked); levels 2–3 ask for both quotient and remainder. Fractions (`fraction`, `WebController.fractionQuestion`): levels 1 and 2 show a pie cut into 2, 3 or 4 parts with some coloured; level 1 gives the denominator and asks for the numerator, level 2 asks for both (`den` flag in the question JSON); level 3 adds `a/da + b/db` with different `da`, `db` in {2, 3, 4} and each fraction strictly below 1 (never 2/2, 3/3, 4/4), decomposed in six fields `= n1/d1 + n2/d2 = nr/dr`: each rewritten fraction must equal the original, `d1 == d2` (any common denominator, e.g. 6/8 + 4/8 or 3/4 + 2/4), and the result must equal the sum (no simplification required); only the wrong groups are cleared after a mistake. The JSON's `answer`/`d` is the sum at the lowest common denominator, for reference only. Level 1 chronos are 8/7/6 s (`DataSeeder` renames the earlier 15/12/10 s rows).

`DataSeeder` bulk-seeds only when a table is empty; the remaining logic is ad-hoc migration/renaming for existing databases. Catalog edits may not reach an existing `data/` database, so verify against a fresh database or reset it.

Scores are saved only when the exact `(menue, niveau1, niveau2, niveau3)` row exists; the Alpine result POST builds the variant from `mode`/`seconde`, so a `seconde` value with no matching `chrono Ns` row also drops silently. Adding a new mode/variant without seeding its `Exercice` row has the same effect. Also, `Score.login` is a denormalized string, not a foreign key; changing a user's login does not update old scores.

## Routes and frontend

- Menu pages: `/algebre`, `/geometrie`, `/heure`, `/physique`; operation pages: `/algebre/{addition,soustraction,multiplication,division,fraction}`, `/geometrie/forme`, `/heure/lire`, `/physique/mesure` (accept `?niveau=`).
- Exercise pages: `/{section}/{type}/exercice?niveau=&mode=libre|chrono|marathon&seconde=`.
- Lesson pages (static, CM2 level): `/algebre/{multiplication,division,fraction}/lecon?niveau=` and `/physique/mesure/lecon` (`lecon-*.ftlh`), linked from a "Leçon" card at the start of each level row.
- Division posée steps come from `WebController.divisionSteps`: each step is `k` = `p` (product to subtract), `d` (remainder followed by the lowered digit) or `r` (final remainder), with `e`/`o` used for column alignment in `exercice-division.ftlh`.
- Alpine.js posts results with `fetch` to `/{section}/{type}/result` using query parameters (`niveau`, `mode`, `seconde`, `correct`), not a JSON body.
- Admin-only controls: algebra chrono-duration editing at `/algebre/{addition,soustraction,multiplication,division,fraction}/chrono/{id}` is gated by `"admin".equals(login)` in `WebController.saveChrono`; the multiplication debug form (`a`/`b`) is gated only in the `multiplication.ftlh` template — the `multiplicationExercice` controller accepts `a`/`b` from any logged-in user. The division debug form is also checked server-side in `divisionExercice`.
- `static/js/champs.js` (loaded by `layout.ftlh`) is shared by every exercise page: the question card carries `data-champs` and `x-effect="index; blocked; finished; Champs.premier()"` to focus the first empty field (or `data-choix` answer button); Left/Right arrows move between fields, Enter jumps to the next empty field or clicks the visible submit button (so inputs need not sit inside the `<form>`); `Champs.bip(true|false)` plays the right/wrong sound next to `correct++` / `attemptsLeft--`. `Champs.fin(this.resultClass)` in each `finish()` plays `static/audio/Victoire-Étoilée.mp3` for a green result (`bg-success`) and `Cap-Champions.mp3` for orange (`bg-warning`). The `layout.aideClavier` macro prints the keyboard hint line.
- Templates import the navigation macro from `layout.ftlh`. Bootstrap and Alpine are vendored under `src/main/resources/static`; no package manager is involved. Keep user-facing text in French and use FreeMarker `.ftlh` syntax/autoescaping.
