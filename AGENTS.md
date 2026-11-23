# AGENTS.md

Aplimath is a French-language Spring Boot monolith (Java 21) for maths drills. Pages are server-rendered FreeMarker (`.ftlh`) with Alpine.js. There is no npm/frontend build, Maven wrapper, CI, linter, or formatter; Maven compile/test is the only verification.

## Commands

- `./start.sh` — from the repo root: kills anything on port 8080, then runs `mvn clean spring-boot:run`.
- `./kill.sh [port]` — stops the listener on that port (default `8080`).
- `mvn test` — runs all tests. The only test is `AplimathApplicationTests.contextLoads`.
- `mvn -Dtest='AplimathApplicationTests#contextLoads' test` — runs that single test.
- Stop a running app before `mvn test`: both use the same file-backed H2 database, which may otherwise be locked.

## Runtime and persistence

- App: `http://localhost:8080`; H2 console: `/h2-console` (JDBC `jdbc:h2:file:./data/aplimath`, user `sa`, blank password).
- `data/` and `target/` are gitignored. The H2 database persists users, scores, and the exercise catalog across restarts.
- Schema comes from `spring.jpa.hibernate.ddl-auto=update`; there is no migration tool. Entity changes do not clean existing data. Deleting `data/` resets everything, after which `DataSeeder` recreates topics, exercises, and the `admin` user.
- Tests boot the full Spring context against the same `./data/aplimath` database, so `CommandLineRunner` seeding runs during `mvn test` and tests can modify local data.
- Uploaded avatars are resized to 480x640 and written by `PhotoStorage` under the classpath's `static/image/photo` (i.e. `target/classes/...` during development). `start.sh`'s `mvn clean` deletes them while the database keeps stale `/image/photo/...` paths. `PhotoStorage` also assumes an exploded classpath, so avatar/mascot file handling will not work from a packaged jar.

## Auth

- Auth is custom session-based MVC, not full Spring Security. `spring-security-crypto` only supplies the BCrypt `PasswordEncoder`.
- `LoginInterceptor` protects `/**` except `/login`, `/register`, `/css/**`, `/js/**`, `/logo/**`, `/image/**`, and `/h2-console/**`. `/api/topics` is therefore session-protected too, but it is a full REST CRUD controller with no role checks: any logged-in user can POST or DELETE topics.
- Session keys are `userLogin`, `userPrenom`, and `userLogo`. Login POST parameters are `login` and `pass`.
- The seeded account is `admin` / `admin`. "Admin" is a literal login-string check (`"admin".equals(login)`), not a role. `/bd` exposes all tables to any logged-in user.

## Exercise data model

This is the least obvious part of the app. `Exercice` encodes the catalog in strings:

- `menue` (misspelled in code and DB; do not rename casually) — `Algèbre`, `Géométrie`, or `Heure`.
- `niveau1` — the exercise type: `addition`, `soustraction`, `multiplication`, `forme`, or `lire`.
- `niveau2` — the literal `"niveau N"` label.
- `niveau3` — the variant: `libre`, `marathon`, or `chrono Ns`.
- `duree` — seconds: `0` for libre, `20` for marathon, `N` for chrono.

A unique constraint covers `(menue, niveau1, niveau2, niveau3)`. Renaming a variant must use the temporary-unique-value pattern from `DataSeeder`/`WebController.saveChrono` (`"chrono TMP"+id` save, then final rename save), or the update can collide. Accented literals such as `Algèbre` and `Géométrie` are keys; preserve them exactly.

Levels are 1–3 for arithmetic and shapes, 1–4 for time-reading (`lire`). Shape level 3 is a UI placeholder; level 2 (advanced shapes) is implemented via `WebController`'s `FORME_N2_*` arrays.

`DataSeeder` bulk-seeds only when a table is empty; the remaining logic is ad-hoc migration/renaming for existing databases. Catalog edits may not reach an existing `data/` database, so verify against a fresh database or reset it.

Scores are saved only when the exact `(menue, niveau1, niveau2, niveau3)` row exists; the Alpine result POST builds the variant from `mode`/`seconde`, so a `seconde` value with no matching `chrono Ns` row also drops silently. Adding a new mode/variant without seeding its `Exercice` row has the same effect. Also, `Score.login` is a denormalized string, not a foreign key; changing a user's login does not update old scores.

## Routes and frontend

- Menu pages: `/algebre`, `/geometrie`, `/heure`; operation pages: `/algebre/{addition,soustraction,multiplication}`, `/geometrie/forme`, `/heure/lire` (accept `?niveau=`).
- Exercise pages: `/{section}/{type}/exercice?niveau=&mode=libre|chrono|marathon&seconde=`.
- Alpine.js posts results with `fetch` to `/{section}/{type}/result` using query parameters (`niveau`, `mode`, `seconde`, `correct`), not a JSON body.
- Admin-only controls: algebra chrono-duration editing at `/algebre/{addition,soustraction,multiplication}/chrono/{id}` is gated by `"admin".equals(login)` in `WebController.saveChrono`; the multiplication debug form (`a`/`b`) is gated only in the `multiplication.ftlh` template — the `multiplicationExercice` controller accepts `a`/`b` from any logged-in user.
- Templates import the navigation macro from `layout.ftlh`. Bootstrap and Alpine are vendored under `src/main/resources/static`; no package manager is involved. Keep user-facing text in French and use FreeMarker `.ftlh` syntax/autoescaping.
