# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

The project's agent instructions live in `AGENTS.md` and are the source of truth for commands, persistence, auth, the exercise data model, and routes. Keep the two files consistent: put shared guidance in `AGENTS.md`, not here.

@AGENTS.md

## Additions specific to this checkout

### Desktop launcher

`./install.sh` installs `icone/aplimath.svg` and a "Primaire Maths" menu entry generated from `aplimath.desktop` (where `__INSTALL_DIR__` is replaced with the repo path) under `~/.local/share/`. The entry runs `run.sh`, so the repo must stay where it was installed.

### Home page stats

In `marathon` mode a score is a count of correct answers with no fixed maximum, not a mark out of 10. `WebController.index()` therefore computes the best and average marks from libre/chrono scores only and reports the marathon record separately. Keep that split when changing stats. The per-exercise table also has a « Dernière fois » column (rows sorted most recent first), and an « Historique » card lists every score with day, time and result.

### Code layout

Single package `com.aplimath` split into `model` (JPA entities: `User`, `Score`, `Exercice`, `Topic`), `repository` (Spring Data), `controller`, `config`, and `service`. Almost all page logic — menus, exercise generation, result saving, admin chrono editing, `/bd` — is in `controller/WebController.java` (~760 lines); `AuthController` handles login/registration and `UserController` handles the user profile. `TopicController` is the standalone REST API. `config/` holds `DataSeeder` (seeding plus ad-hoc migrations), `LoginInterceptor`/`WebConfig` (session auth wiring), and `SecurityConfig` (only the BCrypt bean).

### Git

This is a git repository (local branch `master`; `main` is the PR target). The VM has no network access, so commit locally only and give the user the `git push` command to run.
