
# DestinyCore

[![License: GPL v2](https://img.shields.io/badge/License-GPLv2-blue.svg)](./LICENSE)
[![Stars](https://img.shields.io/github/stars/slash-design/DestinyCore.svg?style=flat&logo=github)](https://github.com/slash-design/DestinyCore/stargazers)
[![Forks](https://img.shields.io/github/forks/slash-design/DestinyCore.svg?style=flat&logo=github)](https://github.com/slash-design/DestinyCore/network/members)

---

## 🚀 Build Status

Windows | GCC | Clang
:------------: | :------------: | :------------:
[![Windows x64](https://github.com/slash-design/DestinyCore/actions/workflows/win-x64-build.yml/badge.svg)](https://github.com/slash-design/DestinyCore/actions/workflows/win-x64-build.yml) | [![GCC](https://github.com/slash-design/DestinyCore/actions/workflows/gcc-build.yml/badge.svg)](https://github.com/slash-design/DestinyCore/actions/workflows/gcc-build.yml) | [![Clang](https://github.com/slash-design/DestinyCore/actions/workflows/clang-build.yml/badge.svg)](https://github.com/slash-design/DestinyCore/actions/workflows/clang-build.yml)

---

## 📖 Introduction

**DestinyCore** is a modern, modular **MMORPG server framework** written in C++ that supports **multiple platforms** (Windows, Linux, macOS) and builds cleanly with **GCC, Clang, and MSVC**.  

It is designed to be **lightweight, scalable, and extensible**, providing developers and server administrators with a stable foundation for World of Warcraft® (Legion 7.3.5) and beyond.  

Key goals of DestinyCore:
- ⚡ Modern C++ design (C++20+)
- 🔌 Modular architecture (authserver, worldserver, shared libs)
- 🤖 Integrated **PlayerBots** system
- 🌍 Multi-database support (auth, characters, world)
- 🛠️ Easy build system (CMake + GitHub Actions CI)
- 🎮 MMO-ready networking with scalability in mind

---

## 🛠️ Requirements

DestinyCore depends on modern development tools and libraries:

- **CMake 3.31+**
- **Boost 1.84.0**
- **MySQL 8.0**
- **OpenSSL 3.x**
- **GCC / Clang / MSVC (Visual Studio 2022 recommended)**

---

## 📦 Installation

1. Clone the repository:
   ```bash
   git clone https://github.com/slash-design/DestinyCore.git
   cd DestinyCore
   ```

2. Create a build directory:
   ```bash
   cmake -S . -B build -DTOOLS=ON
   cmake --build build
   ```

3. Configure your databases (`auth`, `characters`, `world`) and import the SQL structures provided in `/sql/base`.

4. Start the servers:
   ```bash
   ./bin/worldserver
   ./bin/bnetserver
   ```

---

## Docker

Docker Engine and the Docker Compose plugin are required. The images build both
servers inside Docker; `BUILD_JOBS` controls build parallelism (default: 2).

1. Create a `.env` file in the repository root with strong, unique passwords.
   `MYSQL_PASSWORD` must contain only ASCII letters and digits.
   ```dotenv
   MYSQL_ROOT_PASSWORD=replace-with-a-strong-root-password
   MYSQL_PASSWORD=replaceWithAStrongAlphanumericPassword
   ```
2. Run `sh build-containers.sh`. On first initialization MySQL creates the
   five empty databases and a `destiny` user; its data persists in the
   `mysql-data` volume. Changing passwords in `.env` later does not change
   existing MySQL accounts.
3. Download and extract the RAR archive from the
   [upstream DB 735.02 release](https://github.com/slash0x/DestinyCore/releases/tag/DB735.02),
   then run `sh import-database.sh /path/to/extracted`. It imports the base
   schemas, the world and hotfix dumps, and `sql/updates` into empty
   databases. Automatic SQL updates are disabled in the containers, so apply
   any later updates yourself. The files in `sql/base/dev` are not production
   databases.
4. Put extracted 7.3.5 client data (including `dbc`, `maps`, `vmaps` and
   `mmaps`) in `./data` (or set `DATA_DIR` in `.env` to its host path),
   configure the realm addresses in the auth database, then start both
   servers with `docker compose up -d`. The world data directory is mounted
   read-only. Ports 1119, 8081, 8085 and 8086 are published.

The default server configurations are used with container database addresses,
disabled database updates and world console, and `/data` as the world data
directory. To customize other settings, mount your own configuration file at
`/config/bnetserver.conf` or `/config/worldserver.conf` using a Compose
override. Start from the corresponding `.conf.dist` file so that all
container-specific settings are present; those settings always take precedence.
Set the Battle.net REST addresses for your clients and provide appropriate
certificates before exposing the service. The included certificates are for
development only. Stop the stack with `docker compose down`; the database
volume is retained.

---

## 🤝 Contributing

We welcome all contributions!  
Whether you’re fixing a bug, improving documentation, or adding new features — PRs are always appreciated.

- Fork the repo  
- Create a feature branch  
- Submit a pull request  

---

## 🐛 Reporting Issues

Issues can be reported directly via the [GitHub Issue Tracker](https://github.com/slash-design/DestinyCore/issues).  
Before creating a new one, please check for existing reports to avoid duplicates.

---

## 📜 License

This project is licensed under **GPL v2.0**.  
See the [LICENSE](./LICENSE) file for details.

---

## 🌐 Links

- 📂 [GitHub Repository](https://github.com/slash-design/DestinyCore)
- 📌 [Issues](https://github.com/slash-design/DestinyCore/issues)
- 📖 [Documentation (WIP)](https://github.com/slash-design/DestinyCore/wiki)

---

⭐ If you like DestinyCore, consider giving the project a star on GitHub!
