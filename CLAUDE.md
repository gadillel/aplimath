# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

The project's agent instructions live in `AGENTS.md` and are the source of truth for commands, persistence, auth, the exercise data model, and routes. Keep the two files consistent: put shared guidance in `AGENTS.md`, not here.

@AGENTS.md

## Additions specific to this checkout

### Packaged-jar / desktop launcher scripts

`AGENTS.md` covers `start.sh`/`kill.sh`; the remaining root scripts are for running Aplimath as a desktop app:

- `./build.sh` — `mvn clean package -DskipTests` → `target/aplimath-*.jar`.
- `./run.sh` — frees port 8080, builds the jar if missing, then `java -jar` it. Used by the desktop launcher.
- `./install.sh` — installs `icone/aplimath.svg` and a "Primaire Maths" menu entry generated from `aplimath.desktop` (where `__INSTALL_DIR__` is replaced with the repo path) under `~/.local/share/`. The repo must stay where it was when installed.

Because `run.sh` runs the packaged jar, avatar/mascot uploads via `PhotoStorage` do not work in that mode (see the exploded-classpath caveat in `AGENTS.md`). Use `start.sh` when testing those features.

### Code layout

Single package `com.aplimath` split into `model` (JPA entities: `User`, `Score`, `Exercice`, `Topic`), `repository` (Spring Data), `controller`, `config`, and `service`. Almost all page logic — menus, exercise generation, result saving, admin chrono editing, `/bd` — is in `controller/WebController.java` (~760 lines); `AuthController` handles login/registration and `UserController` handles the user profile. `TopicController` is the standalone REST API. `config/` holds `DataSeeder` (seeding plus ad-hoc migrations), `LoginInterceptor`/`WebConfig` (session auth wiring), and `SecurityConfig` (only the BCrypt bean).

### Environment

This directory is not a git repository.
